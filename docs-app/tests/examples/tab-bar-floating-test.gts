import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TabBarHarness } from '@ember-joinery/test-support'
import TabBarFloating from 'docs-app/examples/tab-bar-floating'

module('Example | tab-bar-floating', function (hooks) {
  setupRenderingTest(hooks)

  test('a capsule, with a search beside it and an accessory above', async function (assert) {
    await render(<template><TabBarFloating /></template>)
    const bar = new TabBarHarness()
    assert.strictEqual(bar.variant, 'floating')
    assert.deepEqual(bar.labels, ['Home', 'Inbox', 'Settings'])
    assert.strictEqual(bar.current, 'Home')
    assert.dom(bar.search).hasAttribute('aria-label', 'Search').hasAttribute('href', '#search')
    assert.dom(bar.accessory).containsText('Now playing')
    const surface = bar.part('surface').getBoundingClientRect()
    assert.ok(bar.search!.getBoundingClientRect().left >= surface.right, 'the search is beside')
    assert.ok(bar.accessory!.getBoundingClientRect().bottom <= surface.top, 'the accessory above')
    await a11yAudit()
  })
})
