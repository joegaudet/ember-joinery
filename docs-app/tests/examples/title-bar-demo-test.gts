import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TitleBarHarness, WindowFrameHarness } from '@ember-joinery/test-support'
import TitleBarDemo from 'docs-app/examples/title-bar-demo'

module('Example | title-bar-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a unified title bar with mock controls, a title and a subtitle', async function (assert) {
    await render(<template><TitleBarDemo /></template>)
    const bar = new TitleBarHarness()

    assert.strictEqual(bar.title, 'Inbox')
    assert.strictEqual(bar.subtitle, '3 messages')
    assert.strictEqual(bar.variant, 'unified')
    assert.strictEqual(bar.controls, 'none')
    assert.true(bar.isDraggable)
    assert.dom(bar.trafficLights).hasAttribute('aria-hidden', 'true')
    assert.dom(bar.leading!.querySelector('button')).hasAttribute('aria-label', 'Toggle sidebar')
    assert.dom(bar.trailing!.querySelector('button')).hasAttribute('aria-label', 'Share')
    assert.strictEqual(new WindowFrameHarness().label, 'Inbox', 'the title names the window')
    await a11yAudit()
  })
})
