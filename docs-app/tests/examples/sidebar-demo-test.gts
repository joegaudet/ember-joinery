import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  DropdownMenuHarness,
  SidebarHarness,
  child,
  type SidebarMenuButtonHarness,
} from '@ember-joinery/test-support'
import SidebarDemo from 'docs-app/examples/sidebar-demo'

/**
 * Upstream draws the avatar's initials `--muted-foreground` on `--muted`, 4.34:1 in the default
 * theme, under the 4.5:1 WCAG AA asks of their 14px text (the Avatar page's Accessibility notes
 * say how an app can darken it). So the audit runs every rule but colour contrast over the
 * whole example, then colour contrast over all of it but the initials.
 */
const ALL_BUT_CONTRAST = { rules: { 'color-contrast': { enabled: false } } }
const BUT_THE_INITIALS = {
  include: [['#ember-testing-container']],
  exclude: [['[data-slot="avatar-fallback"]']],
  runOnly: ['color-contrast'],
}

/** The demo's sidebar, as a page object: its team switcher and its user's menu. */
class AppSidebar extends SidebarHarness {
  @child(DropdownMenuHarness, { index: 0 }) declare teams: DropdownMenuHarness
  @child(DropdownMenuHarness, { index: 4 }) declare account: DropdownMenuHarness

  get playground(): SidebarMenuButtonHarness {
    return this.menuButton('Playground')
  }

  /** The second group: Projects. */
  get projects(): HTMLElement {
    return this.element.querySelectorAll<HTMLElement>('[data-slot="sidebar-group"]')[1]!
  }

  /** The page header in the inset. */
  get pageHeader(): HTMLElement {
    return this.inset!.querySelector('header')!
  }

  /** Ends the animations on the page, so that the sizes are the last ones. */
  finishAnimations(): void {
    for (const animation of document.getAnimations()) animation.finish()
  }
}

module('Example | sidebar-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a sidebar that collapses to icons, with a team switcher, collapsible navigation and a user menu', async function () {
    await render(<template><SidebarDemo /></template>)
    const sidebar = new AppSidebar()
    await sidebar.read('state').should.equal('expanded')
    await sidebar.read('groupLabels').should.eql(['Platform', 'Projects'])
    // Playground starts open
    await sidebar.playground.read('isExpanded').should.be.true()
    await sidebar.read('menuSubButtonLabels').should.eql(['History', 'Starred', 'Settings'])
    await sidebar.menuButton('Models').click()
    await sidebar
      .read('menuSubButtonLabels')
      .should.eql(['History', 'Starred', 'Settings', 'Genesis', 'Explorer', 'Quantum'])
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS)

    await sidebar.teams.open()
    await sidebar.teams.read('side').should.equal('right')
    await sidebar.teams.read('labels').should.eql(['Teams'])
    await sidebar.teams
      .read('items')
      .should.eql(['Acme Inc', 'Acme Corp.', 'Evil Corp.', 'Add team'])
    await sidebar.teams.select('Evil Corp.')
    // it switches teams
    await sidebar.menuButtons[0]!.read('text').should.equal('Evil Corp. Free')

    await sidebar.account.open()
    await sidebar.account.read('align').should.equal('end')
    await sidebar.account
      .read('items')
      .should.eql(['Upgrade to Pro', 'Account', 'Billing', 'Notifications', 'Log out'])
    await sidebar.account.close()
  })

  test('collapsed, it shows its icons, and tooltips name them', async function () {
    await render(<template><SidebarDemo /></template>)
    const sidebar = new AppSidebar()
    await sidebar.toggle()
    // The sidebar and the page header ease to their new sizes: end that, to measure them.
    sidebar.finishAnimations()
    await sidebar.read('state').should.equal('collapsed')
    await sidebar.read('collapsible').should.equal('icon')
    // the projects hide
    await sidebar.styleOf('projects', 'display').should.equal('none')
    // the page header shrinks to h-12
    await sidebar.styleOf('pageHeader', 'height').should.equal('48px')

    await sidebar.playground.hover()
    await sidebar.playground.read('isTooltipShown').should.be.true()
    await sidebar.playground.read('tooltip').should.equal('Playground')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS)
    await sidebar.playground.unhover()

    await sidebar.toggleWithRail()
    // the rail opens it again
    await sidebar.read('state').should.equal('expanded')
  })
})
