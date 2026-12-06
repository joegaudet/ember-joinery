---
'@ember-joinery/formwright': major
---

`@ember-joinery/formwright` uses Formwright 4: its peers `@ember-formwright/ember` and
`@ember-formwright/test-support` are `^4.0.0` (before, `^1.3.0`). Formwright 1 is not supported
any more, because Formwright 2 changed the types of a control. The gate ran with Formwright 4.0.1.

- The package declares each control name of `registerJoineryControls()` for Glint, in
  Formwright's `FormwrightControls` and `FormwrightChoiceControls`. Glint then checks a field
  against Joinery's component of that name. For example, `<field.Control @rows={{6}} />` on a
  `textarea` field is correct.
- A path must hold what its control stores, as Formwright 2 says. Type the path of a `number`,
  `currency`, `select`, `native-select`, `combobox`, `rating`, `date-picker`, or single
  `toggle-group` field to hold `null` (`seats: number | null`).
- Each control takes its own arguments as Formwright 2 types them (`OptionArgs`, `RangeArgs`,
  `LengthArgs`, `CurrencyArgs`). The `date-picker` control declares `@locale`. The `currency`
  control no longer passes `@min`, `@max` and `@step` to Formwright's currency control, which
  never read them.
- `isOptionDisabled(key)` of the choice field harnesses (`CheckboxGroupFieldHarness` and the
  others) is async, as Formwright's `FieldHarness.isOptionDisabled` is now:
  `await form.tasks.isOptionDisabled('push')`.

A major change of one Joinery package is a major change of all of them, because the packages
version together.
