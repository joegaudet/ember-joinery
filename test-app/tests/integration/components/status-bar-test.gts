import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, StatusBar } from '@ember-joinery/ember'
import {
  ButtonHarness,
  StatusBarHarness,
  pseudoTranslator,
  setupTranslator,
  tab,
} from '@ember-joinery/test-support'

const box = (element: Element) => element.getBoundingClientRect()
const style = (element: Element) => getComputedStyle(element)

/** The test's reference paragraph, which has the muted colour. It is beside the bar. */
const reference = () => getRootElement().querySelector('#reference')!

/** The bar: a page object, with the button in its trailing part. */
class Bar extends StatusBarHarness {
  /** The button in the trailing part. */
  get trailingButton(): ButtonHarness {
    return new ButtonHarness({ within: this.trailing! })
  }
}

module('Integration | components | status-bar', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a footer with its parts and items', async function (assert) {
    await render(
      <template>
        <StatusBar @name="status" as |bar|>
          <bar.Leading>
            <bar.Item>main</bar.Item>
            <bar.Item @live={{true}}>Saved</bar.Item>
          </bar.Leading>
          <bar.Center><bar.Item>12 items</bar.Item></bar.Center>
          <bar.Trailing><bar.Item>UTF-8</bar.Item></bar.Trailing>
        </StatusBar>
      </template>,
    )
    const bar = new StatusBarHarness('status')
    assert
      .dom(bar.element)
      .hasTagName('footer')
      .hasClass('jn-material')
      .hasAttribute('data-jn-status-bar')
      .hasAttribute('data-test-jn-wrapper')
      .doesNotHaveAttribute('data-slot')
      .hasAttribute('data-material', 'bar')
      .hasAttribute('data-scroll-edge', 'hard')
      .hasAttribute('data-scroll-edge-side', 'top')
    assert.deepEqual(bar.items, ['main', 'Saved', '12 items', 'UTF-8'])
    assert.strictEqual(bar.liveText, 'Saved')
    assert.dom(bar.leading).hasAttribute('data-jn-status-bar-leading')
    assert.dom(bar.center).hasAttribute('data-jn-status-bar-center')
    assert.dom(bar.trailing).hasAttribute('data-jn-status-bar-trailing')

    const [plain, live] = bar.itemElements
    assert.dom(plain).doesNotHaveAttribute('role')
    assert.dom(live).hasAttribute('role', 'status', 'a polite live region')

    assert.strictEqual(style(bar.element).display, 'flex', 'the style sheet lays it out')
    assert.strictEqual(style(bar.element).height, '24px', '1.5rem')
    assert.strictEqual(style(bar.element).fontSize, '12px')
    assert.strictEqual(style(bar.element).borderTopWidth, '1px', 'its edge is its top')
    assert.strictEqual(style(bar.element).borderBottomWidth, '0px')
    assert.ok(box(bar.leading!).right <= box(bar.center!).left + 1, 'leading, then the centre')
    assert.ok(box(bar.center!).right <= box(bar.trailing!).left + 1, 'then trailing')
    assert.ok(box(bar.element).right - box(bar.trailing!).right < 20, 'which is at the end')
    await a11yAudit()
  })

  test('it has no live text without a live item, and its text is muted', async function (assert) {
    await render(
      <template>
        <p id="reference" style="color: var(--muted-foreground)">Reference</p>
        <StatusBar as |bar|>
          <bar.Item>Ready</bar.Item>
        </StatusBar>
      </template>,
    )
    const bar = new StatusBarHarness()
    assert.strictEqual(bar.liveText, '')
    assert.deepEqual(bar.items, ['Ready'])
    assert.strictEqual(bar.leading, null)
    assert.strictEqual(style(bar.element).color, style(reference()).color)
    await a11yAudit()
  })

  test('it keeps clear of the bottom safe area', async function (assert) {
    await render(
      <template>
        <div style="--jn-safe-bottom: 20px">
          <StatusBar as |bar|>
            <bar.Item>Ready</bar.Item>
          </StatusBar>
        </div>
      </template>,
    )
    const bar = new StatusBarHarness()
    assert.strictEqual(style(bar.element).paddingBottom, '20px')
    assert.strictEqual(style(bar.element).height, '44px')
    await a11yAudit()
  })

  test('Tab reaches a control in it', async function (assert) {
    await render(
      <template>
        <StatusBar as |bar|>
          <bar.Trailing><Button @variant="ghost" @size="xs">Problems</Button></bar.Trailing>
        </StatusBar>
      </template>,
    )
    await tab()
    assert.strictEqual(document.activeElement, new Bar().trailingButton.element)
    await a11yAudit()
  })

  test('right to left, leading is on the right', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <StatusBar as |bar|>
            <bar.Leading><bar.Item>جاهز</bar.Item></bar.Leading>
            <bar.Trailing><bar.Item>سطر ١</bar.Item></bar.Trailing>
          </StatusBar>
        </DirectionProvider>
      </template>,
    )
    const bar = new StatusBarHarness()
    assert.ok(box(bar.leading!).left >= box(bar.trailing!).right - 1)
    await a11yAudit()
  })

  test('right to left, the left safe area stays on the left', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="--jn-safe-left: 40px; --jn-safe-right: 0px">
            <StatusBar as |bar|>
              <bar.Item>جاهز</bar.Item>
            </StatusBar>
          </div>
        </DirectionProvider>
      </template>,
    )
    const bar = new StatusBarHarness()
    assert.strictEqual(style(bar.element).paddingLeft, '52px')
    assert.strictEqual(style(bar.element).paddingRight, '12px')
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('it shows no string of its own', async function (assert) {
      await render(
        <template>
          <StatusBar as |bar|>
            <bar.Item @live={{true}}>⟦saved⟧</bar.Item>
          </StatusBar>
        </template>,
      )
      assert.deepEqual(unlocalized(), [])
    })
  })
})
