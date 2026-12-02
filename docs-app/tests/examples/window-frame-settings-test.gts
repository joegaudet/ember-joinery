import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TabsHarness, TitleBarHarness, WindowFrameHarness } from '@ember-joinery/test-support'
import WindowFrameSettings from 'docs-app/examples/window-frame-settings'

module('Example | window-frame-settings', function (hooks) {
  setupRenderingTest(hooks)

  test('a settings window with its tabs in the title bar', async function (assert) {
    await render(<template><WindowFrameSettings /></template>)
    const frame = new WindowFrameHarness()
    const bar = frame.find(TitleBarHarness)
    const tabs = new TabsHarness()

    assert.strictEqual(frame.variant, 'settings')
    assert.strictEqual(frame.label, 'Settings')
    assert.ok(bar.center!.contains(tabs.list), 'the tab list is in the centre of the title bar')
    assert.deepEqual(tabs.tabValues, ['general', 'appearance', 'advanced'])
    assert.strictEqual(tabs.selected, 'general')
    assert.ok(frame.body.contains(tabs.panel), 'the panel is in the body')

    await tabs.select('appearance')
    assert.strictEqual(tabs.panelText, 'Follow the appearance of the system.')
    await a11yAudit()
  })
})
