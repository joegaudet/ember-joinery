import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, getRootElement, render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  Harness,
  InputHarness,
  ItemHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  ToolbarHarness,
  child,
  the,
  setupSystemRail,
} from '@ember-joinery/test-support'
import IosToolbar from 'docs-app/examples/ios-toolbar'
import { Example } from 'docs-app/components/example'

/** The name of each element: its `aria-label`, else its text. */
const names = (elements: HTMLElement[]) =>
  elements.map(element => element.getAttribute('aria-label') ?? element.textContent!.trim())

/** The shell, as a page object: the frame, its stack, its bar and the toolbar at the bottom. */
class Shell extends AppShellHarness {
  @child(NavigationStackHarness) declare stack: NavigationStackHarness
  @child(NavigationBarHarness) declare bar: NavigationBarHarness
  @child(ToolbarHarness) declare tools: ToolbarHarness
  @child(InputHarness) declare search: InputHarness

  get rows(): ItemHarness[] {
    return this.findAll(ItemHarness)
  }

  /** A message in the list, by its sender. */
  row(sender: string): ItemHarness {
    return this.rows.find(row => row.title === sender)!
  }

  /** A button of the toolbar, by its name. */
  tool(label: string): ButtonHarness {
    return this.tools.findAll(ButtonHarness).find(button => button.label === label)!
  }
  /** The number of `main` landmarks in the shell. */
  get mainLandmarks(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `h1` headings in the shell. */
  get topHeadings(): number {
    return this.element.querySelectorAll('h1').length
  }

  /** Whether the toolbar is inside the footer. */
  get toolbarInFooter(): boolean {
    return this.footer.contains(this.tools.element)
  }

  /** Whether the content holds more than it shows. */
  get contentOverflows(): boolean {
    return this.main.scrollHeight > this.main.clientHeight
  }

  /** The height of the window that the shell is in. */
  get viewHeight(): number {
    return this.element.ownerDocument.defaultView!.innerHeight
  }
}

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

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{760}} />
    </template>,
  )
  return new ExampleBlock().showAt(375, '[data-test-jn="item"]')
}

module('Example | ios-toolbar', function (hooks) {
  setupRenderingTest(hooks)

  test('the wide layout: a centred column, a bar at the top and a toolbar at the bottom', async function () {
    await render(<template><IosToolbar /></template>)
    const app = new Shell()
    // only the content scrolls
    await app.read('isFullscreen').should.be.true()
    // a column of 30rem at most
    await app.styleOf('element', 'max-width').should.equal('480px')
    // in the centre
    await app
      .styleOf('element', 'margin-left')
      .should.equal(await app.styleOf('element', 'margin-right'))
    // with a border at each side
    await app.styleOf('element', 'border-left-width').should.equal('1px')
    await app.read('mainLandmarks').should.equal(1)
    await app.read('topHeadings').should.equal(1)

    await app.bar.read('title').should.equal('Inbox')
    await app.bar.read('largeTitle').should.equal('Inbox')
    // the toolbar is in the footer
    await app.read('toolbarInFooter').should.be.true()
    await app.classesOf('footer').should.include('jn-material')
    await app.attributeOf('footer', 'data-scroll-edge').should.equal('soft')
    await app.tools.read('label').should.equal('Mailbox')
    await app.tools.read('labels').should.eql(['Unread only', 'New message', 'Search mail'])
    await app.read('rows').should.have.length(12)

    await app.search.fillIn('invoice')
    await the(app.rows.map(row => row.title)).should.eql(['Fennel & Rye Bakery'])
    await app.search.clear()
    await app.tool('Unread only').click()
    await app.tool('Unread only').attributeOf('element', 'aria-pressed').should.equal('true')
    await app.read('rows').should.have.length(4)
    await app.tool('Unread only').click()

    await app.row('Ines Okafor').click()
    await app.stack.read('depth').should.equal(1)
    await app.bar.read('title').should.equal('Ines Okafor')
    await app.stack.read('backLabel').should.equal('Inbox')
    await app.tools.read('label').should.equal('Message')
    await app.tools
      .read('labels')
      .should.eql(['Archive', 'Delete', 'Move to a folder', 'Reply', 'Forward'])

    await app.tools.focus()
    await app.tools.read('focusedLabel').should.equal('Archive')
    await app.tools.press('ArrowRight')
    // one tab stop, and the arrow keys
    await app.tools.read('focusedLabel').should.equal('Delete')

    await app.tool('Archive').click()
    // the message goes, and the list returns
    await app.stack.read('depth').should.equal(0)
    await app.read('rows').should.have.length(11)
    await a11yAudit()
  })

  test('on a phone: the toolbar stays at the bottom, a message pushes a screen and Back returns', async function () {
    const page = await phoneFrame('ios-toolbar')
    const app = new Shell({ within: page })
    // the full width
    await the((await app.boxOf()).width).should.equal(375)
    // no border
    await app.styleOf('element', 'border-left-width').should.equal('0px')
    const bottom = (await app.boxOf('footer')).bottom
    // the toolbar is at the bottom of the screen
    await the(bottom).should.equal(app.viewHeight)
    // and the list scrolls under it
    await app.read('contentOverflows').should.be.true()
    for (const control of app.tools.controls) {
      // a control is a 44px target
      await the((await app.tools.boxOf(control)).height >= 44).should.be.true()
    }

    await app.row('Ines Okafor').click()
    await app.stack.read('depth').should.equal(1)
    await app.tools.read('labels').should.have.length(5)
    for (const control of app.tools.controls) {
      const { width, height } = await app.tools.boxOf(control)
      // an action is a 44px target
      await the(width >= 44 && height >= 44).should.be.true()
    }

    await app.stack.back()
    await app.stack.read('depth').should.equal(0)
    await app.bar.read('title').should.equal('Inbox')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the first action is at the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IosToolbar /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    await app.row('Ines Okafor').click()
    const first = await app.tool('Archive').boxOf()
    const last = await app.tool('Forward').boxOf()
    // the first action is on the right of the last
    await the(first.left >= last.right).should.be.true()
    const back = await app.stack.boxOf('backButton')
    const title = await app.bar.boxOf('titleElement')
    // Back is on the right of the title
    await the(back.left >= title.right).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><IosToolbar /></div>
      </template>,
    )
    // the toolbar blurs what is under it
    await new Shell().styleOf('footer', 'backdrop-filter', '::before').should.include('blur')
    // and so does the bar at the top
    await new Shell().bar.styleOf('element', 'backdrop-filter', '::before').should.include('blur')
    await a11yAudit()

    await render(<template><IosToolbar /></template>)
    // no glass without the attribute
    await new Shell().styleOf('footer', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | ios-toolbar | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const rail = setupSystemRail(hooks)

  test('the actions go to the rail, and the filter and the search stay at the bottom', async function (assert) {
    await render(<template><IosToolbar /></template>)
    const app = new Shell()
    assert.true(app.hasShellToolbar)
    assert.deepEqual(names(app.shellToolbar.items), ['Select', 'New message'])
    assert.false(names(app.bar.findAll(ButtonHarness).map(b => b.element)).includes('Select'))
    assert.deepEqual(app.tools.labels, ['Unread only', 'Search mail'])

    await app.row('Ines Okafor').click()
    assert.deepEqual(names(app.shellToolbar.items), [
      'Archive',
      'Delete',
      'Move to a folder',
      'Reply',
      'Forward',
    ])
    // the bottom row has nothing left, so it goes
    assert.dom('[data-test-jn="toolbar"]', app.element).doesNotExist()
    await a11yAudit()

    rail.set(false)
    await settled()
    assert.false(app.hasShellToolbar)
    assert.deepEqual(app.tools.labels, [
      'Archive',
      'Delete',
      'Move to a folder',
      'Reply',
      'Forward',
    ])
    await app.stack.back()
    assert.deepEqual(app.tools.labels, ['Unread only', 'New message', 'Search mail'])
    assert.true(names(app.bar.findAll(ButtonHarness).map(b => b.element)).includes('Select'))
  })
})
