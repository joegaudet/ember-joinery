import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CameraCaptureHarness, setupFakeCamera } from '@ember-joinery/test-support'
import CameraCaptureField from 'docs-app/examples/camera-capture-field'

module('Example | camera-capture-field', function (hooks) {
  setupRenderingTest(hooks)
  setupFakeCamera(hooks)

  test('it takes photos in a row, files, and voice notes, and stays live', async function (assert) {
    await render(<template><CameraCaptureField /></template>)
    const camera = new CameraCaptureHarness()
    await camera.start()
    await camera.takePhoto()
    await camera.takePhoto()
    assert.strictEqual(camera.state, 'live')
    await camera.chooseFiles([new File(['a'], 'a.png'), new File(['b'], 'b.png')])
    await camera.recordVoice()
    await new Promise(resolve => setTimeout(resolve, 200))
    await camera.stopRecording()
    assert.strictEqual(camera.state, 'live')
    assert.dom('[data-test-saved]').hasText('Photos: 2. Files: 2. Voice notes: 1.')
    await a11yAudit()
  })
})
