import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { find, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CarouselHarness } from '@ember-joinery/carousel/test-support'
import CarouselApiDemo from 'docs-app/examples/carousel-api'

module('Example | carousel-api', function (hooks) {
  setupRenderingTest(hooks)

  test('the API counts the slides, and its select event follows the current one', async function () {
    await render(<template><CarouselApiDemo /></template>)
    const carousel = new CarouselHarness()
    const count = () => find('.text-muted-foreground')!.textContent!.replace(/\s+/g, ' ').trim()

    // from scrollSnapList() and selectedScrollSnap()
    await the(count()).should.equal('Slide 1 of 5')
    await carousel.scrollNext()
    // on select
    await the(count()).should.equal('Slide 2 of 5')
    await carousel.scrollNext()
    await the(count()).should.equal('Slide 3 of 5')
    await carousel.scrollPrev()
    await the(count()).should.equal('Slide 2 of 5')
    await carousel.read('slidesInView').should.eql([1])
    await a11yAudit()
  })
})
