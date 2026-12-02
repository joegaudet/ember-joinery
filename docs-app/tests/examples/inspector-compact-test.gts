import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InspectorHarness } from '@ember-joinery/test-support'
import InspectorCompact from 'docs-app/examples/inspector-compact'

module('Example | inspector-compact', function (hooks) {
  setupRenderingTest(hooks)

  test('the pane is a sheet from the bottom, closed at the start', async function (assert) {
    await render(
      <template>
        <div style="width: 900px"><InspectorCompact /></div>
      </template>,
    )
    const inspector = new InspectorHarness()

    assert.true(inspector.isCompact)
    assert.false(inspector.isOpen)
    await inspector.open()
    assert.strictEqual(inspector.sheet.side, 'bottom')
    assert.strictEqual(inspector.sheet.label, 'Photo details')
    assert.strictEqual(inspector.title, 'Details')
    await a11yAudit()
    await inspector.close()
    assert.false(inspector.isOpen)
  })
})
