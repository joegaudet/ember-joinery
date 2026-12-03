import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DropdownMenuHarness, SidebarHarness, the } from '@ember-joinery/test-support'
import SidebarHeader from 'docs-app/examples/sidebar-header'

module('Example | sidebar-header', function (hooks) {
  setupRenderingTest(hooks)

  test("the header's menu button opens a workspace menu as wide as itself", async function (assert) {
    await render(<template><SidebarHeader /></template>)
    const sidebar = new SidebarHarness()
    const workspace = sidebar.find(DropdownMenuHarness)
    const button = sidebar.menuButton('Select Workspace')
    // the menu button is its trigger
    await workspace.read('trigger').should.equal(button.element)
    assert.dom(button.element.closest('[data-slot="sidebar-header"]')).exists()

    await workspace.open()
    await button.read('isExpanded').should.be.true()
    await workspace.read('items').should.eql(['Acme Inc', 'Acme Corp.'])
    // The test container is drawn at half size, and the menu, in the top layer, isn't: its
    // width is the button's box, which anchoring sets as --jn-anchor-width.
    const content = getComputedStyle(workspace.content!)
    const anchorWidth = Number.parseFloat(content.getPropertyValue('--jn-anchor-width'))
    // anchoring measures the button's box
    await the(
      Math.abs(anchorWidth - button.element.getBoundingClientRect().width) < 1,
    ).should.be.true()
    // w-(--radix-popper-anchor-width): as wide as the button, and min-w-32
    await the(Number.parseFloat(content.width)).should.equal(Math.max(anchorWidth, 128))
    await a11yAudit()

    await workspace.close()
    await sidebar.toggle()
    // the trigger in the page closes the sidebar
    await sidebar.read('isOpen').should.be.false()
    await a11yAudit()
  })
})
