import { module, test } from 'qunit'
import { setupTest } from 'test-app/tests/helpers'
import {
  AuthError,
  auth0Adapter,
  authFetch,
  cookieAdapter,
  crossTab,
  oidcAdapter,
  safeReturnTo,
  type AuthAdapter,
  type WebAuthnLike,
} from '@ember-joinery/auth'
import { fakeAuth0, fakeHost, fakeUserManager } from './-fakes.ts'

const studio = (h = fakeHost(), webauthn?: WebAuthnLike) =>
  cookieAdapter({
    me: '/studio/me',
    signIn: '/studio/login',
    signOut: '/studio/logout',
    fetch: h.fetch,
    passkeys: webauthn ? { base: '/studio/passkeys', webauthn: async () => webauthn } : undefined,
  })

const okWebAuthn: WebAuthnLike = {
  startAuthentication: async () => ({ id: 'cred' }),
  startRegistration: async () => ({ id: 'cred' }),
}

module('Integration | auth | safeReturnTo (NFR-3)', function (hooks) {
  setupTest(hooks)

  test('a local path stays', function (assert) {
    assert.strictEqual(safeReturnTo('/studio/posts?tab=drafts#top'), '/studio/posts?tab=drafts#top')
  })

  test('another origin, a protocol-relative path or a trick becomes /', function (assert) {
    for (const bad of [
      'https://evil.example/',
      '//evil.example',
      '/\\evil.example',
      '%2F%2Fevil.example',
      '/%2Fevil.example',
      '/\t/evil.example',
      'javascript:alert(1)',
      '',
      undefined,
      42,
    ]) {
      assert.strictEqual(safeReturnTo(bad), '/', String(bad))
    }
  })
})

module('Integration | auth | authFetch (FR-3)', function (hooks) {
  setupTest(hooks)

  const bearer = (tokens: string[], renew = true): AuthAdapter & { signIns: number } => {
    const a = {
      signIns: 0,
      transport: 'bearer' as const,
      provider: 'Test',
      state: async () => ({ status: 'signed-out' as const }),
      token: async () => tokens[0] ?? null,
      subscribe: () => () => {},
      signIn: async () => void a.signIns++,
      signOut: async () => {},
      renew: renew
        ? async () => {
            tokens.shift()
            return tokens.length > 0
          }
        : undefined,
    }
    return a
  }

  test('a bearer adapter adds its token, but keeps a header that the caller set', async function (assert) {
    const seen: (string | null)[] = []
    const f = authFetch(bearer(['t1']), {
      fetch: async (_i, init) => {
        seen.push(new Headers(init?.headers).get('authorization'))
        return new Response('{}')
      },
    })
    await f('/api/posts')
    await f('/api/posts', { headers: { authorization: 'Basic abc' } })
    assert.deepEqual(seen, ['Bearer t1', 'Basic abc'])
  })

  test('a 401 renews one time and sends again', async function (assert) {
    const seen: (string | null)[] = []
    const adapter = bearer(['old', 'new'])
    const f = authFetch(adapter, {
      fetch: async (_i, init) => {
        const auth = new Headers(init?.headers).get('authorization')
        seen.push(auth)
        return new Response(null, { status: auth === 'Bearer new' ? 200 : 401 })
      },
    })
    const response = await f('/api/posts')
    assert.strictEqual(response.status, 200)
    assert.deepEqual(seen, ['Bearer old', 'Bearer new'])
    assert.strictEqual(adapter.signIns, 0)
  })

  test('a second 401 calls onUnauthorized with the URL, and gives the 401 back', async function (assert) {
    const urls: string[] = []
    const f = authFetch(bearer(['a', 'b']), {
      fetch: async () => new Response(null, { status: 401 }),
      onUnauthorized: url => void urls.push(url),
    })
    assert.strictEqual((await f('/api/posts')).status, 401)
    assert.deepEqual(urls, ['/api/posts'])
  })

  test('with no renew, a 401 starts the sign-in of the adapter', async function (assert) {
    const adapter = bearer(['a'], false)
    const f = authFetch(adapter, { fetch: async () => new Response(null, { status: 401 }) })
    await f('/api/posts')
    assert.strictEqual(adapter.signIns, 1)
  })

  test('a cookie adapter sends same-origin credentials and the X-Requested-With header, and no token', async function (assert) {
    let init: RequestInit | undefined
    const f = authFetch(studio(), {
      fetch: async (_i, i) => {
        init = i
        return new Response('{}')
      },
    })
    await f('/studio/api/posts', { method: 'POST' })
    const headers = new Headers(init?.headers)
    assert.strictEqual(init?.credentials, 'same-origin')
    assert.strictEqual(headers.get('x-requested-with'), 'joinery-auth')
    assert.false(headers.has('authorization'))
  })
})

module('Integration | auth | cookie adapter (FR-4, FR-8, FR-9)', function (hooks) {
  setupTest(hooks)

  test('a password sign-in posts a form with a safe next, then /me gives the user', async function (assert) {
    const h = fakeHost()
    const adapter = studio(h)
    await adapter.signInWithPassword('joe', 'secret', 'https://evil.example/')
    const post = h.requests.find(r => r.method === 'POST')
    assert.strictEqual(post?.path, '/studio/login')
    assert.strictEqual(post?.headers.get('content-type'), 'application/x-www-form-urlencoded')
    assert.strictEqual(post?.headers.get('x-requested-with'), 'joinery-auth')
    assert.deepEqual(Object.fromEntries(new URLSearchParams(post?.body)), {
      username: 'joe',
      password: 'secret',
      next: '/',
    })
    const state = await adapter.state()
    assert.strictEqual(state.status === 'signed-in' && state.user.name, 'Joe Gaudet')
  })

  test('a wrong password is an AuthError "invalid"', async function (assert) {
    const h = fakeHost()
    h.nextLogin = 'invalid'
    const error = await studio(h)
      .signInWithPassword('joe', 'nope')
      .catch((e: unknown) => e)
    assert.true(error instanceof AuthError)
    assert.strictEqual((error as AuthError).code, 'invalid')
    assert.false(h.signedIn)
  })

  test('a 429 is "rate-limited" with the seconds of Retry-After', async function (assert) {
    const h = fakeHost()
    h.nextLogin = 'limited'
    const error = (await studio(h)
      .signInWithPassword('joe', 'x')
      .catch((e: unknown) => e)) as AuthError
    assert.strictEqual(error.code, 'rate-limited')
    assert.strictEqual(error.retryAfter, 900)
  })

  test('a passkey sign-in asks for a challenge, runs the ceremony and verifies it', async function (assert) {
    const h = fakeHost()
    const calls: string[] = []
    const adapter = studio(h, {
      startAuthentication: async o => {
        calls.push(`auth:${JSON.stringify(o.optionsJSON)}`)
        return { id: 'cred' }
      },
      startRegistration: async () => ({}),
    })
    await adapter.signInWithPasskey()
    assert.deepEqual(calls, ['auth:{"challenge":"abc","rpId":"app.example"}'])
    assert.deepEqual(
      h.requests.map(r => `${r.method} ${r.path}`),
      ['POST /studio/passkeys/options', 'POST /studio/passkeys/verify'],
    )
    assert.true(h.signedIn)
  })

  test('a closed passkey prompt is "cancelled" and sends no verify', async function (assert) {
    const h = fakeHost()
    const adapter = studio(h, {
      startAuthentication: async () => {
        throw Object.assign(new Error('The operation either timed out or was not allowed.'), {
          name: 'NotAllowedError',
        })
      },
      startRegistration: async () => ({}),
    })
    const error = (await adapter.signInWithPasskey().catch((e: unknown) => e)) as AuthError
    assert.strictEqual(error.code, 'cancelled')
    assert.false(h.requests.some(r => r.path.endsWith('/verify')))
  })

  test('add, list and remove passkeys', async function (assert) {
    const h = fakeHost()
    h.signedIn = true
    const adapter = studio(h, okWebAuthn)
    const added = await adapter.addPasskey('Laptop')
    assert.strictEqual(added.id, 'pk1')
    assert.deepEqual(
      (await adapter.listPasskeys()).map(p => p.id),
      ['pk1'],
    )
    await adapter.removePasskey('pk1')
    assert.deepEqual(await adapter.listPasskeys(), [])
  })

  test('with no passkeys set, the passkey methods throw', async function (assert) {
    const adapter = studio()
    assert.false(adapter.passkeys)
    await assert.rejects(adapter.listPasskeys(), /passkeys are not turned on/)
  })

  test('a server error is "network", not signed-out', async function (assert) {
    const adapter = cookieAdapter({
      me: '/me',
      signIn: '/login',
      signOut: '/logout',
      fetch: async () => new Response(null, { status: 500 }),
    })
    const error = (await adapter.state().catch((e: unknown) => e)) as AuthError
    assert.strictEqual(error.code, 'network')
  })
})

module('Integration | auth | provider fixes (FR-2, FR-7)', function (hooks) {
  setupTest(hooks)

  test('Auth0: signIn carries a safe return path, and handleCallback gives it back', async function (assert) {
    const f = fakeAuth0()
    const adapter = auth0Adapter(f.sdk)
    await adapter.signIn({ returnTo: '//evil.example' })
    assert.deepEqual(f.signInStarts, [{ returnTo: '/' }])
    const { returnTo } = await adapter.handleCallback!(
      new URL('https://app.example/auth/callback?code=c'),
    )
    assert.strictEqual(returnTo, '/studio/posts')
  })

  test('Auth0: a provider error is an AuthError with the provider code', async function (assert) {
    const adapter = auth0Adapter(fakeAuth0().sdk)
    const error = (await adapter.handleCallback!(
      new URL('https://app.example/auth/callback?error=access_denied'),
    ).catch((e: unknown) => e)) as AuthError
    assert.strictEqual(error.code, 'provider')
    assert.strictEqual(error.providerCode, 'access_denied')
  })

  test('OIDC: an expired user renews in silence one time', async function (assert) {
    const f = fakeUserManager()
    const adapter = oidcAdapter(f.sdk)
    await f.signInAtProvider()
    const first = await adapter.token()
    f.expire()
    const second = await adapter.token()
    assert.ok(second)
    assert.notStrictEqual(second, first)
  })

  test('OIDC: when the silent renew fails, it is signed out', async function (assert) {
    const f = fakeUserManager() as ReturnType<typeof fakeUserManager> & { failSilent(): void }
    const adapter = oidcAdapter(f.sdk)
    await f.signInAtProvider()
    f.expire()
    f.failSilent()
    assert.strictEqual(await adapter.token(), null)
    assert.deepEqual(await adapter.state(), { status: 'signed-out' })
  })
})

module('Integration | auth | crossTab (FR-6)', function (hooks) {
  setupTest(hooks)

  test('a sign-out in one tab reaches the other tab, and not the same tab', async function (assert) {
    const name = `joinery-auth-test-${Math.random()}`
    let first = 0
    let second = 0
    const a = crossTab(() => first++, name)
    const b = crossTab(() => second++, name)
    a.signedOut()
    await new Promise(resolve => setTimeout(resolve, 50))
    assert.strictEqual(second, 1, 'the other tab heard it')
    assert.strictEqual(first, 0, 'the tab that signed out did not')
    a.stop()
    b.stop()
  })

  test('with no BroadcastChannel it does nothing', function (assert) {
    const t = crossTab(
      () => {},
      'x',
      () => undefined,
    )
    t.signedOut()
    t.stop()
    assert.ok(true, 'no error')
  })
})
