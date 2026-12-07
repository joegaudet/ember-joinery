import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { getRootElement, visit, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, the } from '@ember-joinery/test-support'

/** The guide page, read by CSS selector: the bare elements of the examples have no parts. */
class PageHarness extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The first element that matches `selector`, or `null`. */
  at(selector: string): HTMLElement | null {
    return getRootElement().querySelector<HTMLElement>(selector)
  }

  /** The value `--border` resolves to on the element at `selector`, as a computed colour. */
  borderColour(selector: string): string {
    const probe = document.createElement('span')
    probe.style.color = 'var(--border)'
    this.at(selector)!.append(probe)
    const colour = getComputedStyle(probe).color
    probe.remove()
    return colour
  }

  /** The top margin a bare `<p>` gets inside the element at `selector`. */
  bareParagraphMargin(selector: string): string {
    const probe = document.createElement('p')
    this.at(selector)!.append(probe)
    const margin = getComputedStyle(probe).marginTop
    probe.remove()
    return margin
  }
}

/**
 * Typography's examples are bare elements styled with utilities, which on ui.shadcn.com sit on
 * Tailwind's preflight. The guide gives them, and only them, the share of it they rely on
 * (examples.css), in the frame and on the parity route alike.
 */
module('Acceptance | typography examples', function (hooks) {
  setupApplicationTest(hooks)

  test('on the parity route, they start from the reset a Tailwind app gives them', async function () {
    const page = new PageHarness()
    await visit('/parity/typography-list')
    const list = page.at('[data-parity] ul')
    // no browser indent, only the class's
    await page.styleOf(list, 'padding-left').should.equal('0px')
    // ml-6
    await page.styleOf(list, 'margin-left').should.equal('24px')
    // list-disc puts the bullets back
    await page.styleOf(list, 'list-style-type').should.equal('disc')

    await visit('/parity/typography-h2')
    const heading = page.at('[data-parity] h2')
    // no browser margin
    await page.styleOf(heading, 'margin-bottom').should.equal('0px')
    // border-b
    await page.styleOf(heading, 'border-bottom-width').should.equal('1px')
    // in --border
    await page
      .styleOf(heading, 'border-bottom-color')
      .should.equal(page.borderColour('[data-parity]'))

    await visit('/parity/typography-table')
    await page.styleOf(page.at('[data-parity] table'), 'border-collapse').should.equal('collapse')
    await page
      .styleOf(page.at('[data-parity] th'), 'border-top-color')
      .should.equal(page.borderColour('[data-parity]'))
    await a11yAudit({ rules: { region: { enabled: false } } })
  })

  test('other examples get no reset: Joinery parts bring their own', async function () {
    await visit('/parity/alert-demo')
    const page = new PageHarness()
    // a bare <p> keeps its margin
    await the(page.bareParagraphMargin('[data-parity]')).should.not.equal('0px')
    await a11yAudit({ rules: { region: { enabled: false } } })
  })

  test("in the guide's frame, the stage names its example", async function () {
    await visit('/components/typography.md')
    const page = new PageHarness()
    await waitUntil(() => page.at('[data-example="typography-list"] ul'))
    const list = page.at('[data-example="typography-list"] ul')
    await page.styleOf(list, 'padding-left').should.equal('0px')
    await page.styleOf(list, 'margin-left').should.equal('24px')
    await page
      .textOf(page.at('[data-example="typography-h1"] h1'))
      .should.equal('Taxing Laughter: The Joke Tax Chronicles')
    // The specimens are real headings, so the h4 follows its section's h2 (see pages-test.ts).
    await a11yAudit({ rules: { 'heading-order': { enabled: false } } })
  })
})
