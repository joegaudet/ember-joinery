import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render, settled, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  ButtonHarness,
  DocumentHarness,
  InputHarness,
  LabelHarness,
  SplitViewHarness,
  SwitchHarness,
  TitleBarHarness,
  WindowFrameHarness,
  child,
  the,
  setupSystemRail,
} from '@ember-joinery/test-support'
import MacosSettingsSidebar from 'docs-app/examples/macos-settings-sidebar'
import { Example } from 'docs-app/components/example'

const text = (element: Element) => (element.textContent ?? '').replace(/\s+/g, ' ').trim()

/** The shell, as a page object: the window is its root, and the split view is in its body. */
class Shell extends WindowFrameHarness {
  @child(SplitViewHarness) declare view: SplitViewHarness
  @child(TitleBarHarness, 'main') declare bar: TitleBarHarness
  @child(InputHarness) declare search: InputHarness

  /** The links of the panes, in order. */
  get links(): HTMLElement[] {
    return [...this.view.sidebar.querySelectorAll<HTMLElement>('a')]
  }

  link(name: string): HTMLElement {
    return this.links.find(link => text(link) === name)!
  }

  /** Opens a pane with its link. */
  async openPane(name: string): Promise<void> {
    await click(this.link(name))
  }

  /** A button of the history: `Back` or `Forward`. */
  history(label: 'Back' | 'Forward'): ButtonHarness {
    return this.bar.findAll(ButtonHarness).find(button => button.label === label)!
  }

  /** The label of each row of the pane, in order. */
  get rowLabels(): LabelHarness[] {
    return this.view.findAll(LabelHarness).filter(label => this.view.detail.contains(label.element))
  }

  /** The text of the label of each row of the pane, in order. */
  get rows(): string[] {
    return this.rowLabels.map(label => label.text)
  }

  /** The names of the links, in order. */
  get linkNames(): string[] {
    return this.links.map(text)
  }

  /** The height of the Back button of the split view. */
  get backButtonHeight(): number {
    return this.view.backButton!.getBoundingClientRect().height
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

/** The guide's example frame: its width switcher, and the page in its 375px frame. */
class GuideFrame extends DocumentHarness {
  get phone(): HTMLIFrameElement | null {
    return this.element.querySelector<HTMLIFrameElement>('iframe[width="375"]')
  }

  /** Shows the example at 375px, and gives the frame's body once `ready` renders in it. */
  async phoneBody(ready: string): Promise<HTMLElement> {
    await click(this.element.querySelector<HTMLElement>('[data-test-example-width="375"]')!)
    await waitUntil(() => this.phone?.contentDocument?.querySelector(ready))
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
  return new GuideFrame().phoneBody('[data-jn-split-view]')
}

module('Example | macos-settings-sidebar', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a list of panes, a pane of grouped rows, and a history', async function () {
    await render(
      <template>
        <div style="width: 1100px"><MacosSettingsSidebar /></div>
      </template>,
    )
    const app = new Shell()
    await app.read('isFill').should.be.true()
    await app.view.read('columnNames').should.eql(['sidebar', 'detail'])
    await app.view.tagNameOf('sidebar').should.equal('nav')
    await app.read('mainLandmarks').should.equal(1)
    await app.read('topHeadings').should.equal(1)
    await app.bar.read('controls').should.equal('none')

    await app
      .read('linkNames')
      .should.eql([
        'General',
        'Appearance',
        'Notifications',
        'Sound',
        'Network',
        'Privacy',
        'Accounts',
        'Storage',
        'Keyboard',
        'Updates',
      ])
    await app.attributeOf(app.link('General'), 'aria-current').should.equal('page')
    await app.bar.read('title').should.equal('General')
    await app
      .read('rows')
      .should.eql([
        'Open at login',
        'Show in the menu bar',
        'Default view',
        'Language',
        'Region',
        'First day of the week',
      ])
    const first = new SwitchHarness({ within: app.view.detail })
    // the label names the control
    await first.read('label').should.equal('Open at login')
    await first.read('isChecked').should.be.true()
    await first.toggle()
    await first.read('isChecked').should.be.false()

    // no history at the start
    await app.history('Back').read('isDisabled').should.be.true()
    await app.history('Forward').read('isDisabled').should.be.true()
    await app.openPane('Network')
    await app.bar.read('title').should.equal('Network')
    await app.attributeOf(app.link('Network'), 'aria-current').should.equal('page')
    await app.openPane('Sound')
    await app.bar.read('title').should.equal('Sound')
    await app.history('Back').click()
    // Back shows the pane before
    await app.bar.read('title').should.equal('Network')
    await app.history('Back').click()
    await app.bar.read('title').should.equal('General')
    // a pane keeps its values
    await new SwitchHarness({ within: app.view.detail }).read('isChecked').should.be.false()
    await app.history('Forward').click()
    // Forward shows the pane after
    await app.bar.read('title').should.equal('Network')

    await app.search.fillIn('no')
    // the field searches the panes
    await app.read('linkNames').should.eql(['Notifications'])
    await app.search.fillIn('')
    await a11yAudit()
  })

  test('on a phone: the list of panes is the first screen, and Back returns to it', async function () {
    const page = await phoneFrame('macos-settings-sidebar')
    const app = new Shell({ within: page })
    await waitUntil(() => app.view.isCompact)
    // a stack: the list first
    await app.view.read('columnNames').should.eql(['sidebar'])
    // a touch target of 44px
    await the((await app.boxOf(app.link('Sound'))).height >= 44).should.be.true()

    await app.openPane('Sound')
    // then the pane
    await app.view.read('columnNames').should.eql(['detail'])
    await app.bar.read('title').should.equal('Sound')
    // no history here
    await app.history('Back').styleOf('element', 'display').should.equal('none')
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.backButtonHeight >= 44)
    // a touch target of 44px
    await the((await app.view.boxOf('backButton')).height >= 44).should.be.true()

    await app.view.back()
    await app.view.read('columnNames').should.eql(['sidebar'])
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the list of panes is on the right of the pane', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 1100px"><MacosSettingsSidebar /></div>
        </DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const nav = await app.view.boxOf('sidebar')
    const content = await app.view.boxOf('detail')
    // the sidebar starts where the pane ends
    await the(nav.left >= content.right - 1).should.be.true()
    const label = await app.rowLabels[0]!.boxOf()
    const control = await new SwitchHarness({ within: app.view.detail }).boxOf()
    // the label of a row is on the right of its control
    await the(label.left >= control.right - 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass" style="width: 1100px"><MacosSettingsSidebar /></div>
      </template>,
    )
    // the title bar blurs what scrolls under it
    await new Shell().bar.styleOf('element', 'backdrop-filter', '::before').should.match(/blur/)
    // the sidebar is a material
    await new Shell().view.classesOf('sidebar').should.include('jn-material')
    // for native vibrancy
    await new Shell().view
      .attributeOf('sidebar', 'data-material-blending')
      .should.equal('behind-window')
    await a11yAudit()

    await render(
      <template>
        <div style="width: 1100px"><MacosSettingsSidebar /></div>
      </template>,
    )
    // no glass without the attribute
    await new Shell().bar.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | macos-settings-sidebar | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const rail = setupSystemRail(hooks)

  test('the window has an empty rail: the history and the search stay in place', async function (assert) {
    await render(<template><MacosSettingsSidebar /></template>)
    const app = new Shell()
    assert.true(app.hasShellToolbar, 'the window renders the rail')
    assert.strictEqual(app.shellToolbar.controls.length, 0)
    assert.strictEqual(app.shellToolbar.items.length, 0)
    assert.dom('[data-history="back"]', app.bar.element).exists('the history stays')
    await a11yAudit()

    rail.set(false)
    await settled()
    assert.false(app.hasShellToolbar)
  })
})
