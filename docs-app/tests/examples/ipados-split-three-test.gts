import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  ButtonHarness,
  NavigationBarHarness,
  SplitViewHarness,
  ToggleGroupHarness,
  child,
} from '@ember-joinery/test-support'
import IpadosSplitThree from 'docs-app/examples/ipados-split-three'
import { Example } from 'docs-app/components/example'

const text = (element: Element | null) => (element?.textContent ?? '').replace(/\s+/g, ' ').trim()

/** The helpdesk, as a page object: the queues, the conversations and the open conversation. */
class Helpdesk extends SplitViewHarness {
  @child(NavigationBarHarness, 'conversations') declare listBar: NavigationBarHarness
  @child(NavigationBarHarness, 'conversation') declare detailBar: NavigationBarHarness

  /** The "Columns" control, which sets the view's `@mode`. */
  @child(ToggleGroupHarness) declare modes: ToggleGroupHarness

  #links(attribute: string): HTMLAnchorElement[] {
    return [...this.element.querySelectorAll<HTMLAnchorElement>(`a[${attribute}]`)]
  }

  /** The name of each queue, in order. */
  get queues(): string[] {
    return this.#links('data-queue').map(link => link.getAttribute('data-queue')!)
  }

  get currentQueue(): string | null {
    const link = this.#links('data-queue').find(
      candidate => candidate.getAttribute('aria-current') === 'page',
    )
    return link?.getAttribute('data-queue') ?? null
  }

  async pickQueue(name: string): Promise<void> {
    await click(this.#links('data-queue').find(link => link.getAttribute('data-queue') === name)!)
  }

  /** The subject of each conversation in the list, in order. */
  get subjects(): string[] {
    return this.#links('data-ticket').map(link => text(link.querySelector('[data-ticket-subject]')))
  }

  /** The subject of the conversation that the list marks as open. */
  get currentSubject(): string | null {
    const link = this.#links('data-ticket').find(
      candidate => candidate.getAttribute('aria-current') === 'true',
    )
    return link ? text(link.querySelector('[data-ticket-subject]')) : null
  }

  ticketLink(subject: string): HTMLAnchorElement {
    return this.#links('data-ticket').find(
      link => text(link.querySelector('[data-ticket-subject]')) === subject,
    )!
  }

  async openTicket(subject: string): Promise<void> {
    await click(this.ticketLink(subject))
  }

  /** The back button of a column. A compact view renders each column, and shows one. */
  backButtonIn(column: 'content' | 'detail'): ButtonHarness {
    const own = this.column(column)
    return this.findAll(ButtonHarness).find(
      button =>
        own.contains(button.element) && button.element.hasAttribute('data-jn-split-view-back'),
    )!
  }

  get messages(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('[data-message]')]
  }

  /** Takes away the request for glass of the element around the example. */
  dropGlass(): void {
    this.element.parentElement!.closest('[data-jn-material]')!.removeAttribute('data-jn-material')
  }
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  await click('[data-test-example-width="375"]')
  const frame = () => find('iframe[width="375"]') as HTMLIFrameElement | null
  await waitUntil(() => frame()?.contentDocument?.querySelector('[data-jn-split-view]'))
  return frame()!.contentDocument!.body
}

module('Example | ipados-split-three', function (hooks) {
  setupRenderingTest(hooks)

  test('the tablet layout: queues, conversations and a conversation', async function (assert) {
    await render(<template><IpadosSplitThree /></template>)
    const view = new Helpdesk()
    assert.deepEqual(view.columnNames, ['sidebar', 'content', 'detail'])
    assert.dom(view.sidebar).hasTagName('nav').hasAttribute('aria-label', 'Queues')
    assert.dom(view.content).hasAttribute('aria-label', 'Conversations')
    assert.dom(view.detail).hasTagName('main')
    assert.deepEqual(view.queues, [
      'Inbox',
      'Assigned to me',
      'Urgent',
      'Waiting',
      'Solved',
      'Spam',
    ])
    assert.strictEqual(view.currentQueue, 'Inbox')
    assert.strictEqual(view.listBar.title, 'Inbox')
    assert.dom(view.listBar.titleElement).hasTagName('h2')
    assert.strictEqual(view.subjects.length, 10)
    assert.strictEqual(view.currentSubject, 'Checkout fails with a saved card')
    assert.strictEqual(view.detailBar.title, 'Checkout fails with a saved card')
    assert.dom(view.detailBar.titleElement).hasTagName('h1', 'the one main heading')
    assert.strictEqual(view.messages.length, 7)
    assert.true(view.detailBar.isSticky, 'the messages scroll below the bar')
    assert.strictEqual(getComputedStyle(view.detail.firstElementChild!).overflowY, 'auto')

    await view.openTicket('Invoice shows the wrong tax rate')
    assert.strictEqual(view.currentSubject, 'Invoice shows the wrong tax rate')
    assert.strictEqual(view.detailBar.title, 'Invoice shows the wrong tax rate')
    assert.strictEqual(view.messages.length, 4)
    await a11yAudit()

    await view.pickQueue('Urgent')
    assert.strictEqual(view.currentQueue, 'Urgent')
    assert.strictEqual(view.listBar.title, 'Urgent')
    assert.deepEqual(view.subjects, [
      'Checkout fails with a saved card',
      'Team cannot sign in after the domain change',
    ])
    await a11yAudit()

    await view.pickQueue('Spam')
    assert.deepEqual(view.subjects, [])
    assert.strictEqual(view.detailBar.title, 'No conversation')
    await a11yAudit()
  })

  test('the "Columns" control: the sidebar tiles, overlays or displaces', async function (assert) {
    // The view measures its own width. 1100 pixels is wide, but too narrow for three columns.
    await render(
      <template>
        <div style="width: 1100px"><IpadosSplitThree /></div>
      </template>,
    )
    const view = new Helpdesk()
    await waitUntil(() => view.element.offsetWidth === 1100)
    assert.true(view.detailBar.trailing!.contains(view.modes.element))
    assert.dom(view.modes.element).hasAttribute('aria-label', 'Columns')
    assert.deepEqual(view.modes.itemValues, ['tile', 'overlay', 'displace'])
    assert.deepEqual(view.modes.value, ['tile'])
    assert.strictEqual(view.sidebarLayout, 'tiled')

    await view.modes.toggle('overlay')
    assert.strictEqual(view.mode, 'overlay')
    assert.strictEqual(view.sidebarLayout, 'overlaid', 'the view is too narrow for three columns')
    assert.dom(view.sidebar).hasAttribute('data-floating')
    assert.ok(view.backdrop)
    await a11yAudit()
    await view.pressBackdrop()
    assert.strictEqual(view.visibility, 'double-column')
    assert.deepEqual(view.columnNames, ['content', 'detail'])
    assert.true(view.listBar.leading!.contains(view.sidebarToggle), 'the toggle is in the list')
    await view.toggleSidebar()
    assert.strictEqual(view.sidebarLayout, 'overlaid')
    await view.pressBackdrop()

    await view.modes.toggle('displace')
    await view.toggleSidebar()
    assert.strictEqual(view.sidebarLayout, 'displaced')
    assert.deepEqual(view.columnNames, ['sidebar', 'content', 'detail'])
    const detail = view.detail.getBoundingClientRect()
    assert.true(detail.right > view.element.getBoundingClientRect().right, 'it goes off the edge')
    await a11yAudit()

    await view.modes.toggle('tile')
    assert.strictEqual(view.sidebarLayout, 'tiled')
    await a11yAudit()
  })

  test('on a phone: a stack of three screens, with a back button', async function (assert) {
    const page = await phoneFrame('ipados-split-three')
    const view = new Helpdesk({ within: page })
    await waitUntil(() => view.isCompact)
    assert.strictEqual(view.compactColumn, 'sidebar', 'the queues first')
    assert.false(view.modes.exists, 'the modes are for a wide view')

    await view.pickQueue('Assigned to me')
    assert.strictEqual(view.compactColumn, 'content')
    assert.strictEqual(view.listBar.title, 'Assigned to me')
    assert.true(view.ticketLink('Add a second workspace').getBoundingClientRect().height >= 44)

    await view.openTicket('Add a second workspace')
    assert.strictEqual(view.compactColumn, 'detail')
    assert.strictEqual(view.detailBar.title, 'Add a second workspace')
    const back = view.backButtonIn('detail')
    // A button's size is a transition (`transition-all`), so this waits for its end.
    await waitUntil(() => back.element.getBoundingClientRect().height >= 44)
    assert.true(back.element.getBoundingClientRect().width >= 44, 'a touch target')

    await back.click()
    assert.strictEqual(view.compactColumn, 'content', 'back to the list')
    await view.backButtonIn('content').click()
    assert.strictEqual(view.compactColumn, 'sidebar', 'back to the queues')
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right, then the list, then the detail', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IpadosSplitThree /></DirectionProvider>
      </template>,
    )
    const view = new Helpdesk()
    const sidebar = view.sidebar.getBoundingClientRect()
    const list = view.content.getBoundingClientRect()
    const detail = view.detail.getBoundingClientRect()
    assert.true(sidebar.left >= list.right - 2, 'the sidebar starts where the list ends')
    assert.true(list.left >= detail.right - 2, 'the list starts where the detail ends')
    await a11yAudit()
  })

  test('glass: the sidebar and the bars are materials', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><IpadosSplitThree /></div>
      </template>,
    )
    const view = new Helpdesk()
    for (const material of [view.sidebar, view.listBar.element, view.detailBar.element]) {
      assert.true(getComputedStyle(material, '::before').backdropFilter.includes('blur'))
    }
    view.dropGlass()
    assert.strictEqual(getComputedStyle(view.sidebar, '::before').content, 'none', 'opaque')
    assert.strictEqual(getComputedStyle(view.detailBar.element, '::before').content, 'none')
    await a11yAudit()
  })
})
