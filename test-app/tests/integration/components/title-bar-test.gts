import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { getRootElement, render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, TitleBar, Toolbar } from '@ember-joinery/ember'
import {
  ButtonHarness,
  TitleBarHarness,
  ToolbarHarness,
  pseudoTranslator,
  setupTranslator,
  tab,
} from '@ember-joinery/test-support'

const box = (element: Element) => element.getBoundingClientRect()
const style = (element: Element) => getComputedStyle(element)
const region = (element: Element) => style(element).getPropertyValue('-webkit-app-region')

/** The test container is drawn scaled: a measured distance divided by this is a CSS length. */
function scale(): number {
  const container = getRootElement() as HTMLElement
  return container.getBoundingClientRect().width / container.offsetWidth
}

/** A title bar: a page object, with the button in its leading part and its mock controls. */
class Bar extends TitleBarHarness {
  /** The button in the leading part. */
  get leadingButton(): ButtonHarness {
    return new ButtonHarness({ within: this.leading! })
  }

  /** The circles of the mock window controls: close, minimize and zoom. */
  get lights(): Element[] {
    return [...this.trafficLights!.children]
  }
}

module('Integration | components | title-bar', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a header with its parts in a row', async function (assert) {
    await render(
      <template>
        <TitleBar @name="main" @inactive={{false}} as |bar|>
          <bar.Leading><Button @variant="ghost">Back</Button></bar.Leading>
          <bar.Title @subtitle="3 messages">Inbox</bar.Title>
          <bar.Center>Centre</bar.Center>
          <bar.Trailing><Button @variant="ghost">Share</Button></bar.Trailing>
        </TitleBar>
      </template>,
    )
    const bar = new TitleBarHarness('main')
    assert
      .dom(bar.element)
      .hasTagName('header')
      .hasClass('jn-material')
      .hasAttribute('data-jn-title-bar')
      .hasAttribute('data-test-jn-wrapper')
      .doesNotHaveAttribute('data-slot')
      .hasAttribute('data-material', 'bar')
      .hasAttribute('data-scroll-edge', 'hard')
      .hasAttribute('data-variant', 'unified')
      .hasAttribute('data-controls', 'none')
      .hasAttribute('data-draggable')
      .doesNotHaveAttribute('data-inactive')
    assert.strictEqual(bar.title, 'Inbox')
    assert.strictEqual(bar.subtitle, '3 messages')
    assert.strictEqual(bar.variant, 'unified')
    assert.strictEqual(bar.controls, 'none')
    assert.true(bar.isDraggable)
    assert.false(bar.isInactive)
    assert.dom(bar.titleElement).hasTagName('h1').hasAttribute('data-jn-title-bar-title')
    assert.dom(bar.leading).hasAttribute('data-jn-title-bar-leading').hasText('Back')
    assert.dom(bar.center).hasAttribute('data-jn-title-bar-center').hasText('Centre')
    assert.dom(bar.trailing).hasAttribute('data-jn-title-bar-trailing').hasText('Share')
    assert.strictEqual(bar.toolbar, null, 'no toolbar row')
    assert.strictEqual(bar.trafficLights, null, 'no mock controls')

    assert.strictEqual(style(bar.element).display, 'flex', 'the style sheet lays it out')
    assert.strictEqual(style(bar.leading!).height, '52px', 'a unified row is 3.25rem')
    assert.strictEqual(style(bar.element).borderBottomWidth, '1px', 'a hard scroll edge')
    assert.ok(box(bar.leading!).right <= box(bar.titleElement).left + 1, 'leading, then the title')
    assert.ok(box(bar.titleElement).right <= box(bar.center!).left + 1, 'then the centre')
    assert.ok(
      box(bar.element).right - box(bar.trailing!).right < 20 * scale(),
      'trailing is at the end',
    )
    await a11yAudit()
  })

  test('@variant sets the height, and expanded puts the toolbar row under the title', async function (assert) {
    await render(
      <template>
        <section aria-label="Compact">
          <TitleBar @name="compact" @variant="unified-compact" as |bar|>
            <bar.Title @as="h2">Compact</bar.Title>
          </TitleBar>
        </section>
        <section aria-label="Expanded">
          <TitleBar @name="expanded" @variant="expanded" as |bar|>
            <bar.Title @as="h2">Expanded</bar.Title>
            <bar.Toolbar>
              <Toolbar @name="tools" aria-label="Tools" as |t|>
                <Button @variant="ghost" {{t.item}}>One</Button>
                <Button @variant="ghost" {{t.item}}>Two</Button>
              </Toolbar>
            </bar.Toolbar>
          </TitleBar>
        </section>
      </template>,
    )
    const compact = new TitleBarHarness('compact')
    assert.strictEqual(compact.variant, 'unified-compact')
    assert.dom(compact.titleElement).hasTagName('h2')
    assert.strictEqual(
      style(compact.element).height,
      '39px',
      'a compact row is 2.375rem, and its line',
    )
    assert.strictEqual(
      style(compact.element).getPropertyValue('--title-bar-height').trim(),
      '2.375rem',
    )

    const expanded = new TitleBarHarness('expanded')
    assert.strictEqual(expanded.variant, 'expanded')
    assert.dom(expanded.toolbar).hasAttribute('data-jn-title-bar-toolbar')
    assert.ok(
      box(expanded.toolbar!).top >= box(expanded.titleElement).bottom - 1,
      'the toolbar row is under the title row',
    )
    assert.ok(
      Math.abs(box(expanded.toolbar!).width - box(expanded.element).width) < 40 * scale(),
      'and runs the width of the bar',
    )

    const tools = new ToolbarHarness('tools')
    await tools.focus()
    await tools.press('ArrowRight')
    assert.strictEqual(tools.focusedLabel, 'Two', 'the Toolbar keeps its arrow keys inside a part')
    await a11yAudit()
  })

  test('it is a drag region, but for its controls and the parts marked data-no-drag', async function (assert) {
    await render(
      <template>
        <section aria-label="Drag">
          <TitleBar @name="drag" as |bar|>
            <bar.Leading><Button>Back</Button></bar.Leading>
            <bar.Title @as="h2">Drag</bar.Title>
            <bar.Trailing data-no-drag>Still</bar.Trailing>
          </TitleBar>
        </section>
        <section aria-label="Fixed">
          <TitleBar @name="fixed" @draggable={{false}} as |bar|>
            <bar.Title @as="h2">Fixed</bar.Title>
          </TitleBar>
        </section>
      </template>,
    )
    const drag = new Bar('drag')
    assert.true(drag.isDraggable)
    assert.strictEqual(region(drag.element), 'drag')
    assert.strictEqual(region(drag.leadingButton.element), 'no-drag')
    assert.strictEqual(region(drag.trailing!), 'no-drag')

    const fixed = new TitleBarHarness('fixed')
    assert.false(fixed.isDraggable)
    assert.dom(fixed.element).doesNotHaveAttribute('data-draggable')
    assert.notStrictEqual(region(fixed.element), 'drag')

    await tab()
    assert.strictEqual(
      document.activeElement,
      drag.leadingButton.element,
      'Tab goes to its first control: the bar itself takes no focus',
    )
    await a11yAudit()
  })

  test('@controls="start" keeps room for the window controls, 78px or what the app set', async function (assert) {
    await render(
      <template>
        <section aria-label="Default">
          <TitleBar @name="default" @controls="start" as |bar|>
            <bar.Title @as="h2">Default</bar.Title>
          </TitleBar>
        </section>
        <section aria-label="App" style="--jn-window-controls-inset: 60px">
          <TitleBar @name="app" @controls="start" as |bar|>
            <bar.Title @as="h2">App</bar.Title>
          </TitleBar>
        </section>
        <section aria-label="None">
          <TitleBar @name="none" as |bar|>
            <bar.Title @as="h2">None</bar.Title>
          </TitleBar>
        </section>
      </template>,
    )
    assert.strictEqual(new TitleBarHarness('default').controls, 'start')
    assert.strictEqual(style(new TitleBarHarness('default').element).paddingLeft, '78px')
    assert.strictEqual(style(new TitleBarHarness('app').element).paddingLeft, '60px')
    assert.strictEqual(style(new TitleBarHarness('none').element).paddingLeft, '12px')
    await a11yAudit()
  })

  test('@controls="overlay" takes its place and size from the title bar area', async function (assert) {
    await render(
      <template>
        <div
          style="width: 600px; --jn-titlebar-x: 80px; --jn-titlebar-width: 400px; --jn-titlebar-height: 33px"
        >
          <TitleBar @name="overlay" @controls="overlay" as |bar|>
            <bar.Title>Overlay</bar.Title>
          </TitleBar>
        </div>
        <div style="width: 600px">
          <section aria-label="Tab">
            <TitleBar @name="tab" @controls="overlay" as |bar|>
              <bar.Title @as="h2">Tab</bar.Title>
            </TitleBar>
          </section>
        </div>
      </template>,
    )
    const overlay = new TitleBarHarness('overlay')
    assert.strictEqual(overlay.controls, 'overlay')
    assert.strictEqual(style(overlay.element).marginLeft, '80px')
    assert.strictEqual(style(overlay.element).width, '400px')
    assert.strictEqual(
      style(overlay.element).height,
      '34px',
      'the height of the area, and its line',
    )

    const inTab = new TitleBarHarness('tab')
    assert.strictEqual(style(inTab.element).width, '600px', 'the full width in a browser tab')
    assert.strictEqual(style(inTab.element).height, '53px', 'and its own height')
    await a11yAudit()
  })

  test('it is inactive while the window has no focus, and @inactive forces it', async function (assert) {
    await render(
      <template>
        <section aria-label="Window">
          <TitleBar @name="window" as |bar|>
            <bar.Title @as="h2">Window</bar.Title>
          </TitleBar>
        </section>
        <section aria-label="Forced">
          <TitleBar @name="forced" @inactive={{true}} as |bar|>
            <bar.TrafficLights />
            <bar.Title @as="h2">Forced</bar.Title>
          </TitleBar>
        </section>
        <section aria-label="Active">
          <TitleBar @name="active" @inactive={{false}} as |bar|>
            <bar.TrafficLights />
            <bar.Title @as="h2">Active</bar.Title>
          </TitleBar>
        </section>
      </template>,
    )
    const bar = new TitleBarHarness('window')
    const forced = new Bar('forced')
    const active = new Bar('active')

    window.dispatchEvent(new Event('blur'))
    await settled()
    assert.true(bar.isInactive, 'the window lost focus')
    assert.dom(bar.element).hasAttribute('data-inactive')
    assert.true(forced.isInactive)
    assert.false(active.isInactive, '@inactive={{false}} keeps it active')

    window.dispatchEvent(new Event('focus'))
    await settled()
    assert.false(bar.isInactive, 'the window has focus again')
    assert.true(forced.isInactive, '@inactive={{true}} keeps it inactive')

    assert.notStrictEqual(
      style(forced.titleElement).color,
      style(active.titleElement).color,
      'an inactive title is dimmed',
    )
    const [close] = forced.lights
    const [activeClose] = active.lights
    assert.notStrictEqual(
      style(close!).backgroundColor,
      style(activeClose!).backgroundColor,
      'and the mock controls lose their colours',
    )
    await a11yAudit()
  })

  test('TrafficLights draws three decorative circles', async function (assert) {
    await render(
      <template>
        <TitleBar @inactive={{false}} as |bar|>
          <bar.TrafficLights />
          <bar.Title>Mock</bar.Title>
        </TitleBar>
      </template>,
    )
    const bar = new Bar()
    const lights = bar.trafficLights!
    assert.dom(lights).hasAttribute('aria-hidden', 'true')
    assert.strictEqual(bar.lights.length, 3)
    assert.strictEqual(style(bar.lights[0]!).width, '12px')
    assert.strictEqual(style(bar.lights[0]!).borderTopLeftRadius, '9999px')
    assert.strictEqual(
      new Set(bar.lights.map(light => style(light).backgroundColor)).size,
      3,
      'close, minimize and zoom each have a colour',
    )
    assert.ok(box(lights).right <= box(bar.titleElement).left + 1, 'before the title')
    await a11yAudit()
  })

  test('@scrollEdge picks what it draws where content scrolls under it', async function (assert) {
    await render(
      <template>
        <section aria-label="Soft">
          <TitleBar @name="soft" @scrollEdge="soft" as |bar|>
            <bar.Title @as="h2">Soft</bar.Title>
          </TitleBar>
        </section>
        <section aria-label="None">
          <TitleBar @name="none" @scrollEdge="none" as |bar|>
            <bar.Title @as="h2">None</bar.Title>
          </TitleBar>
        </section>
      </template>,
    )
    assert.dom(new TitleBarHarness('soft').element).hasAttribute('data-scroll-edge', 'soft')
    const none = new TitleBarHarness('none').element
    assert.dom(none).doesNotHaveAttribute('data-scroll-edge')
    assert.strictEqual(style(none).borderBottomWidth, '0px')
    await a11yAudit()
  })

  test('it keeps clear of the top safe area', async function (assert) {
    await render(
      <template>
        <div style="--jn-safe-top: 20px">
          <TitleBar as |bar|>
            <bar.Title>Notch</bar.Title>
          </TitleBar>
        </div>
      </template>,
    )
    assert.strictEqual(style(new TitleBarHarness().element).paddingTop, '20px')
    await a11yAudit()
  })

  test('right to left, leading and the controls inset are on the right', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <TitleBar @controls="start" as |bar|>
            <bar.Leading><Button @variant="ghost">رجوع</Button></bar.Leading>
            <bar.Title>البريد</bar.Title>
            <bar.Trailing><Button @variant="ghost">مشاركة</Button></bar.Trailing>
          </TitleBar>
        </DirectionProvider>
      </template>,
    )
    const bar = new TitleBarHarness()
    assert.strictEqual(style(bar.element).paddingRight, '78px', 'the inset follows')
    assert.strictEqual(style(bar.element).paddingLeft, '12px')
    assert.ok(box(bar.leading!).left >= box(bar.titleElement).right - 1, 'leading is on the right')
    assert.ok(box(bar.trailing!).right <= box(bar.titleElement).left + 1, 'trailing on the left')
    await a11yAudit()
  })

  test('right to left, the left safe area stays on the left', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="--jn-safe-left: 40px; --jn-safe-right: 0px">
            <TitleBar @controls="start" as |bar|>
              <bar.Title>البريد</bar.Title>
            </TitleBar>
          </div>
        </DirectionProvider>
      </template>,
    )
    const bar = new TitleBarHarness()
    assert.strictEqual(style(bar.element).paddingLeft, '52px', 'the inset and the safe area')
    assert.strictEqual(style(bar.element).paddingRight, '78px', 'the controls inset only')
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('it shows no string of its own', async function (assert) {
      await render(
        <template>
          <TitleBar as |bar|>
            <bar.TrafficLights />
            <bar.Title @subtitle="⟦subtitle⟧">⟦title⟧</bar.Title>
          </TitleBar>
        </template>,
      )
      assert.deepEqual(unlocalized(), [])
    })
  })
})
