---
'@ember-joinery/formwright': minor
'@ember-joinery/ember': minor
---

The `radio`, `checkbox-group`, `combobox` and `native-select` controls take a block for the
content of each option, as the `select` and `toggle-group` controls do. A radio group or a
checkbox group gives the block `option.Title` and `option.Description`, then the option:
`<field.Control @variant="card" as |option plan|><option.Title>{{plan.name}}</option.Title>`.
A combobox gives the block the option, for each item. A native select gives it the option, for
the text of each `<option>`. `@options` stays the data. Without a block, the accessors write
each option as before.

The harnesses read both forms: `optionLabel(key)` and `optionDescription(key)` on
`RadioGroupFieldHarness` and `CheckboxGroupFieldHarness`, `itemTexts` on
`ComboboxFieldHarness`, and `text` and `optionText(key)` on `NativeSelectFieldHarness`.
