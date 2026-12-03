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
  the,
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
    await view.read('columnNames').should.eql(['sidebar', 'content', 'detail'])
    assert.dom(view.sidebar).hasTagName('nav').hasAttribute('aria-label', 'Queues')
    await view.attributeOf('content', 'aria-label').should.equal('Conversations')
    await view.tagNameOf('detail').should.equal('main')
    await view
      .read('queues')
      .should.eql(['Inbox', 'Assigned to me', 'Urgent', 'Waiting', 'Solved', 'Spam'])
    await view.read('currentQueue').should.equal('Inbox')
    await view.listBar.read('title').should.equal('Inbox')
    await view.listBar.tagNameOf('titleElement').should.equal('h2')
    await view.read('subjects').should.have.length(10)
    await view.read('currentSubject').should.equal('Checkout fails with a saved card')
    await view.detailBar.read('title').should.equal('Checkout fails with a saved card')
    // the one main heading
    await view.detailBar.tagNameOf('titleElement').should.equal('h1')
    await view.read('messages').should.have.length(7)
    // the messages scroll below the bar
    await view.detailBar.read('isSticky').should.be.true()
    await view.detail.styleOf('firstElementChild', 'overflow-y').should.equal('auto')

    await view.openTicket('Invoice shows the wrong tax rate')
    await view.read('currentSubject').should.equal('Invoice shows the wrong tax rate')
    await view.detailBar.read('title').should.equal('Invoice shows the wrong tax rate')
    await view.read('messages').should.have.length(4)
    await a11yAudit()

    await view.pickQueue('Urgent')
    await view.read('currentQueue').should.equal('Urgent')
    await view.listBar.read('title').should.equal('Urgent')
    await view
      .read('subjects')
      .should.eql([
        'Checkout fails with a saved card',
        'Team cannot sign in after the domain change',
      ])
    await a11yAudit()

    await view.pickQueue('Spam')
    await view.read('subjects').should.eql([])
    await view.detailBar.read('title').should.equal('No conversation')
    await a11yAudit()
  })

  test('the "Columns" control: the sidebar tiles, overlays or displaces', async function () {
    // The view measures its own width. 1100 pixels is wide, but too narrow for three columns.
    await render(
      <template>
        <div style="width: 1100px"><IpadosSplitThree /></div>
      </template>,
    )
    const view = new Helpdesk()
    await waitUntil(() => view.element.offsetWidth === 1100)
    await the(view.detailBar.trailing!.contains(view.modes.element)).should.be.true()
    await view.modes.attributeOf('element', 'aria-label').should.equal('Columns')
    await view.modes.read('itemValues').should.eql(['tile', 'overlay', 'displace'])
    await view.modes.read('value').should.eql(['tile'])
    await view.read('sidebarLayout').should.equal('tiled')

    await view.modes.toggle('overlay')
    await view.read('mode').should.equal('overlay')
    // the view is too narrow for three columns
    await view.read('sidebarLayout').should.equal('overlaid')
    await view.attributeOf('sidebar', 'data-floating').should.not.be.null()
    await the(Boolean(view.backdrop)).should.be.true()
    await a11yAudit()
    await view.pressBackdrop()
    await view.read('visibility').should.equal('double-column')
    await view.read('columnNames').should.eql(['content', 'detail'])
    // the toggle is in the list
    await the(view.listBar.leading!.contains(view.sidebarToggle)).should.be.true()
    await view.toggleSidebar()
    await view.read('sidebarLayout').should.equal('overlaid')
    await view.pressBackdrop()

    await view.modes.toggle('displace')
    await view.toggleSidebar()
    await view.read('sidebarLayout').should.equal('displaced')
    await view.read('columnNames').should.eql(['sidebar', 'content', 'detail'])
    const detail = view.detail.getBoundingClientRect()
    // it goes off the edge
    await the(detail.right > view.element.getBoundingClientRect().right).should.be.true()
    await a11yAudit()

    await view.modes.toggle('tile')
    await view.read('sidebarLayout').should.equal('tiled')
    await a11yAudit()
  })

  test('on a phone: a stack of three screens, with a back button', async function () {
    const page = await phoneFrame('ipados-split-three')
    const view = new Helpdesk({ within: page })
    await waitUntil(() => view.isCompact)
    // the queues first
    await view.read('compactColumn').should.equal('sidebar')
    // the modes are for a wide view
    await view.modes.read('exists').should.be.false()

    await view.pickQueue('Assigned to me')
    await view.read('compactColumn').should.equal('content')
    await view.listBar.read('title').should.equal('Assigned to me')
    await the(
      view.ticketLink('Add a second workspace').getBoundingClientRect().height >= 44,
    ).should.be.true()

    await view.openTicket('Add a second workspace')
    await view.read('compactColumn').should.equal('detail')
    await view.detailBar.read('title').should.equal('Add a second workspace')
    const back = view.backButtonIn('detail')
    // A button's size is a transition (`transition-all`), so this waits for its end.
    await waitUntil(() => back.element.getBoundingClientRect().height >= 44)
    // a touch target
    await the(back.element.getBoundingClientRect().width >= 44).should.be.true()

    await back.click()
    // back to the list
    await view.read('compactColumn').should.equal('content')
    await view.backButtonIn('content').click()
    // back to the queues
    await view.read('compactColumn').should.equal('sidebar')
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right, then the list, then the detail', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IpadosSplitThree /></DirectionProvider>
      </template>,
    )
    const view = new Helpdesk()
    const sidebar = view.sidebar.getBoundingClientRect()
    const list = view.content.getBoundingClientRect()
    const detail = view.detail.getBoundingClientRect()
    // the sidebar starts where the list ends
    await the(sidebar.left >= list.right - 2).should.be.true()
    // the list starts where the detail ends
    await the(list.left >= detail.right - 2).should.be.true()
    await a11yAudit()
  })

  test('glass: the sidebar and the bars are materials', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><IpadosSplitThree /></div>
      </template>,
    )
    const view = new Helpdesk()
    for (const material of [view.sidebar, view.listBar.element, view.detailBar.element]) {
      await the(
        getComputedStyle(material, '::before').backdropFilter.includes('blur'),
      ).should.be.true()
    }
    view.dropGlass()
    // opaque
    await view.styleOf('sidebar', 'content', '::before').should.equal('none')
    await view.detailBar.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})
