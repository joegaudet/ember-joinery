import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { click, currentURL, visit, waitFor } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, the } from '@ember-joinery/test-support'

/** The nav: which link is current, which leave the guide, and following one. */
class RoutingNavHarness extends Harness {
  static component = 'routing-nav'

  link(label: string) {
    const link = this.parts('link').find(element => element.textContent!.includes(label))
    if (!link) throw new Error(`no link "${label}"`)
    return link
  }

  get current() {
    return this.parts('link')
      .filter(link => link.getAttribute('aria-current') === 'page')
      .map(link => link.textContent!.trim())
  }

  async follow(label: string) {
    await click(this.link(label))
  }
}

module('Example | link-helper-nav', function (hooks) {
  // Active links depend on the router's URL, so this visits the page the example is on.
  setupApplicationTest(hooks)

  test('the link to this page is current, and a click is a transition', async function () {
    await visit('/primitives/link-helper.md')
    await waitFor('[data-test-jn="routing-nav"]')
    const nav = new RoutingNavHarness()
    await nav.read('current').should.eql(['Link helper'])
    // external: a new tab
    await nav.attributeOf(nav.link('ember-primitives'), 'target').should.equal('_blank')
    await nav.attributeOf(nav.link('Proper links'), 'target').should.be.null()

    await nav.follow('Proper links')
    await the(currentURL()).should.equal('/primitives/proper-links.md')
    await a11yAudit()
  })
})
