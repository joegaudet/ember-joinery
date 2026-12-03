import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TabBarHarness } from '@ember-joinery/test-support'
import TabBarTop from 'docs-app/examples/tab-bar-top'

/** The tab bar: a page object, with what comes first in its parent. */
class TopTabBar extends TabBarHarness {
  /** The first element in the bar's parent. */
  get firstInParent(): Element | null {
    return this.element.parentElement!.firstElementChild
  }
}

module('Example | tab-bar-top', function (hooks) {
  setupRenderingTest(hooks)

  test('a centred capsule at the top', async function (assert) {
    await render(<template><TabBarTop /></template>)
    const bar = new TopTabBar()
    assert.strictEqual(bar.placement, 'top')
    assert.strictEqual(bar.variant, 'floating')
    assert.deepEqual(bar.labels, ['Home', 'Inbox', 'Settings'])
    const nav = bar.element.getBoundingClientRect()
    const surface = bar.part('surface').getBoundingClientRect()
    assert.ok(Math.abs(surface.left - nav.left - (nav.right - surface.right)) <= 1, 'centred')
    assert.strictEqual(bar.firstInParent, bar.element, 'before the list')
    await a11yAudit()
  })
})
