import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InspectorHarness } from '@ember-joinery/test-support'
import InspectorResizable from 'docs-app/examples/inspector-resizable'

module('Example | inspector-resizable', function (hooks) {
  setupRenderingTest(hooks)

  test('the separator resizes the pane with the keyboard, in its limits', async function (assert) {
    await render(
      <template>
        <div style="width: 900px"><InspectorResizable /></div>
      </template>,
    )
    const inspector = new InspectorHarness()

    assert.strictEqual(inspector.label, 'Photo details')
    assert.strictEqual(inspector.width, 224)
    await inspector.pressSeparator('ArrowLeft')
    assert.strictEqual(inspector.width, 240)
    await inspector.pressSeparator('End')
    assert.strictEqual(inspector.width, 320)
    await inspector.pressSeparator('Home')
    assert.strictEqual(inspector.width, 160)
    await a11yAudit()
  })
})
