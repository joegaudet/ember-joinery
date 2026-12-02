import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TitleBarHarness, WindowFrameHarness } from '@ember-joinery/test-support'
import WindowFramePanel from 'docs-app/examples/window-frame-panel'

module('Example | window-frame-panel', function (hooks) {
  setupRenderingTest(hooks)

  test('a utility panel and a HUD', async function (assert) {
    await render(<template><WindowFramePanel /></template>)
    const panel = new WindowFrameHarness('panel')
    const hud = new WindowFrameHarness('hud')

    assert.strictEqual(panel.variant, 'panel')
    assert.strictEqual(panel.label, 'Inspector')
    assert.strictEqual(panel.find(TitleBarHarness).title, 'Inspector')

    assert.strictEqual(hud.variant, 'hud')
    assert.strictEqual(hud.label, 'Colours')
    assert.dom(hud.element).hasAttribute('data-material', 'hud')
    assert.notStrictEqual(
      getComputedStyle(hud.element).backgroundColor,
      getComputedStyle(panel.element).backgroundColor,
      'the HUD is dark',
    )
    await a11yAudit()
  })
})
