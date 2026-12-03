import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { currentURL, visit, waitFor } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DocumentHarness, LinkHarness, the } from '@ember-joinery/test-support'

/** The page, with the example's links. */
class ExamplePage extends DocumentHarness {
  get example(): HTMLElement {
    return this.element.querySelector<HTMLElement>('[data-test-example="link-active"]')!
  }

  /** The example's links, by their text. */
  get links(): Record<string, LinkHarness> {
    return Object.fromEntries(
      LinkHarness.findAll()
        .filter(link => this.example.contains(link.element))
        .map(link => [link.text, link]),
    )
  }
}

module('Example | link-active', function (hooks) {
  // Active links depend on the router's URL, so this visits the page the example is on.
  setupApplicationTest(hooks)

  test('the link to this page is active, and red', async function () {
    await visit('/primitives/link.md')
    await waitFor('[data-test-example="link-active"] [data-test-jn="link"]')
    const { 'This page': here, 'Related page': related } = new ExamplePage().links

    await here!.read('isCurrent').should.be.true()
    await here!.read('current').should.equal('page')
    await here!.attributeOf('element', 'data-active').should.equal('true')
    await here!.styleOf('element', 'color').should.equal('rgb(204, 0, 0)')
    await related!.read('isCurrent').should.be.false()

    await related!.follow()
    // a click is a transition
    await the(currentURL()).should.equal('/primitives/proper-links.md')
    await a11yAudit()
  })
})
