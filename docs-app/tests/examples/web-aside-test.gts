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
  the,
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

  test('the desktop layout: a sidebar, a page with a table, and an inspector at the end', async function () {
    await render(<template><WebAside /></template>)
    const app = new Shell()
    await app.frame.read('layout').should.equal('alt')
    await app.frame.read('isFullscreen').should.be.true()
    // the Sidebar is in the sidebar region
    await the(app.frame.sidebar.contains(app.container)).should.be.true()
    // the page header is the bar
    await app.page.read('isHeaderSticky').should.be.true()
    // the sidebar's trigger is in the page header
    await the(app.page.nav.contains(app.trigger)).should.be.true()
    // the inspector's trigger is in the page header
    await the(app.page.actions.contains(app.inspector.trigger)).should.be.true()
    await app.read('mainCount').should.equal(1)
    await app.read('h1Count').should.equal(1)

    await app.read('menuButtonLabels').should.eql(['Orders', 'Suppliers', 'Products', 'Reports'])
    await app.menuButton('Orders').read('isActive').should.be.true()
    await app.menuButton('Orders').attributeOf('element', 'aria-current').should.equal('page')
    await app.page.read('title').should.equal('Orders')
    await app.table.read('columns').should.eql(['Order', 'Supplier', 'Status', 'Placed', 'Total'])
    await app.table.read('rowCount').should.equal(16)

    await app.inspector.read('isCompact').should.be.false()
    await app.inspector.read('isOpen').should.be.true()
    await app.inspector.read('label').should.equal('Order details')
    // the first order, to start
    await app.inspector.read('title').should.equal('PO-3184')
    await app.inspector.textOf('pane').should.include('Marlow Foods')

    await app.order('PO-3181').click()
    // the inspector follows the selection
    await app.inspector.read('title').should.equal('PO-3181')
    await app.inspector.textOf('pane').should.include('Rheinwerk Steel')
    await app.order('PO-3181').attributeOf('element', 'aria-pressed').should.equal('true')

    await app.status.read('value').should.equal('ordered')
    await app.status.select('shipped')
    // the table shows the new status
    await the(app.table.rows[3]![2]).should.equal('Shipped')

    await app.inspector.toggle()
    // the trigger closes the pane
    await app.inspector.read('isOpen').should.be.false()
    await app.order('PO-3179').click()
    // a row opens it again
    await app.inspector.read('isOpen').should.be.true()
    await app.inspector.read('title').should.equal('PO-3179')
    await a11yAudit()

    await app.menuButton('Suppliers').click()
    await app.page.read('title').should.equal('Suppliers')
    await app.page.find(EmptyHarness).read('title').should.equal('No Suppliers yet')
    // the inspector is for the orders only
    await app.inspector.read('pane').should.be.null()
    await a11yAudit()
  })

  test('on a phone: the inspector is a sheet, and the sidebar is a sheet', async function () {
    const page = await phoneFrame('web-aside')
    const app = new Shell({ within: page })
    await waitUntil(() => app.isMobile && app.inspector.isCompact)
    // the inspector is a sheet, closed
    await app.inspector.read('isOpen').should.be.false()
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.inspector.trigger!.getBoundingClientRect().height >= 44)
    // a 44px target
    await the(app.inspector.trigger!.getBoundingClientRect().height >= 44).should.be.true()
    // a 44px target
    await the(app.order('PO-3182').element.getBoundingClientRect().height >= 44).should.be.true()

    await app.order('PO-3182').click()
    await waitUntil(() => app.inspector.isOpen)
    // a row opens the sheet
    await app.inspector.sheet.read('isOpen').should.be.true()
    await app.inspector.read('title').should.equal('PO-3182')
    await app.inspector.sheet.close()
    await app.inspector.read('isOpen').should.be.false()

    await app.inspector.toggle()
    // the trigger opens the sheet too
    await app.inspector.read('isOpen').should.be.true()
    await app.inspector.sheet.close()

    // the app navigation is a sheet, closed
    await app.read('isOpen').should.be.false()
    await app.toggle()
    await app.read('isOpen').should.be.true()
    await app.menuButton('Reports').click()
    await waitUntil(() => !app.isOpen)
    // a link closes the sheet and shows its screen
    await app.page.read('title').should.equal('Reports')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right, and the inspector is on the left', async function () {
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
    // the sidebar starts where the content ends
    await the(nav.left >= content.right - 1).should.be.true()
    // the inspector ends where the content starts
    await the(pane.right <= content.left + 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebAside /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().page.header, '::before')
    // the page header is glass
    await the(bar().backdropFilter.includes('blur')).should.be.true()
    // the sidebar is a material
    await new Shell().frame.classesOf('sidebar').should.include('jn-material')
    // the inspector is a material
    await new Shell().inspector.classesOf('pane').should.include('jn-material')
    await a11yAudit()

    await render(<template><WebAside /></template>)
    // no glass without the attribute
    await the(bar().content).should.equal('none')
    await a11yAudit()
  })
})
