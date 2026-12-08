import Component from '@glimmer/component'
import Avatar from '@ember-joinery/ember/components/avatar'
import Button from '@ember-joinery/ember/components/button'
import DropdownMenu from '@ember-joinery/ember/components/dropdown-menu'
import Skeleton from '@ember-joinery/ember/components/skeleton'
import { t, translate } from '@ember-joinery/primitives/i18n'
import { messages } from '../messages.ts'
import { session } from '../session.ts'
import SignInButton from './sign-in-button.gts'

export interface UserMenuSignature {
  Args: {
    /** Called by the Passkeys item. Without it, the menu has no Passkeys item. */
    onPasskeys?: () => void
  }
  Element: HTMLButtonElement | HTMLAnchorElement
}

const eq = (a: unknown, b: unknown) => a === b

const initials = (name: string): string =>
  name
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 2)
    .map(word => word[0]?.toUpperCase())
    .join('')

/**
 * The header control of the session:
 *
 * - signed in: a menu button with the avatar and the name, and a menu with Sign out;
 * - signed out: a `<SignInButton>`;
 * - unknown (a server render, the first check): a skeleton, so the page never shows "Sign in"
 *   to a signed-in user for a moment.
 *
 *   <UserMenu @onPasskeys={{this.openPasskeys}} />
 */
export default class UserMenu extends Component<UserMenuSignature> {
  get session() {
    return session(this)
  }

  get user() {
    return this.session.user
  }

  get initials(): string {
    return initials(this.user?.name ?? '')
  }

  get label(): string {
    return translate(this, messages.userMenuLabel, { name: this.user?.name ?? '' })
  }

  get method(): string | undefined {
    const method = this.user?.method
    return method === 'passkey' || method === 'password'
      ? translate(this, messages.signedInWith, { method })
      : this.user?.email
  }

  signOut = () => void this.session.signOut()

  <template>
    {{#if this.user}}
      <DropdownMenu @name="user-menu" as |m|>
        <Button @variant="ghost" aria-label={{this.label}} {{m.trigger}} ...attributes>
          <Avatar @size="sm" as |a|>
            {{#if this.user.picture}}<a.Image @src={{this.user.picture}} alt="" />{{/if}}
            <a.Fallback>{{this.initials}}</a.Fallback>
          </Avatar>
          {{this.user.name}}
        </Button>
        <m.Content @align="end">
          <m.Label data-test-jn-part="label">
            <div>{{this.user.name}}</div>
            {{#if this.method}}<div data-test-jn-part="method">{{this.method}}</div>{{/if}}
          </m.Label>
          <m.Separator />
          {{#if @onPasskeys}}
            <m.Item @onSelect={{@onPasskeys}} data-test-jn-part="passkeys">
              {{t messages.passkeysItem}}
            </m.Item>
            <m.Separator />
          {{/if}}
          <m.Item @onSelect={{this.signOut}} data-test-jn-part="sign-out">
            {{t messages.signOut}}
          </m.Item>
        </m.Content>
      </DropdownMenu>
    {{else if (eq this.session.state.status "signed-out")}}
      <SignInButton @size="sm" ...attributes />
    {{else}}
      <Skeleton
        @name="user-menu-loading"
        class="jn-avatar"
        role="status"
        aria-label={{t messages.sessionLoading}}
      />
    {{/if}}
  </template>
}
