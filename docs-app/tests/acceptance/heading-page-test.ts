import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { getRootElement, visit, waitFor } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, HeadingHarness, scrollIntoView, the } from '@ember-joinery/test-support'

/** The guide page, read by CSS selector: the guide's own markup has no harness parts. */
class PageHarness extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** How many `<h1>` elements the page has. */
  get h1Count(): number {
    return getRootElement().querySelectorAll('h1').length
  }

  /** The levels of the headings an `<Example>` on the page shows, in order. */
  levelsIn(example: string): number[] {
    return [
      ...getRootElement().querySelectorAll(
        `[data-test-example="${example}"] .example-preview :is(h1, h2, h3, h4, h5, h6)`,
      ),
    ].map(heading => Number(heading.localName.slice(1)))
  }
}

/**
 * The Heading page's examples, where a reader sees them: inside the guide's page, whose own
 * headings come first. Their example tests render them on their own, where they start at h1.
 */
module('Acceptance | primitives/heading.md', function (hooks) {
  setupApplicationTest(hooks)

  test('the examples’ headings carry on from the page’s, which keeps its one h1', async function () {
    await visit('/primitives/heading.md')
    await waitFor('[data-test-example="heading-demo"] .example-preview', { timeout: 15000 })
    // The demo renders once it is in view.
    await scrollIntoView('[data-test-example="heading-demo"] .example-preview')
    const page = new PageHarness()

    // the demo, under Usage’s h2: top, nav, article, link, section, article, footer
    await the(HeadingHarness.findAll().map(heading => heading.level)).should.eql([
      3, 4, 4, 4, 5, 6, 5,
    ])
    // the custom heading, under its h2
    await page.read('levelsIn', 'heading-custom').should.eql([3, 4])
    // the page keeps one h1
    await page.read('h1Count').should.equal(1)
    await a11yAudit()
  })
})
