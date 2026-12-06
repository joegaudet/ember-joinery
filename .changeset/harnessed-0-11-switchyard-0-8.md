---
'@ember-joinery/test-support': patch
'@ember-joinery/primitives': patch
'@ember-joinery/code-block': patch
'@ember-joinery/file-upload': patch
'@ember-joinery/power-calendar': patch
---

The packages accept Harnessed 0.11 and Switchyard 0.8, and keep the versions that they accepted
before:

- `@ember-joinery/test-support`: `@harnessed-ts/core` and `@harnessed-ts/ember` are
  `>=0.10.0 <0.12.0` (before, `^0.10.0`).
- `@ember-joinery/primitives`, `code-block`, `file-upload` and `power-calendar`:
  `@switchyard-ts/core` and `@switchyard-ts/ember` are `>=0.3.0 <0.9.0` (before, `^0.3.0`).

The gate ran with Harnessed 0.11.0 and Switchyard 0.8.0. A range that keeps the old versions
lets an app move to the new ones when it is ready. It also lets the app keep one copy of each
package.
