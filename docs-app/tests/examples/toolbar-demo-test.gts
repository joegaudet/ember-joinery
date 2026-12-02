import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ToolbarHarness } from '@ember-joinery/test-support'
import ToolbarDemo from 'docs-app/examples/toolbar-demo'

module('Example | toolbar-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('two groups, a separator and an action, with one tab stop', async function (assert) {
    await render(<template><ToolbarDemo /></template>)
    const toolbar = new ToolbarHarness()
    assert.strictEqual(toolbar.label, 'Text formatting')
    assert.deepEqual(toolbar.labels, ['Undo', 'Redo', 'Bold', 'Italic', 'Underline', 'Share'])
    assert.deepEqual(
      toolbar.groups.map(group => group.getAttribute('aria-label')),
      ['History', 'Style'],
    )
    assert.strictEqual(toolbar.separators.length, 1)

    await toolbar.focus()
    assert.strictEqual(toolbar.focusedLabel, 'Undo')
    await toolbar.press('ArrowRight')
    assert.strictEqual(toolbar.focusedLabel, 'Bold', 'the arrows skip the disabled Redo')
    await toolbar.press('End')
    assert.strictEqual(toolbar.focusedLabel, 'Share')
    await a11yAudit()
  })
})
