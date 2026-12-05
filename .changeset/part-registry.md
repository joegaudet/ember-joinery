---
'@ember-joinery/primitives': minor
'@ember-joinery/chart': patch
---

New primitive: `PartRegistry` (`@ember-joinery/primitives/part-registry`). A parent keeps the
parts that its block declares in it, in the order that they were added. Each part adds itself
in its constructor and removes itself when it is destroyed. The parent reads `items` after its
block, so the first render has every part. A part in an `{{#if}}` block registers with no
backtracking assertion.

The chart uses this registry. Before, the chart had a private copy of it.
