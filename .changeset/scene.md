---
'@ember-joinery/scene': minor
'@ember-joinery/ember': minor
---

Add `@ember-joinery/scene`, an opt-in add-on: `<Scene>` draws a Three.js scene with a
`PerspectiveCamera` that follows the `Camera3D` state of `CameraControls`. With no WebGL, it
shows a translated fallback, and the controls stay. It exports `applyCamera`, `fitCamera` and
`hasWebGL`, and `SceneHarness` from `/test-support`. `three` is a peer dependency.
