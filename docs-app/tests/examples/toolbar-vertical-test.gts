import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ToolbarHarness } from '@ember-joinery/test-support'
import ToolbarVertical from 'docs-app/examples/toolbar-vertical'

module('Example | toolbar-vertical', function (hooks) {
  setupRenderingTest(hooks)

  test('a column of tools, which the up and down arrows move along', async function (assert) {
    await render(<template><ToolbarVertical /></template>)
    const toolbar = new ToolbarHarness()
    assert.strictEqual(toolbar.orientation, 'vertical')
    assert.deepEqual(toolbar.labels, ['Select', 'Pan', 'Draw', 'Rectangle'])
    await toolbar.focus()
    await toolbar.press('ArrowDown')
    assert.strictEqual(toolbar.focusedLabel, 'Pan')
    await toolbar.press('ArrowUp')
    await toolbar.press('ArrowUp')
    assert.strictEqual(toolbar.focusedLabel, 'Rectangle', 'it wraps round')
    await a11yAudit()
  })
})
