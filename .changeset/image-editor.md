---
'@ember-joinery/primitives': minor
'@ember-joinery/ember': minor
'@ember-joinery/test-support': minor
---

Add `ImageEditor`, which crops (free or to a ratio), rotates, flips, draws, adds arrows and text,
and changes brightness and contrast, with undo and redo. Save gives the edited image as a
`Blob`. Each drag has a way with single clicks: number fields, arrow keys, and "Add" buttons.
Add `ImageEditorHarness`. Add the `@ember-joinery/primitives/image-edit` primitive: the edits as
plain data (`ImageEdit` and its functions), an undo history (`EditHistory`), and
`renderImageEdit()`, which encodes an edit as a `Blob`.
