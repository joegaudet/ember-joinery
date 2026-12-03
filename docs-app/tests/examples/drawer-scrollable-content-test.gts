import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, DrawerHarness, tab, the } from '@ember-joinery/test-support'
import DrawerScrollableContent from 'docs-app/examples/drawer-scrollable-content'

module('Example | drawer-scrollable-content', function (hooks) {
  setupRenderingTest(hooks)

  test('a drawer from the right whose text scrolls between its header and footer', async function (assert) {
    await render(<template><DrawerScrollableContent /></template>)
    const drawer = new DrawerHarness()
    await drawer.textOf('trigger').should.equal('Scrollable Content')
    await drawer.open()
    await drawer.read('direction').should.equal('right')
    await drawer.read('label').should.equal('Move Goal')
    await drawer.read('descriptionText').should.equal('Set your daily activity goal.')
    drawer.finishAnimations()

    const content = drawer.content!
    const scroller = content.querySelector<HTMLElement>('.overflow-y-auto')!
    await the(scroller.querySelectorAll('p')).should.have.length(10)
    // the text scrolls
    await the(scroller.scrollHeight > scroller.clientHeight).should.be.true()
    const footer = content.querySelector('[data-slot="drawer-footer"]')!
    // the footer stays at the bottom
    await the(Math.round(footer.getBoundingClientRect().bottom)).should.equal(
      Math.round(content.getBoundingClientRect().bottom),
    )
    assert.dom(content).isFocused('focus is on the drawer')
    await tab()
    assert.dom(scroller).isFocused('then the text, which a keyboard can scroll')
    await a11yAudit()

    await drawer
      .findAll(ButtonHarness)
      .find(button => button.text === 'Cancel')!
      .click()
    // Cancel closes it
    await drawer.read('isOpen').should.be.false()
    await drawer.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })
})
