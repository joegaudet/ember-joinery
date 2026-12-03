import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  ButtonHarness,
  InputHarness,
  LabelHarness,
  SplitViewHarness,
  SwitchHarness,
  TitleBarHarness,
  WindowFrameHarness,
  child,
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

module('Example | macos-settings-sidebar', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a list of panes, a pane of grouped rows, and a history', async function (assert) {
    await render(
      <template>
        <div style="width: 1100px"><MacosSettingsSidebar /></div>
      </template>,
    )
    const app = new Shell()
    assert.true(app.isFill)
    assert.deepEqual(app.view.columnNames, ['sidebar', 'detail'])
    assert.strictEqual(app.view.sidebar.tagName, 'NAV')
    assert.strictEqual(app.mainLandmarks, 1)
    assert.strictEqual(app.topHeadings, 1)
    assert.strictEqual(app.bar.controls, 'none')

    assert.deepEqual(app.links.map(text), [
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
    assert.dom(app.link('General')).hasAttribute('aria-current', 'page')
    assert.strictEqual(app.bar.title, 'General')
    assert.deepEqual(app.rows, [
      'Open at login',
      'Show in the menu bar',
      'Default view',
      'Language',
      'Region',
      'First day of the week',
    ])
    const first = new SwitchHarness({ within: app.view.detail })
    assert.strictEqual(first.label, 'Open at login', 'the label names the control')
    assert.true(first.isChecked)
    await first.toggle()
    assert.false(first.isChecked)

    assert.true(app.history('Back').isDisabled, 'no history at the start')
    assert.true(app.history('Forward').isDisabled)
    await app.openPane('Network')
    assert.strictEqual(app.bar.title, 'Network')
    assert.dom(app.link('Network')).hasAttribute('aria-current', 'page')
    await app.openPane('Sound')
    assert.strictEqual(app.bar.title, 'Sound')
    await app.history('Back').click()
    assert.strictEqual(app.bar.title, 'Network', 'Back shows the pane before')
    await app.history('Back').click()
    assert.strictEqual(app.bar.title, 'General')
    assert.false(
      new SwitchHarness({ within: app.view.detail }).isChecked,
      'a pane keeps its values',
    )
    await app.history('Forward').click()
    assert.strictEqual(app.bar.title, 'Network', 'Forward shows the pane after')

    await app.search.fillIn('no')
    assert.deepEqual(app.links.map(text), ['Notifications'], 'the field searches the panes')
    await app.search.fillIn('')
    await a11yAudit()
  })

  test('on a phone: the list of panes is the first screen, and Back returns to it', async function (assert) {
    const page = await phoneFrame('macos-settings-sidebar')
    const app = new Shell({ within: page })
    await waitUntil(() => app.view.isCompact)
    assert.deepEqual(app.view.columnNames, ['sidebar'], 'a stack: the list first')
    assert.ok(app.link('Sound').getBoundingClientRect().height >= 44, 'a touch target of 44px')

    await app.openPane('Sound')
    assert.deepEqual(app.view.columnNames, ['detail'], 'then the pane')
    assert.strictEqual(app.bar.title, 'Sound')
    assert.strictEqual(
      getComputedStyle(app.history('Back').element).display,
      'none',
      'no history here',
    )
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.view.backButton!.getBoundingClientRect().height >= 44)
    assert.ok(app.view.backButton!.getBoundingClientRect().height >= 44, 'a touch target of 44px')

    await app.view.back()
    assert.deepEqual(app.view.columnNames, ['sidebar'])
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the list of panes is on the right of the pane', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 1100px"><MacosSettingsSidebar /></div>
        </DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const nav = app.view.sidebar.getBoundingClientRect()
    const content = app.view.detail.getBoundingClientRect()
    assert.ok(nav.left >= content.right - 1, 'the sidebar starts where the pane ends')
    const label = app.rowLabels[0]!.element.getBoundingClientRect()
    const control = new SwitchHarness({ within: app.view.detail }).element.getBoundingClientRect()
    assert.ok(label.left >= control.right - 1, 'the label of a row is on the right of its control')
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass" style="width: 1100px"><MacosSettingsSidebar /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().bar.element, '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the title bar blurs what scrolls under it')
    assert.dom(new Shell().view.sidebar).hasClass('jn-material', 'the sidebar is a material')
    assert
      .dom(new Shell().view.sidebar)
      .hasAttribute('data-material-blending', 'behind-window', 'for native vibrancy')
    await a11yAudit()

    await render(
      <template>
        <div style="width: 1100px"><MacosSettingsSidebar /></div>
      </template>,
    )
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    await a11yAudit()
  })
})
