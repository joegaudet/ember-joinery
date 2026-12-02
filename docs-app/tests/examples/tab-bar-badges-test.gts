import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TabBarHarness } from '@ember-joinery/test-support'
import TabBarBadges from 'docs-app/examples/tab-bar-badges'

/** The tab bar: a page object, with the text that a badge says. */
class BadgedTabBar extends TabBarHarness {
  /** The visually hidden label of the badge on the item with this label. */
  badgeLabel(label: string): HTMLElement | undefined {
    const item = this.item(label)
    return this.parts('badge-label').find(part => item.contains(part))
  }
}

module('Example | tab-bar-badges', function (hooks) {
  setupRenderingTest(hooks)

  test('a count, a text and a dot', async function (assert) {
    await render(<template><TabBarBadges /></template>)
    const bar = new BadgedTabBar()
    assert.deepEqual(bar.labels, ['Home', 'Inbox', 'Chat', 'Alerts'])
    assert.strictEqual(bar.badgeOf('Home'), null)
    assert.strictEqual(bar.badgeOf('Inbox'), '3')
    assert.strictEqual(bar.badgeOf('Chat'), '99+')
    assert.strictEqual(bar.badgeOf('Alerts'), '')
    assert.dom(bar.badgeLabel('Chat')).hasText('More than 99 unread')
    await a11yAudit()
  })
})
