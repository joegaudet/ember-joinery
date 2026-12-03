import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TabBarHarness, tab } from '@ember-joinery/test-support'
import TabBarDemo from 'docs-app/examples/tab-bar-demo'

/** The heading of the section on show. It is beside the bar, not in it. */
const sectionHeading = () => getRootElement().querySelector('h3')

module('Example | tab-bar-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('three sections, and a click moves the current one', async function (assert) {
    await render(<template><TabBarDemo /></template>)
    const bar = new TabBarHarness()
    assert.strictEqual(bar.label, 'Tabs')
    assert.strictEqual(bar.variant, 'bar')
    assert.deepEqual(bar.labels, ['Home', 'Inbox', 'Settings'])
    assert.strictEqual(bar.current, 'Home')
    await bar.select('Inbox')
    assert.strictEqual(bar.current, 'Inbox')
    assert.dom(sectionHeading()).hasText('Inbox')
    await a11yAudit()
  })

  test('Tab reaches the first link', async function (assert) {
    await render(<template><TabBarDemo /></template>)
    await tab()
    assert.strictEqual(document.activeElement, new TabBarHarness().items[0])
    await a11yAudit()
  })
})
