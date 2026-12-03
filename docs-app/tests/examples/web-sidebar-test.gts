import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  BreadcrumbHarness,
  ButtonHarness,
  CardHarness,
  CommandDialogHarness,
  DropdownMenuHarness,
  EmptyHarness,
  PageHarness,
  SidebarHarness,
  TableHarness,
  child,
  the,
} from '@ember-joinery/test-support'
import WebSidebar from 'docs-app/examples/web-sidebar'
import { Example } from 'docs-app/components/example'

/** Renders the example in its 375px frame, and gives the body of the frame's document. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  await click('[data-test-example-width="375"]')
  const frame = () => find('iframe[width="375"]') as HTMLIFrameElement | null
  await waitUntil(() => frame()?.contentDocument?.querySelector('[data-jn-page-title]'))
  return frame()!.contentDocument!.body
}

/** The shell, as a page object: the sidebar's provider is its root, and the frame is in it. */
class Shell extends SidebarHarness {
  @child(AppShellHarness) declare frame: AppShellHarness
  @child(PageHarness) declare page: PageHarness
  @child(BreadcrumbHarness) declare breadcrumb: BreadcrumbHarness
  @child(CommandDialogHarness) declare search: CommandDialogHarness

  /** The cards of the page. */
  get cards(): CardHarness[] {
    return this.page.findAll(CardHarness)
  }

  /** The number of `<main>` and of `<h1>` elements in the shell. */
  count(tag: 'main' | 'h1'): number {
    return this.element.querySelectorAll(tag).length
  }

  /** A button of the header, by the start of its accessible name. */
  headerButton(label: string): ButtonHarness {
    const buttons = this.frame.findAll(ButtonHarness)
    return buttons.find(
      button => this.frame.header.contains(button.element) && button.label.startsWith(label),
    )!
  }

  /** The workspace switcher, in the sidebar's header. */
  get workspace(): DropdownMenuHarness {
    return this.findAll(DropdownMenuHarness)[0]!
  }

  /** The user menu, in the sidebar's footer. */
  get user(): DropdownMenuHarness {
    return this.findAll(DropdownMenuHarness)[1]!
  }
}

module('Example | web-sidebar', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a full-height sidebar, a header, and a page that follows the navigation', async function () {
    await render(<template><WebSidebar /></template>)
    const app = new Shell()
    await app.frame.read('layout').should.equal('alt')
    await app.frame.read('isFullscreen').should.be.true()
    // the Sidebar is in the sidebar region
    await the(app.frame.sidebar.contains(app.container)).should.be.true()
    // the trigger is in the header
    await the(app.frame.header.contains(app.trigger)).should.be.true()
    await app.read('count', 'main').should.equal(1)
    await app.read('count', 'h1').should.equal(1)

    await app.read('groupLabels').should.eql(['Operations', 'Account'])
    await the(app.menuButtonLabels.slice(1, -1)).should.eql([
      'Overview',
      'Shipments',
      'Customers',
      'Reports',
      'Settings',
      'Help',
    ])
    await app.read('menuSubButtonLabels').should.eql(['Delivery times', 'Carrier costs'])
    // it has a rail
    await the(Boolean(app.rail)).should.be.true()
    await app.menuButton('Overview').read('isActive').should.be.true()
    await app.menuButton('Overview').attributeOf('element', 'aria-current').should.equal('page')
    await app.page.read('title').should.equal('Overview')
    await app.breadcrumb.read('current').should.equal('Overview')
    await the(app.cards.map(card => card.description)).should.eql([
      'In transit',
      'Delivered today',
      'Delayed',
      'On-time rate',
    ])

    await app.menuButton('Shipments').click()
    await app.page.read('title').should.equal('Shipments')
    await app.menuButton('Overview').read('isActive').should.be.false()
    await app.menuButton('Shipments').read('isActive').should.be.true()
    const table = app.page.find(TableHarness)
    await table
      .read('columns')
      .should.eql(['Shipment', 'Customer', 'Destination', 'Carrier', 'Status', 'ETA'])
    await table.read('rowCount').should.equal(14)

    await app.menuButton('Customers').click()
    await app.page.find(EmptyHarness).read('title').should.equal('No customers yet')
    await app.menuSubButton('Carrier costs').click()
    await app.page.read('title').should.equal('Carrier costs')
    await app.menuSubButton('Carrier costs').read('isActive').should.be.true()

    await app.toggle()
    await app.read('state').should.equal('collapsed')
    // down to its icons
    await app.read('collapsible').should.equal('icon')
    await a11yAudit()
  })

  test('the menus and the search: a workspace switcher, a user menu, and ⌘K', async function () {
    await render(<template><WebSidebar /></template>)
    const app = new Shell()
    await app.workspace.open()
    await app.workspace
      .read('items')
      .should.eql(['Portside Logistics', 'Coastal Imports', 'Portside Labs'])
    await app.workspace.select('Coastal Imports')
    await the(app.menuButtons[0]!.text.startsWith('Coastal Imports')).should.be.true()

    await app.user.open()
    await app.user.read('items').should.eql(['Account', 'Billing', 'Notifications', 'Log out'])
    await app.user.close()

    await app.search.read('isOpen').should.be.false()
    await app.search.pressHotkey('mod+k')
    await app.search.read('isOpen').should.be.true()
    await app.search.command.read('hasItem', 'Shipments').should.be.true()
    await a11yAudit()
    await app.search.command.choose('Shipments')
    await app.search.read('isOpen').should.be.false()
    await app.page.read('title').should.equal('Shipments')

    await app.headerButton('Search').click()
    // the search button opens it too
    await app.search.read('isOpen').should.be.true()
    await app.search.pressEscape()
    await app.headerButton('Notifications').locate().should.not.be.absent()
    await a11yAudit()
  })

  test('on a phone: the sidebar is a sheet, opened from the header', async function () {
    const app = new Shell({ within: await phoneFrame('web-sidebar') })
    await waitUntil(() => app.isMobile)
    // a sheet, closed
    await app.read('isOpen').should.be.false()
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.trigger.getBoundingClientRect().height >= 44)
    // a touch target of 44px
    await the(app.trigger.getBoundingClientRect().height >= 44).should.be.true()

    await app.toggle()
    await app.sheet.read('isOpen').should.be.true()
    await app.menuButton('Shipments').click()
    await waitUntil(() => !app.isOpen)
    // a link closes the sheet and shows its screen
    await app.page.read('title').should.equal('Shipments')

    await app.toggle()
    await app.sheet.read('isOpen').should.be.true()
    await app.sheet.close()
    await app.read('isOpen').should.be.false()
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right of the content', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebSidebar /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    await waitUntil(() => app.side === 'right')
    const nav = app.container!.getBoundingClientRect()
    const content = app.page.element.getBoundingClientRect()
    // the sidebar starts where the content ends
    await the(nav.left >= content.right - 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebSidebar /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().frame.header, '::before')
    // the header blurs what scrolls under it
    await the(bar().backdropFilter.includes('blur')).should.be.true()
    // the sidebar is a material
    await new Shell().frame.classesOf('sidebar').should.include('jn-material')
    await a11yAudit()

    await render(<template><WebSidebar /></template>)
    // no glass without the attribute
    await the(bar().content).should.equal('none')
    await a11yAudit()
  })
})
