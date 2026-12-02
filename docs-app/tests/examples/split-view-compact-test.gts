import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SplitViewHarness } from '@ember-joinery/test-support'
import SplitViewCompact from 'docs-app/examples/split-view-compact'

module('Example | split-view-compact', function (hooks) {
  setupRenderingTest(hooks)

  test('one column at a time: the list, then the detail, then back', async function (assert) {
    await render(
      <template>
        <div style="width: 900px"><SplitViewCompact /></div>
      </template>,
    )
    const view = new SplitViewHarness()

    assert.true(view.isCompact)
    assert.deepEqual(view.columnNames, ['sidebar'])
    await click(view.sidebar.querySelector('button')!)
    assert.deepEqual(view.columnNames, ['detail'])
    assert.dom(view.backButton).hasText('Settings')
    await a11yAudit()
    await view.back()
    assert.strictEqual(view.compactColumn, 'sidebar')
  })
})
