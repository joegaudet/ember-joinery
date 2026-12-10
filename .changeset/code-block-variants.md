---
'@ember-joinery/code-block': minor
'@ember-joinery/ember': minor
---

`<CodeBlock @variants>` shows one example in named variants, such as stock Ember and Veneer. A
toggle (a Joinery `ToggleGroup`) selects the variant. The block shows the note and the code of
the chosen variant, and its copy button copies that code. `localStorage` keeps the choice under
`CODE_VARIANT_KEY` (`workbench:code-variant`). Thus all blocks on the page switch together, and a
choice in another tab switches them too. Without a saved choice, the block shows the first
variant. `@variantsLabel` gives the toggle its accessible name (default "Code variant").

`CodeBlockHarness` gets `variantToggle`, `variantNames`, `variantLabels`, `selectedVariant`,
`variantNote`, `variantToggleLabel` and `selectVariant()`. `joinery.css` styles the note and the
toggle (`jn-code-block-note`, `jn-code-block-variants`).
