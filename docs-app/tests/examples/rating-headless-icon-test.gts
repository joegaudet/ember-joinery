import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { RatingHarness } from '@ember-joinery/test-support'
import RatingHeadlessIcon from 'docs-app/examples/rating-headless-icon'

/** The rating, with the icons that turn over when picked. */
class FlipRating extends RatingHarness {
  /** The icons turned over (`rotate-180`). */
  get flipped(): Element[] {
    return [...this.element.querySelectorAll('.rotate-180')]
  }

  /** The icon of the item `value`. */
  iconOf(value: number): Element {
    return this.item(value).querySelector('[aria-hidden="true"] > div')!
  }
}

module('Example | rating-headless-icon', function (hooks) {
  setupRenderingTest(hooks)

  test('each item draws its value, and the picked ones turn over', async function () {
    await render(<template><RatingHeadlessIcon /></template>)
    const rating = new FlipRating()

    await rating.read('label').should.equal('Rate it')
    await rating.read('value').should.equal(0)
    // the icon component shows each value
    await rating.read('starTexts').should.equal('1 2 3 4 5')
    // each radio keeps its name
    await rating.read('labelOf', 3).should.equal('3 stars')

    await rating.select(3)
    await rating.read('value').should.equal(3)
    await rating.read('stars').should.equal('★ ★ ★ ☆ ☆')
    // told @isSelected
    await rating.read('flipped').should.have.length(3)
    await rating.classesOf(rating.iconOf(4)).should.not.include('rotate-180')

    await rating.focus()
    await rating.press('ArrowRight')
    // the keyboard is a radio group’s
    await rating.read('value').should.equal(4)
    await rating.select(4)
    // picking it again clears it
    await rating.read('value').should.equal(0)
    await rating.read('flipped').should.have.length(0)
    await a11yAudit()
  })
})
