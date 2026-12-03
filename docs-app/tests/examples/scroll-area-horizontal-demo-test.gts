import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ScrollAreaHarness, the } from '@ember-joinery/test-support'
import ScrollAreaHorizontalDemo from 'docs-app/examples/scroll-area-horizontal-demo'

module('Example | scroll-area-horizontal-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('three photos in a row, scrolled across with the horizontal scrollbar', async function (assert) {
    await render(<template><ScrollAreaHorizontalDemo /></template>)
    const works = new ScrollAreaHarness()
    assert.dom('figure', works.viewport).exists({ count: 3 })
    assert.dom('img', works.viewport).hasAttribute('alt', 'Photo by Ornella Binni')
    assert.dom('figcaption', works.viewport).hasText('Photo by Ornella Binni')
    // w-96
    await the(works.element.offsetWidth).should.equal(384)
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
