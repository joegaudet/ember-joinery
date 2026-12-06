---
'@ember-joinery/ember': patch
---

A destructive Alert's description now has the full `--destructive` colour, in every style and
base colour. Before, it had upstream's 90% of `--destructive`, which is 4.49:1 on `--card` in
the light themes. That is less than the 4.5:1 that WCAG AA asks of small text. The full colour
is 4.76:1 in the light themes, and 5.86:1 to 6.2:1 in the dark themes.

This is a deviation from shadcn/ui. To get upstream's colour back, set it in your own CSS. It
does not meet WCAG AA.

```css
[data-slot='alert'][data-variant='destructive'] > [data-slot='alert-description'] {
  color: color-mix(in oklab, var(--destructive) 90%, transparent);
}
```
