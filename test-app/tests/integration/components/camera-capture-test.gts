import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { CameraCapture } from '@ember-joinery/ember'
import { CameraCaptureHarness, setupFakeCamera } from '@ember-joinery/test-support'
import { pickMimeType } from '@ember-joinery/primitives/capture'

const FRONT = { deviceId: 'front', label: 'Front camera' }
const BACK = { deviceId: 'back', label: 'Back camera' }

module('Integration | components | camera-capture', function (hooks) {
  setupRenderingTest(hooks)

  module('with a camera', function (hooks) {
    const fake = setupFakeCamera(hooks, { devices: [FRONT, BACK] })

    test('it asks for the camera only when the user starts it', async function (assert) {
      await render(<template><CameraCapture @name="avatar" class="mine" /></template>)
      const camera = new CameraCaptureHarness('avatar')
      assert
        .dom(camera.element)
        .hasClass('jn-camera-capture')
        .hasClass('mine')
        .hasAttribute('role', 'region')
        .hasAttribute('data-slot', 'camera-capture')
      assert.strictEqual(camera.label, 'Camera')
      assert.strictEqual(camera.state, 'idle')
      assert.strictEqual(fake.requests.length, 0, 'no getUserMedia before a user action')
      assert.deepEqual(camera.controls, ['Start camera'])
      await a11yAudit()

      await camera.start()
      assert.strictEqual(fake.requests.length, 1)
      assert.deepEqual(fake.requests[0]!.video, { facingMode: 'user' })
      assert.strictEqual(camera.state, 'live')
      assert.true(camera.isPreviewing, 'the preview shows the stream')
      assert.deepEqual(camera.controls, [
        'Take photo',
        'Record',
        'Switch camera',
        'Turn off camera',
      ])
      await a11yAudit()
    })

    test('@facingMode chooses the camera to ask for', async function (assert) {
      await render(<template><CameraCapture @name="scan" @facingMode="environment" /></template>)
      await new CameraCaptureHarness('scan').start()
      assert.deepEqual(fake.requests[0]!.video, { facingMode: 'environment' })
    })

    test('it takes a photo from the preview, and retakes it', async function (assert) {
      const photos: Blob[] = []
      const onCapture = (photo: Blob) => photos.push(photo)
      await render(<template><CameraCapture @name="avatar" @onCapture={{onCapture}} /></template>)
      const camera = new CameraCaptureHarness('avatar')
      await camera.start()
      await camera.takePhoto()
      assert.strictEqual(camera.state, 'captured')
      assert.strictEqual(photos.length, 1)
      assert.strictEqual(photos[0]!.type, 'image/jpeg')
      assert.true(photos[0]!.size > 0)
      assert.true(camera.hasPhoto)
      assert.dom(camera.photo).hasAttribute('alt', 'The photo you took')
      assert.true(camera.photo!.src.startsWith('blob:'))
      assert.false(camera.isPreviewing, 'the photo replaces the preview')
      await a11yAudit()

      await camera.retake()
      assert.strictEqual(camera.state, 'live')
      assert.false(camera.hasPhoto)
      assert.true(camera.isPreviewing)
    })

    test('@continuous reports each photo and stays live', async function (assert) {
      const photos: Blob[] = []
      const onCapture = (photo: Blob) => photos.push(photo)
      await render(
        <template>
          <CameraCapture @name="field" @continuous={{true}} @onCapture={{onCapture}} />
        </template>,
      )
      const camera = new CameraCaptureHarness('field')
      await camera.start()
      await camera.takePhoto()
      await camera.takePhoto()
      assert.strictEqual(photos.length, 2)
      assert.strictEqual(camera.state, 'live')
      assert.false(camera.hasPhoto)
      assert.false(camera.hasControl('retake'))
      assert.true(camera.isPreviewing)
    })

    test('@onFiles offers "Choose files" while live, and reports them all at once', async function (assert) {
      const calls: File[][] = []
      const onFiles = (files: File[]) => calls.push(files)
      await render(
        <template>
          <CameraCapture @name="field" @onFiles={{onFiles}} @accept="image/*,video/*" />
        </template>,
      )
      const camera = new CameraCaptureHarness('field')
      await camera.start()
      assert.deepEqual(camera.controls, [
        'Take photo',
        'Record',
        'Choose files',
        'Switch camera',
        'Turn off camera',
      ])
      assert
        .dom(camera.part('files'))
        .hasAttribute('multiple')
        .hasAttribute('accept', 'image/*,video/*')
      const a = new File(['a'], 'a.png', { type: 'image/png' })
      const b = new File(['b'], 'b.png', { type: 'image/png' })
      await camera.chooseFiles([a, b])
      assert.deepEqual(calls, [[a, b]])
      assert.strictEqual(camera.state, 'live')
      await a11yAudit()
    })

    test('it switches to the next camera', async function (assert) {
      await render(<template><CameraCapture @name="avatar" /></template>)
      const camera = new CameraCaptureHarness('avatar')
      await camera.start()
      await camera.switchCamera()
      assert.strictEqual(camera.state, 'live')
      assert.deepEqual(fake.requests[1]!.video, { deviceId: { exact: 'back' } })
      assert.strictEqual(
        fake.streams[0]!.getVideoTracks()[0]!.readyState,
        'ended',
        'the old camera stops',
      )
    })

    test('turning it off, or removing it, stops the camera', async function (assert) {
      await render(<template><CameraCapture @name="avatar" /></template>)
      const camera = new CameraCaptureHarness('avatar')
      await camera.start()
      await camera.turnOff()
      assert.strictEqual(camera.state, 'idle')
      assert.true(fake.allStopped)
      assert.strictEqual(camera.video, null)
    })

    test('its controls are a toolbar: one tab stop, and the arrow keys move', async function (assert) {
      await render(<template><CameraCapture @name="avatar" /></template>)
      const camera = new CameraCaptureHarness('avatar')
      await camera.start()
      const toolbar = camera.toolbar
      assert.strictEqual(toolbar.label, 'Camera controls')
      await toolbar.focus()
      assert.strictEqual(toolbar.focusedLabel, 'Take photo')
      await toolbar.press('ArrowRight')
      assert.strictEqual(toolbar.focusedLabel, 'Record')
      await toolbar.press('End')
      assert.strictEqual(toolbar.focusedLabel, 'Turn off camera')
      await toolbar.press('Home')
      assert.strictEqual(toolbar.focusedLabel, 'Take photo')
      await toolbar.press('ArrowLeft')
      assert.strictEqual(toolbar.focusedLabel, 'Turn off camera', 'it wraps round')
    })

    test('right to left, the arrows follow the text', async function (assert) {
      await render(
        <template>
          <DirectionProvider @dir="rtl">
            <div dir="rtl"><CameraCapture @name="avatar" /></div>
          </DirectionProvider>
        </template>,
      )
      const camera = new CameraCaptureHarness('avatar')
      await camera.start()
      await camera.toolbar.focus()
      await camera.toolbar.press('ArrowLeft')
      assert.strictEqual(camera.toolbar.focusedLabel, 'Record')
    })
  })

  module('with zoom and a light', function (hooks) {
    const fake = setupFakeCamera(hooks, {
      capabilities: { zoom: { min: 1, max: 4, step: 0.5 }, torch: true },
    })

    test('it shows zoom and a light only when the camera has them', async function (assert) {
      await render(<template><CameraCapture @name="scan" /></template>)
      const camera = new CameraCaptureHarness('scan')
      await camera.start()
      assert.deepEqual(camera.controls, ['Take photo', 'Record', 'Light', 'Turn off camera'])
      const zoom = camera.zoom!
      assert.deepEqual([zoom.min, zoom.max, zoom.value], [1, 4, [1]])
      assert.deepEqual(zoom.labels, ['Zoom'])
      await zoom.focus()
      await zoom.press('ArrowRight')
      assert.deepEqual(fake.applied.at(-1) as unknown, { advanced: [{ zoom: 1.5 }] })

      await camera.toggleTorch()
      assert.dom(camera.control('torch')).hasAttribute('aria-pressed', 'true')
      assert.deepEqual(fake.applied.at(-1) as unknown, { advanced: [{ torch: true }] })
      await a11yAudit()
    })
  })

  module('without zoom or a light', function (hooks) {
    setupFakeCamera(hooks)

    test('it shows neither, and no switch for one camera', async function (assert) {
      await render(<template><CameraCapture @name="scan" /></template>)
      const camera = new CameraCaptureHarness('scan')
      await camera.start()
      assert.strictEqual(camera.zoom, null)
      assert.false(camera.hasControl('torch'))
      assert.false(camera.hasControl('switch'))
    })
  })

  module('recording', function (hooks) {
    const fake = setupFakeCamera(hooks)

    test('it records, and reports the video when it stops', async function (assert) {
      const videos: Blob[] = []
      const onRecord = (video: Blob) => videos.push(video)
      await render(<template><CameraCapture @name="clip" @onRecord={{onRecord}} /></template>)
      const camera = new CameraCaptureHarness('clip')
      await camera.start()
      assert.deepEqual(fake.requests[0]!.audio, false, 'no microphone without @audio')
      await camera.record()
      assert.strictEqual(camera.state, 'recording')
      assert.true(camera.isRecording)
      assert.deepEqual(camera.controls, ['Stop recording', 'Turn off camera'])
      assert.dom(camera.part('recording')).hasAttribute('role', 'status').hasText('Recording 0:00')
      assert.strictEqual(camera.elapsed, '0:00')
      assert.dom(camera.part('elapsed')).hasAttribute('role', 'timer')
      await a11yAudit()

      await new Promise(resolve => setTimeout(resolve, 1100))
      await settled()
      assert.strictEqual(camera.elapsed, '0:01', 'it counts the seconds')
      await camera.stopRecording()
      assert.strictEqual(camera.state, 'live', 'a stopped recording goes back to the preview')
      assert.false(camera.isRecording)
      assert.strictEqual(camera.elapsed, null)
      assert.strictEqual(videos.length, 1, 'settled() waits for the recording')
      const expected = pickMimeType(
        ['video/mp4;codecs=avc1,mp4a', 'video/mp4'],
        MediaRecorder.isTypeSupported?.bind(MediaRecorder),
      )
      assert.true(videos[0]!.type.startsWith(expected?.split(';')[0] ?? 'video/'), videos[0]!.type)
    })

    test('@onVoice records the microphone only, and reports the audio', async function (assert) {
      const videos: Blob[] = []
      const voices: Blob[] = []
      const onRecord = (video: Blob) => videos.push(video)
      const onVoice = (audio: Blob) => voices.push(audio)
      await render(
        <template>
          <CameraCapture
            @name="field"
            @audio={{true}}
            @onRecord={{onRecord}}
            @onVoice={{onVoice}}
          />
        </template>,
      )
      const camera = new CameraCaptureHarness('field')
      await camera.start()
      assert.deepEqual(camera.controls, ['Take photo', 'Record', 'Record voice', 'Turn off camera'])
      await camera.recordVoice()
      assert.strictEqual(camera.state, 'recording')
      assert.dom(camera.part('recording')).hasText('Recording voice 0:00')
      assert.deepEqual(camera.controls, ['Stop recording', 'Turn off camera'])
      await a11yAudit()
      await new Promise(resolve => setTimeout(resolve, 200))
      await camera.stopRecording()
      assert.strictEqual(camera.state, 'live')
      assert.strictEqual(videos.length, 0, 'a voice take is not a video')
      assert.strictEqual(voices.length, 1)
      const expected = pickMimeType(
        ['audio/mp4', 'audio/webm'],
        MediaRecorder.isTypeSupported?.bind(MediaRecorder),
      )
      assert.true(voices[0]!.type.startsWith(expected ?? 'audio/'), voices[0]!.type)
    })

    test('without @audio, there is no "Record voice"', async function (assert) {
      const onVoice = () => {}
      await render(<template><CameraCapture @name="field" @onVoice={{onVoice}} /></template>)
      const camera = new CameraCaptureHarness('field')
      await camera.start()
      assert.false(camera.hasControl('record-voice'))
    })

    test('@audio asks for the microphone too', async function (assert) {
      await render(<template><CameraCapture @name="clip" @audio={{true}} /></template>)
      const camera = new CameraCaptureHarness('clip')
      await camera.start()
      assert.true(fake.requests[0]!.audio)
      assert.strictEqual(fake.streams[0]!.getAudioTracks().length, 1)
    })

    test('without MediaRecorder, there is no Record button', async function (assert) {
      const original = Object.getOwnPropertyDescriptor(globalThis, 'MediaRecorder')!
      Object.defineProperty(globalThis, 'MediaRecorder', {
        configurable: true,
        writable: true,
        value: undefined,
      })
      try {
        const onVoice = () => {}
        await render(
          <template><CameraCapture @name="clip" @audio={{true}} @onVoice={{onVoice}} /></template>,
        )
        const camera = new CameraCaptureHarness('clip')
        await camera.start()
        assert.false(camera.hasControl('record'))
        assert.false(camera.hasControl('record-voice'))
        assert.deepEqual(camera.controls, ['Take photo', 'Turn off camera'])
      } finally {
        Object.defineProperty(globalThis, 'MediaRecorder', original)
      }
    })
  })

  module('blocked', function (hooks) {
    const fake = setupFakeCamera(hooks, { fail: 'NotAllowedError' })

    test('it tells how to allow the camera, and offers a file', async function (assert) {
      const files: File[] = []
      const onFile = (file: File) => files.push(file)
      await render(<template><CameraCapture @name="avatar" @onFile={{onFile}} /></template>)
      const camera = new CameraCaptureHarness('avatar')
      await camera.start()
      assert.strictEqual(camera.state, 'denied')
      assert.strictEqual(
        camera.message,
        'Camera access is blocked Allow the camera in the settings of your browser for this site. Then try again.',
      )
      assert.deepEqual(camera.controls, ['Try again', 'Choose a file'])
      assert.dom(camera.part('denied')).hasAttribute('role', 'alert')
      await a11yAudit()

      const file = new File(['x'], 'me.png', { type: 'image/png' })
      await camera.chooseFile(file)
      assert.deepEqual(files, [file])

      fake.fail = undefined
      await camera.tryAgain()
      assert.strictEqual(camera.state, 'live')
    })

    test('@onFiles offers "Choose files" alongside "Choose a file"', async function (assert) {
      const one: File[] = []
      const many: File[][] = []
      const onFile = (file: File) => one.push(file)
      const onFiles = (files: File[]) => many.push(files)
      await render(
        <template>
          <CameraCapture @name="avatar" @onFile={{onFile}} @onFiles={{onFiles}} />
        </template>,
      )
      const camera = new CameraCaptureHarness('avatar')
      await camera.start()
      assert.deepEqual(camera.controls, ['Try again', 'Choose a file', 'Choose files'])
      const a = new File(['a'], 'a.png', { type: 'image/png' })
      const b = new File(['b'], 'b.png', { type: 'image/png' })
      await camera.chooseFiles([a, b])
      await camera.chooseFile(a)
      assert.deepEqual(many, [[a, b]])
      assert.deepEqual(one, [a])
      await a11yAudit()
    })

    test('without @onFile it offers no file', async function (assert) {
      await render(<template><CameraCapture @name="avatar" /></template>)
      const camera = new CameraCaptureHarness('avatar')
      await camera.start()
      assert.deepEqual(camera.controls, ['Try again'])
      assert.strictEqual(camera.queryPart('file'), null)
    })
  })

  module('with no camera', function (hooks) {
    setupFakeCamera(hooks, { fail: 'NotFoundError' })

    test('NotFoundError: it says there is no camera, and offers a file', async function (assert) {
      const onFile = () => {}
      await render(<template><CameraCapture @name="avatar" @onFile={{onFile}} /></template>)
      const camera = new CameraCaptureHarness('avatar')
      await camera.start()
      assert.strictEqual(camera.state, 'no-device')
      assert.strictEqual(
        camera.message,
        'No camera found Connect a camera, then try again. You can also choose a file.',
      )
      assert.deepEqual(camera.controls, ['Try again', 'Choose a file'])
      await a11yAudit()
    })
  })

  module('with a camera that does not fit', function (hooks) {
    setupFakeCamera(hooks, { fail: 'OverconstrainedError' })

    test('OverconstrainedError is no camera too', async function (assert) {
      await render(<template><CameraCapture @name="avatar" /></template>)
      const camera = new CameraCaptureHarness('avatar')
      await camera.start()
      assert.strictEqual(camera.state, 'no-device')
    })
  })
})
