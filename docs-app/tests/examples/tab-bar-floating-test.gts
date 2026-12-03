import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TabBarHarness, the } from '@ember-joinery/test-support'
import TabBarFloating from 'docs-app/examples/tab-bar-floating'

module('Example | tab-bar-floating', function (hooks) {
  setupRenderingTest(hooks)

  test('a capsule, with a search beside it and an accessory above', async function (assert) {
    await render(<template><TabBarFloating /></template>)
    const bar = new TabBarHarness()
    await bar.read('variant').should.equal('floating')
    await bar.read('labels').should.eql(['Home', 'Inbox', 'Settings'])
    await bar.read('current').should.equal('Home')
    assert.dom(bar.search).hasAttribute('aria-label', 'Search').hasAttribute('href', '#search')
    await bar.textOf('accessory').should.include('Now playing')
    const surface = bar.part('surface').getBoundingClientRect()
    // the search is beside
    await the(bar.search!.getBoundingClientRect().left >= surface.right).should.be.true()
    // the accessory above
    await the(bar.accessory!.getBoundingClientRect().bottom <= surface.top).should.be.true()
    await a11yAudit()
  })
})
