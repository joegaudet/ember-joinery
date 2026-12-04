---
'ember-joinery': patch
---

`ember-joinery` runs on `@ember-workbench/copy`, the copy engine of the Ember Workbench libraries.
The commands and their output stay the same, with these additions: `add --dry-run --json` and
`list --json` print JSON for a script, and `joinery.json` records the version that wrote the
copies and the components that you asked for. A name such as `toString` is now an unknown
component.
