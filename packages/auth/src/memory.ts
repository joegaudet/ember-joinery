import { AuthError, type AuthUser, type SessionState } from './adapter.ts'
import type { CookieAdapter, Passkey, PasskeySupport } from './cookie.ts'
import { Listeners } from './-private/listeners.ts'

export interface MemoryAdapterOptions {
  /** `cookie` (default) shows the password form; `bearer` acts as a redirect provider. */
  transport?: 'cookie' | 'bearer'
  /** The provider name. Default `this site` for cookie, `Auth0` for bearer. */
  provider?: string
  /** Turns on passkeys (cookie only). Default true. */
  passkeys?: boolean
  /** Starts signed in as this user. */
  user?: AuthUser
  /** The password that `signInWithPassword` accepts. Default `secret`. */
  password?: string
  /** The passkeys at the start. */
  passkeyList?: Passkey[]
  /** The browser offers passkeys in the user name field (`passkeySupport().autofill`). */
  autofill?: boolean
  /** The password manager can add a passkey with no prompt (`passkeySupport().upgrade`). */
  upgrade?: boolean
}

export interface MemoryAdapter extends CookieAdapter {
  /** Signs in as `user` "at the provider", and tells the listeners. */
  signInAs(user: AuthUser): void
  /**
   * What the next passkey prompt does. Default `ok`. `wait` keeps it open until
   * `endPasskeyPrompt()`, so a test can see the waiting state. `refuse`: the user accepts the
   * prompt, and the host does not accept the passkey (an `AuthError` "invalid").
   */
  nextPasskey: 'ok' | 'cancel' | 'wait' | 'refuse'
  /** Ends a prompt that `nextPasskey: 'wait'` keeps open, as the user accepts it. */
  endPasskeyPrompt(): void
  /** True while a passkey autofill waits for the user. */
  readonly autofillWaiting: boolean
  /**
   * The user picks the passkey that the user name field offers, as with Face ID or Touch ID.
   * It completes the autofill sign-in that waits.
   */
  pickAutofillPasskey(): void
  /** How many times `confirmWithPasskey()` succeeded. */
  confirmations: number
  /** The seconds of `Retry-After` of the next password sign-in, or 0 for no limit. */
  rateLimitFor: number
  /** The error of the next `handleCallback`, as a provider gives it. */
  callbackError: AuthError | undefined
  /** The return paths that `signIn` got, in order. */
  signIns: (string | undefined)[]
}

export const DEMO_USER: AuthUser = {
  id: 'joe',
  name: 'Joe Gaudet',
  email: 'joe@example.com',
  method: 'passkey',
}

/**
 * An adapter that keeps its session in memory, for tests, stories, demos and prototypes. Pass
 * it to `session(this).configure(...)`. It acts as a cookie adapter with passkeys, or with
 * `transport: 'bearer'` as a redirect provider.
 *
 *   const adapter = memoryAdapter({ user: DEMO_USER })
 *   session(owner).configure(adapter, { server: false })
 */
export function memoryAdapter(options: MemoryAdapterOptions = {}): MemoryAdapter {
  const listeners = new Listeners()
  const transport = options.transport ?? 'cookie'
  let user = options.user
  let passkeys = [...(options.passkeyList ?? [])]
  let endPrompt = () => {}
  // The autofill that waits for the user: a browser has one at most.
  let autofill: { pick: () => void; stop: () => void } | undefined
  const stopAutofill = () => autofill?.stop()
  /** The host checks the answer of the user. */
  const hostCheck = () => {
    if (adapter.nextPasskey === 'refuse') {
      throw new AuthError('invalid', 'The host did not accept the passkey.')
    }
  }
  const passkeyPrompt = async () => {
    // A new prompt stops the autofill, as @simplewebauthn/browser does.
    stopAutofill()
    if (adapter.nextPasskey === 'wait') await new Promise<void>(resolve => (endPrompt = resolve))
    else await Promise.resolve()
    if (adapter.nextPasskey === 'cancel') throw new AuthError('cancelled', 'No passkey was used.')
    hostCheck()
  }
  const waitForAutofill = (signal?: AbortSignal) =>
    new Promise<void>((resolve, reject) => {
      stopAutofill()
      const entry = {
        pick: () => {
          autofill = undefined
          resolve()
        },
        stop: () => {
          autofill = undefined
          reject(new AuthError('cancelled', 'No passkey was used.'))
        },
      }
      if (signal?.aborted) return entry.stop()
      signal?.addEventListener('abort', () => autofill === entry && entry.stop(), { once: true })
      autofill = entry
    })
  const adapter: MemoryAdapter = {
    transport: transport as 'cookie',
    provider: options.provider ?? (transport === 'cookie' ? 'this site' : 'Auth0'),
    passkeys: transport === 'cookie' && options.passkeys !== false,
    async passkeySupport(): Promise<PasskeySupport> {
      return {
        autofill: adapter.passkeys && options.autofill === true,
        upgrade: adapter.passkeys && options.upgrade === true,
      }
    },
    get autofillWaiting() {
      return autofill !== undefined
    },
    pickAutofillPasskey() {
      if (!autofill) throw new Error('memoryAdapter: no passkey autofill waits')
      autofill.pick()
    },
    confirmations: 0,
    nextPasskey: 'ok',
    rateLimitFor: 0,
    callbackError: undefined,
    signIns: [],
    endPasskeyPrompt: () => endPrompt(),
    async state(): Promise<SessionState> {
      return user ? { status: 'signed-in', user } : { status: 'signed-out' }
    },
    async token() {
      return transport === 'bearer' && user ? `test-token-${user.id}` : null
    },
    subscribe: listener => listeners.add(listener),
    async signIn(opts = {}) {
      adapter.signIns.push(opts.returnTo)
    },
    async signOut() {
      user = undefined
      listeners.emit()
    },
    signInAs(next) {
      user = next
      listeners.emit()
    },
    async signInWithPassword(username, password) {
      if (adapter.rateLimitFor > 0) {
        throw new AuthError('rate-limited', 'Too many tries.', { retryAfter: adapter.rateLimitFor })
      }
      if (password !== (options.password ?? 'secret')) {
        throw new AuthError('invalid', 'The user name or password is not correct.')
      }
      adapter.signInAs({ ...DEMO_USER, id: username, method: 'password' })
    },
    async signInWithPasskey(opts = {}) {
      if (opts.autofill) {
        await waitForAutofill(opts.signal)
        hostCheck()
      } else await passkeyPrompt()
      adapter.signInAs({ ...DEMO_USER, method: 'passkey' })
    },
    async addPasskey(name = 'iCloud Keychain', opts = {}) {
      // An automatic add has no prompt. It still stops the autofill, as the browser does.
      if (opts.automatic) stopAutofill()
      else await passkeyPrompt()
      const passkey = {
        id: `pk${passkeys.length + 1}`,
        name,
        createdAt: '2026-12-08',
        lastUsedAt: null,
      }
      passkeys = [...passkeys, passkey]
      return passkey
    },
    async listPasskeys() {
      return passkeys
    },
    async removePasskey(id) {
      passkeys = passkeys.filter(p => p.id !== id)
    },
    async confirmWithPasskey() {
      await passkeyPrompt()
      if (!user) throw new AuthError('invalid', 'The host did not accept the passkey.')
      adapter.confirmations++
    },
    async handleCallback() {
      if (adapter.callbackError) throw adapter.callbackError
      adapter.signInAs({ ...DEMO_USER, method: 'redirect' })
      return { returnTo: '/studio/posts' }
    },
  }
  return adapter
}
