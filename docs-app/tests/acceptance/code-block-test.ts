import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { getRootElement, visit, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness } from '@ember-joinery/test-support'

/** The guide page, read by CSS selector: the examples' bare text has no harness parts. */
class PageHarness extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The first element that matches `selector`, or `null`. */
  at(selector: string): HTMLElement | null {
    return getRootElement().querySelector<HTMLElement>(selector)
  }
}

/**
 * Code Block's RTL and Typeset examples put bare paragraphs, a heading and inline code beside
 * the block, which on ui.shadcn.com sit on Tailwind's preflight. The guide gives those two
 * examples, and no others, the share of it they rely on (examples.css), on the parity route and
 * in the frame alike, keyed on the stage's own `data-parity` or `data-example`.
 */
module('Acceptance | code block examples', function (hooks) {
  setupApplicationTest(hooks)

  test('on the parity route, the bare text starts from the reset a Tailwind app gives it', async function () {
    await visit('/parity/code-block-typeset')
    const page = new PageHarness()
    await waitUntil(() => page.at('[data-parity] h3'))
    const heading = page.at('[data-parity] h3')
    // no browser margin on the heading
    await page.styleOf(heading, 'margin-top').should.equal('0px')
    // the text weight, as preflight gives it
    await page.styleOf(heading, 'font-weight').should.equal('400')
    await page.styleOf(page.at('[data-parity] p'), 'margin-top').should.equal('0px')
    // inline code at the paragraph's size
    await page
      .styleOf(page.at('[data-parity] p > code'), 'font-size')
      .should.equal(await page.styleOf(page.at('[data-parity] p'), 'font-size'))
    await a11yAudit({ rules: { region: { enabled: false } } })
  })

  test("in the guide's frame, the stage names its example", async function () {
    await visit('/components/code-block.md')
    const page = new PageHarness()
    await waitUntil(() => page.at('[data-example="code-block-typeset"] h3'))
    const heading = page.at('[data-example="code-block-typeset"] h3')
    await page.styleOf(heading, 'margin-top').should.equal('0px')
    await page.styleOf(heading, 'font-weight').should.equal('400')
    await page
      .styleOf(page.at('[data-example="code-block-rtl"] p'), 'margin-top')
      .should.equal('0px')
    await a11yAudit()
  })
})
