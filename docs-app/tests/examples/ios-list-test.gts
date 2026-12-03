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
  the,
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

  test('the wide layout: a centred column, sections with headers that stick, and row actions', async function () {
    await render(<template><IosList /></template>)
    const app = new Shell()
    // only the content scrolls
    await app.read('isFullscreen').should.be.true()
    const frame = getComputedStyle(app.element)
    // a column of 30rem at most
    await the(frame.maxWidth).should.equal('480px')
    // in the centre
    await the(frame.marginLeft).should.equal(frame.marginRight)
    // with a border at each side
    await the(frame.borderLeftWidth).should.equal('1px')
    await app.read('mainLandmarks').should.equal(1)
    await app.read('topHeadings').should.equal(1)

    await app.bar.read('title').should.equal('Notifications')
    await app.bar.read('largeTitle').should.equal('Notifications')
    await the(texts(app.headers)).should.eql(['Today', 'Yesterday', 'Earlier'])
    const header = getComputedStyle(app.headers[0]!)
    await the(header.position).should.equal('sticky')
    // a header sticks below the bar
    await the(header.top).should.equal('44px')
    // the indicator too
    await app.pull.styleOf('indicator', 'top').should.equal('44px')
    await app.read('rows').should.have.length(16)

    const row = app.row('Build 482 passed')
    await row.read('isUnread').should.be.true()
    await the(row.more.trigger.getAttribute('aria-label')).should.equal(
      'More actions: Build 482 passed',
    )
    await row.more.open()
    await row.more.read('items').should.eql(['Mark as read', 'Delete'])
    await row.more.select('Mark as read')
    await row.read('isUnread').should.be.false()

    await row.context.open()
    // the same actions
    await row.context.read('items').should.eql(['Mark as unread', 'Delete'])
    await row.context.select('Delete')
    await app.read('rows').should.have.length(15)
    await app.read('row', 'Build 482 passed').should.be.undefined()
    await a11yAudit()
  })

  test('Refresh gets a new row, and Clear shows the empty state', async function () {
    await render(<template><IosList /></template>)
    const app = new Shell()
    await app.action('Refresh').click()
    await app.pull.read('isRefreshing').should.be.true()
    await app.action('Refresh').read('isDisabled').should.be.true()
    await refreshed(app)
    await app.pull.read('announcement').should.equal('Updated')
    await app.read('rows').should.have.length(17)
    await app.rows[0]!.read('title').should.equal('Deploy to staging finished')

    await app.action('Clear').click()
    await app.read('rows').should.have.length(0)
    await app.read('headers').should.eql([])
    const empty = app.find(EmptyHarness)
    await empty.read('title').should.equal('No notifications')
    await a11yAudit()

    await new ButtonHarness({ within: empty }).click()
    await refreshed(app)
    // the button of the empty state refreshes too
    await app.read('rows').should.have.length(1)
    await a11yAudit()
  })

  test('on a phone: the list fills the screen, and a pull refreshes it', async function () {
    const page = await phoneFrame('ios-list')
    const view = page.ownerDocument.defaultView!
    const app = new Shell({ within: page })
    // the full width
    await the(app.element.getBoundingClientRect().width).should.equal(375)
    // no border
    await the(view.getComputedStyle(app.element).borderLeftWidth).should.equal('0px')
    // the list scrolls
    await the(app.main.scrollHeight > app.main.clientHeight).should.be.true()
    for (const button of [app.action('Clear'), app.action('Refresh'), app.rows[0]!.more.trigger]) {
      const element = button instanceof ButtonHarness ? button.element : button
      // a 44px target
      await the(element.getBoundingClientRect().height >= 44).should.be.true()
    }

    await app.pull.refresh()
    await app.pull.read('isRefreshing').should.be.true()
    await refreshed(app)
    await app.read('rows').should.have.length(17)
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the More button of a row is at the left', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IosList /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const row = app.rows[0]!
    const text = row.content.getBoundingClientRect()
    const more = row.more.trigger.getBoundingClientRect()
    // More is on the left of the text of the row
    await the(more.right <= text.left).should.be.true()
    const clear = app.action('Clear').element.getBoundingClientRect()
    const refresh = app.action('Refresh').element.getBoundingClientRect()
    // and Clear is on the right of Refresh
    await the(clear.left >= refresh.right).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><IosList /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().bar.element, '::before')
    // the bar blurs what scrolls under it
    await the(bar().backdropFilter.includes('blur')).should.be.true()
    await a11yAudit()

    await render(<template><IosList /></template>)
    // no glass without the attribute
    await the(bar().content).should.equal('none')
    await a11yAudit()
  })
})
