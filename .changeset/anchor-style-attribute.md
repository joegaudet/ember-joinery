---
'@ember-joinery/primitives': patch
---

When `anchorTo` stops, it now removes the `style` attribute that it added. Before, Chrome could
leave an empty `style=""` on the element. The attribute stays when the element had it before.
