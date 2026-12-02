import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InspectorHarness } from '@ember-joinery/test-support'
import InspectorDemo from 'docs-app/examples/inspector-demo'

module('Example | inspector-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('the pane is open after the content; the trigger closes and opens it', async function (assert) {
    await render(
      <template>
        <div style="width: 900px"><InspectorDemo /></div>
      </template>,
    )
    const inspector = new InspectorHarness()

    assert.true(inspector.isOpen)
    assert.false(inspector.isCompact)
    assert.strictEqual(inspector.title, 'Document')
    assert.strictEqual(inspector.width, 224, '14rem, from --inspector-width')
    await inspector.close()
    assert.strictEqual(inspector.pane, null)
    await inspector.open()
    assert.dom(inspector.pane).includesText('3,480')
    await a11yAudit()
  })
})
