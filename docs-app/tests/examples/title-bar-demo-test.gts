import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, TitleBarHarness, WindowFrameHarness } from '@ember-joinery/test-support'
import TitleBarDemo from 'docs-app/examples/title-bar-demo'

/** The inbox's title bar: a page object, with the button at each side. */
class InboxBar extends TitleBarHarness {
  /** The button in the leading part. */
  get leadingButton(): ButtonHarness {
    return new ButtonHarness({ within: this.leading! })
  }

  /** The button in the trailing part. */
  get trailingButton(): ButtonHarness {
    return new ButtonHarness({ within: this.trailing! })
  }
}

module('Example | title-bar-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a unified title bar with mock controls, a title and a subtitle', async function (assert) {
    await render(<template><TitleBarDemo /></template>)
    const bar = new InboxBar()

    assert.strictEqual(bar.title, 'Inbox')
    assert.strictEqual(bar.subtitle, '3 messages')
    assert.strictEqual(bar.variant, 'unified')
    assert.strictEqual(bar.controls, 'none')
    assert.true(bar.isDraggable)
    assert.dom(bar.trafficLights).hasAttribute('aria-hidden', 'true')
    assert.dom(bar.leadingButton.element).hasAttribute('aria-label', 'Toggle sidebar')
    assert.dom(bar.trailingButton.element).hasAttribute('aria-label', 'Share')
    assert.strictEqual(new WindowFrameHarness().label, 'Inbox', 'the title names the window')
    await a11yAudit()
  })
})
