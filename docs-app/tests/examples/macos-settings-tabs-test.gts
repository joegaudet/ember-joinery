import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, getRootElement, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  DocumentHarness,
  SwitchHarness,
  TabsHarness,
  TitleBarHarness,
  WindowFrameHarness,
  child,
  the,
  setupSystemRail,
} from '@ember-joinery/test-support'
import MacosSettingsTabs from 'docs-app/examples/macos-settings-tabs'
import { Example } from 'docs-app/components/example'

const text = (element: Element) => (element.textContent ?? '').replace(/\s+/g, ' ').trim()

/** The shell, as a page object: the tabs are its root, and the window is in them. */
class Shell extends TabsHarness {
  @child(WindowFrameHarness) declare frame: WindowFrameHarness
  @child(TitleBarHarness) declare bar: TitleBarHarness

  /** The backdrop that the window is on. */
  get backdrop(): HTMLElement {
    return this.element.closest<HTMLElement>('[data-backdrop]')!
  }

  /** The icon of a tab. */
  iconOf(value: string): SVGElement {
    return this.trigger(value).querySelector('svg')!
  }

  /** The text of a tab, below its icon. */
  labelOf(value: string): HTMLElement {
    return this.trigger(value).querySelector('span')!
  }

  /** The text of each tab, in order. */
  get triggerTexts(): string[] {
    return this.triggers.map(text)
  }

  /** Whether the window is as wide as the page it is in. */
  get fillsWidth(): boolean {
    const frame = this.frame.element
    return frame.getBoundingClientRect().width === frame.ownerDocument.body.clientWidth
  }

  /** Whether the window is as tall as the page it is in, or taller. */
  get fillsHeight(): boolean {
    const frame = this.frame.element
    return frame.getBoundingClientRect().height >= frame.ownerDocument.documentElement.clientHeight
  }

  /** The number of `main` landmarks in the window. */
  get mainLandmarks(): number {
    return this.frame.element.querySelectorAll('main').length
  }

  /** The number of `h1` headings in the window. */
  get topHeadings(): number {
    return this.frame.element.querySelectorAll('h1').length
  }
}

/** The guide's example: its width switcher, and the frame that shows the example at 375px. */
class ExampleFrame extends DocumentHarness {
  get phoneWidth(): HTMLElement | null {
    return getRootElement().querySelector('[data-test-example-width="375"]')
  }

  get phone(): HTMLIFrameElement | null {
    return getRootElement().querySelector('iframe[width="375"]')
  }

  /** Switches to 375px, and gives the frame's body once `selector` is in it. */
  async phoneBody(selector: string): Promise<HTMLElement> {
    await click(this.phoneWidth!)
    await waitUntil(() => this.phone?.contentDocument?.querySelector(selector))
    return this.phone!.contentDocument!.body
  }
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{760}} />
    </template>,
  )
  return new ExampleFrame().phoneBody('[data-jn-window-frame]')
}

module('Example | macos-settings-tabs', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a settings window with its tabs in the toolbar', async function () {
    await render(<template><MacosSettingsTabs /></template>)
    const app = new Shell()
    await app.frame.read('variant').should.equal('settings')
    // a window in the page, not the viewport
    await app.frame.read('isFill').should.be.false()
    await app.bar.read('title').should.equal('General')
    await app.bar.read('controls').should.equal('none')
    // the tabs are in the toolbar row
    await the(app.bar.toolbar!.contains(app.list)).should.be.true()
    await app.read('tabValues').should.eql(['general', 'appearance', 'accounts', 'advanced'])
    await app.read('triggerTexts').should.eql(['General', 'Appearance', 'Accounts', 'Advanced'])
    await app.read('selected').should.equal('general')
    // the pane is in the body
    await the(app.frame.body.contains(app.panel)).should.be.true()
    await app.read('mainLandmarks').should.equal(1)
    await app.read('topHeadings').should.equal(1)

    const backdrop = await app.boxOf('backdrop')
    const frame = await app.frame.boxOf()
    // the window is in the centre of its backdrop
    await the(
      Math.abs(frame.left + frame.right - backdrop.left - backdrop.right) < 4,
    ).should.be.true()
    const list = await app.boxOf('list')
    // centred tabs
    await the(Math.abs(list.left + list.right - frame.left - frame.right) < 4).should.be.true()
    const icon = await app.boxOf(app.iconOf('general'))
    const label = await app.boxOf(app.labelOf('general'))
    // the icon is over the label
    await the(icon.bottom <= label.top + 1).should.be.true()

    const startup = new SwitchHarness({ within: app.panel! })
    await startup.read('isChecked').should.be.true()
    await startup.toggle()
    // a row of the form works
    await startup.read('isChecked').should.be.false()

    await app.select('appearance')
    // the title follows the pane
    await app.bar.read('title').should.equal('Appearance')
    await app.textOf('panel').should.include('Accent colour')
    await app.press('ArrowRight')
    // the arrow keys move between the panes
    await app.read('selected').should.equal('accounts')
    await app.bar.read('title').should.equal('Accounts')
    await a11yAudit()
  })

  test('on a phone: the window fills the screen', async function () {
    const body = await phoneFrame('macos-settings-tabs')
    const app = new Shell({ within: body })
    await waitUntil(() => app.fillsWidth)
    // as wide as the screen
    await app.read('fillsWidth').should.be.true()
    // and as tall
    await app.read('fillsHeight').should.be.true()
    // a touch target of 44px
    await the((await app.boxOf(app.trigger('advanced'))).height >= 44).should.be.true()

    await app.select('advanced')
    await app.bar.read('title').should.equal('Advanced')
    await app.textOf('panel').should.include('Proxy')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the first tab is on the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><MacosSettingsTabs /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const first = await app.boxOf(app.trigger('general'))
    const last = await app.boxOf(app.trigger('advanced'))
    // the tabs run from the right
    await the(first.left >= last.right - 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><MacosSettingsTabs /></div>
      </template>,
    )
    // the title bar is glass
    await new Shell().bar.styleOf('element', 'backdrop-filter', '::before').should.include('blur')
    await a11yAudit()

    await render(<template><MacosSettingsTabs /></template>)
    // no glass without the attribute
    await new Shell().bar.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | macos-settings-tabs | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  setupSystemRail(hooks)

  test('the window does not fill the screen, so it has no rail', async function (assert) {
    await render(<template><MacosSettingsTabs /></template>)
    const app = new Shell()
    assert.false(app.frame.hasShellToolbar)
    assert.strictEqual(app.triggerTexts.length, 4, 'the tabs stay in the title bar')
    await a11yAudit()
  })
})
