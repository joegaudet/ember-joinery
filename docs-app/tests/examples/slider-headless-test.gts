import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, SliderHarness } from '@ember-joinery/test-support'
import SliderHeadless from 'docs-app/examples/slider-headless'

/** The rendered example, with the line that tells the range. */
class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  get caption(): HTMLParagraphElement | null {
    return this.element.querySelector('p')
  }
}

module('Example | slider-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('a price range that snaps to the prices', async function () {
    await render(<template><SliderHeadless /></template>)
    const slider = new SliderHarness()
    await slider.read('value').should.eql([20, 100])
    await slider.read('labels').should.eql(['Lowest price', 'Highest price'])
    await slider.read('max').should.equal(200)
    await slider.press('ArrowRight', { thumb: 0 })
    // the next price
    await slider.read('value').should.eql([50, 100])
    await new Example().textOf('caption').should.equal('50 to 100 dollars')
    await a11yAudit()
  })
})
