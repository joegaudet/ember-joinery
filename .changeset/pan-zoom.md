---
'@ember-joinery/primitives': minor
'@ember-joinery/ember': minor
'@ember-joinery/test-support': minor
---

Add `PanZoom`, a view that pans and zooms its content by drag, wheel, pinch, keys and toolbar
buttons, and its `PanZoomHarness`. Add the `@ember-joinery/primitives/gesture` primitive: the
`GestureMachine` (a Switchyard chart), the `gesture` modifier, and the `Camera2D` and `Camera3D`
types with their clamp helpers.

The toolbar of `PanZoom` is a WAI-ARIA toolbar: one tab stop, and the arrow keys move between
the buttons. A button at a limit is `aria-disabled`, so it keeps its focus.
