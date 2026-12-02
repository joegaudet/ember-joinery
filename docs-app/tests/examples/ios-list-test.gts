import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  ContextMenuHarness,
  DropdownMenuHarness,
  EmptyHarness,
  ItemHarness,
  NavigationBarHarness,
  PullToRefreshHarness,
  child,
} from '@ember-joinery/test-support'
import IosList from 'docs-app/examples/ios-list'
import { Example } from 'docs-app/components/example'

/** A row of the list: its More menu, and the menu of a right click or a long press. */
class Row extends ItemHarness {
  @child(DropdownMenuHarness) declare more: DropdownMenuHarness

  get context(): ContextMenuHarness {
    return new ContextMenuHarness({ within: this.element.closest('li')! })
  }

  get isUnread(): boolean {
    return this.media.textContent!.includes('Unread')
  }
}

/** The shell, as a page object: the frame, its bar, the pull to refresh and the rows. */
class Shell extends AppShellHarness {
  @child(NavigationBarHarness) declare bar: NavigationBarHarness
  @child(PullToRefreshHarness) declare pull: PullToRefreshHarness

  get rows(): Row[] {
    return this.findAll(Row)
  }

  /** A row, by its title. */
  row(title: string): Row {
    return this.rows.find(row => row.title === title)!
  }

  /** The headers of the sections. */
  get headers(): HTMLElement[] {
    return [...this.main.querySelectorAll<HTMLElement>('h2')]
  }

  /** A button of the bar, by its name. */
  action(label: string): ButtonHarness {
    return this.bar.findAll(ButtonHarness).find(button => button.label === label)!
  }
  /** The number of `main` landmarks in the shell. */
  get mainLandmarks(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `h1` headings in the shell. */
  get topHeadings(): number {
    return this.element.querySelectorAll('h1').length
  }
}

const texts = (elements: Element[]) => elements.map(element => element.textContent?.trim())
const refreshed = (app: Shell) => waitUntil(() => !app.pull.isRefreshing, { timeout: 3000 })

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{760}} />
    </template>,
  )
  await click('[data-test-example-width="375"]')
  const frame = () => find('iframe[width="375"]') as HTMLIFrameElement | null
  await waitUntil(() => frame()?.contentDocument?.querySelector('[data-test-jn="item"]'))
  return frame()!.contentDocument!.body
}

module('Example | ios-list', function (hooks) {
  setupRenderingTest(hooks)

  test('the wide layout: a centred column, sections with headers that stick, and row actions', async function (assert) {
    await render(<template><IosList /></template>)
    const app = new Shell()
    assert.true(app.isFullscreen, 'only the content scrolls')
    const frame = getComputedStyle(app.element)
    assert.strictEqual(frame.maxWidth, '480px', 'a column of 30rem at most')
    assert.strictEqual(frame.marginLeft, frame.marginRight, 'in the centre')
    assert.strictEqual(frame.borderLeftWidth, '1px', 'with a border at each side')
    assert.strictEqual(app.mainLandmarks, 1)
    assert.strictEqual(app.topHeadings, 1)

    assert.strictEqual(app.bar.title, 'Notifications')
    assert.strictEqual(app.bar.largeTitle, 'Notifications')
    assert.deepEqual(texts(app.headers), ['Today', 'Yesterday', 'Earlier'])
    const header = getComputedStyle(app.headers[0]!)
    assert.strictEqual(header.position, 'sticky')
    assert.strictEqual(header.top, '44px', 'a header sticks below the bar')
    assert.strictEqual(getComputedStyle(app.pull.indicator).top, '44px', 'the indicator too')
    assert.strictEqual(app.rows.length, 16)

    const row = app.row('Build 482 passed')
    assert.true(row.isUnread)
    assert.strictEqual(
      row.more.trigger.getAttribute('aria-label'),
      'More actions: Build 482 passed',
    )
    await row.more.open()
    assert.deepEqual(row.more.items, ['Mark as read', 'Delete'])
    await row.more.select('Mark as read')
    assert.false(row.isUnread)

    await row.context.open()
    assert.deepEqual(row.context.items, ['Mark as unread', 'Delete'], 'the same actions')
    await row.context.select('Delete')
    assert.strictEqual(app.rows.length, 15)
    assert.strictEqual(app.row('Build 482 passed'), undefined)
    await a11yAudit()
  })

  test('Refresh gets a new row, and Clear shows the empty state', async function (assert) {
    await render(<template><IosList /></template>)
    const app = new Shell()
    await app.action('Refresh').click()
    assert.true(app.pull.isRefreshing)
    assert.true(app.action('Refresh').isDisabled)
    await refreshed(app)
    assert.strictEqual(app.pull.announcement, 'Updated')
    assert.strictEqual(app.rows.length, 17)
    assert.strictEqual(app.rows[0]!.title, 'Deploy to staging finished')

    await app.action('Clear').click()
    assert.strictEqual(app.rows.length, 0)
    assert.deepEqual(app.headers, [])
    const empty = app.find(EmptyHarness)
    assert.strictEqual(empty.title, 'No notifications')
    await a11yAudit()

    await new ButtonHarness({ within: empty }).click()
    await refreshed(app)
    assert.strictEqual(app.rows.length, 1, 'the button of the empty state refreshes too')
    await a11yAudit()
  })

  test('on a phone: the list fills the screen, and a pull refreshes it', async function (assert) {
    const page = await phoneFrame('ios-list')
    const view = page.ownerDocument.defaultView!
    const app = new Shell({ within: page })
    assert.strictEqual(app.element.getBoundingClientRect().width, 375, 'the full width')
    assert.strictEqual(view.getComputedStyle(app.element).borderLeftWidth, '0px', 'no border')
    assert.ok(app.main.scrollHeight > app.main.clientHeight, 'the list scrolls')
    for (const button of [app.action('Clear'), app.action('Refresh'), app.rows[0]!.more.trigger]) {
      const element = button instanceof ButtonHarness ? button.element : button
      assert.ok(element.getBoundingClientRect().height >= 44, 'a 44px target')
    }

    await app.pull.refresh()
    assert.true(app.pull.isRefreshing)
    await refreshed(app)
    assert.strictEqual(app.rows.length, 17)
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the More button of a row is at the left', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IosList /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const row = app.rows[0]!
    const text = row.content.getBoundingClientRect()
    const more = row.more.trigger.getBoundingClientRect()
    assert.ok(more.right <= text.left, 'More is on the left of the text of the row')
    const clear = app.action('Clear').element.getBoundingClientRect()
    const refresh = app.action('Refresh').element.getBoundingClientRect()
    assert.ok(clear.left >= refresh.right, 'and Clear is on the right of Refresh')
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><IosList /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().bar.element, '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the bar blurs what scrolls under it')
    await a11yAudit()

    await render(<template><IosList /></template>)
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    await a11yAudit()
  })
})
