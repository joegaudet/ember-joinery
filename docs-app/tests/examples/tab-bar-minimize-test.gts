import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, scrollTo } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TabBarHarness } from '@ember-joinery/test-support'
import TabBarMinimize from 'docs-app/examples/tab-bar-minimize'

module('Example | tab-bar-minimize', function (hooks) {
  setupRenderingTest(hooks)

  test('a scroll down minimizes the bar, and a scroll up restores it', async function (assert) {
    await render(<template><TabBarMinimize /></template>)
    const bar = new TabBarHarness()
    const scroller = bar.element.parentElement!
    assert.false(bar.isMinimized)
    await scrollTo(scroller, 0, 40)
    await scrollTo(scroller, 0, 400)
    assert.true(bar.isMinimized)
    assert.deepEqual(bar.labels, ['Home', 'Inbox', 'Settings'], 'the labels keep their text')
    await a11yAudit()
    await scrollTo(scroller, 0, 200)
    assert.false(bar.isMinimized)
    await a11yAudit()
  })
})
