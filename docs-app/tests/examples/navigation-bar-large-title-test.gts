import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, Harness, NavigationBarHarness } from '@ember-joinery/test-support'
import NavigationBarLargeTitle from 'docs-app/examples/navigation-bar-large-title'

/** The test's root element. */
class Page extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The contacts in the list under the bar. The list is beside the bar, not in it. */
  get contacts(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('li')]
  }
}

module('Example | navigation-bar-large-title', function (hooks) {
  setupRenderingTest(hooks)

  test('a large title over a list, with one heading', async function () {
    await render(<template><NavigationBarLargeTitle /></template>)
    const bar = new NavigationBarHarness()

    await bar.read('hasLargeTitle').should.be.true()
    await bar.read('title').should.equal('Contacts')
    await bar.read('largeTitle').should.equal('Contacts')
    // the title in the bar is the heading
    await bar.tagNameOf('titleElement').should.equal('h1')
    // the copy is hidden
    await bar.attributeOf('largeTitleElement', 'aria-hidden').should.equal('true')
    await bar.find(ButtonHarness).read('label').should.equal('Add contact')
    await new Page().read('contacts').should.have.length(17)
    await a11yAudit()
  })
})
