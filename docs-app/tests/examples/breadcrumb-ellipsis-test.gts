import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BreadcrumbHarness, the } from '@ember-joinery/test-support'
import BreadcrumbEllipsis from 'docs-app/examples/breadcrumb-ellipsis'

module('Example | breadcrumb-ellipsis', function (hooks) {
  setupRenderingTest(hooks)

  test('the crumbs between Home and Components collapse into an ellipsis', async function (assert) {
    await render(<template><BreadcrumbEllipsis /></template>)
    const breadcrumb = new BreadcrumbHarness()

    await breadcrumb.read('isCollapsed').should.be.true()
    // it reads as nothing
    await breadcrumb.read('items').should.eql(['Home', '', 'Components', 'Breadcrumb'])
    assert.dom(breadcrumb.link('Components')).hasAttribute('href', '/docs/components')
    const ellipsis = breadcrumb.part('ellipsis')
    assert.dom(ellipsis).hasAttribute('aria-hidden', 'true')
    // size-5
    await the(getComputedStyle(ellipsis).width).should.equal('20px')
    await a11yAudit()
  })
})
