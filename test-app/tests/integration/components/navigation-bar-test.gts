import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShell,
  Button,
  NavigationBar,
  NavigationBarLargeTitle,
  NavigationStack,
} from '@ember-joinery/ember'
import {
  AppShellHarness,
  NavigationBarHarness,
  pseudoTranslator,
  setupTranslator,
  tab,
} from '@ember-joinery/test-support'

const box = (element: Element) => element.getBoundingClientRect()
const style = (element: Element) => getComputedStyle(element)

/** How much the test container is scaled: a measured distance divided by it is a CSS length. */
function scale(): number {
  const container = getRootElement() as HTMLElement
  return box(container).width / container.offsetWidth
}

/** Two frames: a scroll-driven animation takes the new scroll position in the next frame. */
const frames = () =>
  new Promise<void>(resolve => requestAnimationFrame(() => requestAnimationFrame(() => resolve())))

/** The level-one headings in the test. */
const headings = () => getRootElement().querySelectorAll('h1')

/** A bar in a scroll container: a page object, with that container. */
class ScrolledBar extends NavigationBarHarness {
  /** The scroll container around the bar. */
  get scroller(): HTMLElement {
    return this.element.closest<HTMLElement>('[data-scroller]')!
  }
}

module('Integration | components | navigation-bar', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a sticky header bar with its parts', async function (assert) {
    await render(
      <template>
        <NavigationBar @name="contacts" as |bar|>
          <bar.Leading><Button @variant="ghost" @size="sm">Back</Button></bar.Leading>
          <bar.Title>Contacts</bar.Title>
          <bar.Trailing><Button @variant="ghost" @size="sm">Add</Button></bar.Trailing>
        </NavigationBar>
      </template>,
    )
    const bar = new NavigationBarHarness('contacts')
    assert
      .dom(bar.element)
      .hasTagName('header')
      .hasClass('jn-navigation-bar')
      .hasClass('jn-material')
      .hasAttribute('data-slot', 'navigation-bar')
      .hasAttribute('data-material', 'bar')
      .hasAttribute('data-scroll-edge', 'soft')
      .doesNotHaveAttribute('data-large-title')
    assert.strictEqual(bar.title, 'Contacts')
    assert.dom(bar.titleElement).hasTagName('h1').hasAttribute('data-slot', 'navigation-bar-title')
    assert.dom(bar.leading).hasText('Back')
    assert.dom(bar.trailing).hasText('Add')
    assert.false(bar.hasLargeTitle)
    assert.strictEqual(bar.largeTitle, '')

    assert.true(bar.isSticky)
    assert.strictEqual(style(bar.element).position, 'sticky')
    assert.strictEqual(style(bar.element).top, '0px')
    assert.strictEqual(style(bar.element).height, '44px', '2.75rem tall')
    assert.strictEqual(style(bar.titleElement!).fontSize, '17px')
    assert.strictEqual(style(bar.titleElement!).fontWeight, '600')
    assert.strictEqual(style(bar.titleElement!).textOverflow, 'ellipsis')
    assert.strictEqual(style(bar.titleElement!).opacity, '1')

    const middle = (element: Element) => (box(element).left + box(element).right) / 2
    assert.ok(
      Math.abs(middle(bar.titleElement!) - middle(bar.element)) / scale() <= 1,
      'the title is in the centre',
    )
    assert.ok(box(bar.leading!).right <= box(bar.titleElement!).left + 1, 'leading is before it')
    assert.ok(box(bar.trailing!).left >= box(bar.titleElement!).right - 1, 'trailing is after it')

    await tab()
    assert.dom(document.activeElement).hasText('Back', 'Tab goes through the bar in order')
    await tab()
    assert.dom(document.activeElement).hasText('Add')
    await a11yAudit()
  })

  test('the title stays in the centre with one side only, and a long title truncates', async function (assert) {
    await render(
      <template>
        <div style="width: 320px">
          <NavigationBar as |bar|>
            <bar.Title @as="h2">A very long title that does not fit in a bar this narrow</bar.Title>
            <bar.Trailing><Button @variant="ghost" @size="sm">Done</Button></bar.Trailing>
          </NavigationBar>
        </div>
      </template>,
    )
    const bar = new NavigationBarHarness()
    assert.dom(bar.titleElement).hasTagName('h2')
    assert.strictEqual(bar.leading, null)
    assert.ok(bar.titleElement!.scrollWidth > bar.titleElement!.clientWidth, 'it truncates')
    assert.ok(box(bar.trailing!).left >= box(bar.titleElement!).right - 1, 'and keeps off the end')
    assert.ok(box(bar.trailing!).right <= box(bar.element).right + 1)
    await a11yAudit()
  })

  test('@scrollEdge sets the edge, and none takes it away', async function (assert) {
    await render(
      <template>
        <NavigationBar @name="hard" @scrollEdge="hard" as |bar|>
          <bar.Title>Hard</bar.Title>
        </NavigationBar>
        {{! In an article, the second header is not a second banner landmark. }}
        <article>
          <NavigationBar @name="none" @scrollEdge="none" as |bar|>
            <bar.Title @as="h2">None</bar.Title>
          </NavigationBar>
        </article>
      </template>,
    )
    const hard = new NavigationBarHarness('hard')
    assert.dom(hard.element).hasAttribute('data-scroll-edge', 'hard')
    assert.strictEqual(style(hard.element).borderBottomWidth, '1px')
    assert.dom(new NavigationBarHarness('none').element).doesNotHaveAttribute('data-scroll-edge')
    await a11yAudit()
  })

  test('it keeps clear of the safe areas', async function (assert) {
    await render(
      <template>
        <div style="--jn-safe-top: 47px; --jn-safe-left: 44px; --jn-safe-right: 34px">
          <NavigationBar as |bar|>
            <bar.Leading>Back</bar.Leading>
            <bar.Title>Contacts</bar.Title>
          </NavigationBar>
        </div>
      </template>,
    )
    const bar = new NavigationBarHarness()
    assert.strictEqual(style(bar.element).paddingTop, '47px')
    assert.strictEqual(style(bar.element).height, '91px', 'the bar and the safe area')
    assert.strictEqual(style(bar.element).paddingLeft, '52px', 'the left safe area and 0.5rem')
    assert.strictEqual(style(bar.element).paddingRight, '42px')
    await a11yAudit()
  })

  test('a large title: one heading, and the inline title shows as it scrolls under the bar', async function (assert) {
    await render(
      <template>
        <div data-scroller style="height: 300px; overflow: auto" tabindex="0">
          <NavigationBar @largeTitle={{true}} as |bar|>
            <bar.Title>Contacts</bar.Title>
          </NavigationBar>
          <NavigationBarLargeTitle>Contacts</NavigationBarLargeTitle>
          <div style="height: 1200px">Everyone</div>
        </div>
      </template>,
    )
    const bar = new ScrolledBar()
    assert.true(bar.hasLargeTitle)
    assert.dom(bar.element).hasAttribute('data-large-title')
    assert.strictEqual(bar.largeTitle, 'Contacts')
    const large = bar.largeTitleElement!
    assert
      .dom(large)
      .hasTagName('div')
      .hasAttribute('aria-hidden', 'true')
      .hasAttribute('data-slot', 'navigation-bar-large-title')
    assert.strictEqual(style(large).fontSize, '34px')
    assert.strictEqual(style(large).lineHeight, '41px')
    assert.strictEqual(style(large).fontWeight, '700')
    assert.strictEqual(headings().length, 1, 'one heading')

    assert.true(CSS.supports('animation-timeline: scroll()'), 'this browser has scroll timelines')
    const title = bar.titleElement!
    await frames()
    assert.strictEqual(style(title).opacity, '0', 'at the top, the large title is the title')
    const reveal = () => style(bar.element).getPropertyValue('--jn-navigation-bar-reveal')
    assert.strictEqual(reveal(), '0', 'and the bar has no fill and no edge')

    const scroller = bar.scroller
    scroller.scrollTop = 200
    await frames()
    assert.strictEqual(style(title).opacity, '1', 'scrolled, the inline title shows')
    assert.strictEqual(reveal(), '1', 'on its bar')
    assert.ok(
      Math.abs(box(bar.element).top - box(scroller).top) <= 1,
      'the bar stays at the top of the scroller',
    )
    await a11yAudit()
  })

  test('a large title over content that does not overflow: the large title is the one title on show', async function (assert) {
    await render(
      <template>
        <div style="height: 300px; overflow: auto">
          <NavigationBar @largeTitle={{true}} as |bar|>
            <bar.Title>Contacts</bar.Title>
          </NavigationBar>
          <NavigationBarLargeTitle>Contacts</NavigationBarLargeTitle>
          <p>Nobody yet.</p>
        </div>
      </template>,
    )
    const bar = new NavigationBarHarness()
    await frames()
    assert.strictEqual(
      style(bar.titleElement!).opacity,
      '0',
      'nothing scrolls, so the inline title never shows over the large one',
    )
    assert.strictEqual(style(bar.element).getPropertyValue('--jn-navigation-bar-reveal'), '0')
    await a11yAudit()
  })

  test('it works in a fullscreen app shell, where the content scrolls under it', async function (assert) {
    await render(
      <template>
        <AppShell @fullscreen={{true}} as |shell|>
          <shell.Main>
            <NavigationStack @depth={{1}} as |stack|>
              <NavigationBar @largeTitle={{true}} as |bar|>
                <bar.Leading><stack.BackButton /></bar.Leading>
                <bar.Title>Ada</bar.Title>
              </NavigationBar>
              <NavigationBarLargeTitle>Ada</NavigationBarLargeTitle>
              <div style="height: 3000px">Details</div>
            </NavigationStack>
          </shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness()
    const bar = new NavigationBarHarness()
    assert.dom(bar.leading).hasText('Back')
    shell.main.scrollTop = 500
    await frames()
    assert.ok(Math.abs(box(bar.element).top - box(shell.main).top) <= 1, 'the bar sticks')
    assert.strictEqual(style(bar.titleElement!).opacity, '1')
    await a11yAudit()
  })

  test("under a fullscreen app shell's header, the bar stops below the header", async function (assert) {
    await render(
      <template>
        <AppShell @fullscreen={{true}} as |shell|>
          <shell.Header @as="div">Window</shell.Header>
          <shell.Main>
            <NavigationBar as |bar|>
              <bar.Title>Ada</bar.Title>
            </NavigationBar>
            <div style="height: 3000px">Details</div>
          </shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness()
    const bar = new NavigationBarHarness()
    // The shell's content has the header's height as its scroll padding, and a sticky element
    // stops at the scroll padding: the bar needs no offset of its own.
    assert.strictEqual(style(bar.element).top, '0px')
    shell.main.scrollTop = 500
    await frames()
    assert.ok(
      Math.abs(box(bar.element).top - box(shell.header).bottom) <= 1,
      'scrolled, the bar is under the header, not behind it',
    )
    await a11yAudit()
  })

  test('right to left, leading is on the right', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <NavigationBar as |bar|>
            <bar.Leading>رجوع</bar.Leading>
            <bar.Title>جهات الاتصال</bar.Title>
            <bar.Trailing>إضافة</bar.Trailing>
          </NavigationBar>
        </DirectionProvider>
      </template>,
    )
    const bar = new NavigationBarHarness()
    assert.ok(box(bar.leading!).left >= box(bar.titleElement!).right - 1, 'leading on the right')
    assert.ok(box(bar.trailing!).right <= box(bar.titleElement!).left + 1, 'trailing on the left')
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('it has no string of its own', async function (assert) {
      await render(
        <template>
          <NavigationBar @largeTitle={{true}} as |bar|>
            <bar.Title>⟦title⟧</bar.Title>
          </NavigationBar>
          <NavigationBarLargeTitle>⟦title⟧</NavigationBarLargeTitle>
        </template>,
      )
      assert.deepEqual(unlocalized(), [])
    })
  })
})
