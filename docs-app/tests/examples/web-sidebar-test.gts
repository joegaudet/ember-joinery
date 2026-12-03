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

  test('the desktop layout: a full-height sidebar, a header, and a page that follows the navigation', async function (assert) {
    await render(<template><WebSidebar /></template>)
    const app = new Shell()
    assert.strictEqual(app.frame.layout, 'alt')
    assert.true(app.frame.isFullscreen)
    assert.true(app.frame.sidebar.contains(app.container), 'the Sidebar is in the sidebar region')
    assert.true(app.frame.header.contains(app.trigger), 'the trigger is in the header')
    assert.strictEqual(app.count('main'), 1)
    assert.strictEqual(app.count('h1'), 1)

    assert.deepEqual(app.groupLabels, ['Operations', 'Account'])
    assert.deepEqual(app.menuButtonLabels.slice(1, -1), [
      'Overview',
      'Shipments',
      'Customers',
      'Reports',
      'Settings',
      'Help',
    ])
    assert.deepEqual(app.menuSubButtonLabels, ['Delivery times', 'Carrier costs'])
    assert.ok(app.rail, 'it has a rail')
    assert.true(app.menuButton('Overview').isActive)
    assert.dom(app.menuButton('Overview').element).hasAttribute('aria-current', 'page')
    assert.strictEqual(app.page.title, 'Overview')
    assert.strictEqual(app.breadcrumb.current, 'Overview')
    assert.deepEqual(
      app.cards.map(card => card.description),
      ['In transit', 'Delivered today', 'Delayed', 'On-time rate'],
    )

    await app.menuButton('Shipments').click()
    assert.strictEqual(app.page.title, 'Shipments')
    assert.false(app.menuButton('Overview').isActive)
    assert.true(app.menuButton('Shipments').isActive)
    const table = app.page.find(TableHarness)
    assert.deepEqual(table.columns, [
      'Shipment',
      'Customer',
      'Destination',
      'Carrier',
      'Status',
      'ETA',
    ])
    assert.strictEqual(table.rowCount, 14)

    await app.menuButton('Customers').click()
    assert.strictEqual(app.page.find(EmptyHarness).title, 'No customers yet')
    await app.menuSubButton('Carrier costs').click()
    assert.strictEqual(app.page.title, 'Carrier costs')
    assert.true(app.menuSubButton('Carrier costs').isActive)

    await app.toggle()
    assert.strictEqual(app.state, 'collapsed')
    assert.strictEqual(app.collapsible, 'icon', 'down to its icons')
    await a11yAudit()
  })

  test('the menus and the search: a workspace switcher, a user menu, and ⌘K', async function (assert) {
    await render(<template><WebSidebar /></template>)
    const app = new Shell()
    await app.workspace.open()
    assert.deepEqual(app.workspace.items, [
      'Portside Logistics',
      'Coastal Imports',
      'Portside Labs',
    ])
    await app.workspace.select('Coastal Imports')
    assert.true(app.menuButtons[0]!.text.startsWith('Coastal Imports'))

    await app.user.open()
    assert.deepEqual(app.user.items, ['Account', 'Billing', 'Notifications', 'Log out'])
    await app.user.close()

    assert.false(app.search.isOpen)
    await app.search.pressHotkey('mod+k')
    assert.true(app.search.isOpen)
    assert.true(app.search.command.hasItem('Shipments'))
    await a11yAudit()
    await app.search.command.choose('Shipments')
    assert.false(app.search.isOpen)
    assert.strictEqual(app.page.title, 'Shipments')

    await app.headerButton('Search').click()
    assert.true(app.search.isOpen, 'the search button opens it too')
    await app.search.pressEscape()
    assert.dom(app.headerButton('Notifications').element).exists()
    await a11yAudit()
  })

  test('on a phone: the sidebar is a sheet, opened from the header', async function (assert) {
    const app = new Shell({ within: await phoneFrame('web-sidebar') })
    await waitUntil(() => app.isMobile)
    assert.false(app.isOpen, 'a sheet, closed')
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.trigger.getBoundingClientRect().height >= 44)
    assert.ok(app.trigger.getBoundingClientRect().height >= 44, 'a touch target of 44px')

    await app.toggle()
    assert.true(app.sheet.isOpen)
    await app.menuButton('Shipments').click()
    await waitUntil(() => !app.isOpen)
    assert.strictEqual(app.page.title, 'Shipments', 'a link closes the sheet and shows its screen')

    await app.toggle()
    assert.true(app.sheet.isOpen)
    await app.sheet.close()
    assert.false(app.isOpen)
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right of the content', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebSidebar /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    await waitUntil(() => app.side === 'right')
    const nav = app.container!.getBoundingClientRect()
    const content = app.page.element.getBoundingClientRect()
    assert.ok(nav.left >= content.right - 1, 'the sidebar starts where the content ends')
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><WebSidebar /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().frame.header, '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the header blurs what scrolls under it')
    assert.dom(new Shell().frame.sidebar).hasClass('jn-material', 'the sidebar is a material')
    await a11yAudit()

    await render(<template><WebSidebar /></template>)
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    await a11yAudit()
  })
})
