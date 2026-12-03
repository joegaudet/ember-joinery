import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, focus, render, triggerKeyEvent, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  ButtonHarness,
  InputHarness,
  SplitViewHarness,
  TitleBarHarness,
  ToolbarHarness,
  WindowFrameHarness,
  child,
  the,
} from '@ember-joinery/test-support'
import MacosThreePane from 'docs-app/examples/macos-three-pane'
import { Example } from 'docs-app/components/example'

const text = (element: Element | null | undefined) =>
  (element?.textContent ?? '').replace(/\s+/g, ' ').trim()

/** The shell, as a page object: the window is its root. */
class Shell extends WindowFrameHarness {
  @child(TitleBarHarness) declare bar: TitleBarHarness
  @child(ToolbarHarness) declare toolbar: ToolbarHarness
  @child(SplitViewHarness) declare view: SplitViewHarness

  /** The links of the mailboxes, in order. */
  get links(): HTMLElement[] {
    return [...this.view.sidebar.querySelectorAll<HTMLElement>('a')]
  }

  link(name: string): HTMLElement {
    return this.links.find(link => text(link) === name)!
  }

  /** Opens a mailbox with its link. */
  async openMailbox(name: string): Promise<void> {
    await click(this.link(name))
  }

  /** The list of messages: a listbox. */
  get list(): HTMLElement {
    return this.view.content.querySelector<HTMLElement>('[role="listbox"]')!
  }

  get options(): HTMLElement[] {
    return [...this.list.querySelectorAll<HTMLElement>('[role="option"]')]
  }

  /** The subject of each message in the list, in order. */
  get subjects(): string[] {
    return this.options.map(option => text(option.querySelector('[data-subject]')))
  }

  /** The option of the selected message. */
  get selectedOption(): HTMLElement | null {
    return this.list.querySelector<HTMLElement>('[aria-selected="true"]')
  }

  /** The subject of the selected message. */
  get selected(): string {
    return text(this.selectedOption?.querySelector('[data-subject]'))
  }

  /** The option that the list says is active, by its `aria-activedescendant`. */
  get activeDescendant(): string | null {
    return this.list.getAttribute('aria-activedescendant')
  }

  /** Moves focus to the list. */
  async focusList(): Promise<void> {
    await focus(this.list)
  }

  /** Presses a key in the list. */
  async pressInList(key: 'ArrowDown' | 'ArrowUp' | 'Home' | 'End'): Promise<void> {
    await triggerKeyEvent(this.list, 'keydown', key)
  }

  /** Selects a message with a click on its option. */
  async pick(index: number): Promise<void> {
    await click(this.options[index]!)
  }

  /** The subject of the message that the detail shows. */
  get subject(): string {
    return text(this.view.detail.querySelector('h2'))
  }

  /** The search field of the title bar. */
  get search(): InputHarness {
    return new InputHarness({ within: this.bar.trailing! })
  }

  /** An action of the toolbar, by its name. */
  tool(label: string): ButtonHarness {
    return this.toolbar.findAll(ButtonHarness).find(button => button.label === label)!
  }

  /** The back button of the column that a phone shows. Each column after the first has one. */
  get back(): ButtonHarness {
    return this.view
      .findAll(ButtonHarness)
      .find(
        button =>
          button.element.hasAttribute('data-jn-split-view-back') &&
          button.element.getClientRects().length > 0,
      )!
  }

  /** The button in the title bar that hides and shows the mailboxes. */
  get sidebarButton(): ButtonHarness {
    return new ButtonHarness({ within: this.bar.leading! })
  }

  /** The number of `main` landmarks in the window. */
  get mainLandmarks(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `h1` headings in the window. */
  get topHeadings(): number {
    return this.element.querySelectorAll('h1').length
  }
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{760}} />
    </template>,
  )
  await click('[data-test-example-width="375"]')
  const frame = () => find('iframe[width="375"]') as HTMLIFrameElement | null
  await waitUntil(() => frame()?.contentDocument?.querySelector('[data-jn-split-view]'))
  return frame()!.contentDocument!.body
}

module('Example | macos-three-pane', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: mailboxes, messages and a message, below one title bar', async function (assert) {
    await render(
      <template>
        <div style="width: 1200px"><MacosThreePane /></div>
      </template>,
    )
    const app = new Shell()
    await app.read('isFill').should.be.true()
    // the title bar is across the window
    await the(app.titleBar.contains(app.bar.element)).should.be.true()
    await app.view.read('columnNames').should.eql(['sidebar', 'content', 'detail'])
    // the columns are resizable
    await app.view.read('separators').should.have.length(2)
    await app.read('mainLandmarks').should.equal(1)
    await app.read('topHeadings').should.equal(1)

    await the(app.links.map(text)).should.eql([
      'Inbox',
      'Flagged',
      'Drafts',
      'Sent',
      'Archive',
      'Bin',
    ])
    assert.dom(app.link('Inbox')).hasAttribute('aria-current', 'page')
    // the actions are in the centre
    await the(app.bar.center!.contains(app.toolbar.element)).should.be.true()
    await app.toolbar.read('labels').should.eql(['New message', 'Reply', 'Archive', 'Delete'])
    await app.search.read('label').should.equal('Search messages')

    await app.read('options').should.have.length(12)
    await app.read('selected').should.equal('Harbour schedule for week 24')
    await app.read('subject').should.equal('Harbour schedule for week 24')

    await app.focusList()
    await app.pressInList('ArrowDown')
    // the down arrow selects the next message
    await app.read('selected').should.equal('Invoice 2041 is due')
    // the detail follows the selection
    await app.read('subject').should.equal('Invoice 2041 is due')
    await app.read('activeDescendant').should.equal(app.selectedOption!.id)
    await app.pressInList('ArrowUp')
    await app.read('selected').should.equal('Harbour schedule for week 24')
    await app.pressInList('End')
    await the(app.options.at(-1)!.getAttribute('aria-selected')).should.equal('true')

    await app.search.fillIn('invoice')
    // the search field filters the messages
    await app.read('options').should.have.length(1)
    await app.search.fillIn('')

    await app.pick(1)
    await app.tool('Archive').click()
    // Archive takes the message from the mailbox
    await app.read('options').should.have.length(11)
    await app.openMailbox('Archive')
    await app.bar.read('title').should.equal('Archive')
    await the(
      app.options.map(text).some(option => option.includes('Invoice 2041 is due')),
    ).should.be.true()

    await app.sidebarButton.click()
    await app.view.read('visibility').should.equal('double-column')
    await app.view.read('columnNames').should.eql(['content', 'detail'])
    await app.sidebarButton.attributeOf('element', 'aria-expanded').should.equal('false')
    await a11yAudit()
  })

  test('on a phone: a column at a time, from the mailboxes to a message and back', async function () {
    const page = await phoneFrame('macos-three-pane')
    const app = new Shell({ within: page })
    await waitUntil(() => app.view.isCompact)
    await app.view.read('columnNames').should.eql(['sidebar'])
    // a touch target of 44px
    await the(app.link('Sent').getBoundingClientRect().height >= 44).should.be.true()

    await app.openMailbox('Sent')
    // a mailbox shows its messages
    await app.view.read('columnNames').should.eql(['content'])
    await app.bar.read('title').should.equal('Sent')
    const second = app.subjects[1]
    await app.pick(1)
    // a message shows its text
    await app.view.read('columnNames').should.eql(['detail'])
    await app.read('subject').should.equal(second)
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.back.element.getBoundingClientRect().height >= 44)
    // a touch target of 44px
    await the(app.back.element.getBoundingClientRect().height >= 44).should.be.true()

    await app.back.click()
    await app.view.read('compactColumn').should.equal('content')
    await app.back.click()
    await app.view.read('compactColumn').should.equal('sidebar')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the mailboxes are on the right of the message', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 1200px"><MacosThreePane /></div>
        </DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const nav = app.view.sidebar.getBoundingClientRect()
    const list = app.view.content.getBoundingClientRect()
    const content = app.view.detail.getBoundingClientRect()
    // the mailboxes start where the messages end
    await the(nav.left >= list.right - 1).should.be.true()
    // the messages start where the message ends
    await the(list.left >= content.right - 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass" style="width: 1200px"><MacosThreePane /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().bar.element, '::before')
    // the title bar is glass
    await the(bar().backdropFilter.includes('blur')).should.be.true()
    // the sidebar is a material
    await new Shell().view.classesOf('sidebar').should.include('jn-material')
    // for native vibrancy
    await new Shell().view
      .attributeOf('sidebar', 'data-material-blending')
      .should.equal('behind-window')
    await a11yAudit()

    await render(
      <template>
        <div style="width: 1200px"><MacosThreePane /></div>
      </template>,
    )
    // no glass without the attribute
    await the(bar().content).should.equal('none')
    await a11yAudit()
  })
})
