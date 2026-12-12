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
      upgrade: true, // optional: see "A passkey after a password sign-in"
    },
  }),
  { signInRoute: 'login' },
)
```

The passkey code loads only when a user uses a passkey. Add `@simplewebauthn/browser` to your app
to use passkeys.

Passkeys need a secure context: HTTPS, or `localhost`. Where the browser has no WebAuthn, or the
page is not secure, `adapter.passkeys` is `false`. The form then shows no passkey button, and
the passkey list does not render.

## The host contract

Your server must give these endpoints. Each one uses the session cookie.

| Request               | Body                                    | Answer                                                |
| --------------------- | --------------------------------------- | ----------------------------------------------------- |
| `GET {me}`            |                                         | 200 with `{ id, name, email, method }`, or 401        |
| `GET {signIn}`        | Query: `returnTo`                       | Your sign-in page, if `signInRoute` is not set        |
| `POST {signIn}`       | A form: `username`, `password`, `next`  | 2xx, 401 for a wrong password, 429 for too many       |
| `POST {signOut}`      |                                         | 2xx                                                   |
| `POST {base}/options` | `{ kind, automatic? }`                  | The WebAuthn options, as JSON                         |
| `POST {base}/verify`  | `{ kind, response, name?, automatic? }` | 2xx. For `add`, the new passkey                       |
| `GET {base}`          |                                         | The passkeys: `[{ id, name, createdAt, lastUsedAt }]` |
| `DELETE {base}/{id}`  |                                         | 2xx                                                   |

- `kind` is `sign-in`, `add` or `confirm`. `automatic: true` comes only with `add`. See
  [Face ID and Touch ID](#face-id-and-touch-id).
- Send `Retry-After` with a 429. The form then shows the wait in minutes.
- Answer with a status, not a redirect. The adapter does not follow a redirect.

## What your server must do

The adapter cannot make the session safe alone. Do each of these on the server.

**Cross-site requests**

- Refuse each request that is not a `GET` and has no `X-Requested-With: joinery-auth`
  header. This includes `{signIn}` and `{signOut}`. A form on another site cannot send this
  header.
- Also check `Origin`, or `Sec-Fetch-Site: same-origin`.
- Do not allow `X-Requested-With` in a CORS policy that sends credentials to other origins.
- If your framework has a CSRF token (Rails, Django), keep it. Send it with the `fetch`
  option of `cookieAdapter`.

**The session cookie**

- Set the cookie with `Secure`, `HttpOnly` and `SameSite=Lax` (or `Strict`). Use the
  `__Host-` prefix.
- Make a new session ID after each sign-in, with a password or a passkey.
- Send `Cache-Control: no-store` with the answer of `{me}`.

**The return path**

- Check `next` and `returnTo` on the server too. Accept only a local path that starts with
  one `/`.

**Passkeys**

- Keep the challenge of `{base}/options` in the session. Use it one time only, give it a short
  life, and bind it to its `kind`. Do not trust the `kind` that `{base}/verify` gets.
- Check the origin, the RP ID and the user verification of each answer.
- Give `GET {base}` and `DELETE {base}/{id}` the passkeys of the signed-in user only.
- Accept `add` only from a signed-in session. If you can, ask for a recent sign-in too. Thus,
  a stolen session cannot add a passkey of the thief.
- Accept `confirm` only from a signed-in session, and only for a passkey of that user.
- Accept `automatic: true` only in the first five minutes after a password sign-in in the
  session.

<Example @name="auth-passkey-list" @title="Passkeys" />

## Face ID and Touch ID

A passkey is how a web page uses Face ID, Touch ID, Windows Hello or a phone. The browser shows
the prompt, not the page. The page cannot tell which one the user has. Thus, the screens say
"passkey".

Your host decides what the user must do, in the WebAuthn options of `{base}/options`. The
adapter sends the options to the browser with no change. Set them for each `kind`:

| `kind`             | Set in the options                                                                                              | Check in `{base}/verify`                                |
| ------------------ | --------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------- |
| `sign-in`          | An empty `allowCredentials`. `userVerification: 'required'`                                                     | User verification                                       |
| `add`              | `residentKey: 'required'`, `userVerification: 'required'`, and the passkeys of the user in `excludeCredentials` | User verification                                       |
| `add`, `automatic` | `residentKey: 'required'`, `userVerification: 'preferred'`, and `excludeCredentials`                            | No user verification. See below.                        |
| `confirm`          | The passkeys of the user in `allowCredentials`. `userVerification: 'required'`                                  | User verification. The passkey is of the signed-in user |

- `userVerification: 'required'` makes the browser ask for Face ID, Touch ID, a fingerprint or
  the device PIN. A security key with no PIN cannot then sign in.
- Do not set `authenticatorAttachment` for `add`. Then a user can add a phone or a security
  key too. Set `'platform'` only to allow this device alone.
- With `@simplewebauthn/server`, give these to `generateRegistrationOptions` and
  `generateAuthenticationOptions`. Give `requireUserVerification` to the two verify functions.

### Passkey autofill

`SignInForm` asks the browser to show the passkeys of the site in the user name field. The user
then picks a passkey there, and Face ID or Touch ID signs them in. The form asks for a
`sign-in` challenge each time it renders, so it needs no change on your host.

A browser with no autofill still has the passkey button. The button stops the autofill. If the
user closes its prompt, the field offers the passkeys again.

### A passkey after a password sign-in

With `upgrade: true`, `SignInForm` asks the password manager for a passkey after a password
sign-in. The password manager adds it with no prompt. Not all browsers can do this, and a
browser does it only when its password manager filled the password. `passkeySupport()` tells
the form if the browser can.

The adapter sends `automatic: true` with this `add`. The user did not verify, so your host must:

- Accept it only in the first five minutes after a password sign-in in the session.
- Not ask for user verification in `{base}/verify`.
- Put the passkeys of the user in `excludeCredentials`, so the browser adds no second one.

The form does not show an error when the browser adds no passkey.

### Confirm a sensitive action

`adapter.confirmWithPasskey()` asks the signed-in user for their passkey again. Use it before an
action that a stolen session must not do, such as a delete or a change of email.

1. Call `confirmWithPasskey()`. It sends `kind: 'confirm'`.
2. On a good answer, your host keeps the time in the session.
3. Call the endpoint of the action. The endpoint checks that the time is less than five minutes
   old.

An `AuthError` with the code `cancelled` means the user closed the prompt. The code `invalid`
means that the host did not accept the passkey. Show the action only to a user who has a
passkey (`listPasskeys()`).

<Example @name="auth-confirm-with-passkey" @title="Confirm with a passkey" />

### Native shells

In a PWA, passkeys work as on the web. In an app that wraps a web view, do these steps:

- On iOS, give the app the associated domain `webcredentials:` of your RP ID. Then the web view
  can use passkeys.
- In Electron and Tauri, test passkeys on each platform. Support changes with the version.
- A lock with Face ID or Touch ID on the device, through the operating system, is not a sign-in.
  Put it in the shell, not in `@ember-joinery/auth`.
