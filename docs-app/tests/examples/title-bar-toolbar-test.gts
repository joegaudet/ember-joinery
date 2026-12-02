import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputHarness, TitleBarHarness, ToolbarHarness } from '@ember-joinery/test-support'
import TitleBarToolbar from 'docs-app/examples/title-bar-toolbar'

module('Example | title-bar-toolbar', function (hooks) {
  setupRenderingTest(hooks)

  test('a toolbar in the centre and a search field at the end', async function (assert) {
    await render(<template><TitleBarToolbar /></template>)
    const bar = new TitleBarHarness()
    const toolbar = bar.find(ToolbarHarness)
    const search = bar.find(InputHarness)

    assert.strictEqual(bar.title, 'Mail')
    assert.strictEqual(toolbar.label, 'Message')
    assert.deepEqual(toolbar.labels, ['Reply', 'Archive', 'Delete'])
    assert.ok(bar.center!.contains(toolbar.element))
    assert.ok(bar.trailing!.contains(search.control))

    await toolbar.focus()
    await toolbar.press('ArrowRight')
    assert.strictEqual(toolbar.focusedLabel, 'Archive', 'the arrow keys move in the toolbar')

    await search.fillIn('invoice')
    assert.strictEqual(search.value, 'invoice')
    await a11yAudit()
  })
})
