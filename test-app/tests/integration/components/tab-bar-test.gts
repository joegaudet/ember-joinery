import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { render, scrollTo } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { LinkTo } from '@ember/routing'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { House, Inbox, Settings } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { AppShell, Icon, TabBar } from '@ember-joinery/ember'
import {
  AppShellHarness,
  TabBarHarness,
  pseudoTranslator,
  setupTranslator,
  tab,
} from '@ember-joinery/test-support'

const box = (element: Element) => element.getBoundingClientRect()
const style = (element: Element) => getComputedStyle(element)

/** How much the test container is drawn scaled down: a rendered box is that much smaller. */
function scale(): number {
  const container = document.querySelector<HTMLElement>('#ember-testing')!
  return container.getBoundingClientRect().width / container.offsetWidth
}

/** The style rule for an item with visible focus, wherever the layers put it. */
function focusRule(rules: Iterable<CSSRule | CSSStyleSheet>): CSSStyleRule | undefined {
  for (const rule of rules) {
    if (
      'selectorText' in rule &&
      String(rule.selectorText).includes('.jn-tab-bar-item:focus-visible')
    ) {
      return rule as CSSStyleRule
    }
    const found = 'cssRules' in rule ? focusRule(rule.cssRules as CSSRuleList) : undefined
    if (found) return found
  }
  return undefined
}

/** A rendered length in CSS pixels. */
const px = (length: number) => Math.round((length / scale()) * 100) / 100

module('Integration | components | tab-bar', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a nav of links, with the current one marked', async function (assert) {
    await render(
      <template>
        <TabBar @name="main" as |bar|>
          <bar.Item @href="#home" @current={{true}}>
            <Icon @icon={{House}} /><span>Home</span>
          </bar.Item>
          <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>Inbox</span></bar.Item>
          <bar.Item @href="#settings"><Icon @icon={{Settings}} /><span>Settings</span></bar.Item>
        </TabBar>
      </template>,
    )
    const bar = new TabBarHarness('main')
    assert
      .dom(bar.element)
      .hasTagName('nav')
      .hasAttribute('aria-label', 'Tabs')
      .hasClass('jn-tab-bar')
      .hasAttribute('data-slot', 'tab-bar')
      .hasAttribute('data-variant', 'bar')
      .hasAttribute('data-placement', 'bottom')
      .doesNotHaveAttribute('data-minimized')
      .doesNotHaveAttribute('role')
    assert.strictEqual(bar.label, 'Tabs')
    assert.strictEqual(bar.variant, 'bar')
    assert.strictEqual(bar.placement, 'bottom')
    assert.false(bar.isMinimized)
    assert.deepEqual(bar.labels, ['Home', 'Inbox', 'Settings'])
    assert.strictEqual(bar.current, 'Home')
    assert.strictEqual(bar.search, null)
    assert.strictEqual(bar.accessory, null)

    const [home, inbox] = bar.items
    assert
      .dom(home)
      .hasTagName('a')
      .hasAttribute('href', '#home')
      .hasAttribute('aria-current', 'page')
      .hasClass('jn-tab-bar-item')
      .hasAttribute('data-slot', 'tab-bar-item')
    assert.dom(inbox).doesNotHaveAttribute('aria-current')

    const surface = bar.part('surface')
    assert
      .dom(surface)
      .hasClass('jn-material')
      .hasAttribute('data-material', 'bar')
      .hasAttribute('data-scroll-edge', 'soft')
      .hasAttribute('data-scroll-edge-side', 'top')
    assert.strictEqual(style(bar.element).position, 'sticky')
    assert.strictEqual(style(bar.element).bottom, '0px')
    assert.strictEqual(style(surface).display, 'flex')
    assert.strictEqual(style(surface).height, '49px', '3.0625rem, with no safe area')
    assert.strictEqual(px(box(surface).width), px(box(bar.element).width), 'the full width')
    assert.strictEqual(style(home!).flexDirection, 'column', 'the icon is over the label')
    assert.strictEqual(style(home!.querySelector('span')!).fontSize, '10px')
    for (const item of bar.items) {
      assert.ok(px(box(item).width) >= 44 && px(box(item).height) >= 44, 'a 44px touch target')
    }
    assert.notStrictEqual(style(home!).color, style(inbox!).color, 'the current item stands out')
    await a11yAudit()
  })

  test('@label names it, and select() follows a link', async function (assert) {
    const clicks: string[] = []
    const stay = (event: Event) => {
      event.preventDefault()
      clicks.push((event.currentTarget as HTMLElement).getAttribute('href')!)
    }
    await render(
      <template>
        <TabBar @label="Sections" as |bar|>
          <bar.Item @href="#home" {{on "click" stay}}><Icon @icon={{House}} /><span
            >Home</span></bar.Item>
          <bar.Item @href="#inbox" {{on "click" stay}}><Icon @icon={{Inbox}} /><span
            >Inbox</span></bar.Item>
        </TabBar>
      </template>,
    )
    const bar = new TabBarHarness()
    assert.strictEqual(bar.label, 'Sections')
    assert.strictEqual(bar.current, null)
    await bar.select('Inbox')
    assert.deepEqual(clicks, ['#inbox'])
    await assert.rejects(bar.select('Nope'), /Nope/)
    await a11yAudit()
  })

  test('an item is another tag with @as, or your own element with the modifier', async function (assert) {
    ;(this.owner as unknown as { setupRouter(): void }).setupRouter()
    await render(
      <template>
        <TabBar as |bar|>
          <bar.Item @as="button" type="button" @current={{true}}>
            <Icon @icon={{House}} /><span>Home</span>
          </bar.Item>
          <LinkTo @route="index" {{bar.item}}><Icon @icon={{Inbox}} /><span>Inbox</span></LinkTo>
          <a href="#settings" class="active" {{bar.item}}>
            <Icon @icon={{Settings}} /><span>Settings</span>
          </a>
          <a href="#more" {{bar.item current=true}}><span>More</span></a>
        </TabBar>
      </template>,
    )
    const bar = new TabBarHarness()
    assert.deepEqual(bar.labels, ['Home', 'Inbox', 'Settings', 'More'])
    const [home, inbox, settings, more] = bar.items
    assert.dom(home).hasTagName('button').hasAttribute('aria-current', 'page')
    assert
      .dom(inbox)
      .hasTagName('a')
      .hasAttribute('href', '/')
      .hasClass('jn-tab-bar-item')
      .hasAttribute('data-slot', 'tab-bar-item')
    assert.dom(more).hasAttribute('aria-current', 'page')
    assert.strictEqual(style(inbox!).flexDirection, 'column', 'styled as the component is')
    assert.strictEqual(
      style(settings!).color,
      style(home!).color,
      'the `active` class is styled as the current item',
    )
    assert.strictEqual(bar.current, 'Home', 'the first current item')
    await a11yAudit()
  })

  test('@badge shows a count or a dot, and says it', async function (assert) {
    await render(
      <template>
        <TabBar as |bar|>
          <bar.Item @href="#home"><Icon @icon={{House}} /><span>Home</span></bar.Item>
          <bar.Item @href="#inbox" @badge={{3}}><Icon @icon={{Inbox}} /><span
            >Inbox</span></bar.Item>
          <bar.Item @href="#chat" @badge="99+" @badgeLabel="Many unread">
            <Icon @icon={{Inbox}} /><span>Chat</span>
          </bar.Item>
          <bar.Item @href="#settings" @badge={{true}}>
            <Icon @icon={{Settings}} /><span>Settings</span>
          </bar.Item>
        </TabBar>
      </template>,
    )
    const bar = new TabBarHarness()
    assert.deepEqual(bar.labels, ['Home', 'Inbox', 'Chat', 'Settings'], 'a badge is not the label')
    assert.strictEqual(bar.badgeOf('Home'), null)
    assert.strictEqual(bar.badgeOf('Inbox'), '3')
    assert.strictEqual(bar.badgeOf('Chat'), '99+')
    assert.strictEqual(bar.badgeOf('Settings'), '', 'a dot')

    const [, inbox, chat, settings] = bar.items
    const badge = inbox!.querySelector('[data-test-jn-part="badge"]')!
    assert.dom(badge).hasAttribute('aria-hidden', 'true').hasClass('jn-tab-bar-badge')
    assert.strictEqual(style(badge).position, 'absolute')
    assert.dom('[data-test-jn-part="badge-label"]', inbox).hasText('3 new')
    assert.dom('[data-test-jn-part="badge-label"]', chat).hasText('Many unread')
    assert.dom('[data-test-jn-part="badge-label"]', settings).hasText('New')
    assert.dom('[data-test-jn-part="badge"]', settings).hasAttribute('data-dot')
    assert.strictEqual(
      style(inbox!.querySelector('[data-test-jn-part="badge-label"]')!).position,
      'absolute',
      'the text is visually hidden',
    )
    await a11yAudit()
  })

  test('floating is a capsule, with the search beside it and the accessory above', async function (assert) {
    await render(
      <template>
        <div style="height: 300px; display: flex; flex-direction: column; justify-content: end">
          <TabBar @variant="floating" as |bar|>
            <bar.Accessory>Now playing</bar.Accessory>
            <bar.Item @href="#home" @current={{true}}>
              <Icon @icon={{House}} /><span>Home</span>
            </bar.Item>
            <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>Inbox</span></bar.Item>
            <bar.Search @href="#search" />
          </TabBar>
        </div>
      </template>,
    )
    const bar = new TabBarHarness()
    const surface = bar.part('surface')
    const search = bar.search!
    const accessory = bar.accessory!
    assert.strictEqual(bar.variant, 'floating')
    assert.dom(surface).hasClass('jn-material').doesNotHaveAttribute('data-scroll-edge')
    assert.strictEqual(style(surface).height, '56px')
    assert.ok(parseFloat(style(surface).borderTopLeftRadius) >= 28, 'the radius is half its height')
    assert.ok(box(surface).left > box(bar.element).left, 'inset from the edge')
    assert.strictEqual(style(bar.element).paddingBottom, '8px', 'above the bottom safe area')

    assert
      .dom(search)
      .hasTagName('a')
      .hasAttribute('href', '#search')
      .hasAttribute('aria-label', 'Search')
      .hasClass('jn-tab-bar-search')
      .hasClass('jn-material')
    assert.dom('svg', search).exists()
    assert.deepEqual(bar.labels, ['Home', 'Inbox'], 'the search is not one of the items')
    assert.ok(box(search).left >= box(surface).right, 'the search is beside the capsule')
    assert.strictEqual(px(box(search).width), 56, 'a circle as tall as the bar')
    assert.strictEqual(px(box(search).height), 56)
    assert.ok(box(search).right <= box(bar.element).right, 'and inside the bar')

    assert
      .dom(accessory)
      .hasText('Now playing')
      .hasClass('jn-tab-bar-accessory')
      .hasClass('jn-material')
    assert.ok(box(accessory).bottom <= box(surface).top, 'the accessory is above the capsule')
    await a11yAudit()
  })

  test('the search is a button without @href, and takes a @label', async function (assert) {
    await render(
      <template>
        <TabBar as |bar|>
          <bar.Item @href="#home"><Icon @icon={{House}} /><span>Home</span></bar.Item>
          <bar.Search @label="Find" />
        </TabBar>
      </template>,
    )
    const bar = new TabBarHarness()
    const search = bar.search!
    assert.dom(search).hasTagName('button').hasAttribute('type', 'button')
    assert.dom(search).hasAttribute('aria-label', 'Find').doesNotHaveClass('jn-material')
    assert.ok(box(search).left >= box(bar.items[0]!).right - 1, 'at the inline end of the bar')
    assert.ok(px(box(search).width) >= 44 && px(box(search).height) >= 44)
    await a11yAudit()
  })

  test('@minimizeOnScroll minimizes it when its scroll container scrolls down', async function (assert) {
    const changes: boolean[] = []
    const changed = (value: boolean) => changes.push(value)
    await render(
      <template>
        <div id="scroller" style="height: 300px; overflow-y: auto">
          <div style="height: 2000px">Long</div>
          <TabBar
            @variant="floating"
            @minimizeOnScroll={{true}}
            @onMinimizedChange={{changed}}
            as |bar|
          >
            <bar.Accessory>Now playing</bar.Accessory>
            <bar.Item @href="#home" @current={{true}}>
              <Icon @icon={{House}} /><span>Home</span>
            </bar.Item>
            <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>Inbox</span></bar.Item>
            <bar.Search @href="#search" />
          </TabBar>
        </div>
      </template>,
    )
    const bar = new TabBarHarness()
    const label = bar.items[0]!.querySelector('span')!
    const wide = px(box(bar.part('surface')).width)
    await scrollTo('#scroller', 0, 100)
    await scrollTo('#scroller', 0, 104)
    assert.false(bar.isMinimized, 'not for less than the threshold')
    await scrollTo('#scroller', 0, 300)
    assert.true(bar.isMinimized)
    assert.dom(bar.element).hasAttribute('data-minimized')
    assert.deepEqual(changes, [true])
    for (const animation of bar.element.getAnimations({ subtree: true })) animation.finish()

    const surface = bar.part('surface')
    assert.strictEqual(style(surface).height, '44px', 'shorter')
    assert.ok(px(box(surface).width) < wide, 'and narrower')
    assert.ok(px(box(label).width) <= 1, 'the labels hide')
    assert.deepEqual(bar.labels, ['Home', 'Inbox'], 'and keep their text')
    assert.ok(box(bar.accessory!).left >= box(surface).right, 'the accessory is beside the bar')
    assert.ok(box(bar.accessory!).right <= box(bar.search!).left, 'and before the search')
    assert.ok(Math.abs(box(bar.accessory!).top - box(surface).top) <= 1, 'in the same row')
    await a11yAudit()

    await scrollTo('#scroller', 0, 200)
    assert.false(bar.isMinimized, 'scrolling up clears it')
    assert.deepEqual(changes, [true, false])
  })

  test('@scrollElement names the scroll container, and the bar variant only gets shorter', async function (assert) {
    class State {
      @tracked scroller: HTMLElement | undefined
    }
    const state = new State()
    await render(
      <template>
        <div id="other" style="height: 100px; overflow-y: auto"><div style="height: 900px">Long
          </div></div>
        <div id="main" style="height: 100px; overflow-y: auto"><div style="height: 900px">Long
          </div></div>
        <TabBar @minimizeOnScroll={{true}} @scrollElement={{state.scroller}} as |bar|>
          <bar.Item @href="#home"><Icon @icon={{House}} /><span>Home</span></bar.Item>
        </TabBar>
      </template>,
    )
    const bar = new TabBarHarness()
    state.scroller = document.querySelector<HTMLElement>('#main')!
    const wide = px(box(bar.part('surface')).width)
    await scrollTo('#other', 0, 50)
    await scrollTo('#other', 0, 300)
    assert.false(bar.isMinimized, 'another scroll container does nothing')
    await scrollTo('#main', 0, 50)
    await scrollTo('#main', 0, 300)
    assert.true(bar.isMinimized)
    for (const animation of bar.element.getAnimations({ subtree: true })) animation.finish()
    assert.strictEqual(style(bar.part('surface')).height, '44px')
    assert.strictEqual(px(box(bar.part('surface')).width), wide, 'as wide as before')
  })

  test('without @minimizeOnScroll a scroll does nothing', async function (assert) {
    await render(
      <template>
        <div id="scroller" style="height: 300px; overflow-y: auto">
          <div style="height: 2000px">Long</div>
          <TabBar as |bar|>
            <bar.Item @href="#home"><Icon @icon={{House}} /><span>Home</span></bar.Item>
          </TabBar>
        </div>
      </template>,
    )
    await scrollTo('#scroller', 0, 50)
    await scrollTo('#scroller', 0, 300)
    assert.false(new TabBarHarness().isMinimized)
  })

  test('@minimized controls it', async function (assert) {
    class State {
      @tracked minimized = true
    }
    const state = new State()
    const asked: boolean[] = []
    const ask = (value: boolean) => asked.push(value)
    await render(
      <template>
        <div id="scroller" style="height: 300px; overflow-y: auto">
          <div style="height: 2000px">Long</div>
          <TabBar
            @minimized={{state.minimized}}
            @onMinimizedChange={{ask}}
            @minimizeOnScroll={{true}}
            as |bar|
          >
            <bar.Item @href="#home"><Icon @icon={{House}} /><span>Home</span></bar.Item>
          </TabBar>
        </div>
      </template>,
    )
    const bar = new TabBarHarness()
    assert.true(bar.isMinimized)
    await scrollTo('#scroller', 0, 300)
    await scrollTo('#scroller', 0, 100)
    assert.deepEqual(asked, [false], 'it asks')
    assert.true(bar.isMinimized, 'and stays as the caller says')
    state.minimized = false
    await scrollTo('#scroller', 0, 100)
    assert.false(bar.isMinimized)
  })

  test('@placement="top" is a centred capsule at the top', async function (assert) {
    await render(
      <template>
        <TabBar @placement="top" as |bar|>
          <bar.Item @href="#home" @current={{true}}>
            <Icon @icon={{House}} /><span>Home</span>
          </bar.Item>
          <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>Inbox</span></bar.Item>
        </TabBar>
      </template>,
    )
    const bar = new TabBarHarness()
    const surface = bar.part('surface')
    assert.strictEqual(bar.placement, 'top')
    assert.strictEqual(bar.variant, 'floating', 'a top bar is always the capsule')
    assert.strictEqual(style(bar.element).top, '0px')
    assert.strictEqual(style(bar.element).position, 'sticky')
    assert.strictEqual(style(bar.element).paddingTop, '8px', 'below the top safe area')
    assert.ok(px(box(surface).width) < px(box(bar.element).width) / 2, 'as narrow as its items')
    const before = box(surface).left - box(bar.element).left
    const after = box(bar.element).right - box(surface).right
    assert.ok(Math.abs(before - after) <= 1, 'centred')
    assert.ok(parseFloat(style(surface).borderTopLeftRadius) >= 28)
    await a11yAudit()
  })

  test("it fills an app shell's footer", async function (assert) {
    await render(
      <template>
        <AppShell style="--app-shell-footer-height: 3.0625rem" as |shell|>
          <shell.Main>Content</shell.Main>
          <shell.Footer @material={{false}} @scrollEdge="none">
            <TabBar as |bar|>
              <bar.Item @href="#home" @current={{true}}>
                <Icon @icon={{House}} /><span>Home</span>
              </bar.Item>
              <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>Inbox</span></bar.Item>
            </TabBar>
          </shell.Footer>
        </AppShell>
      </template>,
    )
    const footer = new AppShellHarness().footer
    const surface = new TabBarHarness().part('surface')
    assert.strictEqual(px(box(surface).width), px(box(footer).width), "the footer's width")
    assert.strictEqual(px(box(surface).height), px(box(footer).height), 'and its height')
    assert.strictEqual(style(footer).height, '49px')
    await a11yAudit()
  })

  test("at the top of an app shell's header, it adds no second safe-area padding", async function (assert) {
    await render(
      <template>
        <AppShell style="--jn-safe-top: 40px" as |shell|>
          <shell.Header @material={{false}} @scrollEdge="none">
            <TabBar @placement="top" as |bar|>
              <bar.Item @href="#home" @current={{true}}>
                <Icon @icon={{House}} /><span>Home</span>
              </bar.Item>
              <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>Inbox</span></bar.Item>
            </TabBar>
          </shell.Header>
          <shell.Main>Content</shell.Main>
        </AppShell>
      </template>,
    )
    const header = new AppShellHarness().header
    assert.strictEqual(style(header).paddingTop, '40px', 'the header keeps clear of the safe area')
    assert.strictEqual(
      style(new TabBarHarness().element).paddingTop,
      '8px',
      'so the bar adds only its gap',
    )
    await a11yAudit()
  })

  test('Tab moves through its links, and focus shows a ring', async function (assert) {
    await render(
      <template>
        <TabBar as |bar|>
          <bar.Item @href="#home"><Icon @icon={{House}} /><span>Home</span></bar.Item>
          <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>Inbox</span></bar.Item>
          <bar.Search @href="#search" />
        </TabBar>
      </template>,
    )
    const bar = new TabBarHarness()
    await tab()
    assert.strictEqual(document.activeElement, bar.items[0])
    await tab()
    assert.strictEqual(document.activeElement, bar.items[1])
    await tab()
    assert.strictEqual(document.activeElement, bar.search)
    // The test window may not have focus, so `:focus-visible` may not match: read the rule.
    const ring = focusRule(document.styleSheets)
    assert.true(ring?.style.getPropertyValue('outline').includes('solid'), 'a focus ring')
    assert.true(ring?.selectorText.includes('.jn-tab-bar-search:focus-visible'))
    await a11yAudit()
  })

  test('right to left, the order mirrors and the search is at the inline end', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <TabBar @variant="floating" as |bar|>
            <bar.Item @href="#home" @current={{true}}>
              <Icon @icon={{House}} /><span>الرئيسية</span>
            </bar.Item>
            <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>الوارد</span></bar.Item>
            <bar.Search @href="#search" />
          </TabBar>
        </DirectionProvider>
      </template>,
    )
    const bar = new TabBarHarness()
    const [first, second] = bar.items
    assert.ok(box(first!).left >= box(second!).right - 1, 'the first item is on the right')
    assert.ok(box(bar.search!).right <= box(second!).left, 'the search is on the left')
    assert.ok(box(bar.search!).left >= box(bar.element).left, 'inside the bar')
    await a11yAudit()
  })

  test('right to left, the left safe area stays on the left', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="--jn-safe-left: 40px; --jn-safe-right: 0px">
            <TabBar @name="bar" as |bar|>
              <bar.Accessory>يعمل الآن</bar.Accessory>
              <bar.Item @href="#home" @current={{true}}>
                <Icon @icon={{House}} /><span>الرئيسية</span>
              </bar.Item>
            </TabBar>
            <TabBar @name="floating" @label="Floating" @variant="floating" as |bar|>
              <bar.Item @href="#home"><Icon @icon={{House}} /><span>الرئيسية</span></bar.Item>
            </TabBar>
            <AppShell as |shell|>
              <shell.Main>المحتوى</shell.Main>
              <shell.Footer @material={{false}} @scrollEdge="none">
                <TabBar @name="footer" @label="Footer" as |bar|>
                  <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>الوارد</span></bar.Item>
                </TabBar>
              </shell.Footer>
            </AppShell>
          </div>
        </DirectionProvider>
      </template>,
    )
    const bar = new TabBarHarness('bar')
    assert.strictEqual(style(bar.part('surface')).paddingLeft, '40px')
    assert.strictEqual(style(bar.part('surface')).paddingRight, '0px')
    assert.strictEqual(style(bar.accessory!).paddingLeft, '56px')
    assert.strictEqual(style(bar.accessory!).paddingRight, '16px')
    const floating = new TabBarHarness('floating')
    assert.strictEqual(style(floating.element).paddingLeft, '56px')
    assert.strictEqual(style(floating.element).paddingRight, '16px')
    const footer = new TabBarHarness('footer')
    assert.strictEqual(style(footer.element).marginLeft, '-40px', "over the footer's own room")
    assert.strictEqual(style(footer.element).marginRight, '0px')
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('every built-in string goes through the translator', async function (assert) {
      await render(
        <template>
          <TabBar as |bar|>
            <bar.Item @href="#a" @badge={{3}}><span>⟦inbox⟧</span></bar.Item>
            <bar.Item @href="#b" @badge={{true}}><span>⟦more⟧</span></bar.Item>
            <bar.Search />
          </TabBar>
        </template>,
      )
      assert.deepEqual(unlocalized(), [])
    })
  })
})
