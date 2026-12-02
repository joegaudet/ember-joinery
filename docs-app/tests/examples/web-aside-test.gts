import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  EmptyHarness,
  InspectorHarness,
  PageHarness,
  SelectHarness,
  SidebarHarness,
  TableHarness,
  child,
} from '@ember-joinery/test-support'
import WebAside from 'docs-app/examples/web-aside'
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
  await waitUntil(() => body()?.querySelector('[data-jn-inspector]'))
  return body()!
}

/** The shell, as a page object: the sidebar's provider is its root, and the frame is in it. */
class Shell extends SidebarHarness {
  @child(AppShellHarness) declare frame: AppShellHarness
  @child(InspectorHarness, 'order') declare inspector: InspectorHarness
  @child(PageHarness) declare page: PageHarness
  @child(TableHarness) declare table: TableHarness
  @child(SelectHarness, 'status') declare status: SelectHarness

  /** The number of `<main>` landmarks in the shell. */
  get mainCount(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `<h1>` headings in the shell. */
  get h1Count(): number {
    return this.element.querySelectorAll('h1').length
  }

  /** The button of a row, by the id of its order. */
  order(id: string): ButtonHarness {
    return this.page.findAll(ButtonHarness).find(button => button.text === id)!
  }
}

module('Example | web-aside', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a sidebar, a page with a table, and an inspector at the end', async function (assert) {
    await render(<template><WebAside /></template>)
    const app = new Shell()
    assert.strictEqual(app.frame.layout, 'alt')
    assert.true(app.frame.isFullscreen)
    assert.true(app.frame.sidebar.contains(app.container), 'the Sidebar is in the sidebar region')
    assert.true(app.page.isHeaderSticky, 'the page header is the bar')
    assert.true(app.page.nav.contains(app.trigger), "the sidebar's trigger is in the page header")
    assert.true(
      app.page.actions.contains(app.inspector.trigger),
      "the inspector's trigger is in the page header",
    )
    assert.strictEqual(app.mainCount, 1)
    assert.strictEqual(app.h1Count, 1)

    assert.deepEqual(app.menuButtonLabels, ['Orders', 'Suppliers', 'Products', 'Reports'])
    assert.true(app.menuButton('Orders').isActive)
    assert.dom(app.menuButton('Orders').element).hasAttribute('aria-current', 'page')
    assert.strictEqual(app.page.title, 'Orders')
    assert.deepEqual(app.table.columns, ['Order', 'Supplier', 'Status', 'Placed', 'Total'])
    assert.strictEqual(app.table.rowCount, 16)

    assert.false(app.inspector.isCompact)
    assert.true(app.inspector.isOpen)
    assert.strictEqual(app.inspector.label, 'Order details')
    assert.strictEqual(app.inspector.title, 'PO-3184', 'the first order, to start')
    assert.dom(app.inspector.pane).includesText('Marlow Foods')

    await app.order('PO-3181').click()
    assert.strictEqual(app.inspector.title, 'PO-3181', 'the inspector follows the selection')
    assert.dom(app.inspector.pane).includesText('Rheinwerk Steel')
    assert.dom(app.order('PO-3181').element).hasAttribute('aria-pressed', 'true')

    assert.strictEqual(app.status.value, 'ordered')
    await app.status.select('shipped')
    assert.strictEqual(app.table.rows[3]![2], 'Shipped', 'the table shows the new status')

    await app.inspector.toggle()
    assert.false(app.inspector.isOpen, 'the trigger closes the pane')
    await app.order('PO-3179').click()
    assert.true(app.inspector.isOpen, 'a row opens it again')
    assert.strictEqual(app.inspector.title, 'PO-3179')
    await a11yAudit()

    await app.menuButton('Suppliers').click()
    assert.strictEqual(app.page.title, 'Suppliers')
    assert.strictEqual(app.page.find(EmptyHarness).title, 'No Suppliers yet')
    assert.strictEqual(app.inspector.pane, null, 'the inspector is for the orders only')
    await a11yAudit()
  })

  test('on a phone: the inspector is a sheet, and the sidebar is a sheet', async function (assert) {
    const page = await phoneFrame('web-aside')
    const app = new Shell({ within: page })
    await waitUntil(() => app.isMobile && app.inspector.isCompact)
    assert.false(app.inspector.isOpen, 'the inspector is a sheet, closed')
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.inspector.trigger!.getBoundingClientRect().height >= 44)
    assert.ok(app.inspector.trigger!.getBoundingClientRect().height >= 44, 'a 44px target')
    assert.ok(app.order('PO-3182').element.getBoundingClientRect().height >= 44, 'a 44px target')

    await app.order('PO-3182').click()
    await waitUntil(() => app.inspector.isOpen)
    assert.true(app.inspector.sheet.isOpen, 'a row opens the sheet')
    assert.strictEqual(app.inspector.title, 'PO-3182')
    await app.inspector.sheet.close()
    assert.false(app.inspector.isOpen)

    await app.inspector.toggle()
    assert.true(app.inspector.isOpen, 'the trigger opens the sheet too')
    await app.inspector.sheet.close()

    assert.false(app.isOpen, 'the app navigation is a sheet, closed')
    await app.toggle()
    assert.true(app.isOpen)
    await app.menuButton('Reports').click()
    await waitUntil(() => !app.isOpen)
    assert.strictEqual(app.page.title, 'Reports', 'a link closes the sheet and shows its screen')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right, and the inspector is on the left', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebAside /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    await waitUntil(() => app.side === 'right')
    const nav = app.container!.getBoundingClientRect()
    const content = app.inspector.content.getBoundingClientRect()
    const pane = app.inspector.pane!.getBoundingClientRect()
    assert.ok(nav.left >= content.right - 1, 'the sidebar starts where the content ends')
    assert.ok(pane.right <= content.left + 1, 'the inspector ends where the content starts')
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><WebAside /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().page.header, '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the page header is glass')
    assert.dom(new Shell().frame.sidebar).hasClass('jn-material', 'the sidebar is a material')
    assert.dom(new Shell().inspector.pane).hasClass('jn-material', 'the inspector is a material')
    await a11yAudit()

    await render(<template><WebAside /></template>)
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    await a11yAudit()
  })
})
