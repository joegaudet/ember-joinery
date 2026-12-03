import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyList from 'docs-app/examples/typography-list'

/** The rendered example as a whole: the list and its items. */
class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The list. */
  get list(): HTMLElement {
    return this.element.querySelector('ul')!
  }

  /** The first item. */
  get firstItem(): HTMLElement {
    return this.element.querySelector('li')!
  }

  /** The text of each item, in order. */
  get itemTexts(): string[] {
    return [...this.element.querySelectorAll('li')].map(li => li.textContent!.trim())
  }
}

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.
module('Example | typography-list', function (hooks) {
  setupRenderingTest(hooks)

  test('a bulleted list', async function () {
    await render(<template><TypographyList /></template>)
    const example = new Example()
    await example
      .read('itemTexts')
      .should.eql([
        '1st level of puns: 5 gold coins',
        '2nd level of jokes: 10 gold coins',
        '3rd level of one-liners : 20 gold coins',
      ])
    // list-disc
    await example.styleOf('list', 'list-style-type').should.equal('disc')
    // ml-6
    await example.styleOf('list', 'margin-left').should.equal('24px')
    // [&>li]:mt-2
    await example.styleOf('firstItem', 'margin-top').should.equal('8px')
    await a11yAudit()
  })
})
