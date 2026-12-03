import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { RatingHarness } from '@ember-joinery/test-support'
import RatingHeadlessNoStyles from 'docs-app/examples/rating-headless-no-styles'

module('Example | rating-headless-no-styles', function (hooks) {
  setupRenderingTest(hooks)

  test('the block shows the rating, and rating.Stars draws a star component for each item', async function (assert) {
    await render(<template><RatingHeadlessNoStyles /></template>)
    const rating = new RatingHarness()

    await rating.read('label').should.equal('Rate it')
    await rating.textOf().should.include('0 of 5')
    await rating.read('starTexts').should.equal('★ ★ ★ ★ ★')
    assert.dom('.item > .icon', rating.element).exists({ count: 5 }, 'Star, once an item')
    assert.dom(rating.part('items')).hasClass('flex')

    await rating.select(4)
    await rating.read('value').should.equal(4)
    await rating.read('stars').should.equal('★ ★ ★ ★ ☆')
    await rating.textOf().should.include('4 of 5')

    await rating.focus()
    await rating.read('focused').should.equal(4)
    await rating.press('ArrowLeft')
    await rating.read('value').should.equal(3)
    await rating.textOf().should.include('3 of 5')
    await a11yAudit()
  })
})
