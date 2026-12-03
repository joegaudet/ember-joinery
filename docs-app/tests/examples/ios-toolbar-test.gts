import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  InputHarness,
  ItemHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  ToolbarHarness,
  child,
  the,
} from '@ember-joinery/test-support'
import IosToolbar from 'docs-app/examples/ios-toolbar'
import { Example } from 'docs-app/components/example'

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
  await waitUntil(() => frame()?.contentDocument?.querySelector('[data-test-jn="item"]'))
  return frame()!.contentDocument!.body
}

module('Example | ios-toolbar', function (hooks) {
  setupRenderingTest(hooks)

  test('the wide layout: a centred column, a bar at the top and a toolbar at the bottom', async function () {
    await render(<template><IosToolbar /></template>)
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

    await app.bar.read('title').should.equal('Inbox')
    await app.bar.read('largeTitle').should.equal('Inbox')
    // the toolbar is in the footer
    await the(app.footer.contains(app.tools.element)).should.be.true()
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
    const view = page.ownerDocument.defaultView!
    const app = new Shell({ within: page })
    // the full width
    await the(app.element.getBoundingClientRect().width).should.equal(375)
    // no border
    await the(view.getComputedStyle(app.element).borderLeftWidth).should.equal('0px')
    const bottom = app.footer.getBoundingClientRect().bottom
    // the toolbar is at the bottom of the screen
    await the(bottom).should.equal(view.innerHeight)
    // and the list scrolls under it
    await the(app.main.scrollHeight > app.main.clientHeight).should.be.true()
    for (const control of app.tools.controls) {
      // a control is a 44px target
      await the(control.getBoundingClientRect().height >= 44).should.be.true()
    }

    await app.row('Ines Okafor').click()
    await app.stack.read('depth').should.equal(1)
    await app.tools.read('labels').should.have.length(5)
    for (const control of app.tools.controls) {
      const { width, height } = control.getBoundingClientRect()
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
    const first = app.tool('Archive').element.getBoundingClientRect()
    const last = app.tool('Forward').element.getBoundingClientRect()
    // the first action is on the right of the last
    await the(first.left >= last.right).should.be.true()
    const back = app.stack.backButton!.getBoundingClientRect()
    const title = app.bar.titleElement!.getBoundingClientRect()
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
    const bottom = () => getComputedStyle(new Shell().footer, '::before')
    const top = () => getComputedStyle(new Shell().bar.element, '::before')
    // the toolbar blurs what is under it
    await the(bottom().backdropFilter.includes('blur')).should.be.true()
    // and so does the bar at the top
    await the(top().backdropFilter.includes('blur')).should.be.true()
    await a11yAudit()

    await render(<template><IosToolbar /></template>)
    // no glass without the attribute
    await the(bottom().content).should.equal('none')
    await a11yAudit()
  })
})
