import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, PullToRefreshHarness, child } from '@ember-joinery/test-support'
import PullToRefreshDemo from 'docs-app/examples/pull-to-refresh-demo'

/** The feed: a page object, with its Refresh button and its messages. */
class Feed extends PullToRefreshHarness {
  @child(ButtonHarness) declare refreshButton: ButtonHarness

  /** The messages: the list items in the feed. */
  get messages(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('li')]
  }
}

module('Example | pull-to-refresh-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a pull gets a new message, and announces it', async function (assert) {
    await render(<template><PullToRefreshDemo /></template>)
    const feed = new Feed()
    assert.strictEqual(feed.messages.length, 3)
    await feed.refresh()
    assert.true(feed.isRefreshing)
    assert.strictEqual(feed.announcement, 'Refreshing')
    await a11yAudit()
    await waitUntil(() => !feed.isRefreshing, { timeout: 3000 })
    assert.strictEqual(feed.announcement, 'Updated')
    assert.strictEqual(feed.messages.length, 4)
    assert.dom(feed.messages[0]).hasText('Message 4')
    await a11yAudit()
  })

  test('the Refresh button does the same, for a user with no touch screen', async function (assert) {
    await render(<template><PullToRefreshDemo /></template>)
    const feed = new Feed()
    const button = feed.refreshButton
    assert.dom(button.element).hasText('Refresh')
    await button.click()
    assert.true(feed.isRefreshing)
    assert.dom(button.element).isDisabled()
    await waitUntil(() => !feed.isRefreshing, { timeout: 3000 })
    assert.dom(button.element).isNotDisabled()
    assert.strictEqual(feed.messages.length, 4)
    await a11yAudit()
  })
})
