---
'@ember-joinery/ember': minor
'@ember-joinery/primitives': minor
'@ember-joinery/test-support': minor
---

New: `CallControls`, the controls of a video call. Its camera and microphone toggles
(`aria-pressed`) set `track.enabled` on the tracks of `@stream`. Its menus list the devices
from `enumerateDevices`, and report a choice to `@onDeviceChange`. "Leave" calls `@onLeave`.
It does no networking. Its buttons are a WAI-ARIA toolbar.

`CameraCapture` records video: "Record" and "Stop recording" give `@onRecord` a `Blob` from
`MediaRecorder`. The button shows only where the browser has `MediaRecorder`. `@audio` asks
for the microphone too.

New in `@ember-joinery/primitives/capture`: `listDevices(mediaDevices, kind?)`. `settled()` now
waits for a recording to be reported.

New in `@ember-joinery/test-support`: `CallControlsHarness`. `CameraCaptureHarness` gets
`record()`, `stopRecording()` and `isRecording`. `setupFakeCamera` lists a fake microphone too,
and gives an audio track when `getUserMedia` asks for `audio`.
