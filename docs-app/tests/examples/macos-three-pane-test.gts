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
    assert.true(app.isFill)
    assert.true(app.titleBar.contains(app.bar.element), 'the title bar is across the window')
    assert.deepEqual(app.view.columnNames, ['sidebar', 'content', 'detail'])
    assert.strictEqual(app.view.separators.length, 2, 'the columns are resizable')
    assert.strictEqual(app.mainLandmarks, 1)
    assert.strictEqual(app.topHeadings, 1)

    assert.deepEqual(app.links.map(text), ['Inbox', 'Flagged', 'Drafts', 'Sent', 'Archive', 'Bin'])
    assert.dom(app.link('Inbox')).hasAttribute('aria-current', 'page')
    assert.true(app.bar.center!.contains(app.toolbar.element), 'the actions are in the centre')
    assert.deepEqual(app.toolbar.labels, ['New message', 'Reply', 'Archive', 'Delete'])
    assert.strictEqual(app.search.label, 'Search messages')

    assert.strictEqual(app.options.length, 12)
    assert.strictEqual(app.selected, 'Harbour schedule for week 24')
    assert.strictEqual(app.subject, 'Harbour schedule for week 24')

    await app.focusList()
    await app.pressInList('ArrowDown')
    assert.strictEqual(
      app.selected,
      'Invoice 2041 is due',
      'the down arrow selects the next message',
    )
    assert.strictEqual(app.subject, 'Invoice 2041 is due', 'the detail follows the selection')
    assert.strictEqual(app.activeDescendant, app.selectedOption!.id)
    await app.pressInList('ArrowUp')
    assert.strictEqual(app.selected, 'Harbour schedule for week 24')
    await app.pressInList('End')
    assert.strictEqual(app.options.at(-1)!.getAttribute('aria-selected'), 'true')

    await app.search.fillIn('invoice')
    assert.strictEqual(app.options.length, 1, 'the search field filters the messages')
    await app.search.fillIn('')

    await app.pick(1)
    await app.tool('Archive').click()
    assert.strictEqual(app.options.length, 11, 'Archive takes the message from the mailbox')
    await app.openMailbox('Archive')
    assert.strictEqual(app.bar.title, 'Archive')
    assert.true(app.options.map(text).some(option => option.includes('Invoice 2041 is due')))

    await app.sidebarButton.click()
    assert.strictEqual(app.view.visibility, 'double-column')
    assert.deepEqual(app.view.columnNames, ['content', 'detail'])
    assert.dom(app.sidebarButton.element).hasAttribute('aria-expanded', 'false')
    await a11yAudit()
  })

  test('on a phone: a column at a time, from the mailboxes to a message and back', async function (assert) {
    const page = await phoneFrame('macos-three-pane')
    const app = new Shell({ within: page })
    await waitUntil(() => app.view.isCompact)
    assert.deepEqual(app.view.columnNames, ['sidebar'])
    assert.ok(app.link('Sent').getBoundingClientRect().height >= 44, 'a touch target of 44px')

    await app.openMailbox('Sent')
    assert.deepEqual(app.view.columnNames, ['content'], 'a mailbox shows its messages')
    assert.strictEqual(app.bar.title, 'Sent')
    const second = app.subjects[1]
    await app.pick(1)
    assert.deepEqual(app.view.columnNames, ['detail'], 'a message shows its text')
    assert.strictEqual(app.subject, second)
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.back.element.getBoundingClientRect().height >= 44)
    assert.ok(app.back.element.getBoundingClientRect().height >= 44, 'a touch target of 44px')

    await app.back.click()
    assert.strictEqual(app.view.compactColumn, 'content')
    await app.back.click()
    assert.strictEqual(app.view.compactColumn, 'sidebar')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the mailboxes are on the right of the message', async function (assert) {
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
    assert.ok(nav.left >= list.right - 1, 'the mailboxes start where the messages end')
    assert.ok(list.left >= content.right - 1, 'the messages start where the message ends')
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass" style="width: 1200px"><MacosThreePane /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().bar.element, '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the title bar is glass')
    assert.dom(new Shell().view.sidebar).hasClass('jn-material', 'the sidebar is a material')
    assert
      .dom(new Shell().view.sidebar)
      .hasAttribute('data-material-blending', 'behind-window', 'for native vibrancy')
    await a11yAudit()

    await render(
      <template>
        <div style="width: 1200px"><MacosThreePane /></div>
      </template>,
    )
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    await a11yAudit()
  })
})
