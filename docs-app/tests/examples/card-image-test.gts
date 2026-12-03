import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BadgeHarness, ButtonHarness, CardHarness, child, the } from '@ember-joinery/test-support'
import CardImage from 'docs-app/examples/card-image'

/** The event card: a page object, with its badge and button declared. */
class EventCard extends CardHarness {
  @child(BadgeHarness) declare badge: BadgeHarness
  @child(ButtonHarness) declare view: ButtonHarness

  /** The cover image. */
  get cover(): HTMLImageElement {
    return this.element.querySelector('img')!
  }
}

module('Example | card-image', function (hooks) {
  setupRenderingTest(hooks)

  test('a cover image above the header, with a badge in its action', async function (assert) {
    await render(<template><CardImage /></template>)
    const card = new EventCard()
    await card.read('title').should.equal('Design systems meetup')
    await card
      .read('description')
      .should.equal('A practical talk on component APIs, accessibility, and shipping faster.')

    const cover = card.cover
    assert.dom(cover).hasAttribute('alt', 'Event cover')
    // pt-0
    await card.styleOf('element', 'padding-top').should.equal('0px')
    // at the top of the card
    await the(cover.offsetTop).should.equal(0)
    // as wide as the card
    await the(cover.offsetWidth).should.equal(card.element.clientWidth)
    // 16:9
    await the(cover.offsetHeight).should.equal(Math.round((cover.offsetWidth * 9) / 16))
    // before the header
    await the(cover.offsetTop < card.header.offsetTop).should.be.true()

    // the badge is the header's action
    await the(card.action.contains(card.badge.element)).should.be.true()
    await card.badge.read('text').should.equal('Featured')
    await card.badge.read('variant').should.equal('secondary')

    await card.view.read('label').should.equal('View Event')
    // w-full
    await the(card.view.element.offsetWidth).should.equal(card.footer.clientWidth - 32)
    await a11yAudit()
  })
})
