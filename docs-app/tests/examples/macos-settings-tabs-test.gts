import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  SwitchHarness,
  TabsHarness,
  TitleBarHarness,
  WindowFrameHarness,
  child,
} from '@ember-joinery/test-support'
import MacosSettingsTabs from 'docs-app/examples/macos-settings-tabs'
import { Example } from 'docs-app/components/example'

const text = (element: Element) => (element.textContent ?? '').replace(/\s+/g, ' ').trim()

/** The shell, as a page object: the tabs are its root, and the window is in them. */
class Shell extends TabsHarness {
  @child(WindowFrameHarness) declare frame: WindowFrameHarness
  @child(TitleBarHarness) declare bar: TitleBarHarness
}

module('Example | macos-settings-tabs', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a settings window with its tabs in the toolbar', async function (assert) {
    await render(<template><MacosSettingsTabs /></template>)
    const app = new Shell()
    assert.strictEqual(app.frame.variant, 'settings')
    assert.false(app.frame.isFill, 'a window in the page, not the viewport')
    assert.strictEqual(app.bar.title, 'General')
    assert.strictEqual(app.bar.controls, 'none')
    assert.true(app.bar.toolbar!.contains(app.list), 'the tabs are in the toolbar row')
    assert.deepEqual(app.tabValues, ['general', 'appearance', 'accounts', 'advanced'])
    assert.deepEqual(app.triggers.map(text), ['General', 'Appearance', 'Accounts', 'Advanced'])
    assert.strictEqual(app.selected, 'general')
    assert.true(app.frame.body.contains(app.panel), 'the pane is in the body')
    assert.strictEqual(app.frame.element.querySelectorAll('main').length, 1)
    assert.strictEqual(app.frame.element.querySelectorAll('h1').length, 1)

    const backdrop = app.element.closest('[data-backdrop]')!.getBoundingClientRect()
    const frame = app.frame.element.getBoundingClientRect()
    assert.ok(
      Math.abs(frame.left + frame.right - backdrop.left - backdrop.right) < 4,
      'the window is in the centre of its backdrop',
    )
    const list = app.list.getBoundingClientRect()
    assert.ok(Math.abs(list.left + list.right - frame.left - frame.right) < 4, 'centred tabs')
    const [icon, label] = [
      app.trigger('general').querySelector('svg')!.getBoundingClientRect(),
      app.trigger('general').querySelector('span')!.getBoundingClientRect(),
    ]
    assert.ok(icon.bottom <= label.top + 1, 'the icon is over the label')

    const startup = new SwitchHarness({ within: app.panel! })
    assert.true(startup.isChecked)
    await startup.toggle()
    assert.false(startup.isChecked, 'a row of the form works')

    await app.select('appearance')
    assert.strictEqual(app.bar.title, 'Appearance', 'the title follows the pane')
    assert.dom(app.panel).includesText('Accent colour')
    await app.press('ArrowRight')
    assert.strictEqual(app.selected, 'accounts', 'the arrow keys move between the panes')
    assert.strictEqual(app.bar.title, 'Accounts')
    await a11yAudit()
  })

  test('on a phone: the window fills the screen', async function (assert) {
    await render(
      <template>
        <Example
          @name="macos-settings-tabs"
          @title="macos-settings-tabs"
          @block={{true}}
          @blockHeight={{760}}
        />
      </template>,
    )
    await click('[data-test-example-width="375"]')
    const frame = () => find('iframe[width="375"]') as HTMLIFrameElement | null
    await waitUntil(() => frame()?.contentDocument?.querySelector('[data-jn-window-frame]'))
    const body = frame()!.contentDocument!.body
    const app = new Shell({ within: body })
    const rect = () => app.frame.element.getBoundingClientRect()
    await waitUntil(() => rect().width === body.clientWidth)
    assert.strictEqual(rect().width, body.clientWidth, 'as wide as the screen')
    assert.ok(rect().height >= body.ownerDocument.documentElement.clientHeight, 'and as tall')
    assert.ok(
      app.trigger('advanced').getBoundingClientRect().height >= 44,
      'a touch target of 44px',
    )

    await app.select('advanced')
    assert.strictEqual(app.bar.title, 'Advanced')
    assert.dom(app.panel).includesText('Proxy')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the first tab is on the right', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><MacosSettingsTabs /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const first = app.trigger('general').getBoundingClientRect()
    const last = app.trigger('advanced').getBoundingClientRect()
    assert.ok(first.left >= last.right - 1, 'the tabs run from the right')
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><MacosSettingsTabs /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().bar.element, '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the title bar is glass')
    await a11yAudit()

    await render(<template><MacosSettingsTabs /></template>)
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    await a11yAudit()
  })
})
