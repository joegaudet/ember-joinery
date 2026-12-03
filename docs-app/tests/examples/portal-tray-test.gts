import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, the } from '@ember-joinery/test-support'
import PortalTray from 'docs-app/examples/portal-tray'

/** The example's card. Its note renders in the tray, and the harness follows it there. */
class CardHarness extends Harness {
  static component = 'card'

  get note() {
    return this.part('note')
  }

  /** The tray that holds the note, or `null` when the note is not in a tray. */
  get tray(): Element | null {
    return this.note.closest('[aria-label="Tray"]')
  }
}

module('Example | portal-tray', function (hooks) {
  setupRenderingTest(hooks)

  test('the card’s note renders in the tray, and is still the card’s', async function () {
    await render(<template><PortalTray /></template>)
    const card = new CardHarness()

    // found through its owner
    await card.textOf('note').should.equal('A note from the card.')
    // not inside the card
    await the(card.element.contains(card.note)).should.be.false()
    // but in the tray
    await card.locate('tray').should.not.be.absent()
    await a11yAudit()
  })
})
