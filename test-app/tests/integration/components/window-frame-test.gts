import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, StatusBar, TitleBar, WindowFrame } from '@ember-joinery/ember'
import {
  StatusBarHarness,
  TitleBarHarness,
  WindowFrameHarness,
  pseudoTranslator,
  setupTranslator,
  tab,
} from '@ember-joinery/test-support'

const box = (element: Element) => element.getBoundingClientRect()
const style = (element: Element) => getComputedStyle(element)

/** A frame: a page object, with the elements that the tests put in it. */
class Frame extends WindowFrameHarness {
  /** The first link in the sidebar. */
  get sidebarLink(): HTMLAnchorElement | null {
    return this.sidebar.querySelector('a')
  }

  /** The reference paragraph in the body, which has the muted colour. */
  get reference(): HTMLElement {
    return this.body.querySelector('#reference')!
  }

  /** The element in the body that has the inner radius. */
  get inner(): HTMLElement {
    return this.body.querySelector('#inner')!
  }
}

module('Integration | components | window-frame', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a labelled section with its regions in a grid', async function (assert) {
    await render(
      <template>
        <WindowFrame @name="mail" @titleId="mail-title" style="height: 300px" as |frame|>
          <frame.TitleBar>
            <TitleBar as |bar|>
              <bar.Title id="mail-title" @as="h2">Mail</bar.Title>
            </TitleBar>
          </frame.TitleBar>
          <frame.Sidebar><a href="#inbox">Inbox</a></frame.Sidebar>
          <frame.Body><Button>Compose</Button></frame.Body>
          <frame.StatusBar>
            <StatusBar as |bar|><bar.Item>3 messages</bar.Item></StatusBar>
          </frame.StatusBar>
        </WindowFrame>
      </template>,
    )
    const frame = new Frame('mail')
    assert
      .dom(frame.element)
      .hasTagName('section')
      .doesNotHaveAttribute('role')
      .hasAttribute('aria-labelledby', 'mail-title')
      .hasAttribute('data-jn-window-frame')
      .hasAttribute('data-variant', 'window')
      .hasAttribute('data-test-jn-wrapper')
      .doesNotHaveAttribute('data-fill')
      .doesNotHaveAttribute('data-inactive')
      .doesNotHaveAttribute('data-slot')
    assert.strictEqual(frame.label, 'Mail')
    assert.strictEqual(frame.variant, 'window')
    assert.false(frame.isFill)
    assert.false(frame.isInactive)
    assert.false(frame.hasFullHeightSidebar)
    assert.true(frame.has('title-bar'))
    assert.strictEqual(frame.find(TitleBarHarness).title, 'Mail')
    assert.deepEqual(frame.find(StatusBarHarness).items, ['3 messages'])

    assert.strictEqual(style(frame.element).display, 'grid', 'the style sheet lays it out')
    assert.strictEqual(style(frame.element).borderTopWidth, '1px', 'an in-page window has a border')
    assert.notStrictEqual(style(frame.element).borderTopLeftRadius, '0px', 'a radius')
    assert.notStrictEqual(style(frame.element).boxShadow, 'none', 'and a shadow')
    assert.ok(box(frame.titleBar).bottom <= box(frame.body).top + 1, 'the title bar is on top')
    assert.ok(
      box(frame.sidebar).right <= box(frame.body).left + 1,
      'the sidebar is beside the body',
    )
    assert.ok(
      box(frame.sidebar).top >= box(frame.titleBar).bottom - 1,
      'the sidebar starts under the title bar',
    )
    assert.ok(box(frame.statusBar).top >= box(frame.body).bottom - 1, 'the status bar is last')
    assert.ok(
      Math.abs(box(frame.statusBar).bottom - box(frame.element).bottom) <= 2,
      'at the bottom of the frame',
    )

    await tab()
    assert.strictEqual(
      document.activeElement,
      frame.sidebarLink,
      'Tab goes to the first control in it: the frame takes no focus',
    )
    await a11yAudit()
  })

  test('it renders only the regions it is given, named by aria-label', async function (assert) {
    await render(
      <template>
        <WindowFrame aria-label="Notes" as |frame|>
          <frame.Body>Content</frame.Body>
        </WindowFrame>
      </template>,
    )
    const frame = new WindowFrameHarness()
    assert.strictEqual(frame.label, 'Notes')
    assert.dom(frame.element).doesNotHaveAttribute('aria-labelledby')
    assert.true(frame.has('body'))
    assert.false(frame.has('title-bar'))
    assert.false(frame.has('sidebar'))
    assert.false(frame.has('status-bar'))
    assert.throws(() => frame.sidebar, /no sidebar/)
    await a11yAudit()
  })

  test('the body scrolls, and the bars stay', async function (assert) {
    await render(
      <template>
        <WindowFrame aria-label="Long" style="height: 200px" as |frame|>
          <frame.TitleBar><div style="height: 40px">Bar</div></frame.TitleBar>
          <frame.Body>
            <Button>More</Button>
            <div style="height: 1000px">Long</div>
          </frame.Body>
        </WindowFrame>
      </template>,
    )
    const frame = new WindowFrameHarness()
    assert.strictEqual(style(frame.body).overflowY, 'auto')
    assert.ok(frame.body.scrollHeight > frame.body.clientHeight, 'it has more than fits')
    assert.ok(box(frame.body).bottom <= box(frame.element).bottom + 1, 'and stays in the frame')
    await a11yAudit()
  })

  test('@fullHeightSidebar runs the sidebar beside the title bar', async function (assert) {
    await render(
      <template>
        <WindowFrame
          aria-label="Files"
          @fullHeightSidebar={{true}}
          style="height: 300px"
          as |frame|
        >
          <frame.TitleBar><div style="height: 40px">Bar</div></frame.TitleBar>
          <frame.Sidebar><a href="#recent">Recent</a></frame.Sidebar>
          <frame.Body>Content</frame.Body>
          <frame.StatusBar><div style="height: 24px">Status</div></frame.StatusBar>
        </WindowFrame>
      </template>,
    )
    const frame = new WindowFrameHarness()
    assert.true(frame.hasFullHeightSidebar)
    assert.ok(
      Math.abs(box(frame.sidebar).top - box(frame.titleBar).top) <= 1,
      'the sidebar starts where the title bar does',
    )
    assert.ok(box(frame.sidebar).right <= box(frame.titleBar).left + 1, 'and is beside it')
    assert.ok(
      Math.abs(box(frame.sidebar).bottom - box(frame.statusBar).bottom) <= 1,
      'down to the bottom',
    )
    assert.dom(frame.sidebar).hasClass('jn-material').hasAttribute('data-material', 'sidebar')
    await a11yAudit()
  })

  test('@fill fills the viewport with no radius, border or shadow', async function (assert) {
    await render(
      <template>
        <WindowFrame aria-label="App" @fill={{true}} as |frame|>
          <frame.Body>Content</frame.Body>
        </WindowFrame>
      </template>,
    )
    const frame = new WindowFrameHarness()
    assert.true(frame.isFill)
    assert.strictEqual(frame.element.offsetHeight, window.innerHeight, '100dvh')
    assert.strictEqual(style(frame.element).borderTopWidth, '0px')
    assert.strictEqual(style(frame.element).borderTopLeftRadius, '0px')
    assert.strictEqual(style(frame.element).boxShadow, 'none')
    await a11yAudit()
  })

  test('@variant: settings is content sized, a panel has a small title bar, a HUD is dark', async function (assert) {
    await render(
      <template>
        <div style="width: 900px; height: 400px">
          <WindowFrame @name="window" aria-label="Window" as |frame|>
            <frame.Body>Content</frame.Body>
          </WindowFrame>
        </div>
        <div style="width: 900px">
          <WindowFrame @name="settings" @variant="settings" aria-label="Settings" as |frame|>
            <frame.Body><div style="height: 120px">General</div></frame.Body>
          </WindowFrame>
          <WindowFrame @name="panel" @variant="panel" aria-label="Inspector" as |frame|>
            <frame.TitleBar>
              <TitleBar as |bar|><bar.Title @as="h2">Inspector</bar.Title></TitleBar>
            </frame.TitleBar>
            <frame.Body>Content</frame.Body>
          </WindowFrame>
          <WindowFrame @name="hud" @variant="hud" aria-label="Colours" as |frame|>
            <frame.TitleBar>
              <TitleBar as |bar|><bar.Title @as="h2">Colours</bar.Title></TitleBar>
            </frame.TitleBar>
            <frame.Body>Content</frame.Body>
          </WindowFrame>
        </div>
      </template>,
    )
    const frame = new WindowFrameHarness('window')
    assert.strictEqual(style(frame.element).width, '900px', 'a window is sized by its container')
    assert.strictEqual(style(frame.element).height, '400px')

    const settings = new WindowFrameHarness('settings')
    assert.strictEqual(settings.variant, 'settings')
    assert.strictEqual(style(settings.element).width, '640px', 'a fixed width')
    assert.strictEqual(settings.element.offsetHeight, 122, 'as tall as its content')

    const panel = new WindowFrameHarness('panel')
    assert.strictEqual(panel.variant, 'panel')
    assert.strictEqual(
      style(panel.find(TitleBarHarness).element).height,
      '29px',
      'a smaller title bar',
    )
    assert.notStrictEqual(
      style(panel.element).boxShadow,
      style(frame.element).boxShadow,
      'a stronger shadow',
    )

    const hud = new WindowFrameHarness('hud')
    assert.strictEqual(hud.variant, 'hud')
    assert.dom(hud.element).hasClass('jn-material').hasAttribute('data-material', 'hud')
    assert.notStrictEqual(
      style(hud.element).backgroundColor,
      style(frame.element).backgroundColor,
      'the hud surface',
    )
    assert.strictEqual(
      style(hud.find(TitleBarHarness).element).backgroundColor,
      'rgba(0, 0, 0, 0)',
      'its title bar shows the surface',
    )
    await a11yAudit()
  })

  test('@inactive lightens the shadow', async function (assert) {
    await render(
      <template>
        <WindowFrame @name="active" aria-label="Active" as |frame|>
          <frame.Body><Button>Content</Button></frame.Body>
        </WindowFrame>
        <WindowFrame @name="inactive" @inactive={{true}} aria-label="Inactive" as |frame|>
          <frame.TitleBar>
            <TitleBar @inactive={{false}} as |bar|>
              <bar.Title @as="h2">Inactive</bar.Title>
            </TitleBar>
          </frame.TitleBar>
          <frame.Body><p
              id="reference"
              style="color: var(--muted-foreground)"
            >Content</p></frame.Body>
        </WindowFrame>
      </template>,
    )
    const active = new WindowFrameHarness('active')
    const inactive = new Frame('inactive')
    assert.false(active.isInactive)
    assert.true(inactive.isInactive)
    assert.dom(inactive.element).hasAttribute('data-inactive')
    assert.notStrictEqual(style(inactive.element).boxShadow, style(active.element).boxShadow)
    assert.strictEqual(
      style(inactive.find(TitleBarHarness).titleElement).color,
      style(inactive.reference).color,
      'a title bar in an inactive frame is dimmed too',
    )
    await a11yAudit()
  })

  test('its inner radius is its radius less its inset and border', async function (assert) {
    await render(
      <template>
        <WindowFrame
          aria-label="Inset"
          style="--window-frame-radius: 20px; --window-frame-inset: 4px"
          as |frame|
        >
          <frame.Body>
            <div id="inner" style="border-radius: var(--window-frame-inner-radius)">Content</div>
          </frame.Body>
        </WindowFrame>
      </template>,
    )
    const frame = new Frame()
    assert.strictEqual(style(frame.element).borderTopLeftRadius, '20px')
    assert.strictEqual(style(frame.element).paddingTop, '4px')
    assert.strictEqual(style(frame.inner).borderTopLeftRadius, '15px')
    await a11yAudit()
  })

  test("native vibrancy: the frame is clear behind its sidebar, and its body has the page's colour", async function (assert) {
    await render(
      <template>
        <div data-jn-material="native">
          <WindowFrame @name="native" @fill={{true}} as |frame|>
            <frame.Sidebar>Folders</frame.Sidebar>
            <frame.Body>Notes</frame.Body>
          </WindowFrame>
        </div>
        <WindowFrame @name="plain" as |frame|>
          <frame.Body>Notes</frame.Body>
        </WindowFrame>
      </template>,
    )
    const clear = 'rgba(0, 0, 0, 0)'
    const native = new WindowFrameHarness('native')
    const background = (element: Element) => getComputedStyle(element).backgroundColor
    assert.strictEqual(background(native.element), clear, 'the window shows through the frame')
    assert.strictEqual(
      getComputedStyle(native.sidebar, '::before').backdropFilter,
      'none',
      'and through the sidebar, which draws no blur of its own',
    )
    assert.notStrictEqual(background(native.body), clear, 'the body is opaque')
    assert.notStrictEqual(
      background(new WindowFrameHarness('plain').element),
      clear,
      'a frame outside it keeps its colour',
    )
  })

  test('right to left, the sidebar is on the right', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <WindowFrame aria-label="البريد" style="height: 200px" as |frame|>
            <frame.Sidebar><a href="#inbox">الوارد</a></frame.Sidebar>
            <frame.Body>المحتوى</frame.Body>
          </WindowFrame>
        </DirectionProvider>
      </template>,
    )
    const frame = new WindowFrameHarness()
    assert.ok(box(frame.sidebar).left >= box(frame.body).right - 1)
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('it shows no string of its own', async function (assert) {
      await render(
        <template>
          <WindowFrame aria-label="⟦window⟧" as |frame|>
            <frame.Sidebar>⟦sidebar⟧</frame.Sidebar>
            <frame.Body>⟦body⟧</frame.Body>
          </WindowFrame>
        </template>,
      )
      assert.deepEqual(unlocalized(), [])
    })
  })
})
