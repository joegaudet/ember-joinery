import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  EmptyHarness,
  InputHarness,
  PageHarness,
  SidebarHarness,
  SplitViewHarness,
  child,
} from '@ember-joinery/test-support'
import WebListDetail from 'docs-app/examples/web-list-detail'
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
  await waitUntil(() => body()?.querySelector('[data-jn-split-view]'))
  return body()!
}

/** The shell, as a page object: the sidebar's provider is its root, and the frame is in it. */
class Shell extends SidebarHarness {
  @child(AppShellHarness) declare frame: AppShellHarness
  @child(SplitViewHarness, 'contacts') declare split: SplitViewHarness
  @child(PageHarness) declare page: PageHarness
  @child(InputHarness, 'search') declare search: InputHarness

  /** The title of the screen: the shell's one `<h1>`. */
  get title(): string {
    return this.frame.header.querySelector('h1')!.textContent!.trim()
  }

  /** The links of the list column, one for each contact. */
  get rows(): HTMLElement[] {
    return [...this.split.sidebar.querySelectorAll<HTMLElement>('ul a')]
  }

  /** The name of each contact in the list. */
  get rowNames(): string[] {
    return this.rows.map(row => row.querySelector('[data-name]')!.textContent!.trim())
  }

  row(contact: string): HTMLElement {
    return this.rows[this.rowNames.indexOf(contact)]!
  }

  /** The number of `<main>` landmarks in the shell. */
  get mainCount(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `<h1>` headings in the shell. */
  get h1Count(): number {
    return this.element.querySelectorAll('h1').length
  }
}

module('Example | web-list-detail', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a sidebar, a list of contacts and the detail of one', async function (assert) {
    await render(<template><WebListDetail /></template>)
    const app = new Shell()
    assert.strictEqual(app.frame.layout, 'alt')
    assert.true(app.frame.isFullscreen)
    assert.true(app.frame.sidebar.contains(app.container), 'the Sidebar is in the sidebar region')
    assert.true(app.frame.header.contains(app.trigger), 'the trigger is in the header')
    assert.strictEqual(app.mainCount, 1)
    assert.strictEqual(app.h1Count, 1)
    assert.strictEqual(app.title, 'Contacts')

    assert.deepEqual(app.menuButtonLabels, ['Contacts', 'Companies', 'Deals', 'Tasks'])
    assert.true(app.menuButton('Contacts').isActive)
    assert.dom(app.menuButton('Contacts').element).hasAttribute('aria-current', 'page')

    assert.false(app.split.isCompact)
    assert.deepEqual(app.split.columnNames, ['sidebar', 'detail'])
    assert.strictEqual(app.rows.length, 16)
    assert.dom(app.row('Adele Fontaine')).hasAttribute('aria-current', 'page')
    assert.strictEqual(app.page.title, 'Adele Fontaine', 'the first contact, to start')

    await click(app.row('Dmitri Volkov'))
    assert.strictEqual(app.page.title, 'Dmitri Volkov', 'the detail follows the list')
    assert.strictEqual(app.page.description, 'IT Director, Baltic Freight')
    assert.dom(app.row('Dmitri Volkov')).hasAttribute('aria-current', 'page')
    assert.dom(app.row('Adele Fontaine')).doesNotHaveAttribute('aria-current')

    await app.search.fillIn('baltic')
    assert.deepEqual(app.rowNames, ['Dmitri Volkov', 'Katya Sorokina'], 'the search filters')
    await app.search.clear()

    const before = app.split.widthOf('sidebar')
    await app.split.pressSeparator(0, 'ArrowRight')
    assert.ok(app.split.widthOf('sidebar') > before, 'the arrow keys move the divider')

    await app.split.toggleSidebar()
    assert.deepEqual(app.split.columnNames, ['detail'], 'the toggle hides the list')
    await app.split.toggleSidebar()
    assert.deepEqual(app.split.columnNames, ['sidebar', 'detail'])
    await a11yAudit()

    await app.menuButton('Deals').click()
    assert.strictEqual(app.title, 'Deals')
    assert.true(app.menuButton('Deals').isActive)
    assert.strictEqual(app.find(EmptyHarness).title, 'No Deals yet')
    await a11yAudit()
  })

  test('on a phone: the list, then the detail with a back button, and the sidebar is a sheet', async function (assert) {
    const page = await phoneFrame('web-list-detail')
    const app = new Shell({ within: page })
    await waitUntil(() => app.isMobile && app.split.isCompact)
    assert.strictEqual(app.split.compactColumn, 'sidebar', 'the list is the first screen')
    assert.strictEqual(app.split.backButton, null)
    assert.ok(app.row('Carmen Ortega').getBoundingClientRect().height >= 44, 'a 44px target')

    await click(app.row('Carmen Ortega'))
    assert.strictEqual(app.split.compactColumn, 'detail', 'a row shows the detail')
    assert.strictEqual(app.page.title, 'Carmen Ortega')
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.split.backButton!.getBoundingClientRect().height >= 44)
    assert.ok(app.split.backButton!.getBoundingClientRect().height >= 44, 'a 44px target')
    await app.split.back()
    assert.strictEqual(app.split.compactColumn, 'sidebar', 'back returns to the list')

    assert.false(app.isOpen, 'the app navigation is a sheet, closed')
    await app.toggle()
    assert.true(app.sheet.isOpen)
    await app.menuButton('Tasks').click()
    await waitUntil(() => !app.isOpen)
    assert.strictEqual(app.title, 'Tasks', 'a link closes the sheet and shows its screen')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right, and the list is on the right of the detail', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebListDetail /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    await waitUntil(() => app.side === 'right')
    const nav = app.container!.getBoundingClientRect()
    const list = app.split.sidebar.getBoundingClientRect()
    const detail = app.split.detail.getBoundingClientRect()
    assert.ok(nav.left >= list.right - 1, 'the sidebar starts where the list ends')
    assert.ok(list.left >= detail.right - 1, 'the list starts where the detail ends')
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><WebListDetail /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().frame.header, '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the header is glass')
    assert.dom(new Shell().frame.sidebar).hasClass('jn-material', 'the sidebar is a material')
    await a11yAudit()

    await render(<template><WebListDetail /></template>)
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    await a11yAudit()
  })
})
