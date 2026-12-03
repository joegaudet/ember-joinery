import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, triggerKeyEvent, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  InputHarness,
  SplitViewHarness,
  TextareaHarness,
  ToggleHarness,
  ToolbarHarness,
  child,
} from '@ember-joinery/test-support'
import WebMail from 'docs-app/examples/web-mail'
import { Example } from 'docs-app/components/example'

const text = (element: Element | null | undefined) => element?.textContent?.trim() ?? ''

/** Renders the example in its 375px frame, and gives the body of the frame's document. */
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

/** The shell, as a page object: the frame is its root. */
class Shell extends AppShellHarness {
  @child(SplitViewHarness, 'mail') declare split: SplitViewHarness
  @child(InputHarness, 'search') declare search: InputHarness
  @child(ToggleHarness, 'unread') declare unread: ToggleHarness
  @child(ToolbarHarness) declare toolbar: ToolbarHarness
  @child(TextareaHarness, 'reply') declare reply: TextareaHarness

  /** The title of the mailbox: the shell's one `<h1>`. */
  get title(): string {
    return text(this.header.querySelector('h1'))
  }

  /** The number of `<main>` and of `<h1>` elements in the shell. */
  count(tag: 'main' | 'h1'): number {
    return this.element.querySelectorAll(tag).length
  }

  /** The links of the first column: the folders, then the labels. */
  get mailboxes(): HTMLElement[] {
    return [...this.split.sidebar.querySelectorAll<HTMLElement>('a')]
  }

  get mailboxTitles(): string[] {
    return this.mailboxes.map(link => text(link.querySelector('[data-title]')))
  }

  mailbox(title: string): HTMLElement {
    return this.mailboxes.find(link => text(link.querySelector('[data-title]')) === title)!
  }

  get list(): HTMLElement {
    return this.split.content.querySelector<HTMLElement>('[role="listbox"]')!
  }

  get options(): HTMLElement[] {
    return [...this.list.querySelectorAll<HTMLElement>('[role="option"]')]
  }

  /** The subject of the selected message in the list. */
  get selected(): string {
    const option = this.options.find(option => option.getAttribute('aria-selected') === 'true')
    return text(option?.querySelector('[data-subject]'))
  }

  /** The subject of the message in the third column. */
  get subject(): string {
    return text(this.split.detail.querySelector('[data-subject]'))
  }

  /** The button that sends the reply. */
  get send(): ButtonHarness {
    return this.split.findAll(ButtonHarness).find(button => button.text === 'Send')!
  }

  /** The status line under the reply. */
  get replyStatus(): HTMLElement {
    return this.split.detail.querySelector<HTMLElement>('[role="status"]')!
  }
}

module('Example | web-mail', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: the mailboxes, the messages and one message', async function (assert) {
    await render(<template><WebMail /></template>)
    const app = new Shell()
    assert.true(app.isFullscreen)
    assert.dom(app.header).includesText('Postbox')
    assert.strictEqual(app.count('main'), 1)
    assert.strictEqual(app.count('h1'), 1)
    assert.strictEqual(app.title, 'Inbox')

    assert.false(app.split.isCompact)
    assert.deepEqual(app.split.columnNames, ['sidebar', 'content', 'detail'])
    assert.strictEqual(app.split.separators.length, 2, 'each line between two columns moves')
    assert.deepEqual(app.mailboxTitles, [
      'Inbox',
      'Drafts',
      'Sent',
      'Archive',
      'Trash',
      'Work',
      'Travel',
      'Receipts',
    ])
    assert.dom(app.mailbox('Inbox')).hasAttribute('aria-current', 'page')
    assert.dom(app.mailbox('Inbox')).includesText('3', 'the folder shows its unread count')

    assert.dom(app.list).hasAttribute('aria-label', 'Messages')
    assert.strictEqual(app.options.length, 12)
    assert.strictEqual(app.selected, 'Contract draft for review')
    assert.strictEqual(app.subject, 'Contract draft for review')

    await click(app.options[3]!)
    assert.strictEqual(app.subject, 'Receipt for your order 48213', 'a click shows the message')

    await app.unread.click()
    assert.strictEqual(app.options.length, 3, 'the filter leaves the unread messages')
    await app.unread.click()
    await app.search.fillIn('lisbon')
    assert.strictEqual(app.options.length, 1, 'the search filters the messages')
    await app.search.clear()

    await click(app.mailbox('Travel'))
    assert.strictEqual(app.title, 'Travel')
    assert.strictEqual(app.options.length, 3, 'a label is a mailbox too')
    assert.strictEqual(app.subject, 'Your booking to Lisbon is confirmed')

    const before = app.split.widthOf('content')
    await app.split.pressSeparator(1, 'ArrowRight')
    assert.ok(app.split.widthOf('content') > before, 'the arrow keys move a divider')

    await app.reply.fillIn('Thank you.')
    await app.send.click()
    assert.dom(app.replyStatus).includesText('Reply sent')
    await a11yAudit()
  })

  test('the keyboard: the arrows move the selection in the list, and in the toolbar', async function (assert) {
    await render(<template><WebMail /></template>)
    const app = new Shell()
    const tabStops = () => app.options.filter(option => option.tabIndex === 0)
    assert.strictEqual(tabStops().length, 1, 'the list is one tab stop')

    app.options[0]!.focus()
    await triggerKeyEvent(app.list, 'keydown', 'ArrowDown')
    assert.strictEqual(app.selected, 'Your booking to Lisbon is confirmed')
    assert.strictEqual(app.subject, 'Your booking to Lisbon is confirmed', 'the message follows')
    assert.strictEqual(document.activeElement, app.options[1], 'focus moves with the selection')
    assert.deepEqual(tabStops(), [app.options[1]])

    await triggerKeyEvent(app.list, 'keydown', 'End')
    assert.strictEqual(app.selected, 'Lunch on Friday?')
    await triggerKeyEvent(app.list, 'keydown', 'ArrowDown')
    assert.strictEqual(app.selected, 'Lunch on Friday?', 'the selection stops at the end')
    await triggerKeyEvent(app.list, 'keydown', 'ArrowUp')
    assert.strictEqual(app.selected, 'Welcome to the platform team')
    await triggerKeyEvent(app.list, 'keydown', 'Home')
    assert.strictEqual(app.selected, 'Contract draft for review')

    assert.strictEqual(app.toolbar.label, 'Message actions')
    assert.deepEqual(app.toolbar.labels, [
      'Reply',
      'Reply all',
      'Forward',
      'Archive',
      'Delete',
      'Mark as unread',
    ])
    await app.toolbar.focus()
    await app.toolbar.press('ArrowRight')
    assert.strictEqual(app.toolbar.focusedLabel, 'Reply all')
    await a11yAudit()
  })

  test('on a phone: a stack of the mailboxes, the messages and the message', async function (assert) {
    const app = new Shell({ within: await phoneFrame('web-mail') })
    await waitUntil(() => app.split.isCompact)
    assert.strictEqual(app.split.compactColumn, 'sidebar', 'the mailboxes are the first screen')
    assert.strictEqual(app.split.backButton, null)
    assert.ok(app.mailbox('Sent').getBoundingClientRect().height >= 44, 'a 44px target')

    await click(app.mailbox('Sent'))
    assert.strictEqual(app.split.compactColumn, 'content', 'a mailbox shows its messages')
    assert.strictEqual(app.title, 'Sent')
    assert.strictEqual(app.options.length, 2)

    await click(app.options[1]!)
    assert.strictEqual(app.split.compactColumn, 'detail', 'a message shows in its own screen')
    assert.strictEqual(app.subject, 'Booking request for June')

    await app.split.back()
    assert.strictEqual(app.split.compactColumn, 'content', 'back returns to the messages')
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.split.backButton!.getBoundingClientRect().height >= 44)
    assert.ok(app.split.backButton!.getBoundingClientRect().height >= 44, 'a 44px target')
    await app.split.back()
    assert.strictEqual(app.split.compactColumn, 'sidebar', 'and then to the mailboxes')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the mailboxes are on the right, then the messages, then the message', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebMail /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const mailboxes = app.split.sidebar.getBoundingClientRect()
    const messages = app.split.content.getBoundingClientRect()
    const message = app.split.detail.getBoundingClientRect()
    assert.ok(mailboxes.left >= messages.right - 1, 'the mailboxes start where the messages end')
    assert.ok(messages.left >= message.right - 1, 'the messages start where the message ends')
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><WebMail /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().header, '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the header is glass')
    assert.dom(new Shell().split.sidebar).hasClass('jn-material', 'the mailboxes are a material')
    await a11yAudit()

    await render(<template><WebMail /></template>)
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    await a11yAudit()
  })
})
