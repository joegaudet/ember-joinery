import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  InputGroupHarness,
  InspectorHarness,
  MessageHarness,
  MessageScrollerHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  TabBarHarness,
  child,
} from '@ember-joinery/test-support'
import WebChat from 'docs-app/examples/web-chat'
import { Example } from 'docs-app/components/example'

/** Renders the example in its 375px frame, and gives the body of the frame's document. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  await click('[data-test-example-width="375"]')
  const frame = () => find('iframe[width="375"]') as HTMLIFrameElement | null
  await waitUntil(() => frame()?.contentDocument?.querySelector('[data-test-jn="tab-bar"]'))
  return frame()!.contentDocument!.body
}

/** The shell, as a page object: the frame is its root. */
class Shell extends AppShellHarness {
  @child(InspectorHarness, 'details') declare inspector: InspectorHarness
  @child(MessageScrollerHarness) declare scroller: MessageScrollerHarness
  @child(InputGroupHarness) declare composer: InputGroupHarness
  @child(TabBarHarness) declare tabs: TabBarHarness
  @child(NavigationStackHarness) declare stack: NavigationStackHarness
  @child(NavigationBarHarness) declare bar: NavigationBarHarness

  /** The number of `<main>` and of `<h1>` elements in the shell. */
  count(tag: 'main' | 'h1'): number {
    return this.element.querySelectorAll(tag).length
  }

  /** The name of a conversation's link. */
  name(link: Element): string {
    return link.querySelector('[data-name]')!.textContent!.trim()
  }

  /** The links of the conversations: in the sidebar, or in the first screen of the Chats tab. */
  get channels(): HTMLElement[] {
    const region = this.has('sidebar') ? this.sidebar : this.main
    return [...region.querySelectorAll<HTMLElement>('ul a')]
  }

  get channelNames(): string[] {
    return this.channels.map(link => this.name(link))
  }

  channel(label: string): HTMLElement {
    return this.channels.find(link => this.name(link) === label)!
  }

  /** The bar of the conversation: its name and the inspector's trigger. */
  get conversationBar(): HTMLElement {
    return this.main.querySelector<HTMLElement>('[data-conversation-bar]')!
  }

  /** The heading of the conversation, in its bar. */
  get conversationTitle(): HTMLElement {
    return this.conversationBar.querySelector<HTMLElement>('h1')!
  }

  get messages(): MessageHarness[] {
    return this.scroller.findAll(MessageHarness)
  }

  async send(text: string): Promise<void> {
    await this.composer.fillIn(text)
    await this.composer.find(ButtonHarness).click()
    await this.scroller.settle()
  }
}

module('Example | web-chat', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: the conversations, one conversation and its details', async function (assert) {
    await render(<template><WebChat /></template>)
    const app = new Shell()
    assert.true(app.isFullscreen)
    assert.dom(app.sidebar).hasAttribute('aria-label', 'Chats')
    assert.dom(app.sidebar).includesText('Lanternworks')
    assert.strictEqual(app.count('main'), 1)
    assert.strictEqual(app.count('h1'), 1)

    assert.deepEqual(app.channelNames, [
      'general',
      'design',
      'support',
      'launch',
      'Mateo Rossi',
      'Aiko Sato',
      'Lena Fischer',
    ])
    assert.dom(app.channel('general')).hasAttribute('aria-current', 'page')
    assert.dom(app.channel('design')).includesText('3', 'a conversation shows its unread count')
    assert.dom(app.conversationTitle).includesText('general')

    await app.scroller.settle()
    assert.strictEqual(app.scroller.label, 'Messages in general')
    assert.strictEqual(app.messages.length, 14)
    assert.dom(app.scroller.content).hasAttribute('role', 'log', 'new messages are announced')
    assert.strictEqual(app.messages[0]!.align, 'start')
    assert.strictEqual(app.messages[3]!.align, 'end', "the user's own messages are at the end")

    await app.send('The plants are watered.')
    assert.strictEqual(app.messages.length, 15, 'the composer adds a message')
    assert.true(app.messages[14]!.text.includes('The plants are watered.'))
    assert.strictEqual(app.messages[14]!.align, 'end')
    assert.strictEqual(app.composer.value, '', 'the composer is empty again')

    assert.true(app.inspector.isOpen)
    assert.strictEqual(app.inspector.label, 'Conversation details')
    assert.dom(app.inspector.pane).includesText('News for the whole company.')
    assert.dom(app.inspector.pane).includesText('Members (5)')
    await a11yAudit()

    await click(app.channel('design'))
    assert.dom(app.channel('design')).hasAttribute('aria-current', 'page')
    assert.dom(app.conversationTitle).includesText('design')
    await app.scroller.settle()
    assert.strictEqual(app.messages.length, 5)
    assert.dom(app.inspector.pane).includesText('Members (3)')

    await app.inspector.toggle()
    assert.false(app.inspector.isOpen, 'the trigger closes the details')
    await a11yAudit()
  })

  test('on a phone: a tab bar, and the Chats tab is a stack', async function (assert) {
    const app = new Shell({ within: await phoneFrame('web-chat') })
    assert.false(app.has('sidebar'), 'no sidebar')
    assert.true(app.footer.contains(app.tabs.element), 'the tab bar is in the footer')
    assert.deepEqual(app.tabs.labels, ['Chats', 'Mentions', 'Search', 'You'])
    assert.strictEqual(app.tabs.current, 'Chats')
    assert.strictEqual(app.tabs.badgeOf('Mentions'), '2')
    assert.strictEqual(app.bar.title, 'Chats')
    assert.strictEqual(app.stack.depth, 0)
    assert.strictEqual(app.channels.length, 7, 'the Chats tab is the list of conversations')
    assert.ok(app.channel('support').getBoundingClientRect().height >= 44, 'a 44px target')

    await click(app.channel('support'))
    assert.strictEqual(app.stack.depth, 1, 'a conversation is on the stack')
    assert.dom(app.conversationTitle).includesText('support')
    assert.strictEqual(app.stack.backLabel, 'Chats')
    await app.scroller.settle()
    assert.strictEqual(app.messages.length, 4)
    assert.strictEqual(app.count('h1'), 1)

    await waitUntil(() => app.inspector.isCompact)
    assert.false(app.inspector.isOpen, 'the details are a sheet, closed')
    await app.inspector.toggle()
    assert.true(app.inspector.sheet.isOpen)
    await app.inspector.sheet.close()

    await app.stack.back()
    assert.strictEqual(app.stack.depth, 0)
    assert.strictEqual(app.bar.title, 'Chats', 'back returns to the list')

    await app.tabs.select('Mentions')
    assert.strictEqual(app.tabs.current, 'Mentions')
    assert.strictEqual(app.bar.title, 'Mentions')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right, and the details are on the left', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebChat /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const nav = app.sidebar.getBoundingClientRect()
    const content = app.inspector.content.getBoundingClientRect()
    const pane = app.inspector.pane!.getBoundingClientRect()
    assert.ok(nav.left >= content.right - 1, 'the sidebar starts where the conversation ends')
    assert.ok(pane.right <= content.left + 1, 'the details end where the conversation starts')
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><WebChat /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().conversationBar, '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the bar blurs the messages under it')
    assert.dom(new Shell().sidebar).hasClass('jn-material', 'the sidebar is a material')
    assert.dom(new Shell().inspector.pane).hasClass('jn-material', 'the details are a material')
    await a11yAudit()

    await render(<template><WebChat /></template>)
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    await a11yAudit()
  })
})
