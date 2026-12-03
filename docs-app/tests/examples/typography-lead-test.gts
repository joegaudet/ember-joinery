import { module, test } from 'qunit'
import { Harness } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyLead from 'docs-app/examples/typography-lead'

/** The rendered example, with its lead paragraph. */
class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  get lead(): HTMLParagraphElement | null {
    return this.element.querySelector('p')
  }
}

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.
module('Example | typography-lead', function (hooks) {
  setupRenderingTest(hooks)

  test('a large, muted introduction', async function () {
    await render(<template><TypographyLead /></template>)
    const example = new Example()
    await example.textOf('lead').should.include('A modal dialog that interrupts the user')
    // text-xl
    await example.styleOf('lead', 'font-size').should.equal('20px')
    // muted
    const color = await example.styleOf('element', 'color')
    await example.styleOf('lead', 'color').should.not.equal(color)
    await a11yAudit()
  })
})
