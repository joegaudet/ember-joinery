import { module, test } from 'qunit'
import { Harness } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyP from 'docs-app/examples/typography-p'

/** The rendered example, with its paragraph. */
class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  get paragraph(): HTMLParagraphElement | null {
    return this.element.querySelector('p')
  }
}

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.
module('Example | typography-p', function (hooks) {
  setupRenderingTest(hooks)

  test('a paragraph with a roomy line height', async function () {
    await render(<template><TypographyP /></template>)
    const example = new Example()
    await example.textOf('paragraph').should.include('repealed the joke tax.')
    // leading-7
    await example.styleOf('paragraph', 'line-height').should.equal('28px')
    await a11yAudit()
  })
})
