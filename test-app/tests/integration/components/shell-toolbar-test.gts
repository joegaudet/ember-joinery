import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled } from '@ember/test-helpers'
import { SYSTEM_RAIL_QUERY } from '@ember-joinery/primitives/system-rail'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  AppShell,
  Button,
  Inspector,
  ShellToolbarItems,
  SplitView,
  WindowFrame,
} from '@ember-joinery/ember'
import {
  AppShellHarness,
  InspectorHarness,
  ShellToolbarHarness,
  SplitViewHarness,
  WindowFrameHarness,
  EMULATED_SYSTEM_RAIL_QUERY,
  setupSystemRail,
} from '@ember-joinery/test-support'

type Mode = 'auto' | 'on' | 'off'

const box = (element: Element) => element.getBoundingClientRect()
const style = (element: Element) => getComputedStyle(element)
const texts = (elements: Element[]) => elements.map(element => element.textContent!.trim())

/** Whether `a` comes before `b` in the document, and so in the tab order. */
const before = (a: Element, b: Element) =>
  Boolean(a.compareDocumentPosition(b) & Node.DOCUMENT_POSITION_FOLLOWING)

class State {
  @tracked toolbar: Mode = 'on'
}

module('Integration | components | shell-toolbar', function (hooks) {
  setupRenderingTest(hooks)

  test('an app shell renders the rail at the right, with the page items in it', async function (assert) {
    await render(
      <template>
        <AppShell @name="app" @toolbar="on" as |shell|>
          <shell.Header>
            {{#unless shell.hasToolbar}}<button type="button">Menu</button>{{/unless}}
            Acme
          </shell.Header>
          <shell.Toolbar>
            <Button aria-label="Menu">≡</Button>

          </shell.Toolbar>
          <shell.Main>
            <h1>Posts</h1>
            <ShellToolbarItems>
              <Button>New post</Button>
              <Button>Refresh</Button>
            </ShellToolbarItems>
          </shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness('app')
    assert.true(shell.hasShellToolbar)
    const rail = shell.shellToolbar
    assert.dom(rail.element).hasTagName('aside').hasAttribute('aria-label', 'Toolbar')
    assert.deepEqual(texts(rail.items), ['New post', 'Refresh'], 'the page items are in the rail')
    assert.dom(shell.main).doesNotIncludeText('New post', 'and not in the page')
    assert.dom(shell.header).doesNotIncludeText('Menu', 'the app hides its header trigger')

    assert.ok(Math.abs(box(rail.element).right - box(shell.element).right) < 1, 'at the right')
    assert.ok(box(rail.element).top <= box(shell.header).top + 1, 'from the top')
    assert.ok(box(shell.main).right <= box(rail.element).left + 1, 'the content stops at it')
    assert.strictEqual(style(rail.element).width, '84px')
    assert.ok(before(shell.main, rail.element), 'the toolbar comes after the content')
    await a11yAudit()
  })

  test('the rail runs the full height in both layouts', async function (assert) {
    for (const layout of ['default', 'alt'] as const) {
      await render(
        <template>
          <AppShell @name="app" @layout={{layout}} @toolbar="on" as |shell|>
            <shell.Header>Acme</shell.Header>
            <shell.Sidebar>Nav</shell.Sidebar>
            <shell.Main>Content</shell.Main>
            <shell.Footer>Status</shell.Footer>
          </AppShell>
        </template>,
      )
      const shell = new AppShellHarness('app')
      const rail = shell.shellToolbar.element
      assert.ok(box(rail).top <= box(shell.header).top + 1, `${layout}: beside the header`)
      assert.ok(box(rail).bottom >= box(shell.footer).bottom - 1, `${layout}: beside the footer`)
      assert.ok(box(shell.header).right <= box(rail).left + 1, `${layout}: the header stops at it`)
    }
  })

  test('without a rail, the items render in place and the shell is as before', async function (assert) {
    for (const toolbar of ['off', 'auto'] as const) {
      await render(
        <template>
          <AppShell @name="app" @toolbar={{toolbar}} as |shell|>
            <shell.Header>
              {{#unless shell.hasToolbar}}<button type="button">Menu</button>{{/unless}}
            </shell.Header>
            <shell.Main>
              <ShellToolbarItems><Button>New post</Button></ShellToolbarItems>
            </shell.Main>
          </AppShell>
        </template>,
      )
      const shell = new AppShellHarness('app')
      assert.false(shell.hasShellToolbar, `${toolbar}: no rail (the test window is not a Duo)`)
      assert.throws(() => shell.shellToolbar, /no toolbar/)
      assert.dom(shell.main).includesText('New post', `${toolbar}: the item is in place`)
      assert.dom(shell.header).includesText('Menu', `${toolbar}: the header keeps its trigger`)
      assert.ok(
        Math.abs(box(shell.main).right - box(shell.element).right) < 1,
        `${toolbar}: the content takes the full width`,
      )
    }
  })

  test('the items move when the rail comes and goes', async function (assert) {
    const state = new State()
    await render(
      <template>
        <AppShell @name="app" @toolbar={{state.toolbar}} as |shell|>
          <shell.Main>
            <ShellToolbarItems><Button>New post</Button></ShellToolbarItems>
          </shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness('app')
    assert.deepEqual(texts(shell.shellToolbar.items), ['New post'])

    state.toolbar = 'off'
    await rerender()
    assert.false(shell.hasShellToolbar)
    assert.dom(shell.main).includesText('New post', 'back in place')

    state.toolbar = 'on'
    await rerender()
    assert.deepEqual(texts(shell.shellToolbar.items), ['New post'], 'in the rail again')
    assert.dom(shell.main).doesNotIncludeText('New post')
  })

  test('a window frame has a rail only when it fills the viewport', async function (assert) {
    await render(
      <template>
        <div style="height: 300px">
          <WindowFrame @name="window" @toolbar="on" aria-label="Report" as |frame|>
            <frame.Body><ShellToolbarItems><Button>Share</Button></ShellToolbarItems></frame.Body>
          </WindowFrame>
        </div>
      </template>,
    )
    const window = new WindowFrameHarness('window')
    assert.false(window.hasShellToolbar, 'a window in a page never has a rail')
    assert.dom(window.body).includesText('Share')

    await render(
      <template>
        <WindowFrame @name="app" @fill={{true}} @toolbar="on" aria-label="Report" as |frame|>
          <frame.TitleBar>Report</frame.TitleBar>
          <frame.Body><ShellToolbarItems><Button>Share</Button></ShellToolbarItems></frame.Body>
          <frame.StatusBar>1,204 words</frame.StatusBar>
        </WindowFrame>
      </template>,
    )
    const app = new WindowFrameHarness('app')
    assert.deepEqual(texts(app.shellToolbar.items), ['Share'])
    const rail = app.shellToolbar.element
    assert.ok(Math.abs(box(rail).right - box(app.element).right) < 1, 'at the right')
    assert.ok(box(rail).top <= box(app.titleBar).top + 1, 'beside the title bar')
    assert.ok(box(app.body).right <= box(rail).left + 1, 'the body stops at it')
    await a11yAudit()
  })

  test('a split view and an inspector have a rail only when the app asks', async function (assert) {
    await render(
      <template>
        <div style="width: 466px; height: 400px">
          <SplitView @name="off" @cookieName={{false}} as |view|>
            <view.Detail><ShellToolbarItems><Button>New note</Button></ShellToolbarItems></view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    assert.false(new SplitViewHarness('off').hasShellToolbar, 'default off')

    await render(
      <template>
        <div style="width: 466px; height: 400px">
          <SplitView @name="notes" @toolbar="on" @cookieName={{false}} as |view|>
            <view.Detail><ShellToolbarItems><Button>New note</Button></ShellToolbarItems></view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewHarness('notes')
    assert.deepEqual(texts(view.shellToolbar.items), ['New note'])
    assert.ok(Math.abs(box(view.shellToolbar.element).right - box(view.element).right) < 1)
    const columns = view.element.querySelector('[data-jn-split-view-group]')!
    assert.ok(
      box(columns).right <= box(view.shellToolbar.element).left + 1,
      'the columns stop at it',
    )

    await render(
      <template>
        <div style="width: 466px; height: 400px">
          <Inspector @name="photo" @toolbar="on" @cookieName={{false}} as |inspector|>
            <inspector.Toolbar><inspector.Trigger /></inspector.Toolbar>
            <inspector.Content>
              <ShellToolbarItems><Button>Crop</Button></ShellToolbarItems>
            </inspector.Content>
          </Inspector>
        </div>
      </template>,
    )
    const inspector = new InspectorHarness('photo')
    assert.deepEqual(texts(inspector.shellToolbar.items), ['Crop'])
    assert
      .dom('[data-jn-shell-toolbar] [data-jn-inspector-trigger]')
      .exists('the app put the trigger in the rail')
    assert.false(new InspectorHarness('photo').isOpen)
    await a11yAudit()
  })

  test('nested shells have one rail, from the outermost root', async function (assert) {
    await render(
      <template>
        <AppShell @name="app" @toolbar="on" as |shell|>
          <shell.Main>
            <div style="height: 300px">
              <SplitView @name="mail" @toolbar="on" @cookieName={{false}} as |view|>
                <view.Toolbar><Button>Inner</Button></view.Toolbar>
                <view.Detail>
                  {{if view.hasToolbar "inner sees a toolbar"}}
                  <ShellToolbarItems><Button>Compose</Button></ShellToolbarItems>
                </view.Detail>
              </SplitView>
            </div>
          </shell.Main>
        </AppShell>
      </template>,
    )
    assert.strictEqual(document.querySelectorAll('[data-jn-shell-toolbar]').length, 1, 'one rail')
    const mail = new SplitViewHarness('mail')
    assert.false(mail.hasShellToolbar, 'the inner view renders none')
    assert.dom(mail.detail).includesText('inner sees a toolbar', "its hasToolbar is the outer's")
    assert.deepEqual(texts(new AppShellHarness('app').shellToolbar.items), ['Compose'])
    assert.deepEqual(
      texts(new AppShellHarness('app').shellToolbar.controls),
      ['Inner'],
      "the inner Toolbar's block goes to the same rail",
    )
  })

  test('an outer root that asks for no rail lets an inner root have it', async function (assert) {
    await render(
      <template>
        <div style="height: 400px">
          <Inspector @name="outer" @cookieName={{false}} as |inspector|>
            <inspector.Content>
              <WindowFrame
                @name="window"
                @fill={{true}}
                @toolbar="on"
                aria-label="Report"
                as |frame|
              >
                <frame.Toolbar><inspector.Trigger /></frame.Toolbar>
                <frame.Body>
                  <ShellToolbarItems><Button>Share</Button></ShellToolbarItems>
                </frame.Body>
              </WindowFrame>
            </inspector.Content>
          </Inspector>
        </div>
      </template>,
    )
    assert.false(new InspectorHarness('outer').hasShellToolbar, 'the inspector is off')
    const window = new WindowFrameHarness('window')
    assert.deepEqual(texts(window.shellToolbar.items), ['Share'], 'the window has the rail')
    assert.strictEqual(window.shellToolbar.controls.length, 1, 'with the inspector trigger')
  })

  test("the rail harness finds the rail by itself, with the app's controls first", async function (assert) {
    await render(
      <template>
        <AppShell @toolbar="on" as |shell|>
          <shell.Toolbar><Button aria-label="Menu">≡</Button></shell.Toolbar>
          <shell.Main><ShellToolbarItems><Button>Go</Button></ShellToolbarItems></shell.Main>
        </AppShell>
      </template>,
    )
    const rail = new ShellToolbarHarness()
    assert.strictEqual(rail.label, 'Toolbar')
    assert.deepEqual(texts(rail.items), ['Go'])
    assert.deepEqual(texts(rail.controls), ['≡'])
  })
})

module('Integration | components | shell-toolbar | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const rail = setupSystemRail(hooks)

  test('its query is the primitive one', function (assert) {
    assert.strictEqual(EMULATED_SYSTEM_RAIL_QUERY, SYSTEM_RAIL_QUERY)
  })

  test('auto renders the rail on the Duo outer screen, and follows a turn', async function (assert) {
    await render(
      <template>
        <AppShell @name="app" as |shell|>
          <shell.Main><ShellToolbarItems><Button>New post</Button></ShellToolbarItems></shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness('app')
    assert.deepEqual(texts(shell.shellToolbar.items), ['New post'])

    rail.set(false)
    await settled()
    assert.false(shell.hasShellToolbar, 'landscape: no rail')
    assert.dom(shell.main).includesText('New post')

    rail.set(true)
    await settled()
    assert.true(shell.hasShellToolbar, 'portrait again')
  })

  test('a split view defaults to off, and a window frame needs @fill', async function (assert) {
    await render(
      <template>
        <div style="height: 300px">
          <SplitView @name="off" @cookieName={{false}}><div /></SplitView>
          <WindowFrame @name="window" aria-label="Report"><div /></WindowFrame>
        </div>
      </template>,
    )
    assert.false(new SplitViewHarness('off').hasShellToolbar)
    assert.false(new WindowFrameHarness('window').hasShellToolbar)
  })
})
