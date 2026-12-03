import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CollapsibleHarness } from '@ember-joinery/test-support'
import AsPart from 'docs-app/examples/as-part'

/** The example's collapsible. Both elements are its `trigger` part, so it finds both. */
class AsPartCollapsible extends CollapsibleHarness {
  /** The part's own button: the first trigger. */
  get button(): HTMLElement {
    return this.parts('trigger')[0]!
  }

  /** The link: the second trigger, from the `part` modifier. */
  get link(): HTMLElement {
    return this.parts('trigger')[1]!
  }

  async pressButton(): Promise<void> {
    await click(this.button)
  }

  async pressLink(): Promise<void> {
    await click(this.link)
  }
}

module('Example | as-part', function (hooks) {
  setupRenderingTest(hooks)

  test('the part component and the part modifier are both the trigger', async function () {
    await render(<template><AsPart /></template>)
    const collapsible = new AsPartCollapsible()

    await collapsible.tagNameOf('button').should.equal('button')
    await collapsible.attributeOf('button', 'aria-expanded').should.equal('false')
    await collapsible.tagNameOf('link').should.equal('a')
    // the link is the same part
    await collapsible.attributeOf('link', 'aria-expanded').should.equal('false')
    await collapsible.read('isShown').should.be.false()

    await collapsible.pressLink()
    // the link opened it
    await collapsible.read('isOpen').should.be.true()
    await collapsible.read('isShown').should.be.true()
    await collapsible.attributeOf('link', 'aria-expanded').should.equal('true')
    await collapsible.attributeOf('link', 'data-state').should.equal('open')

    await collapsible.pressButton()
    // and the button closed it
    await collapsible.read('isOpen').should.be.false()
    await collapsible.read('isShown').should.be.false()
    await a11yAudit()
  })
})
