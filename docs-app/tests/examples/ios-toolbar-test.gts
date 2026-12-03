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

  test('the wide layout: a centred column, a bar at the top and a toolbar at the bottom', async function (assert) {
    await render(<template><IosToolbar /></template>)
    const app = new Shell()
    assert.true(app.isFullscreen, 'only the content scrolls')
    const frame = getComputedStyle(app.element)
    assert.strictEqual(frame.maxWidth, '480px', 'a column of 30rem at most')
    assert.strictEqual(frame.marginLeft, frame.marginRight, 'in the centre')
    assert.strictEqual(frame.borderLeftWidth, '1px', 'with a border at each side')
    assert.strictEqual(app.mainLandmarks, 1)
    assert.strictEqual(app.topHeadings, 1)

    assert.strictEqual(app.bar.title, 'Inbox')
    assert.strictEqual(app.bar.largeTitle, 'Inbox')
    assert.true(app.footer.contains(app.tools.element), 'the toolbar is in the footer')
    assert.dom(app.footer).hasClass('jn-material')
    assert.dom(app.footer).hasAttribute('data-scroll-edge', 'soft')
    assert.strictEqual(app.tools.label, 'Mailbox')
    assert.deepEqual(app.tools.labels, ['Unread only', 'New message', 'Search mail'])
    assert.strictEqual(app.rows.length, 12)

    await app.search.fillIn('invoice')
    assert.deepEqual(
      app.rows.map(row => row.title),
      ['Fennel & Rye Bakery'],
    )
    await app.search.clear()
    await app.tool('Unread only').click()
    assert.dom(app.tool('Unread only').element).hasAttribute('aria-pressed', 'true')
    assert.strictEqual(app.rows.length, 4)
    await app.tool('Unread only').click()

    await app.row('Ines Okafor').click()
    assert.strictEqual(app.stack.depth, 1)
    assert.strictEqual(app.bar.title, 'Ines Okafor')
    assert.strictEqual(app.stack.backLabel, 'Inbox')
    assert.strictEqual(app.tools.label, 'Message')
    assert.deepEqual(app.tools.labels, [
      'Archive',
      'Delete',
      'Move to a folder',
      'Reply',
      'Forward',
    ])

    await app.tools.focus()
    assert.strictEqual(app.tools.focusedLabel, 'Archive')
    await app.tools.press('ArrowRight')
    assert.strictEqual(app.tools.focusedLabel, 'Delete', 'one tab stop, and the arrow keys')

    await app.tool('Archive').click()
    assert.strictEqual(app.stack.depth, 0, 'the message goes, and the list returns')
    assert.strictEqual(app.rows.length, 11)
    await a11yAudit()
  })

  test('on a phone: the toolbar stays at the bottom, a message pushes a screen and Back returns', async function (assert) {
    const page = await phoneFrame('ios-toolbar')
    const view = page.ownerDocument.defaultView!
    const app = new Shell({ within: page })
    assert.strictEqual(app.element.getBoundingClientRect().width, 375, 'the full width')
    assert.strictEqual(view.getComputedStyle(app.element).borderLeftWidth, '0px', 'no border')
    const bottom = app.footer.getBoundingClientRect().bottom
    assert.strictEqual(bottom, view.innerHeight, 'the toolbar is at the bottom of the screen')
    assert.ok(app.main.scrollHeight > app.main.clientHeight, 'and the list scrolls under it')
    for (const control of app.tools.controls) {
      assert.ok(control.getBoundingClientRect().height >= 44, 'a control is a 44px target')
    }

    await app.row('Ines Okafor').click()
    assert.strictEqual(app.stack.depth, 1)
    assert.strictEqual(app.tools.labels.length, 5)
    for (const control of app.tools.controls) {
      const { width, height } = control.getBoundingClientRect()
      assert.ok(width >= 44 && height >= 44, 'an action is a 44px target')
    }

    await app.stack.back()
    assert.strictEqual(app.stack.depth, 0)
    assert.strictEqual(app.bar.title, 'Inbox')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the first action is at the right', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IosToolbar /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    await app.row('Ines Okafor').click()
    const first = app.tool('Archive').element.getBoundingClientRect()
    const last = app.tool('Forward').element.getBoundingClientRect()
    assert.ok(first.left >= last.right, 'the first action is on the right of the last')
    const back = app.stack.backButton!.getBoundingClientRect()
    const title = app.bar.titleElement!.getBoundingClientRect()
    assert.ok(back.left >= title.right, 'Back is on the right of the title')
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><IosToolbar /></div>
      </template>,
    )
    const bottom = () => getComputedStyle(new Shell().footer, '::before')
    const top = () => getComputedStyle(new Shell().bar.element, '::before')
    assert.true(bottom().backdropFilter.includes('blur'), 'the toolbar blurs what is under it')
    assert.true(top().backdropFilter.includes('blur'), 'and so does the bar at the top')
    await a11yAudit()

    await render(<template><IosToolbar /></template>)
    assert.strictEqual(bottom().content, 'none', 'no glass without the attribute')
    await a11yAudit()
  })
})
