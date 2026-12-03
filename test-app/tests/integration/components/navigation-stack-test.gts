import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { render, rerender } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { NavigationStack } from '@ember-joinery/ember'
import {
  NavigationStackHarness,
  pseudoTranslator,
  sendPointer,
  setupTranslator,
  tab,
} from '@ember-joinery/test-support'

const style = (element: Element) => getComputedStyle(element)

/** The screens of a stack that the test owns: `@depth` and `@onBack`. */
class Screens {
  @tracked depth = 0
  backs = 0
  push = () => this.depth++
  back = () => {
    this.backs++
    this.depth--
  }
}

/** A stack: a page object, with the icon of its back button. */
class Stack extends NavigationStackHarness {
  /** The icon of the back button. */
  get backIcon(): SVGElement {
    return this.backButton!.querySelector('svg')!
  }
}

module('Integration | components | navigation-stack', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a wrapper at depth 0 where no router has started', async function (assert) {
    await render(
      <template>
        <NavigationStack @name="contacts" @root="contacts" as |stack|>
          <stack.BackButton />
          <p>Depth {{stack.depth}}, {{stack.direction}}, {{if stack.canGoBack "back" "root"}}</p>
        </NavigationStack>
      </template>,
    )
    const stack = new NavigationStackHarness('contacts')
    assert
      .dom(stack.element)
      .hasTagName('div')
      .hasAttribute('data-jn-navigation-stack')
      .hasAttribute('data-test-jn-wrapper')
      .hasAttribute('data-depth', '0')
      .hasAttribute('data-direction', 'push')
      .doesNotHaveAttribute('data-edge-swipe')
      .hasText('Depth 0, push, root')
    assert.strictEqual(stack.depth, 0)
    assert.false(stack.canGoBack)
    assert.strictEqual(stack.direction, 'push')
    assert.strictEqual(stack.backButton, null, 'no back button on the first screen')
    assert.strictEqual(stack.backLabel, '')
    assert.dom(stack.element).doesNotHaveAttribute('data-transitioning')
    assert.strictEqual(
      style(stack.content).viewTransitionName,
      'none',
      'the content has the view transition name only while its own transition runs',
    )
    await a11yAudit()
  })

  test('the back button of the harness is the one of this stack, not of a stack in it', async function (assert) {
    await render(
      <template>
        <NavigationStack @name="outer" @depth={{0}} as |outer|>
          <outer.BackButton />
          <NavigationStack @name="inner" @depth={{1}} as |inner|>
            <inner.BackButton @label="Inner back" />
          </NavigationStack>
        </NavigationStack>
      </template>,
    )
    const outer = new NavigationStackHarness('outer')
    assert.strictEqual(outer.backButton, null, 'the outer stack shows none')
    assert.strictEqual(outer.backLabel, '')
    assert.strictEqual(new NavigationStackHarness('inner').backLabel, 'Inner back')
    await a11yAudit()
  })

  test('@depth and @onBack control it, and the direction follows the depth', async function (assert) {
    const screens = new Screens()
    await render(
      <template>
        <NavigationStack @depth={{screens.depth}} @onBack={{screens.back}} as |stack|>
          <stack.BackButton />
          <p>Depth {{stack.depth}}</p>
        </NavigationStack>
      </template>,
    )
    const stack = new NavigationStackHarness()
    assert.false(stack.canGoBack)

    screens.push()
    screens.push()
    await rerender()
    assert.strictEqual(stack.depth, 2)
    assert.true(stack.canGoBack)
    assert.strictEqual(stack.direction, 'push')
    assert.strictEqual(stack.backLabel, 'Back')
    assert.dom(stack.backButton).hasTagName('button').hasAttribute('type', 'button')

    await stack.back()
    assert.strictEqual(screens.backs, 1, '@onBack runs in place of the router')
    assert.strictEqual(stack.depth, 1)
    assert.strictEqual(stack.direction, 'pop')

    screens.push()
    await rerender()
    assert.strictEqual(stack.direction, 'push')
    await a11yAudit()
  })

  test('the back button: @label, @always, and the keyboard reaches it', async function (assert) {
    const screens = new Screens()
    await render(
      <template>
        <NavigationStack @name="always" @onBack={{screens.back}} as |stack|>
          <stack.BackButton @always={{true}} @label="Contacts" />
        </NavigationStack>
      </template>,
    )
    const stack = new Stack('always')
    assert.strictEqual(stack.backLabel, 'Contacts')
    const icon = stack.backIcon
    assert.dom(icon).hasClass('jn-rtl-flip').hasAttribute('aria-hidden', 'true')
    await tab()
    assert.strictEqual(document.activeElement, stack.backButton, 'Tab stops on it')
    await stack.back()
    assert.strictEqual(screens.backs, 1)
    await a11yAudit()
  })

  test('@animated={{false}} takes the view transition name away', async function (assert) {
    await render(
      <template>
        <NavigationStack @animated={{false}}>Content</NavigationStack>
      </template>,
    )
    const stack = new NavigationStackHarness()
    assert.dom(stack.element).hasAttribute('data-animated', 'false')
    assert.strictEqual(style(stack.content).viewTransitionName, 'none')
    await a11yAudit()
  })

  test('an edge swipe goes back: touch and pen only, from the edge only', async function (assert) {
    const screens = new Screens()
    screens.depth = 1
    await render(
      <template>
        <NavigationStack
          @depth={{screens.depth}}
          @onBack={{screens.back}}
          @edgeSwipe={{true}}
          style="min-height: 200px"
        >Content</NavigationStack>
      </template>,
    )
    const stack = new NavigationStackHarness()
    assert.true(stack.isEdgeSwipeActive)
    assert.dom(stack.element).hasAttribute('data-edge-swipe')
    assert.strictEqual(style(stack.element).touchAction, 'pan-y pinch-zoom')

    const { left, top } = stack.element.getBoundingClientRect()
    const swipe = async (from: number, to: number, pointerType: string) => {
      const init = { pointerType, clientY: top + 10 }
      await sendPointer(stack.element, 'pointerdown', { ...init, clientX: left + from })
      await sendPointer(stack.element, 'pointermove', { ...init, clientX: left + to })
      await sendPointer(stack.element, 'pointerup', { ...init, clientX: left + to })
    }
    await swipe(5, 150, 'mouse')
    assert.strictEqual(screens.backs, 0, 'not a mouse')
    await swipe(60, 200, 'touch')
    assert.strictEqual(screens.backs, 0, 'not from the middle')
    await swipe(5, 60, 'touch')
    assert.strictEqual(screens.backs, 0, 'not a short move')
    await swipe(5, 150, 'pen')
    assert.strictEqual(screens.backs, 1, 'a pen from the edge')

    screens.depth = 1
    await rerender()
    await stack.swipeBack()
    assert.strictEqual(screens.backs, 2, 'a touch from the edge')
    assert.strictEqual(stack.depth, 0)
    await stack.swipeBack()
    assert.strictEqual(screens.backs, 2, 'nothing on the first screen')
    await a11yAudit()
  })

  test('@edgeSwipe: off in a browser tab by default, and with false', async function (assert) {
    const screens = new Screens()
    screens.depth = 1
    await render(
      <template>
        <NavigationStack
          @name="auto"
          @depth={{screens.depth}}
          @onBack={{screens.back}}
          style="min-height: 100px"
        >Auto</NavigationStack>
        <NavigationStack
          @name="off"
          @depth={{screens.depth}}
          @onBack={{screens.back}}
          @edgeSwipe={{false}}
          style="min-height: 100px"
        >Off</NavigationStack>
      </template>,
    )
    const auto = new NavigationStackHarness('auto')
    const off = new NavigationStackHarness('off')
    assert.false(auto.isEdgeSwipeActive, 'the test runs in a tab: the browser keeps its gesture')
    assert.false(off.isEdgeSwipeActive)
    assert.strictEqual(style(off.element).touchAction, 'auto')
    await auto.swipeBack()
    await off.swipeBack()
    assert.strictEqual(screens.backs, 0)
  })

  test('right to left, the edge is the right edge and the chevron points right', async function (assert) {
    const screens = new Screens()
    screens.depth = 1
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <NavigationStack
            @depth={{screens.depth}}
            @onBack={{screens.back}}
            @edgeSwipe={{true}}
            style="min-height: 200px"
            as |stack|
          >
            <stack.BackButton @label="رجوع" />
          </NavigationStack>
        </DirectionProvider>
      </template>,
    )
    const stack = new Stack()
    assert.strictEqual(style(stack.backIcon).rotate, '180deg')

    const { left, top } = stack.element.getBoundingClientRect()
    const init = { pointerType: 'touch', clientY: top + 10 }
    await sendPointer(stack.element, 'pointerdown', { ...init, clientX: left + 5 })
    await sendPointer(stack.element, 'pointermove', { ...init, clientX: left + 150 })
    await sendPointer(stack.element, 'pointerup', { ...init, clientX: left + 150 })
    assert.strictEqual(screens.backs, 0, 'the left edge is the far edge')

    await stack.swipeBack()
    assert.strictEqual(screens.backs, 1, 'from the right edge, to the left')
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('every built-in string goes through the translator', async function (assert) {
      await render(
        <template>
          <NavigationStack as |stack|>
            <stack.BackButton @always={{true}} />
          </NavigationStack>
        </template>,
      )
      assert.deepEqual(unlocalized(), [])
    })
  })
})
