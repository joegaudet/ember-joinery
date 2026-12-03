import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BreadcrumbHarness } from '@ember-joinery/test-support'
import BreadcrumbBasic from 'docs-app/examples/breadcrumb-basic'

/** A breadcrumb, with the icon of its first separator. */
class Breadcrumb extends BreadcrumbHarness {
  get firstChevron(): SVGElement | null {
    return this.separators[0]!.querySelector('svg')
  }
}

module('Example | breadcrumb-basic', function (hooks) {
  setupRenderingTest(hooks)

  test('two links and the current page, with chevrons between', async function () {
    await render(<template><BreadcrumbBasic /></template>)
    const breadcrumb = new Breadcrumb()

    await breadcrumb.read('label').should.equal('breadcrumb')
    await breadcrumb.read('items').should.eql(['Home', 'Components', 'Breadcrumb'])
    await breadcrumb.read('links').should.eql(['Home', 'Components'])
    await breadcrumb.read('current').should.equal('Breadcrumb')
    await breadcrumb.read('separators').should.have.length(2)
    // a chevron
    await breadcrumb.classesOf('firstChevron').should.include('jn-rtl-flip')
    await a11yAudit()
  })
})
