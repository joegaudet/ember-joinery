# Cookie sessions

`cookieAdapter` is for a session that your server keeps in an `HttpOnly` cookie. Use it with
Rails, Django, Auth.js, Better Auth, or a sign-in of your own. JavaScript never sees a token.

```ts
import { cookieAdapter, session } from '@ember-joinery/auth'

session(this).configure(
  cookieAdapter({
    me: '/studio/me',
    signIn: '/studio/login',
    signOut: '/studio/logout',
    passkeys: {
      base: '/studio/passkeys',
      webauthn: () => import('@simplewebauthn/browser'),
    },
  }),
  { signInRoute: 'login' },
)
```

The passkey code loads only when a user uses a passkey. Add `@simplewebauthn/browser` to your app
to use passkeys.

## The host contract

Your server must give these endpoints. Each one uses the session cookie.

| Request               | Body                                   | Answer                                                |
| --------------------- | -------------------------------------- | ----------------------------------------------------- |
| `GET {me}`            |                                        | 200 with `{ id, name, email, method }`, or 401        |
| `POST {signIn}`       | A form: `username`, `password`, `next` | 2xx, 401 for a wrong password, 429 for too many       |
| `POST {signOut}`      |                                        | 2xx                                                   |
| `POST {base}/options` | `{ kind: 'sign-in' \| 'add' }`         | The WebAuthn options, as JSON                         |
| `POST {base}/verify`  | `{ kind, response, name? }`            | 2xx. For `add`, the new passkey                       |
| `GET {base}`          |                                        | The passkeys: `[{ id, name, createdAt, lastUsedAt }]` |
| `DELETE {base}/{id}`  |                                        | 2xx                                                   |

- Send `Retry-After` with a 429. The form then shows the wait in minutes.
- Check the `next` path on the server too. Accept only a local path.
- Each request from the adapter has `X-Requested-With: joinery-auth`. Your server can refuse a
  write without it, as one defence against cross-site requests.

<Example @name="auth-passkey-list" @title="Passkeys" />
