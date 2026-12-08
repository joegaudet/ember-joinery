import { module, test } from 'qunit'
import { setupTest } from 'test-app/tests/helpers'
import { settled } from '@ember/test-helpers'
import { destroy } from '@ember/destroyable'
import {
  captureMachine,
  capabilitiesOf,
  CaptureState,
  failureOf,
  pickMimeType,
} from '@ember-joinery/primitives/capture'
import { setupFakeCamera } from '@ember-joinery/test-support'

const host = () => ({ mediaDevices: () => navigator.mediaDevices })

module('Integration | primitives | capture', function (hooks) {
  setupTest(hooks)

  test('failureOf sorts the errors of getUserMedia', function (assert) {
    assert.strictEqual(failureOf(new DOMException('', 'NotAllowedError')), 'denied')
    assert.strictEqual(failureOf(new DOMException('', 'SecurityError')), 'denied')
    assert.strictEqual(failureOf(new DOMException('', 'NotFoundError')), 'no-device')
    assert.strictEqual(failureOf(new DOMException('', 'OverconstrainedError')), 'no-device')
    assert.strictEqual(failureOf(new Error('?')), 'no-device')
  })

  test('capabilitiesOf reads zoom and torch only when the track has them', function (assert) {
    const track = (capabilities: object) =>
      ({ getCapabilities: () => capabilities }) as unknown as MediaStreamTrack
    assert.deepEqual(capabilitiesOf(undefined), { zoom: undefined, torch: false })
    assert.deepEqual(capabilitiesOf(track({})), { zoom: undefined, torch: false })
    assert.deepEqual(capabilitiesOf(track({ zoom: { min: 1, max: 3 }, torch: true })), {
      zoom: { min: 1, max: 3, step: 0.1 },
      torch: true,
    })
    assert.deepEqual(
      capabilitiesOf(track({ zoom: { min: 1, max: 1 } })).zoom,
      undefined,
      'a range of one value is no zoom',
    )
  })

  test('pickMimeType takes the first type the browser supports', function (assert) {
    const only = (type: string) => (candidate: string) => candidate === type
    assert.strictEqual(pickMimeType(['audio/mp4', 'audio/webm'], only('audio/webm')), 'audio/webm')
    assert.strictEqual(
      pickMimeType(['audio/mp4', 'audio/webm'], () => true),
      'audio/mp4',
    )
    assert.strictEqual(
      pickMimeType(['video/mp4'], () => false),
      undefined,
    )
    assert.strictEqual(pickMimeType(['video/mp4'], undefined), undefined, 'no isTypeSupported')
  })

  module('with a camera', function (hooks) {
    const fake = setupFakeCamera(hooks, {
      devices: [
        { deviceId: 'a', label: 'A' },
        { deviceId: 'b', label: 'B' },
        { deviceId: 'mic', label: 'Mic', kind: 'audioinput' },
      ],
    })

    test('Idle → Requesting → Live, then Captured and back', async function (assert) {
      const owner = {}
      const capture = captureMachine(owner, host())
      assert.strictEqual(capture.state, CaptureState.Idle)
      capture.open()
      assert.strictEqual(capture.state, CaptureState.Requesting)
      await settled()
      assert.strictEqual(capture.state, CaptureState.Live)
      assert.ok(capture.stream)
      assert.deepEqual(
        capture.cameras.map(camera => camera.deviceId),
        ['a', 'b'],
      )
      capture.captured(new Blob(['x']))
      assert.strictEqual(capture.state, CaptureState.Captured)
      capture.retake()
      assert.strictEqual(capture.state, CaptureState.Live)
      assert.strictEqual(capture.photo, null)
      destroy(owner)
      await settled() // destructors run on the run loop, not at once
      assert.true(fake.allStopped, 'destroying the owner stops the camera')
    })

    test('switchCamera cycles the cameras, and stops the old stream', async function (assert) {
      const capture = captureMachine({}, host())
      capture.open()
      await settled()
      capture.switchCamera()
      await settled()
      assert.deepEqual(fake.requests[1]!.video, { deviceId: { exact: 'b' } })
      assert.strictEqual(fake.streams[0]!.getTracks()[0]!.readyState, 'ended')
      capture.switchCamera('a')
      await settled()
      assert.deepEqual(fake.requests[2]!.video, { deviceId: { exact: 'a' } })
      capture.closeCamera()
      assert.strictEqual(capture.state, CaptureState.Idle)
      assert.true(fake.allStopped)
    })

    test('NotAllowedError is Denied; NotFoundError is NoDevice', async function (assert) {
      const capture = captureMachine({}, host())
      fake.fail = 'NotAllowedError'
      capture.open()
      await settled()
      assert.strictEqual(capture.state, CaptureState.Denied)
      assert.strictEqual(capture.failure, 'denied')
      fake.fail = 'NotFoundError'
      capture.open()
      await settled()
      assert.strictEqual(capture.state, CaptureState.NoDevice)
      fake.fail = undefined
      capture.open()
      await settled()
      assert.strictEqual(capture.state, CaptureState.Live)
    })
  })

  module('recording', function (hooks) {
    setupFakeCamera(hooks)

    test('recordVoice needs an audio track', async function (assert) {
      const capture = captureMachine({}, host())
      capture.open()
      await settled()
      assert.false(capture.hasAudio)
      capture.recordVoice()
      assert.strictEqual(capture.state, CaptureState.Live, 'no microphone, no voice take')
    })

    test('a voice take records the audio only, and reports it to voiced', async function (assert) {
      const videos: Blob[] = []
      const voices: Blob[] = []
      const capture = captureMachine(
        {},
        {
          ...host(),
          audio: () => true,
          recorded: (video: Blob) => videos.push(video),
          voiced: (audio: Blob) => voices.push(audio),
        },
      )
      capture.open()
      await settled()
      assert.true(capture.hasAudio)
      capture.recordVoice()
      assert.strictEqual(capture.state, CaptureState.Recording)
      assert.strictEqual(capture.kind, 'voice')
      await new Promise(resolve => setTimeout(resolve, 200))
      capture.stopRecording()
      await settled()
      assert.strictEqual(capture.state, CaptureState.Live)
      assert.strictEqual(videos.length, 0)
      assert.strictEqual(voices.length, 1)
      assert.true(voices[0]!.type.startsWith('audio/'), voices[0]!.type)

      capture.record()
      assert.strictEqual(capture.kind, 'video')
      capture.stopRecording()
      await settled()
      assert.strictEqual(videos.length, 1)
      assert.strictEqual(voices.length, 1)
    })

    test('elapsed counts the seconds of a recording, and stops with the owner', async function (assert) {
      const owner = {}
      const capture = captureMachine(owner, host())
      capture.open()
      await settled()
      capture.record()
      assert.strictEqual(capture.elapsed, 0)
      await new Promise(resolve => setTimeout(resolve, 1100))
      assert.strictEqual(capture.elapsed, 1)
      destroy(owner)
      await settled()
      await new Promise(resolve => setTimeout(resolve, 1100))
      assert.strictEqual(capture.elapsed, 1, 'the timer stopped')
    })
  })

  test('with no camera API, it is NoDevice', async function (assert) {
    const capture = captureMachine({}, { mediaDevices: () => undefined })
    capture.open()
    await settled()
    assert.strictEqual(capture.state, CaptureState.NoDevice)
  })
})
