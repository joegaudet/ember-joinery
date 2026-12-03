import { module, test } from 'qunit'
import { Harness } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyMuted from 'docs-app/examples/typography-muted'

/** The test's root element. */
class Page extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  get paragraph(): HTMLElement {
    return this.element.querySelector('p')!
  }
}

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.
module('Example | typography-muted', function (hooks) {
  setupRenderingTest(hooks)

  test('small, muted text', async function () {
    await render(<template><TypographyMuted /></template>)
    const page = new Page()
    await page.textOf('paragraph').should.equal('Enter your email address.')
    // text-sm
    await page.styleOf('paragraph', 'font-size').should.equal('14px')
    // muted
    await page
      .styleOf('paragraph', 'color')
      .should.not.equal(await page.styleOf('element', 'color'))
    await a11yAudit()
  })
})
