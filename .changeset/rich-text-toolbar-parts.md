---
'@ember-joinery/tiptap': minor
'@ember-joinery/primitives': minor
'@ember-joinery/ember': minor
---

`RichTextEditor` yields `e.Toolbar` and `e.editor`. The block of `e.Toolbar` gives the tools as
parts, in template order: `tb.BlockType`, `tb.Bold`, `tb.Italic`, `tb.Underline`, `tb.Strike`,
`tb.Code`, `tb.BulletList`, `tb.OrderedList`, `tb.Blockquote`, `tb.CodeBlock`, `tb.Undo` and
`tb.Redo`, with `tb.Group` and `tb.Separator`. A button of the app between two tools joins the
tab stop and the arrow keys of the toolbar. `@toolbar` stays for the default toolbar, which now
renders the same parts. A group of the default toolbar is now a `group` element with
`data-slot="rich-text-editor-group"`, in place of a Toggle Group. Its toggles keep the look of
Toggle Group items. The groups now have a gap of one step, so undo and redo are one step apart.

`RovingFocus` (`@ember-joinery/primitives/roving-focus`) gets `adopt(element)`, which makes an
element an item without the `item` modifier, and `isItem(element)`.
