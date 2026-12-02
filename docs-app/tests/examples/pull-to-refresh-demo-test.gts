import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, PullToRefreshHarness } from '@ember-joinery/test-support'
import PullToRefreshDemo from 'docs-app/examples/pull-to-refresh-demo'

module('Example | pull-to-refresh-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a pull gets a new message, and announces it', async function (assert) {
    await render(<template><PullToRefreshDemo /></template>)
    const feed = new PullToRefreshHarness()
    assert.dom('li', feed.element).exists({ count: 3 })
    await feed.refresh()
    assert.true(feed.isRefreshing)
    assert.strictEqual(feed.announcement, 'Refreshing')
    await a11yAudit()
    await waitUntil(() => !feed.isRefreshing, { timeout: 3000 })
    assert.strictEqual(feed.announcement, 'Updated')
    assert.dom('li', feed.element).exists({ count: 4 })
    assert.dom('li', feed.element).hasText('Message 4')
    await a11yAudit()
  })

  test('the Refresh button does the same, for a user with no touch screen', async function (assert) {
    await render(<template><PullToRefreshDemo /></template>)
    const feed = new PullToRefreshHarness()
    const button = new ButtonHarness({ within: feed })
    assert.dom(button.element).hasText('Refresh')
    await click(button.element)
    assert.true(feed.isRefreshing)
    assert.dom(button.element).isDisabled()
    await waitUntil(() => !feed.isRefreshing, { timeout: 3000 })
    assert.dom(button.element).isNotDisabled()
    assert.dom('li', feed.element).exists({ count: 4 })
    await a11yAudit()
  })
})
