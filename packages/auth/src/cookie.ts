import { isFunction } from '@sindresorhus/is'
import {
  AuthError,
  isServer,
  safeReturnTo,
  type AuthAdapter,
  type AuthUser,
  type SessionState,
} from './adapter.ts'
import { REQUESTED_WITH } from './auth-fetch.ts'
import { Listeners, goToSignIn, str } from './-private/listeners.ts'

/** The browser half of WebAuthn: `@simplewebauthn/browser`, or a module with its shape. */
export interface WebAuthnLike {
  startAuthentication(options: {
    optionsJSON: never
    useBrowserAutofill?: boolean
  }): Promise<unknown>
  startRegistration(options: { optionsJSON: never; useAutoRegister?: boolean }): Promise<unknown>
  /**
   * Stops the ceremony that runs now. `@simplewebauthn/browser` has it. Without it, a passkey
   * autofill that the app stops stays open in the browser until the page unloads.
   */
  WebAuthnAbortService?: { cancelCeremony(): void }
}

/** What this browser can do with passkeys, in addition to a prompt. */
export interface PasskeySupport {
  /**
   * The browser offers the passkeys in the user name field: Face ID or Touch ID from the
   * autofill list (WebAuthn conditional mediation).
   */
  autofill: boolean
  /**
   * After a password sign-in, the password manager can add a passkey with no prompt (WebAuthn
   * conditional create). Only when `passkeys.upgrade` is set.
   */
  upgrade: boolean
}

export interface Passkey {
  id: string
  name: string
  createdAt: string
  lastUsedAt: string | null
}

export interface CookieAdapterOptions {
  /** `GET` gives the user (200) or 401. */
  me: string
  /** `POST` signs in with `username`, `password` and `next`. Also the sign-in page. */
  signIn: string
  /** `POST` signs out. */
  signOut: string
  /**
   * Turns on passkeys. `base` is the path of the passkey endpoints. `webauthn` loads the
   * browser half, so it is in your bundle only when it is used:
   * `webauthn: () => import('@simplewebauthn/browser')`.
   *
   * `upgrade: true` lets `SignInForm` ask the password manager for a passkey after a password
   * sign-in, with no prompt. Your host must accept that `add` (see "Cookie sessions").
   */
  passkeys?: { base: string; webauthn: () => Promise<WebAuthnLike>; upgrade?: boolean }
  /** The `fetch` to use. Default: the global `fetch`. */
  fetch?: typeof fetch
}

export interface SignInWithPasskeyOptions {
  /**
   * Offer the passkeys in the user name field, and wait until the user picks one. The field
   * must have `autocomplete="username webauthn"`. Ask `passkeySupport()` first.
   */
  autofill?: boolean
  /** Stops the sign-in. The promise then rejects with an `AuthError` "cancelled". */
  signal?: AbortSignal
}

export interface AddPasskeyOptions {
  /**
   * Ask the password manager to add a passkey with no prompt, right after a password sign-in.
   * Ask `passkeySupport()` first. The host gets `automatic: true`.
   */
  automatic?: boolean
}

export interface CookieAdapter extends AuthAdapter {
  readonly transport: 'cookie'
  /**
   * True when the adapter has passkeys and this browser can use them: it has WebAuthn and the
   * page is in a secure context (HTTPS or localhost). Always true on the server, so the server
   * render and the browser render agree where WebAuthn works.
   */
  readonly passkeys: boolean
  /** What this browser can do with passkeys, in addition to a prompt. */
  passkeySupport(): Promise<PasskeySupport>
  signInWithPassword(username: string, password: string, returnTo?: string): Promise<void>
  signInWithPasskey(options?: SignInWithPasskeyOptions): Promise<void>
  addPasskey(name?: string, options?: AddPasskeyOptions): Promise<Passkey>
  listPasskeys(): Promise<Passkey[]>
  removePasskey(id: string): Promise<void>
  /**
   * Asks the signed-in user for one of their passkeys before a sensitive action, such as a
   * delete. The host checks the answer and keeps the time in the session. The endpoint of the
   * action then checks that time. Throws an `AuthError`: "cancelled" for a closed prompt,
   * "invalid" for a passkey of another user.
   */
  confirmWithPasskey(): Promise<void>
}

const cancelled = (error: unknown) => {
  const e = error as { name?: string; code?: string }
  return (
    e.name === 'NotAllowedError' || e.name === 'AbortError' || e.code === 'ERROR_CEREMONY_ABORTED'
  )
}

const NO_SUPPORT: PasskeySupport = { autofill: false, upgrade: false }

interface CredentialStatics {
  isConditionalMediationAvailable?: () => Promise<boolean>
  getClientCapabilities?: () => Promise<Record<string, boolean>>
}

/** `PublicKeyCredential` of this browser, or undefined where WebAuthn cannot run. */
function credentialApi(): CredentialStatics | undefined {
  if (isServer() || !globalThis.isSecureContext) return undefined
  const api: unknown = (globalThis as { PublicKeyCredential?: unknown }).PublicKeyCredential
  return isFunction(api) ? (api as CredentialStatics) : undefined
}

/** Asks the browser, and gives false when the browser has no such question or it fails. */
async function ask<T>(question: (() => Promise<T>) | undefined, fallback: T): Promise<T> {
  if (!question) return fallback
  try {
    return await question()
  } catch {
    return fallback
  }
}

/**
 * The adapter for a session that the host keeps in an `HttpOnly` cookie: Rails, Django,
 * Auth.js, Better Auth, or a password and passkey sign-in of your own. JavaScript never sees
 * a token, so `token()` is always null. The host contract is on the guide page "Cookie
 * sessions".
 */
export function cookieAdapter(options: CookieAdapterOptions): CookieAdapter {
  const listeners = new Listeners()
  const request = async (method: string, path: string, body?: unknown, form = false) => {
    const fetchFn = options.fetch ?? globalThis.fetch.bind(globalThis)
    const headers: Record<string, string> = { 'x-requested-with': REQUESTED_WITH }
    let payload: string | undefined
    if (body !== undefined) {
      headers['content-type'] = form ? 'application/x-www-form-urlencoded' : 'application/json'
      payload = form
        ? new URLSearchParams(body as Record<string, string>).toString()
        : JSON.stringify(body)
    }
    try {
      // A redirect could send the password to another origin: the contract answers 2xx.
      return await fetchFn(path, {
        method,
        headers,
        body: payload,
        credentials: 'same-origin',
        redirect: 'error',
      })
    } catch (e) {
      throw new AuthError('network', (e as Error).message)
    }
  }
  const fail = (
    response: Response,
    invalid = 'The user name or password is not correct.',
  ): never => {
    if (response.status === 401 || response.status === 403) {
      throw new AuthError('invalid', invalid)
    }
    if (response.status === 429) {
      const seconds = Number(response.headers.get('retry-after'))
      throw new AuthError('rate-limited', 'Too many tries.', {
        retryAfter: Number.isFinite(seconds) && seconds > 0 ? seconds : undefined,
      })
    }
    throw new AuthError('network', `The server answered ${response.status}.`)
  }
  const webauthn = async () => {
    if (!options.passkeys) throw new Error('cookieAdapter: passkeys are not turned on')
    return { base: options.passkeys.base, lib: await options.passkeys.webauthn() }
  }
  type Kind = 'sign-in' | 'add' | 'confirm'
  const challenge = async (base: string, kind: Kind, extra: Record<string, unknown> = {}) => {
    const response = await request('POST', `${base}/options`, { kind, ...extra })
    if (!response.ok) fail(response)
    return (await response.json()) as never
  }
  /** Runs the browser prompt, and makes each error an `AuthError`. */
  const ceremony = async (
    lib: WebAuthnLike,
    none: string,
    run: () => Promise<unknown>,
    signal?: AbortSignal,
  ): Promise<unknown> => {
    if (signal?.aborted) throw new AuthError('cancelled', none)
    let open = true
    // Stop only this ceremony: a later one already stopped it, and must go on.
    const stop = () => {
      if (open) lib.WebAuthnAbortService?.cancelCeremony()
    }
    signal?.addEventListener('abort', stop, { once: true })
    try {
      return await run()
    } catch (e) {
      if (cancelled(e)) throw new AuthError('cancelled', none)
      throw new AuthError('provider', (e as Error).message)
    } finally {
      open = false
      signal?.removeEventListener('abort', stop)
    }
  }

  return {
    transport: 'cookie',
    provider: 'this site',
    get passkeys() {
      return options.passkeys !== undefined && (isServer() || credentialApi() !== undefined)
    },
    async passkeySupport() {
      const api = options.passkeys ? credentialApi() : undefined
      if (!api) return NO_SUPPORT
      const [autofill, capabilities] = await Promise.all([
        ask(api.isConditionalMediationAvailable?.bind(api), false),
        options.passkeys?.upgrade
          ? ask(api.getClientCapabilities?.bind(api), {} as Record<string, boolean>)
          : ({} as Record<string, boolean>),
      ])
      return { autofill: autofill === true, upgrade: capabilities.conditionalCreate === true }
    },
    async state(): Promise<SessionState> {
      const response = await request('GET', options.me)
      if (response.status === 401 || response.status === 403) return { status: 'signed-out' }
      if (!response.ok) fail(response)
      const u = (await response.json()) as Record<string, unknown>
      const id = str(u.id) ?? ''
      const user: AuthUser = {
        id,
        name: str(u.name) ?? str(u.email) ?? id,
        email: str(u.email),
        picture: str(u.picture),
        method: str(u.method),
      }
      return { status: 'signed-in', user }
    },
    token: async () => null,
    subscribe: listener => listeners.add(listener),
    async signIn(opts = {}) {
      goToSignIn(options.signIn, safeReturnTo(opts.returnTo))
    },
    async signOut() {
      const response = await request('POST', options.signOut)
      // A refused sign-out keeps the session on the server, so the UI must not say signed out.
      if (!response.ok) fail(response)
      listeners.emit()
    },
    async signInWithPassword(username, password, returnTo) {
      const body = { username, password, next: safeReturnTo(returnTo) }
      const response = await request('POST', options.signIn, body, true)
      if (!response.ok) fail(response)
      listeners.emit()
    },
    async signInWithPasskey(opts = {}) {
      const { base, lib } = await webauthn()
      const optionsJSON = await challenge(base, 'sign-in')
      const answer = await ceremony(
        lib,
        'No passkey was used.',
        () => lib.startAuthentication({ optionsJSON, useBrowserAutofill: opts.autofill }),
        opts.signal,
      )
      const response = await request('POST', `${base}/verify`, {
        kind: 'sign-in',
        response: answer,
      })
      if (!response.ok) fail(response, 'The host did not accept the passkey.')
      listeners.emit()
    },
    async addPasskey(name, opts = {}) {
      const { base, lib } = await webauthn()
      // The host relaxes its checks for an automatic add only, so it must know of one.
      const automatic = opts.automatic ? { automatic: true } : {}
      const optionsJSON = await challenge(base, 'add', automatic)
      const answer = await ceremony(lib, 'No passkey was added.', () =>
        lib.startRegistration({ optionsJSON, useAutoRegister: opts.automatic }),
      )
      const response = await request('POST', `${base}/verify`, {
        kind: 'add',
        response: answer,
        name,
        ...automatic,
      })
      if (!response.ok) fail(response, 'The host did not accept the passkey.')
      return (await response.json()) as Passkey
    },
    async confirmWithPasskey() {
      const { base, lib } = await webauthn()
      const optionsJSON = await challenge(base, 'confirm')
      const answer = await ceremony(lib, 'No passkey was used.', () =>
        lib.startAuthentication({ optionsJSON }),
      )
      const response = await request('POST', `${base}/verify`, {
        kind: 'confirm',
        response: answer,
      })
      if (!response.ok) fail(response, 'The host did not accept the passkey.')
    },
    async listPasskeys() {
      const { base } = await webauthn()
      const response = await request('GET', base)
      if (!response.ok) fail(response)
      return (await response.json()) as Passkey[]
    },
    async removePasskey(id) {
      const { base } = await webauthn()
      const response = await request('DELETE', `${base}/${encodeURIComponent(id)}`)
      if (!response.ok) fail(response)
    },
  }
}
