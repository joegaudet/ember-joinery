import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { AppShell, SidebarProvider } from '@ember-joinery/ember'
import {
  AppShellHarness,
  SidebarHarness,
  pseudoTranslator,
  setupTranslator,
} from '@ember-joinery/test-support'

const box = (element: Element) => element.getBoundingClientRect()
const style = (element: Element) => getComputedStyle(element)

/** A Sidebar: a page object, with the panel inside its container. */
class Nav extends SidebarHarness {
  /** The panel that draws the sidebar's fill (`data-slot="sidebar-inner"`). */
  get inner(): HTMLElement {
    return this.container!.querySelector<HTMLElement>('[data-slot="sidebar-inner"]')!
  }
}

module('Integration | components | app-shell', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders each region as a landmark, in a grid', async function (assert) {
    await render(
      <template>
        <AppShell @name="app" as |shell|>
          <shell.Header>Acme</shell.Header>
          <shell.Sidebar><a href="#home">Home</a></shell.Sidebar>
          <shell.Main><h1>Dashboard</h1></shell.Main>
          <shell.Aside>Activity</shell.Aside>
          <shell.Footer>Status</shell.Footer>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness('app')
    assert
      .dom(shell.element)
      .hasTagName('div')
      .hasAttribute('data-jn-app-shell')
      .hasAttribute('data-layout', 'default')
      .hasAttribute('data-test-jn-wrapper')
      .doesNotHaveAttribute('data-fullscreen')
    assert.strictEqual(shell.layout, 'default')
    assert.false(shell.isFullscreen)
    assert.strictEqual(style(shell.element).display, 'grid')

    assert.dom(shell.header).hasTagName('header').hasText('Acme')
    assert.dom(shell.sidebar).hasTagName('nav').hasAttribute('aria-label', 'Main')
    assert.dom(shell.main).hasTagName('main').hasAttribute('tabindex', '-1')
    assert.dom(shell.aside).hasTagName('aside').hasAttribute('aria-label', 'Details')
    assert.dom(shell.footer).hasTagName('footer').hasText('Status')

    assert.ok(box(shell.header).bottom <= box(shell.main).top + 1, 'the header is over the content')
    assert.ok(box(shell.sidebar).right <= box(shell.main).left + 1, 'the sidebar is before it')
    assert.ok(box(shell.aside).left >= box(shell.main).right - 1, 'the aside is after it')
    assert.strictEqual(
      style(shell.footer).gridRowStart,
      'footer',
      'the footer is the last row (it sticks to the bottom of a short window, over the content)',
    )
    assert.ok(
      box(shell.sidebar).top >= box(shell.header).bottom - 1,
      'the sidebar starts under the header',
    )
    assert.strictEqual(style(shell.header).position, 'sticky', 'the header sticks')
    assert.strictEqual(style(shell.footer).position, 'sticky', 'the footer sticks')
    await a11yAudit()
  })

  test('it renders only the regions it is given', async function (assert) {
    await render(
      <template>
        <AppShell as |shell|>
          <shell.Main>Content</shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness()
    assert.true(shell.has('main'))
    assert.false(shell.has('header'))
    assert.false(shell.has('sidebar'))
    assert.false(shell.has('aside'))
    assert.false(shell.has('footer'))
    assert.strictEqual(
      style(shell.element).getPropertyValue('--jn-app-shell-top').trim(),
      '0px',
      'no header takes no room',
    )
    await a11yAudit()
  })

  test('the alt layout runs the sidebar the full height, beside the header', async function (assert) {
    await render(
      <template>
        <AppShell @layout="alt" as |shell|>
          <shell.Header>Acme</shell.Header>
          <shell.Sidebar><a href="#home">Home</a></shell.Sidebar>
          <shell.Main>Content</shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness()
    assert.strictEqual(shell.layout, 'alt')
    assert.ok(
      Math.abs(box(shell.sidebar).top - box(shell.header).top) <= 1,
      'the sidebar starts where the header does',
    )
    assert.ok(box(shell.sidebar).right <= box(shell.header).left + 1, 'and is beside it')
    await a11yAudit()
  })

  test('fullscreen fills the window, and its content scrolls under the bars', async function (assert) {
    await render(
      <template>
        <AppShell @fullscreen={{true}} as |shell|>
          <shell.Header>Acme</shell.Header>
          <shell.Main><div style="height: 3000px">Long</div></shell.Main>
          <shell.Footer>Tabs</shell.Footer>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness()
    assert.true(shell.isFullscreen)
    assert.strictEqual(style(shell.element).overflow, 'hidden', 'the shell does not scroll')
    assert.strictEqual(style(shell.main).overflowY, 'auto', 'the content does')
    assert
      .dom(shell.main)
      .hasAttribute('tabindex', '0', 'so it is in the tab order, for the keyboard to scroll it')
    assert.ok(shell.main.scrollHeight > shell.main.clientHeight, 'and has more than fits')
    assert.ok(
      Math.abs(box(shell.main).top - box(shell.header).top) <= 1,
      'the content runs under the header',
    )
    assert.ok(
      Math.abs(box(shell.main).bottom - box(shell.footer).bottom) <= 1,
      'and under the footer',
    )
    assert.strictEqual(
      style(shell.main).paddingTop,
      style(shell.header).height,
      "padded by the header's height",
    )
    await a11yAudit()
  })

  test('the skip link moves focus to the content', async function (assert) {
    await render(
      <template>
        <AppShell as |shell|>
          <shell.Header><a href="#one">One</a></shell.Header>
          <shell.Main><h1>Dashboard</h1></shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness()
    assert.strictEqual(shell.skipLinkLabel, 'Skip to main content')
    const link = shell.skipLink
    assert.strictEqual(shell.element.firstElementChild, link, 'it is the first thing in the shell')
    assert.strictEqual(link.getAttribute('href'), `#${shell.main.id}`)
    assert.false(shell.mainHasFocus)
    await shell.skipToMain()
    assert.true(shell.mainHasFocus)
    await a11yAudit()
  })

  test('@skipLink={{false}} leaves it out, and @skipLinkLabel words it', async function (assert) {
    await render(
      <template>
        <AppShell @name="none" @skipLink={{false}} as |shell|>
          <shell.Main>One</shell.Main>
        </AppShell>
        <AppShell @name="worded" @skipLinkLabel="Jump to content" as |shell|>
          <shell.Main>Two</shell.Main>
        </AppShell>
      </template>,
    )
    assert.strictEqual(new AppShellHarness('none').skipLinkLabel, '')
    assert.strictEqual(new AppShellHarness('worded').skipLinkLabel, 'Jump to content')
  })

  test('its bars are materials, and its panes can be', async function (assert) {
    await render(
      <template>
        <AppShell as |shell|>
          <shell.Header @scrollEdge="soft">Acme</shell.Header>
          <shell.Sidebar @material={{true}} @label="Sections">Nav</shell.Sidebar>
          <shell.Main>Content</shell.Main>
          <shell.Aside>Plain</shell.Aside>
          <shell.Footer @material={{false}} @scrollEdge="none">Status</shell.Footer>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness()
    assert
      .dom(shell.header)
      .hasClass('jn-material')
      .hasAttribute('data-material', 'bar')
      .hasAttribute('data-scroll-edge', 'soft')
    assert
      .dom(shell.sidebar)
      .hasClass('jn-material')
      .hasAttribute('data-material', 'sidebar')
      .hasAttribute('data-material-blending', 'behind-window')
      .hasAttribute('aria-label', 'Sections')
    assert.dom(shell.aside).doesNotHaveClass('jn-material')
    assert
      .dom(shell.footer)
      .doesNotHaveClass('jn-material')
      .doesNotHaveAttribute('data-scroll-edge')
    await a11yAudit()
  })

  test('right to left, the sidebar is on the right', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <AppShell as |shell|>
            <shell.Sidebar><a href="#home">الرئيسية</a></shell.Sidebar>
            <shell.Main>المحتوى</shell.Main>
            <shell.Aside>تفاصيل</shell.Aside>
          </AppShell>
        </DirectionProvider>
      </template>,
    )
    const shell = new AppShellHarness()
    assert.ok(box(shell.sidebar).left >= box(shell.main).right - 1, 'the sidebar is on the right')
    assert.ok(box(shell.aside).right <= box(shell.main).left + 1, 'the aside is on the left')
    await a11yAudit()
  })

  test('right to left, the left safe area stays on the left', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="--jn-safe-left: 40px; --jn-safe-right: 0px">
            <AppShell as |shell|>
              <shell.Header>العنوان</shell.Header>
              <shell.Sidebar><a href="#home">الرئيسية</a></shell.Sidebar>
              <shell.Main>المحتوى</shell.Main>
              <shell.Aside>تفاصيل</shell.Aside>
              <shell.Footer>الحالة</shell.Footer>
            </AppShell>
          </div>
        </DirectionProvider>
      </template>,
    )
    const shell = new AppShellHarness()
    for (const bar of [shell.header, shell.footer]) {
      assert.strictEqual(style(bar).paddingLeft, '40px')
      assert.strictEqual(style(bar).paddingRight, '0px')
    }
    assert.strictEqual(style(shell.aside).paddingLeft, '40px', 'the aside is on the left')
    assert.strictEqual(style(shell.aside).paddingRight, '0px')
    assert.strictEqual(style(shell.sidebar).paddingLeft, '0px', 'the sidebar is on the right')
    assert.strictEqual(style(shell.sidebar).paddingRight, '0px')
    assert.strictEqual(style(shell.skipLink).marginLeft, '40px')
    assert.strictEqual(style(shell.skipLink).marginRight, '0px')
    await a11yAudit()
  })

  test("Joinery's Sidebar in the sidebar region starts under the header", async function (assert) {
    await render(
      <template>
        <SidebarProvider @name="nav" @cookieName={{false}} as |s|>
          <AppShell as |shell|>
            <shell.Header><s.Trigger /></shell.Header>
            <shell.Sidebar @material={{true}}>
              <s.Sidebar>
                <s.Content>Links</s.Content>
              </s.Sidebar>
            </shell.Sidebar>
            <shell.Main>Content</shell.Main>
          </AppShell>
        </SidebarProvider>
      </template>,
    )
    const shell = new AppShellHarness()
    const nav = new Nav('nav')
    const container = nav.container!
    assert.strictEqual(
      style(container).top,
      style(shell.header).height,
      'the fixed sidebar starts below the header',
    )
    assert.ok(box(shell.main).left >= box(container).right - 1, 'and the content is beside it')
    assert.strictEqual(
      style(nav.inner).backgroundColor,
      'rgba(0, 0, 0, 0)',
      "in a material region, the Sidebar's panel draws no fill over the material",
    )
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('every built-in string goes through the translator', async function (assert) {
      await render(
        <template>
          <AppShell as |shell|>
            <shell.Sidebar>⟦nav⟧</shell.Sidebar>
            <shell.Main>⟦content⟧</shell.Main>
            <shell.Aside>⟦aside⟧</shell.Aside>
          </AppShell>
        </template>,
      )
      assert.deepEqual(unlocalized(), [])
    })
  })
})
