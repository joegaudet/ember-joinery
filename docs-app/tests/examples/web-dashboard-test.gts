import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  CardHarness,
  DropdownMenuHarness,
  EmptyHarness,
  PageHarness,
  SelectHarness,
  SidebarHarness,
  TableHarness,
  TabsHarness,
  child,
} from '@ember-joinery/test-support'
import WebDashboard from 'docs-app/examples/web-dashboard'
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
  @child(TabsHarness) declare tabs: TabsHarness
  @child(SelectHarness) declare range: SelectHarness
  @child(TableHarness) declare activity: TableHarness
  @child(DropdownMenuHarness) declare user: DropdownMenuHarness

  /** The four metric cards. */
  get metrics(): CardHarness[] {
    return this.page.findAll(CardHarness).slice(0, 4)
  }

  /** The bar chart: an image with a text alternative. */
  get chart(): HTMLElement {
    return this.page.body.querySelector<HTMLElement>('[role="img"]')!
  }

  /** The number of `<main>` landmarks in the shell. */
  get mainCount(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `<h1>` headings in the shell. */
  get h1Count(): number {
    return this.element.querySelectorAll('h1').length
  }

  /** The region the table scrolls sideways in. */
  get activityRegion(): HTMLElement {
    return this.activity.element.closest<HTMLElement>('[role="region"]')!
  }

  /** The element that names the region, by its `aria-labelledby`. */
  get activityName(): HTMLElement {
    const id = this.activityRegion.getAttribute('aria-labelledby')!
    return this.element.ownerDocument.getElementById(id)!
  }
}

module('Example | web-dashboard', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: metric cards, a bar chart and a table, in the sidebar frame', async function (assert) {
    await render(<template><WebDashboard /></template>)
    const app = new Shell()
    assert.strictEqual(app.frame.layout, 'alt')
    assert.true(app.frame.sidebar.contains(app.container), 'the Sidebar is in the sidebar region')
    assert.true(app.frame.header.contains(app.trigger), 'the trigger is in the header')
    assert.deepEqual(app.groupLabels, ['Analytics', 'Workspace'])
    assert.deepEqual(app.menuButtonLabels.slice(1, -1), [
      'Dashboard',
      'Visitors',
      'Campaigns',
      'Team',
      'Settings',
    ])
    assert.true(app.menuButton('Dashboard').isActive)
    assert.dom(app.menuButton('Dashboard').element).hasAttribute('aria-current', 'page')
    assert.strictEqual(app.mainCount, 1)
    assert.strictEqual(app.h1Count, 1)

    assert.strictEqual(app.page.title, 'Dashboard')
    assert.true(app.page.actions.contains(app.range.trigger), 'the date range is an action')
    assert.strictEqual(app.range.label, 'Date range')
    assert.strictEqual(app.range.valueText, 'Last 30 days')
    assert.dom(app.page.actions).includesText('Export')
    assert.true(app.page.headerFooter.contains(app.tabs.list), 'the tabs are in the header')
    assert.deepEqual(app.tabs.tabValues, ['overview', 'analytics', 'reports'])
    assert.strictEqual(app.tabs.selected, 'overview')

    assert.deepEqual(
      app.metrics.map(card => [card.description, card.title]),
      [
        ['Revenue', '$48,290'],
        ['Visitors', '128,400'],
        ['Sign-ups', '3,912'],
        ['Conversion', '3.05%'],
      ],
    )
    assert.ok(
      app.chart.getAttribute('aria-label')?.includes('Visitors by week'),
      'the chart has a text alternative',
    )
    assert.deepEqual(app.activity.columns, ['Event', 'Account', 'Plan', 'Date', 'Amount'])
    assert.strictEqual(app.activity.rowCount, 12)
    assert.dom(app.activityRegion).hasAria('labelledby', 'web-dashboard-activity')
    assert.dom(app.activityName).hasText('Recent activity', 'the region has a name')
    assert.dom(app.activityRegion).hasAttribute('tabindex', '0')

    await app.range.open()
    await app.range.select('7d')
    assert.strictEqual(app.range.valueText, 'Last 7 days')
    assert.strictEqual(app.metrics[0]!.title, '$11,740', 'the metrics follow the range')

    await app.tabs.select('reports')
    assert.true(app.tabs.isShown('reports'))
    assert.strictEqual(app.page.find(EmptyHarness).title, 'No reports yet')
    await app.tabs.select('analytics')
    assert.dom(app.tabs.panel).includesText('Traffic by channel')

    await app.user.open()
    assert.deepEqual(app.user.items, ['Account', 'Billing', 'Log out'])
    await app.user.close()
    await a11yAudit()
  })

  test('on a phone: the sidebar is a sheet, the cards stack, and the table scrolls sideways', async function (assert) {
    const page = await phoneFrame('web-dashboard')
    const app = new Shell({ within: page })
    await waitUntil(() => app.isMobile)
    assert.false(app.isOpen, 'a sheet, closed')
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.trigger.getBoundingClientRect().height >= 44)
    assert.ok(app.trigger.getBoundingClientRect().height >= 44, 'a touch target of 44px')
    await app.toggle()
    assert.true(app.sheet.isOpen)
    assert.true(app.menuButtonLabels.includes('Campaigns'), 'the same sidebar, in the sheet')
    await app.sheet.close()
    assert.false(app.isOpen)

    const [first, second] = app.metrics.map(card => card.element.getBoundingClientRect())
    assert.strictEqual(first!.left, second!.left, 'one column')
    assert.ok(second!.top >= first!.bottom, 'the cards stack')
    const region = app.activityRegion
    assert.ok(region.scrollWidth > region.clientWidth, 'the table is wider than its region')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right of the content', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebDashboard /></DirectionProvider>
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
        <div data-jn-material="glass"><WebDashboard /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().frame.header, '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the header blurs what scrolls under it')
    assert.dom(new Shell().frame.sidebar).hasClass('jn-material', 'the sidebar is a material')
    await a11yAudit()

    await render(<template><WebDashboard /></template>)
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    await a11yAudit()
  })
})
