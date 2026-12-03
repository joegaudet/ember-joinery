import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, StickyFooterHarness, child } from '@ember-joinery/test-support'
import StickyFooterDemo from 'docs-app/examples/sticky-footer-demo'

/**
 * The example: its StickyFooter, and the two buttons in its content. The StickyFooter is a
 * wrapper, so the buttons are the example's parts.
 */
class DemoHarness extends Harness {
  static override component = 'sticky-footer-demo'

  @child(StickyFooterHarness) declare layout: StickyFooterHarness

  async add(times = 1): Promise<void> {
    for (let i = 0; i < times; i++) await click(this.part('add-content'))
  }

  async remove(times = 1): Promise<void> {
    for (let i = 0; i < times; i++) await click(this.part('remove-content'))
  }
}

module('Example | sticky-footer-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('the footer stays at the bottom until the content pushes it down', async function () {
    await render(<template><StickyFooterDemo /></template>)
    const demo = new DemoHarness()
    const { layout } = demo
    await layout.textOf('footer').should.equal('This is the footer')
    // little content: at the bottom
    await layout.read('isFooterAtBottom').should.be.true()

    await demo.add(30)
    // a lot of content
    await layout.read('overflows').should.be.true()
    // the footer is below it
    await layout.read('isFooterVisible').should.be.false()
    await layout.scrollToEnd()
    // until scrolled to
    await layout.read('isFooterAtBottom').should.be.true()

    await layout.scrollToTop()
    await demo.remove(30)
    // back at the bottom
    await layout.read('isFooterAtBottom').should.be.true()
    await a11yAudit()
  })
})
