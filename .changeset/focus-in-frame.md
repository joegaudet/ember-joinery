---
'@ember-joinery/primitives': patch
---

`focusElement` and `focusFirst` read the focus of the element's own document. In a frame they
read the page's, so the arrow keys of a roving-focus group (a toolbar, tabs, a toggle group)
did not move focus there.
