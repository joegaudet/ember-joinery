import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BreadcrumbHarness } from '@ember-joinery/test-support'
import BreadcrumbBasic from 'docs-app/examples/breadcrumb-basic'

module('Example | breadcrumb-basic', function (hooks) {
  setupRenderingTest(hooks)

  test('two links and the current page, with chevrons between', async function (assert) {
    await render(<template><BreadcrumbBasic /></template>)
    const breadcrumb = new BreadcrumbHarness()

    await breadcrumb.read('label').should.equal('breadcrumb')
    await breadcrumb.read('items').should.eql(['Home', 'Components', 'Breadcrumb'])
    await breadcrumb.read('links').should.eql(['Home', 'Components'])
    await breadcrumb.read('current').should.equal('Breadcrumb')
    await breadcrumb.read('separators').should.have.length(2)
    assert.dom(breadcrumb.separators[0]!.querySelector('svg')).hasClass('jn-rtl-flip', 'a chevron')
    await a11yAudit()
  })
})
