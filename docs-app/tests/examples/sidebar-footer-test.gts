import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DropdownMenuHarness, SidebarHarness, the } from '@ember-joinery/test-support'
import SidebarFooter from 'docs-app/examples/sidebar-footer'

/** The sidebar, with the footer that holds the account button. */
class AccountSidebar extends SidebarHarness {
  get footer(): HTMLElement | null {
    return this.menuButton('Username').element.closest('[data-slot="sidebar-footer"]')
  }

  get inner(): HTMLElement | null {
    return this.footer?.closest('[data-slot="sidebar-inner"]') ?? null
  }
}

module('Example | sidebar-footer', function (hooks) {
  setupRenderingTest(hooks)

  test("the footer's menu button opens the account menu above it", async function () {
    await render(<template><SidebarFooter /></template>)
    const sidebar = new AccountSidebar()
    const account = sidebar.find(DropdownMenuHarness)
    await sidebar.locate('footer').should.not.be.absent()
    const footer = await sidebar.boxOf('footer')
    const inner = await sidebar.boxOf('inner')
    // the footer sits at the bottom of the sidebar
    await the(Math.round(footer.bottom)).should.equal(Math.round(inner.bottom))

    await account.open()
    await account.read('side').should.equal('top')
    await account.read('items').should.eql(['Account', 'Billing', 'Sign out'])
    await a11yAudit()
  })
})
