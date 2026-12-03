import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { CarouselHarness } from '@ember-joinery/carousel/test-support'
import CarouselSpacing from 'docs-app/examples/carousel-spacing'

module('Example | carousel-spacing', function (hooks) {
  setupRenderingTest(hooks)

  test('the slides closer together: -ml-1 on the content, pl-1 on each slide', async function () {
    await render(<template><CarouselSpacing /></template>)
    const carousel = new CarouselHarness()

    // -ml-1, not -ml-4
    await carousel.styleOf('container', 'margin-left').should.equal('-4px')
    const [first, second] = carousel.slides
    // pl-1, not pl-4
    await the(getComputedStyle(first!).paddingLeft).should.equal('4px')
    await carousel.read('slidesInView').should.eql([0, 1, 2])
    const [one, two] = carousel.findAll(CardHarness)
    const gap =
      two!.element.getBoundingClientRect().left - one!.element.getBoundingClientRect().right
    const scale = carousel.element.getBoundingClientRect().width / carousel.element.offsetWidth
    // p-1 each side of a card, and pl-1 between
    await the(Math.round(gap / scale)).should.equal(12)
    await the(second!.offsetWidth).should.equal(first!.offsetWidth)

    await carousel.scrollNext()
    await carousel.read('slidesInView').should.eql([1, 2, 3])
    await a11yAudit()
  })
})
