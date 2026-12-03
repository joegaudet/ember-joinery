import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ScrollAreaHarness, SeparatorHarness, the } from '@ember-joinery/test-support'
import ScrollAreaDemo from 'docs-app/examples/scroll-area-demo'

module('Example | scroll-area-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('fifty tags, each over a separator, in a 288px area that scrolls', async function (assert) {
    await render(<template><ScrollAreaDemo /></template>)
    const tags = new ScrollAreaHarness()
    // h-72
    await the(tags.element.offsetHeight).should.equal(288)
    // w-48
    await the(tags.element.offsetWidth).should.equal(192)
    assert.dom('h4', tags.viewport).hasText('Tags')
    await tags.textOf('viewport').should.include('v1.2.0-beta.50')
    await tags.textOf('viewport').should.include('v1.2.0-beta.1')

    const separators = tags.findAll(SeparatorHarness)
    // one under each tag
    await the(separators).should.have.length(50)
    const [first] = separators
    // they only draw a line, as upstream’s
    await first!.read('isDecorative').should.be.true()
    await first!.read('orientation').should.equal('horizontal')
    const style = getComputedStyle(first!.element)
    // my-2
    await the(style.marginTop).should.equal('8px')
    await the(style.height).should.equal('1px')

    // no scrollbar until the pointer is over it
    await tags.read('scrollbar').should.be.null()
    await tags.hover()
    await tags.read('isScrollbarVisible').should.be.true()
    // the list is taller than the area
    await the(tags.maxScrollTop > 0).should.be.true()
    await tags.scrollTo({ top: tags.maxScrollTop })
    // the thumb follows
    await the(tags.thumbOffset() > 0).should.be.true()
    await a11yAudit()
  })
})
