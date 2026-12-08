---
'@ember-joinery/ember': minor
'@ember-joinery/primitives': minor
'@ember-joinery/test-support': minor
---

New: `CameraCapture`, a device camera with a preview and a photo. It asks for the camera only
when the user presses "Start camera". It switches between cameras, and shows zoom and a light
only when the camera reports them. When the camera is blocked or missing, it tells the user what
to do, and offers "Choose a file" (`@onFile`). Its controls are a WAI-ARIA toolbar.

New in `@ember-joinery/primitives/capture`: `CaptureMachine` (`captureMachine(owner, host)`), a
Switchyard chart with the states `idle`, `requesting`, `live`, `recording`, `captured`,
`denied` and `no-device`; `photoOf(video)`; and the `srcObject` modifier.

New in `@ember-joinery/test-support`: `CameraCaptureHarness`, and `setupFakeCamera(hooks,
options)`, which gives headless Chrome a camera from a canvas's `captureStream()`.
