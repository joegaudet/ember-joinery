import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AccordionHarness, the } from '@ember-joinery/test-support'
import AccordionBorders from 'docs-app/examples/accordion-borders'

module('Example | accordion-borders', function (hooks) {
  setupRenderingTest(hooks)

  test('a bordered, rounded accordion with padded items', async function () {
    await render(<template><AccordionBorders /></template>)
    const faq = new AccordionHarness()
    const style = getComputedStyle(faq.element)
    // border
    await the(style.borderTopWidth).should.equal('1px')
    // rounded-lg
    await the(style.borderTopLeftRadius).should.not.equal('0px')

    const [first, , last] = faq.itemValues.map(value => getComputedStyle(faq.item(value)))
    // border-b
    await the(first!.borderBottomWidth).should.equal('1px')
    // last:border-b-0
    await the(last!.borderBottomWidth).should.equal('0px')
    // px-4
    await the(first!.paddingLeft).should.equal('16px')

    await faq.read('openValues').should.eql(['billing'])
    await faq.open('security')
    await faq.read('openValues').should.eql(['security'])
    await a11yAudit()
  })
})
