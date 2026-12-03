import { module, test } from 'qunit'
import { Harness } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyDemo from 'docs-app/examples/typography-demo'

/** The rendered example: the story, with the elements the test reads. */
class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** Each heading, as its tag name and its text, in order. */
  get outline(): string[] {
    return [...this.element.querySelectorAll('h1, h2, h3')].map(
      heading => `${heading.tagName} ${heading.textContent!.trim()}`,
    )
  }

  get lead(): HTMLParagraphElement | null {
    return this.element.querySelectorAll('p')[0] ?? null
  }

  get plan(): HTMLParagraphElement | null {
    return this.element.querySelectorAll('p')[1] ?? null
  }

  get link(): HTMLAnchorElement | null {
    return this.element.querySelector('a')
  }

  get quote(): HTMLQuoteElement | null {
    return this.element.querySelector('blockquote')
  }

  get firstH2(): HTMLHeadingElement | null {
    return this.element.querySelector('h2')
  }

  get listItems(): HTMLLIElement[] {
    return [...this.element.querySelectorAll('ul li')] as HTMLLIElement[]
  }

  get tableRows(): HTMLTableRowElement[] {
    return [...this.element.querySelectorAll('tbody tr')] as HTMLTableRowElement[]
  }
}

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.
module('Example | typography-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('the story, with every style on the page', async function () {
    await render(<template><TypographyDemo /></template>)
    const example = new Example()
    // one outline, in order
    await example
      .read('outline')
      .should.eql([
        'H1 Taxing Laughter: The Joke Tax Chronicles',
        "H2 The King's Plan",
        'H3 The Joke Tax',
        "H3 Jokester's Revolt",
        "H3 The People's Rebellion",
      ])
    // the lead is text-xl
    await example.styleOf('lead', 'font-size').should.equal('20px')
    // mt-6 after the title
    await example.styleOf('lead', 'margin-top').should.equal('24px')

    // The link's text runs into the colon after it, with no space inside the link.
    await example
      .textOf('plan')
      .should.equal(
        'The king thought long and hard, and finally came up with a brilliant plan: he would tax the jokes in the kingdom.',
      )
    await example.textOf('link').should.equal('a brilliant plan')
    await example.styleOf('link', 'text-decoration-line').should.equal('underline')
    // font-medium
    await example.styleOf('link', 'font-weight').should.equal('500')

    await example.styleOf('quote', 'font-style').should.equal('italic')
    await example.read('listItems').should.have.length(3)
    await example.read('tableRows').should.have.length(3)
    await example.styleOf('firstH2', 'border-bottom-width').should.equal('1px')
    await a11yAudit()
  })
})
