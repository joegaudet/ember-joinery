import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { RatingHarness } from '@ember-joinery/test-support'
import RatingHeadlessIcon from 'docs-app/examples/rating-headless-icon'

module('Example | rating-headless-icon', function (hooks) {
  setupRenderingTest(hooks)

  test('each item draws its value, and the picked ones turn over', async function (assert) {
    await render(<template><RatingHeadlessIcon /></template>)
    const rating = new RatingHarness()

    await rating.read('label').should.equal('Rate it')
    await rating.read('value').should.equal(0)
    // the icon component shows each value
    await rating.read('starTexts').should.equal('1 2 3 4 5')
    // each radio keeps its name
    await rating.read('labelOf', 3).should.equal('3 stars')

    await rating.select(3)
    await rating.read('value').should.equal(3)
    await rating.read('stars').should.equal('★ ★ ★ ☆ ☆')
    assert.dom('.rotate-180', rating.element).exists({ count: 3 }, 'told @isSelected')
    assert.dom('[aria-hidden="true"] > div', rating.item(4)).doesNotHaveClass('rotate-180')

    await rating.focus()
    await rating.press('ArrowRight')
    // the keyboard is a radio group’s
    await rating.read('value').should.equal(4)
    await rating.select(4)
    // picking it again clears it
    await rating.read('value').should.equal(0)
    assert.dom('.rotate-180', rating.element).doesNotExist()
    await a11yAudit()
  })
})
