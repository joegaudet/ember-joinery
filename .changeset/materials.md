---
'@ember-joinery/ember': minor
---

Materials: a surface that shows the page behind it. Add the `jn-material` class to a bar or a
pane and pick a thickness (`ultrathin`, `thin`, `regular`, `thick`) or a surface (`bar`,
`sidebar`, `sheet`, `popover`, `hud`) with `data-material`. A material is opaque until the app
sets `data-jn-material="glass"` on its root. It is opaque again for a user who asks for less
transparency or more contrast, and no fill is below the opacity that keeps the theme's text at
WCAG AA. `joinery.css` also sets the safe-area tokens (`--jn-safe-top` and the rest) and the
title bar tokens of an installed desktop app.
