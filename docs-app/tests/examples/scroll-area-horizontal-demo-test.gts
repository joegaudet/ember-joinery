import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ScrollAreaHarness, the } from '@ember-joinery/test-support'
import ScrollAreaHorizontalDemo from 'docs-app/examples/scroll-area-horizontal-demo'

/** The scroll area, with the photos in its viewport. */
class PhotoRow extends ScrollAreaHarness {
  /** Each photo's figure. */
  get figures(): HTMLElement[] {
    return [...this.viewport.querySelectorAll('figure')]
  }

  /** The first photo. */
  get image(): HTMLElement | null {
    return this.viewport.querySelector('img')
  }

  /** The first photo's caption. */
  get caption(): HTMLElement | null {
    return this.viewport.querySelector('figcaption')
  }
}

module('Example | scroll-area-horizontal-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('three photos in a row, scrolled across with the horizontal scrollbar', async function () {
    await render(<template><ScrollAreaHorizontalDemo /></template>)
    const works = new PhotoRow()
    await works.read('figures').should.have.length(3)
    await works.attributeOf('image', 'alt').should.equal('Photo by Ornella Binni')
    await works.textOf('caption').should.equal('Photo by Ornella Binni')
    // w-96
    const area = await works.boxOf()
    await the(area.width).should.equal(384)
    // the row is wider than the area
    await the(works.maxScrollLeft > 0).should.be.true()

    await works.hover()
    // shown while the pointer is over it
    await works.read('isScrollbarVisible', 'horizontal').should.be.true()
    // no vertical scrollbar: nothing overflows down
    await works.read('scrollbar', 'vertical').should.be.null()
    await works.scrollTo({ left: works.maxScrollLeft })
    // the thumb follows
    await the(works.thumbOffset('horizontal') > 0).should.be.true()
    await a11yAudit()
  })
})
