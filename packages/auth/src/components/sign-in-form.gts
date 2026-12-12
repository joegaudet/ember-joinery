import Component from '@glimmer/component'
import type Owner from '@ember/owner'
import { tracked } from '@glimmer/tracking'
import { registerDestructor } from '@ember/destroyable'
import { hash } from '@ember/helper'
import { on } from '@ember/modifier'
import { waitForPromise } from '@ember/test-waiters'
import { CircleAlert, KeyRound } from 'lucide'
import Alert from '@ember-joinery/ember/components/alert'
import Button from '@ember-joinery/ember/components/button'
import Card from '@ember-joinery/ember/components/card'
import Field, {
  FieldDescription,
  FieldGroup,
  FieldLabel,
  FieldSeparator,
} from '@ember-joinery/ember/components/field'
import Icon from '@ember-joinery/ember/components/icon'
import Input from '@ember-joinery/ember/components/input'
import Spinner from '@ember-joinery/ember/components/spinner'
import { idFor } from '@ember-joinery/primitives/id'
import { t, translate } from '@ember-joinery/primitives/i18n'
import { AuthError, safeReturnTo } from '../adapter.ts'
import type { CookieAdapter, PasskeySupport } from '../cookie.ts'
import { messages } from '../messages.ts'
import { session } from '../session.ts'
import SignInButton from './sign-in-button.gts'

type Phase = 'idle' | 'passkey' | 'working'

export interface SignInFormSignature {
  Args: {
    /** The local path to go to after the sign-in. Default `/`. */
    returnTo?: string
    /** The card title. Default "Sign in". */
    title?: string
    /** The text under the title. Default: one for the kind of adapter. */
    description?: string
    /** Called after a sign-in, in place of the default: a transition to `returnTo`. */
    onSignedIn?: (returnTo: string) => void
    /** The form's name, for its harness (`data-test-jn-name`). */
    name?: string
  }
  Blocks: {
    /** Below the card: for example who can sign in. */
    footer: []
  }
  Element: HTMLDivElement
}

/**
 * The sign-in screen. It reads the adapter of `session(this)`:
 *
 * - A cookie adapter shows a passkey button (when passkeys are on), then the user name and
 *   password fields, which a password manager can fill.
 * - A redirect adapter (Auth0, OIDC, Clerk, WorkOS) shows one `<SignInButton>`.
 *
 *   <SignInForm @returnTo={{this.returnTo}} @title="Sign in to the studio" />
 *
 * Errors show in an alert with the `alert` role. A closed passkey prompt is not an error.
 *
 * Where the browser can, the user name field offers the passkeys of the site (passkey
 * autofill), so the user signs in with Face ID or Touch ID from the field. With
 * `passkeys.upgrade` on the adapter, a password sign-in also asks the password manager for a
 * passkey, with no prompt.
 */
export default class SignInForm extends Component<SignInFormSignature> {
  @tracked phase: Phase = 'idle'
  @tracked error: AuthError | undefined
  /** True when `error` came from a passkey, not from the password. */
  @tracked passkeyError = false
  @tracked username = ''

  /** What the browser can do with passkeys, once the adapter has said. */
  #support: PasskeySupport | undefined
  /** Stops the passkey autofill that waits for the user. */
  #autofill: AbortController | undefined

  constructor(owner: Owner, args: SignInFormSignature['Args']) {
    super(owner, args)
    registerDestructor(this, () => this.#autofill?.abort())
    void this.#checkSupport()
  }

  get session() {
    return session(this)
  }

  get cookie(): CookieAdapter | undefined {
    const adapter = this.session.adapter
    return adapter?.transport === 'cookie' ? (adapter as CookieAdapter) : undefined
  }

  get hasPasskeys(): boolean {
    return this.cookie?.passkeys === true
  }

  get busy(): boolean {
    return this.phase !== 'idle'
  }

  get waitingForPasskey(): boolean {
    return this.phase === 'passkey'
  }

  get working(): boolean {
    return this.phase === 'working'
  }

  get returnTo(): string {
    return safeReturnTo(this.args.returnTo)
  }

  get description(): string {
    if (this.args.description) return this.args.description
    if (!this.cookie) {
      return translate(this, messages.signInRedirectDescription, {
        provider: this.session.adapter?.provider ?? '',
      })
    }
    return translate(
      this,
      this.hasPasskeys ? messages.signInPasskeyDescription : messages.signInPasswordDescription,
    )
  }

  get errorTitle(): string | undefined {
    switch (this.error?.code) {
      case undefined:
      case 'cancelled':
        return undefined
      case 'invalid':
        return translate(this, this.passkeyError ? messages.passkeyRefused : messages.invalid)
      case 'rate-limited':
        return translate(this, messages.rateLimited)
      default:
        return translate(this, messages.networkError)
    }
  }

  get errorDescription(): string | undefined {
    if (this.error?.code !== 'rate-limited') return undefined
    const minutes = Math.max(1, Math.ceil((this.error.retryAfter ?? 60) / 60))
    return translate(
      this,
      this.hasPasskeys ? messages.rateLimitedWait : messages.rateLimitedNoPasskey,
      { minutes },
    )
  }

  get ids() {
    const id = idFor(this)
    return { username: `${id}-username`, password: `${id}-password` }
  }

  #run = async (phase: Phase, work: (adapter: CookieAdapter) => Promise<void>) => {
    const adapter = this.cookie
    if (!adapter || this.phase !== 'idle') return
    this.phase = phase
    this.error = undefined
    try {
      await waitForPromise(work(adapter))
      await this.#signedIn()
    } catch (e) {
      this.passkeyError = phase === 'passkey'
      this.error = e instanceof AuthError ? e : new AuthError('network', String(e))
    } finally {
      if (!this.isDestroying) this.phase = 'idle'
    }
  }

  #signedIn = async () => {
    await this.session.refresh()
    if (this.args.onSignedIn) this.args.onSignedIn(this.returnTo)
    else this.session.router.transitionTo(this.returnTo)
  }

  /** Asks the adapter what the browser can do, then starts the autofill where it can. */
  #checkSupport = async () => {
    const adapter = this.cookie
    if (!adapter?.passkeys || this.session.isServer) return
    try {
      this.#support = await waitForPromise(adapter.passkeySupport())
    } catch {
      return
    }
    void this.#listen()
  }

  /**
   * Offers the passkeys in the user name field, and signs in when the user picks one. It waits
   * with no test waiter: the user may never pick one. A prompt of the passkey button stops it,
   * and the form starts it again when that prompt ends with no sign-in.
   */
  #listen = async () => {
    const adapter = this.cookie
    if (!adapter || !this.#support?.autofill || this.#autofill || this.isDestroying) return
    const controller = new AbortController()
    this.#autofill = controller
    let again = false
    try {
      await adapter.signInWithPasskey({ autofill: true, signal: controller.signal })
      await waitForPromise(this.#signedIn())
    } catch (e) {
      // Before the user picks a passkey, an error is not theirs to see: the button stays. After,
      // the host refused the passkey: say so, and offer the passkeys again.
      if (e instanceof AuthError && e.code === 'invalid' && !this.isDestroying) {
        this.passkeyError = true
        this.error = e
        again = true
      }
    } finally {
      if (this.#autofill === controller) this.#autofill = undefined
    }
    if (again) void this.#listen()
  }

  /** After a password sign-in, asks the password manager for a passkey, with no prompt. */
  #upgrade = (adapter: CookieAdapter) => {
    if (!this.#support?.upgrade) return
    // The user has signed in: a passkey that the browser does not add is no error of theirs.
    waitForPromise(adapter.addPasskey(undefined, { automatic: true })).catch(() => {})
  }

  submit = (event: SubmitEvent) => {
    event.preventDefault()
    const form = new FormData(event.target as HTMLFormElement)
    this.username = String(form.get('username') ?? '')
    const password = String(form.get('password') ?? '')
    const passwordInput = (event.target as HTMLFormElement).elements.namedItem('password')
    void this.#run('working', async adapter => {
      try {
        await adapter.signInWithPassword(this.username, password, this.returnTo)
      } finally {
        // The password never stays in the field after a try.
        if (passwordInput instanceof HTMLInputElement) passwordInput.value = ''
      }
      this.#upgrade(adapter)
    })
  }

  usePasskey = async () => {
    await this.#run('passkey', adapter => adapter.signInWithPasskey())
    // The prompt stopped the autofill. With no sign-in, the field offers the passkeys again.
    if (!this.session.isSignedIn) void this.#listen()
  }

  <template>
    <div data-test-jn="sign-in-form" data-test-jn-name={{@name}} ...attributes>
      <Card as |c|>
        <c.Header>
          <c.Title>{{if @title @title (t messages.signInTitle)}}</c.Title>
          <c.Description>{{this.description}}</c.Description>
        </c.Header>
        <c.Content>
          {{#if this.cookie}}
            <form method="post" novalidate {{on "submit" this.submit}}>
              <FieldGroup>
                {{#if this.session.signedOutElsewhere}}
                  <Alert role="status" data-test-jn-part="signed-out-elsewhere" as |a|>
                    <a.Title>{{t messages.signedOutElsewhere}}</a.Title>
                    <a.Description>{{t messages.signedOutElsewhereHelp}}</a.Description>
                  </Alert>
                {{/if}}
                {{#if this.errorTitle}}
                  <Alert @variant="destructive" data-test-jn-part="sign-in-error" as |a|>
                    <Icon @icon={{CircleAlert}} />
                    <a.Title>{{this.errorTitle}}</a.Title>
                    {{#if this.errorDescription}}
                      <a.Description>{{this.errorDescription}}</a.Description>
                    {{/if}}
                  </Alert>
                {{/if}}
                {{#if this.hasPasskeys}}
                  <Field>
                    <Button
                      @variant="outline"
                      type="button"
                      disabled={{this.busy}}
                      data-test-jn-part="passkey"
                      {{on "click" this.usePasskey}}
                    >
                      <Icon @icon={{KeyRound}} />
                      {{t messages.withPasskey}}
                    </Button>
                    {{#if this.waitingForPasskey}}
                      <FieldDescription role="status" data-test-jn-part="passkey-status">
                        {{t messages.waitingForPasskey}}
                      </FieldDescription>
                    {{/if}}
                  </Field>
                  <FieldSeparator>{{t messages.orPassword}}</FieldSeparator>
                {{/if}}
                <Field>
                  <FieldLabel for={{this.ids.username}}>{{t messages.username}}</FieldLabel>
                  <Input
                    id={{this.ids.username}}
                    name="username"
                    autocomplete={{if this.hasPasskeys "username webauthn" "username"}}
                    autocapitalize="none"
                    spellcheck="false"
                    value={{this.username}}
                    required
                  />
                </Field>
                <Field>
                  <FieldLabel for={{this.ids.password}}>{{t messages.password}}</FieldLabel>
                  <Input
                    id={{this.ids.password}}
                    name="password"
                    type="password"
                    autocomplete="current-password"
                    required
                  />
                </Field>
                <Field>
                  <Button
                    type="submit"
                    disabled={{this.busy}}
                    aria-busy={{if this.working "true"}}
                    data-test-jn-part="submit"
                  >
                    {{#if this.working}}
                      <Spinner />
                      {{t messages.signingIn}}
                    {{else}}
                      {{t messages.submit}}
                    {{/if}}
                  </Button>
                </Field>
              </FieldGroup>
            </form>
          {{else}}
            <FieldGroup>
              <Field>
                <SignInButton @returnTo={{this.returnTo}} />
                <FieldDescription>
                  {{t messages.returnsTo (hash path=this.returnTo)}}
                </FieldDescription>
              </Field>
            </FieldGroup>
          {{/if}}
        </c.Content>
      </Card>
      {{yield to="footer"}}
    </div>
  </template>
}
