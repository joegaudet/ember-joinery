---
'@ember-joinery/ember': minor
'@ember-joinery/test-support': minor
---

Add `CameraControls`, the controls of a 3D camera that orbits a target: drag, wheel, pinch,
keys, toolbar buttons and preset views, with the state as text for screen readers and no 3D
dependency. Add its `CameraControlsHarness`.

The toolbar of `CameraControls` is a WAI-ARIA toolbar: one tab stop, and the arrow keys move between
the buttons. A button at a limit is `aria-disabled`, so it keeps its focus.
