---
'@ember-joinery/test-support': minor
---

Every Joinery harness is now a Harnessed `ComponentHarness` (from `@harnessed-ts/core`). The
class names, methods and return types do not change, so existing tests work as before.

New on every harness:

- `read(key, ...args)` gives a getter's value or a method's result as a promise, so a test can
  use `@harnessed-ts/should`: `await dialog.read('label').should.equal('Edit profile')`.
- `textOf()`, `attributeOf()`, `classesOf()`, `tagNameOf()`, `styleOf()`, `boxOf()` and
  `isFocusedAt()` read the root, an element getter such as `trigger`, or an element that a
  harness method gives.
- `locate()` and `self` give a Harnessed query, so `await dialog.should.be.absent()` works.
- `nth()`, `first()`, `last()`, `all()` and `each()` address each instance.

New export: `DocumentHarness` reads the page's `<html>` and `<body>`, for example the classes
that a scroll lock or the color scheme puts there.

New export: `the(value)` gives a value that a test keeps (a submitted form, a recorded call) a
`should`: `await the(submitted).should.eql([...])`.

Import `@harnessed-ts/should/register` once in `tests/test-helper.ts` to use `should`.
