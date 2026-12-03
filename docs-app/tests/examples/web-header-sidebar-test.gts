import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  DropdownMenuHarness,
  EmptyHarness,
  InputHarness,
  PageHarness,
  SidebarHarness,
  TableHarness,
  child,
} from '@ember-joinery/test-support'
import WebHeaderSidebar from 'docs-app/examples/web-header-sidebar'
import { Example } from 'docs-app/components/example'

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  await click('[data-test-example-width="375"]')
  const body = () =>
    (find('iframe[width="375"]') as HTMLIFrameElement | null)?.contentDocument?.body
  await waitUntil(() => body()?.querySelector('[data-jn-page-title]'))
  return body()!
}

/** The shell, as a page object: the sidebar's provider is its root, and the frame is in it. */
class Shell extends SidebarHarness {
  @child(AppShellHarness) declare frame: AppShellHarness
  @child(PageHarness) declare page: PageHarness
  @child(InputHarness, 'search') declare search: InputHarness
  @child(DropdownMenuHarness) declare user: DropdownMenuHarness

  /** The number of `<main>` landmarks in the shell. */
  get mainCount(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `<h1>` headings in the shell. */
  get h1Count(): number {
    return this.element.querySelectorAll('h1').length
  }

  /** The button of an invoice in the table, by its id. */
  invoice(id: string): ButtonHarness {
    return this.page.findAll(ButtonHarness).find(button => button.text === id)!
  }

  /** The button that shows the search field on a phone ("Search", then "Close search"). */
  get searchToggle(): ButtonHarness {
    return this.frame
      .findAll(ButtonHarness)
      .find(button => ['Search', 'Close search'].includes(button.label))!
  }
}

module('Example | web-header-sidebar', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: the header over the sidebar, the content and an aside', async function (assert) {
    await render(<template><WebHeaderSidebar /></template>)
    const app = new Shell()
    assert.strictEqual(app.frame.layout, 'default')
    assert.true(app.frame.header.contains(app.trigger), 'the trigger is in the header')
    assert.dom(app.frame.header).includesText('Ledgerline')
    assert.strictEqual(app.search.label, 'Search')
    assert.true(app.frame.header.contains(app.user.trigger), 'the user menu is in the header')
    assert.strictEqual(
      getComputedStyle(app.container!).top,
      getComputedStyle(app.frame.header).height,
      'the sidebar starts below the header',
    )
    assert.strictEqual(app.mainCount, 1)
    assert.strictEqual(app.h1Count, 1)

    assert.deepEqual(app.groupLabels, ['Billing', 'Workspace'])
    assert.deepEqual(app.menuButtonLabels, ['Invoices', 'Customers', 'Payouts', 'Team', 'Settings'])
    assert.true(app.menuButton('Invoices').isActive)
    assert.dom(app.menuButton('Invoices').element).hasAttribute('aria-current', 'page')
    assert.strictEqual(app.page.title, 'Invoices')
    assert.strictEqual(app.page.find(TableHarness).rowCount, 16)

    assert.true(app.frame.has('aside'))
    assert.dom(app.frame.aside).hasAttribute('aria-label', 'Invoice details')
    assert.dom(app.frame.aside).includesText('INV-2041', 'the first invoice, to start')
    await app.invoice('INV-2038').click()
    assert.dom(app.frame.aside).includesText('INV-2038', 'the aside follows the selection')
    assert.dom(app.invoice('INV-2038').element).hasAttribute('aria-pressed', 'true')

    await app.search.fillIn('quill')
    assert.strictEqual(app.page.find(TableHarness).rowCount, 2, 'the search filters the invoices')
    await app.search.clear()

    await app.user.open()
    assert.deepEqual(app.user.items, ['Profile', 'Billing', 'Log out'])
    await app.user.close()

    await app.menuButton('Customers').click()
    assert.strictEqual(app.page.title, 'Customers')
    assert.strictEqual(app.page.find(EmptyHarness).title, 'No customers yet')
    assert.false(app.frame.has('aside'), 'the aside is the invoices screen only')

    await app.toggle()
    assert.strictEqual(app.state, 'collapsed')
    assert.strictEqual(app.collapsible, 'offcanvas', 'it slides off the screen')
    await a11yAudit()
  })

  test('on a phone: the sidebar is a sheet, and a button stands in for the search field', async function (assert) {
    const page = await phoneFrame('web-header-sidebar')
    const app = new Shell({ within: page })
    await waitUntil(() => app.isMobile)
    assert.false(app.isOpen, 'a sheet, closed')
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.trigger.getBoundingClientRect().height >= 44)
    assert.ok(app.trigger.getBoundingClientRect().height >= 44, 'a touch target of 44px')

    await app.toggle()
    assert.true(app.sheet.isOpen)
    await app.menuButton('Payouts').click()
    await waitUntil(() => !app.isOpen)
    assert.strictEqual(app.page.title, 'Payouts', 'a link closes the sheet and shows its screen')
    await app.toggle()
    await app.sheet.close()
    assert.false(app.isOpen)

    const view = page.ownerDocument.defaultView!
    assert.strictEqual(view.getComputedStyle(app.search.element).display, 'none')
    const button = app.searchToggle
    assert.true(app.frame.header.contains(button.element), 'the button is in the header')
    assert.dom(button.element).hasAttribute('aria-expanded', 'false')
    await button.click()
    assert.notStrictEqual(view.getComputedStyle(app.search.element).display, 'none')
    assert.dom(button.element).hasAttribute('aria-expanded', 'true')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right of the content', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebHeaderSidebar /></DirectionProvider>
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
        <div data-jn-material="glass"><WebHeaderSidebar /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().frame.header, '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the header blurs what scrolls under it')
    assert.dom(new Shell().frame.sidebar).hasClass('jn-material', 'the sidebar is a material')
    assert.dom(new Shell().frame.aside).hasClass('jn-material', 'the aside is a material')
    await a11yAudit()

    await render(<template><WebHeaderSidebar /></template>)
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    await a11yAudit()
  })
})
