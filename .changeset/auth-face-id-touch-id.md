---
'@ember-joinery/auth': minor
---

New: Face ID and Touch ID flows for passkeys in `@ember-joinery/auth`.

- `SignInForm` offers the passkeys of the site in the user name field (passkey autofill). The
  user picks one, and Face ID or Touch ID signs them in. The passkey button stops the autofill,
  and the field offers the passkeys again when its prompt ends with no sign-in.
- `cookieAdapter`: `passkeys` is `false` where the browser has no WebAuthn or the page is not in
  a secure context. The form then shows no passkey button. `passkeySupport()` tells if the
  browser has passkey autofill and conditional create. `signInWithPasskey()` takes `autofill`
  and an `AbortSignal`.
- `confirmWithPasskey()` asks the signed-in user for their passkey before a sensitive action. It
  sends the new `kind: 'confirm'` to the host.
- With `passkeys: { upgrade: true }`, a password sign-in asks the password manager for a
  passkey, with no prompt. The adapter sends `automatic: true` with that `add`.
- A passkey that the host does not accept now shows "This site does not know that passkey. Use
  another passkey or your password.", not the message for a wrong password.
- `memoryAdapter` has `autofill`, `upgrade`, `pickAutofillPasskey()`, `autofillWaiting`,
  `confirmations` and `nextPasskey: 'refuse'`.

The guide's "Cookie sessions" page has the WebAuthn options for each `kind` on the host, and
notes for native shells.
