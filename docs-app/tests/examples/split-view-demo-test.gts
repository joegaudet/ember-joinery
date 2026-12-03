import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SplitViewHarness } from '@ember-joinery/test-support'
import SplitViewDemo from 'docs-app/examples/split-view-demo'

module('Example | split-view-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('two columns; the toggle hides the sidebar, and the separator resizes it', async function (assert) {
    await render(
      <template>
        <div style="width: 900px"><SplitViewDemo /></div>
      </template>,
    )
    const view = new SplitViewHarness()

    assert.false(view.isCompact)
    assert.deepEqual(view.columnNames, ['sidebar', 'detail'])
    assert.dom(view.sidebar).hasAttribute('aria-label', 'Notebooks')
    assert.strictEqual(view.widthOf('sidebar'), 180)
    await view.pressSeparator(0, 'End')
    assert.ok(Math.abs(view.widthOf('sidebar') - 260) <= 2, 'to its maximum')

    await view.toggleSidebar()
    assert.strictEqual(view.visibility, 'detail-only')
    assert.deepEqual(view.columnNames, ['detail'])
    await view.toggleSidebar()
    assert.true(view.has('sidebar'))
    await a11yAudit()
  })
})
