---
'@ember-joinery/ember': minor
'@ember-joinery/primitives': minor
'@ember-joinery/test-support': minor
---

`CameraCapture` gets field capture. All the new arguments are optional. Without them, the
component does what it did before.

- `@continuous`: "Take photo" calls `@onCapture` and the camera stays live. There is no photo
  to check and no "Retake".
- `@onFiles`: "Choose files" shows while the camera is live, and when it is blocked or missing.
  Its file picker takes many files (`multiple`, with `@accept`). `@onFiles` gets them all in
  one call.
- `@onVoice`: "Record voice" records the microphone only, and gives `@onVoice` an audio `Blob`.
  It shows only with `@audio={{true}}`, a microphone, and `MediaRecorder`.
- A recording asks `MediaRecorder` for MP4 first, where the browser supports it (video:
  `video/mp4;codecs=avc1,mp4a`, then `video/mp4`; voice: `audio/mp4`, then `audio/webm`). The
  `Blob`'s `type` is the type that the recorder used.
- The "Recording" status shows the time since the recording started, as `m:ss`, in a `timer`.

New in `@ember-joinery/primitives/capture`: `CaptureMachine.recordVoice()`, `kind` (`video` or
`voice`), `elapsed`, `hasAudio`, the host's `voiced(audio)`, `pickMimeType(candidates,
isSupported)` and the `RecordingKind` type.

New in `@ember-joinery/test-support`: `CameraCaptureHarness` gets `recordVoice()`,
`chooseFiles(files)` and `elapsed`. `takePhoto()` now waits with `settled()`, so it works with
`@continuous` too.
