import { module, test } from 'qunit'
import { DocumentHarness } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyH4 from 'docs-app/examples/typography-h4'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// a page object reads the elements and the styles the classes give them.
class ExamplePage extends DocumentHarness {
  get heading(): HTMLHeadingElement {
    return getRootElement().querySelector('h4')!
  }
}

module('Example | typography-h4', function (hooks) {
  setupRenderingTest(hooks)

  test('a minor heading', async function () {
    await render(<template><TypographyH4 /></template>)
    const page = new ExamplePage()
    await page.textOf('heading').should.equal('People stopped telling jokes')
    // text-xl
    await page.styleOf('heading', 'font-size').should.equal('20px')
    // font-semibold
    await page.styleOf('heading', 'font-weight').should.equal('600')
    await a11yAudit()
  })
})
