import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, getRootElement, render, settled, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  Harness,
  InputGroupHarness,
  InspectorHarness,
  MessageHarness,
  MessageScrollerHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  TabBarHarness,
  child,
  setupSystemRail,
  the,
} from '@ember-joinery/test-support'
import WebChat from 'docs-app/examples/web-chat'
import { Example } from 'docs-app/components/example'

/** The `aria-label` of each element, or its text. */
const names = (elements: Element[]) =>
  elements.map(element => element.getAttribute('aria-label') ?? element.textContent!.trim())

/** The names of the buttons in an element. */
const buttons = (within: Element) => names([...within.querySelectorAll('button')])

/** The guide's example block: its width switcher, and the frame that it renders in. */
class ExampleBlock extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The body of the frame at `width` once it shows `ready`, or `null` until then. */
  frameBody(width: number, ready: string): HTMLElement | null {
    const frame = this.element.querySelector<HTMLIFrameElement>(`iframe[width="${width}"]`)
    const body = frame?.contentDocument?.body
    return body?.querySelector(ready) ? body : null
  }

  /** Shows the example at `width`, and gives the body of its frame once it shows `ready`. */
  async showAt(width: number, ready: string): Promise<HTMLElement> {
    await click(this.element.querySelector(`[data-test-example-width="${width}"]`)!)
    await waitUntil(() => this.frameBody(width, ready))
    return this.frameBody(width, ready)!
  }
}

/** Renders the example in its 375px frame, and gives the body of the frame's document. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new ExampleBlock().showAt(375, '[data-test-jn="tab-bar"]')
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

  /** Whether the tab bar is inside the footer. */
  get tabBarInFooter(): boolean {
    return this.footer.contains(this.tabs.element)
  }

  async send(text: string): Promise<void> {
    await this.composer.fillIn(text)
    await this.composer.find(ButtonHarness).click()
    await this.scroller.settle()
  }
}

module('Example | web-chat', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: the conversations, one conversation and its details', async function () {
    await render(<template><WebChat /></template>)
    const app = new Shell()
    await app.read('isFullscreen').should.be.true()
    await app.attributeOf('sidebar', 'aria-label').should.equal('Chats')
    await app.textOf('sidebar').should.include('Lanternworks')
    await app.read('count', 'main').should.equal(1)
    await app.read('count', 'h1').should.equal(1)

    await app
      .read('channelNames')
      .should.eql([
        'general',
        'design',
        'support',
        'launch',
        'Mateo Rossi',
        'Aiko Sato',
        'Lena Fischer',
      ])
    await app.attributeOf(app.channel('general'), 'aria-current').should.equal('page')
    // a conversation shows its unread count
    await app.textOf(app.channel('design')).should.include('3')
    await app.textOf('conversationTitle').should.include('general')

    await app.scroller.settle()
    await app.scroller.read('label').should.equal('Messages in general')
    await app.read('messages').should.have.length(14)
    // new messages are announced
    await app.scroller.attributeOf('content', 'role').should.equal('log')
    await app.messages[0]!.read('align').should.equal('start')
    // the user's own messages are at the end
    await app.messages[3]!.read('align').should.equal('end')

    await app.send('The plants are watered.')
    // the composer adds a message
    await app.read('messages').should.have.length(15)
    await app.messages[14]!.read('text').should.include('The plants are watered.')
    await app.messages[14]!.read('align').should.equal('end')
    // the composer is empty again
    await app.composer.read('value').should.equal('')

    await app.inspector.read('isOpen').should.be.true()
    await app.inspector.read('label').should.equal('Conversation details')
    await app.inspector.textOf('pane').should.include('News for the whole company.')
    await app.inspector.textOf('pane').should.include('Members (5)')
    await a11yAudit()

    await click(app.channel('design'))
    await app.attributeOf(app.channel('design'), 'aria-current').should.equal('page')
    await app.textOf('conversationTitle').should.include('design')
    await app.scroller.settle()
    await app.read('messages').should.have.length(5)
    await app.inspector.textOf('pane').should.include('Members (3)')

    await app.inspector.toggle()
    // the trigger closes the details
    await app.inspector.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('on a phone: a tab bar, and the Chats tab is a stack', async function () {
    const app = new Shell({ within: await phoneFrame('web-chat') })
    // no sidebar
    await the(app.has('sidebar')).should.be.false()
    // the tab bar is in the footer
    await app.read('tabBarInFooter').should.be.true()
    await app.tabs.read('labels').should.eql(['Chats', 'Mentions', 'Search', 'You'])
    await app.tabs.read('current').should.equal('Chats')
    await app.tabs.read('badgeOf', 'Mentions').should.equal('2')
    await app.bar.read('title').should.equal('Chats')
    await app.stack.read('depth').should.equal(0)
    // the Chats tab is the list of conversations
    await app.read('channels').should.have.length(7)
    // a 44px target
    await the((await app.boxOf(app.channel('support'))).height >= 44).should.be.true()

    await click(app.channel('support'))
    // a conversation is on the stack
    await app.stack.read('depth').should.equal(1)
    await app.textOf('conversationTitle').should.include('support')
    await app.stack.read('backLabel').should.equal('Chats')
    await app.scroller.settle()
    await app.read('messages').should.have.length(4)
    await app.read('count', 'h1').should.equal(1)

    await waitUntil(() => app.inspector.isCompact)
    // the details are a sheet, closed
    await app.inspector.read('isOpen').should.be.false()
    await app.inspector.toggle()
    await app.inspector.sheet.read('isOpen').should.be.true()
    await app.inspector.sheet.close()

    await app.stack.back()
    await app.stack.read('depth').should.equal(0)
    // back returns to the list
    await app.bar.read('title').should.equal('Chats')

    await app.tabs.select('Mentions')
    await app.tabs.read('current').should.equal('Mentions')
    await app.bar.read('title').should.equal('Mentions')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right, and the details are on the left', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebChat /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const nav = await app.boxOf('sidebar')
    const content = await app.inspector.boxOf('content')
    const pane = await app.inspector.boxOf('pane')
    // the sidebar starts where the conversation ends
    await the(nav.left >= content.right - 1).should.be.true()
    // the details end where the conversation starts
    await the(pane.right <= content.left + 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebChat /></div>
      </template>,
    )
    // the bar blurs the messages under it
    await new Shell()
      .styleOf('conversationBar', 'backdrop-filter', '::before')
      .should.include('blur')
    // the sidebar is a material
    await new Shell().classesOf('sidebar').should.include('jn-material')
    // the details are a material
    await new Shell().inspector.classesOf('pane').should.include('jn-material')
    await a11yAudit()

    await render(<template><WebChat /></template>)
    // no glass without the attribute
    await new Shell().styleOf('conversationBar', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-chat | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const rail = setupSystemRail(hooks)

  test('the inspector trigger goes to the rail, and comes back without it', async function (assert) {
    await render(<template><WebChat /></template>)
    const app = new Shell()
    assert.true(app.hasShellToolbar)
    assert.deepEqual(names(app.shellToolbar.controls), ['Toggle the details'])
    assert.deepEqual(app.shellToolbar.items, [], 'the conversation has no main actions')
    assert.deepEqual(buttons(app.conversationBar), [], 'the bar has no trigger')
    await a11yAudit()

    rail.set(false)
    await settled()
    assert.false(app.hasShellToolbar)
    assert.deepEqual(buttons(app.conversationBar), ['Toggle the details'], 'back in the bar')
  })
})
