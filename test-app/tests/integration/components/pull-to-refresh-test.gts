import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, PullToRefresh } from '@ember-joinery/ember'
import {
  ButtonHarness,
  PullToRefreshHarness,
  SpinnerHarness,
  pseudoTranslator,
  sendPointer,
  setupTranslator,
} from '@ember-joinery/test-support'

const style = (element: Element) => getComputedStyle(element)

/** A refresh that the test ends. */
class Refresh {
  calls = 0
  #settle: Array<{ resolve: () => void; reject: (error: Error) => void }> = []

  run = (): Promise<void> => {
    this.calls++
    return new Promise<void>((resolve, reject) => this.#settle.push({ resolve, reject }))
  }

  async finish(): Promise<void> {
    this.#settle.shift()!.resolve()
    await settled()
  }

  async fail(): Promise<void> {
    this.#settle.shift()!.reject(new Error('offline'))
    await settled()
  }
}

/** A pull to refresh: a page object, with what the tests put in it and around it. */
class Feed extends PullToRefreshHarness {
  /** The list in the content. */
  get list(): HTMLElement | null {
    return this.element.querySelector('ul')
  }

  /** The test's content block, `#content`. */
  get content(): HTMLElement {
    return this.element.querySelector<HTMLElement>('#content')!
  }

  /** The test's own indicator block, `#mine`. */
  get ownIndicator(): HTMLElement | null {
    return this.element.querySelector('#mine')
  }

  /** The test's `<output>`, which shows the yielded state. */
  get output(): HTMLOutputElement | null {
    return this.element.querySelector('output')
  }

  /** The test's scroll container around it, `#outer`. */
  get outer(): HTMLElement {
    return this.element.closest<HTMLElement>('#outer')!
  }
}

module('Integration | components | pull-to-refresh', function (hooks) {
  setupRenderingTest(hooks)

  test('it wraps scrolling content, with an indicator and a live region', async function (assert) {
    await render(
      <template>
        <PullToRefresh @name="feed" style="height: 200px">
          <ul><li>One</li><li>Two</li></ul>
        </PullToRefresh>
      </template>,
    )
    const feed = new Feed('feed')
    assert
      .dom(feed.element)
      .hasTagName('div')
      .hasAttribute('data-jn-pull-to-refresh')
      .hasAttribute('data-test-jn-wrapper')
      .hasAttribute('data-state', 'idle')
      .hasAttribute('data-scroll', 'root')
      .doesNotHaveAttribute('data-slot')
    assert.strictEqual(feed.state, 'idle')
    assert.false(feed.isRefreshing)
    assert.strictEqual(feed.announcement, '')
    assert.strictEqual(style(feed.element).overflowY, 'auto', 'the root scrolls')
    assert.strictEqual(style(feed.element).overscrollBehaviorY, 'contain')
    assert.strictEqual(style(feed.element).getPropertyValue('--jn-pull-distance'), '0px')

    assert.dom(feed.indicator).hasAttribute('aria-hidden', 'true')
    assert.strictEqual(style(feed.indicator).position, 'sticky')
    assert.strictEqual(style(feed.indicator).visibility, 'hidden', 'hidden while idle')
    assert.dom(feed.status).hasAttribute('role', 'status').hasAttribute('aria-live', 'polite')
    assert.strictEqual(style(feed.status).position, 'absolute', 'visually hidden')
    assert.dom(feed.list).exists('the content is inside')
    await a11yAudit()
  })

  test('a touch that pulls past the threshold refreshes, until the promise settles', async function (assert) {
    const refresh = new Refresh()
    await render(
      <template>
        <PullToRefresh @onRefresh={{refresh.run}} style="height: 200px" as |pull|>
          {{! A control in the content lets the keyboard reach the scroll container. }}
          <Button {{on "click" pull.refresh}}>Refresh</Button>
          <div style="height: 600px">Feed</div>
        </PullToRefresh>
      </template>,
    )
    const feed = new Feed()

    await feed.pull(60)
    assert.strictEqual(refresh.calls, 0, '60px of finger is 30px of pull: under the threshold')
    assert.strictEqual(feed.state, 'idle')

    await feed.pull(200)
    assert.strictEqual(refresh.calls, 1)
    assert.strictEqual(feed.state, 'refreshing')
    assert.true(feed.isRefreshing)
    assert.strictEqual(feed.announcement, 'Refreshing')
    assert.strictEqual(
      style(feed.element).getPropertyValue('--jn-pull-distance'),
      '64px',
      'it rests at the threshold',
    )
    assert.strictEqual(style(feed.indicator).visibility, 'visible')
    assert.strictEqual(new SpinnerHarness({ within: feed.indicator }).element.tagName, 'svg')

    await feed.pull(200)
    assert.strictEqual(refresh.calls, 1, 'not again while it refreshes')

    await refresh.finish()
    assert.strictEqual(feed.state, 'idle')
    assert.false(feed.isRefreshing)
    assert.strictEqual(feed.announcement, 'Updated')
    assert.strictEqual(style(feed.element).getPropertyValue('--jn-pull-distance'), '0px')
    await a11yAudit()
  })

  test('the states of a pull: pulling, armed, and back', async function (assert) {
    let calls = 0
    const refresh = () => void calls++
    await render(
      <template>
        <PullToRefresh @onRefresh={{refresh}} @threshold={{40}} style="height: 200px">
          <:indicator as |pull|>
            <span id="mine">{{pull.state}} {{pull.progress}}</span>
          </:indicator>
          <:default><div id="content" style="height: 600px">Feed</div></:default>
        </PullToRefresh>
      </template>,
    )
    const feed = new Feed()
    const content = feed.content
    const at = (y: number) => ({ clientX: 10, clientY: y, pointerType: 'touch' })

    await sendPointer(content, 'pointerdown', at(100))
    await sendPointer(content, 'pointermove', at(140))
    assert.strictEqual(feed.state, 'pulling')
    assert.strictEqual(
      style(feed.element).getPropertyValue('--jn-pull-distance'),
      '20px',
      'half the finger',
    )
    assert
      .dom(feed.ownIndicator)
      .hasText('pulling 0.5', 'the indicator block gets the state and progress')
    await sendPointer(content, 'pointermove', at(200))
    assert.strictEqual(feed.state, 'armed')
    assert.dom(feed.ownIndicator).hasText('armed 1')
    await sendPointer(content, 'pointermove', at(120))
    assert.strictEqual(feed.state, 'pulling', 'back under the threshold')
    await sendPointer(content, 'pointermove', at(90))
    assert.strictEqual(feed.state, 'idle', 'above where it started')
    await sendPointer(content, 'pointermove', at(200))
    await sendPointer(content, 'pointercancel', at(200))
    assert.strictEqual(feed.state, 'idle', 'a cancelled touch does not refresh')
    assert.strictEqual(calls, 0)

    await sendPointer(content, 'pointerdown', at(100))
    await sendPointer(content, 'pointermove', at(200))
    await sendPointer(content, 'pointerup', { ...at(200), buttons: 0 })
    assert.strictEqual(calls, 1, 'a refresh that returns nothing')
    assert.strictEqual(feed.state, 'idle', 'ends at once')
    assert.strictEqual(feed.announcement, 'Updated')
  })

  test('it does nothing for a mouse, away from the top, or when disabled', async function (assert) {
    class State {
      @tracked disabled = false
    }
    const state = new State()
    let calls = 0
    const refresh = () => void calls++
    await render(
      <template>
        <PullToRefresh @onRefresh={{refresh}} @disabled={{state.disabled}} style="height: 200px">
          <div style="height: 600px">Feed</div>
        </PullToRefresh>
      </template>,
    )
    const feed = new Feed()
    await feed.pull(300, { pointerType: 'mouse' })
    assert.strictEqual(calls, 0, 'a mouse does not pull')
    await feed.pull(300, { pointerType: 'pen' })
    assert.strictEqual(calls, 1, 'a pen does')

    feed.element.scrollTop = 50
    await feed.pull(300)
    assert.strictEqual(calls, 1, 'not while it is scrolled')
    feed.element.scrollTop = 0

    state.disabled = true
    await settled()
    assert.dom(feed.element).hasAttribute('data-disabled')
    await feed.refresh()
    assert.strictEqual(calls, 1, 'disabled')
  })

  test('it yields refresh and isRefreshing, for a button', async function (assert) {
    const refresh = new Refresh()
    await render(
      <template>
        <PullToRefresh @onRefresh={{refresh.run}} style="height: 200px" as |pull|>
          <Button @name="refresh" disabled={{pull.isRefreshing}} {{on "click" pull.refresh}}>
            Refresh
          </Button>
          <output>{{pull.state}}</output>
        </PullToRefresh>
      </template>,
    )
    const feed = new Feed()
    const button = new ButtonHarness('refresh')
    await button.click()
    assert.strictEqual(refresh.calls, 1)
    assert.true(feed.isRefreshing)
    assert.dom(button.element).isDisabled()
    assert.dom(feed.output).hasText('refreshing')
    assert.strictEqual(feed.announcement, 'Refreshing')
    await refresh.finish()
    assert.dom(button.element).isNotDisabled()
    assert.strictEqual(feed.announcement, 'Updated')
    await a11yAudit()
  })

  test('a refresh that fails ends the state, and does not say Updated', async function (assert) {
    const refresh = new Refresh()
    let start!: () => Promise<void>
    const grab = (action: () => Promise<void>) => void (start = action)
    await render(
      <template>
        <PullToRefresh @onRefresh={{refresh.run}} style="height: 100px" as |pull|>
          {{grab pull.refresh}}
          Feed
        </PullToRefresh>
      </template>,
    )
    const feed = new Feed()
    const failure = start().catch((error: Error) => error.message)
    await settled()
    assert.true(feed.isRefreshing)
    await refresh.fail()
    assert.strictEqual(await failure, 'offline', 'the failure is the caller’s to handle')
    assert.strictEqual(feed.state, 'idle')
    assert.strictEqual(feed.announcement, '', 'it did not update')
  })

  test('a refresh that fails after a pull is not an unhandled rejection', async function (assert) {
    const refresh = new Refresh()
    const unhandled: unknown[] = []
    const record = (event: PromiseRejectionEvent) => {
      event.preventDefault()
      unhandled.push(event.reason)
    }
    window.addEventListener('unhandledrejection', record)
    await render(
      <template>
        <PullToRefresh @onRefresh={{refresh.run}} style="height: 100px">Feed</PullToRefresh>
      </template>,
    )
    const feed = new Feed()
    await feed.pull(300)
    assert.true(feed.isRefreshing)
    await refresh.fail()
    // The browser reports an unhandled rejection in a task of its own.
    await new Promise(resolve => setTimeout(resolve, 50))
    window.removeEventListener('unhandledrejection', record)
    assert.deepEqual(unhandled, [], 'the gesture has no caller, so the component takes it')
    assert.strictEqual(feed.state, 'idle')
    assert.strictEqual(feed.announcement, '', 'it did not update')
  })

  test('@scroll="window" and @scrollElement pull at the top of another scroll container', async function (assert) {
    class State {
      @tracked scroller: HTMLElement | undefined
    }
    const state = new State()
    let calls = 0
    const refresh = () => void calls++
    await render(
      <template>
        <div id="outer" style="height: 200px; overflow-y: auto">
          <PullToRefresh @name="element" @onRefresh={{refresh}} @scrollElement={{state.scroller}}>
            <div style="height: 600px">Feed</div>
          </PullToRefresh>
        </div>
        <PullToRefresh @name="window" @onRefresh={{refresh}} @scroll="window">Short</PullToRefresh>
      </template>,
    )
    const feed = new Feed('element')
    const outer = feed.outer
    state.scroller = outer
    await settled()
    assert.dom(feed.element).hasAttribute('data-scroll', 'element')
    assert.strictEqual(style(feed.element).overflowY, 'visible', 'the root does not scroll')
    outer.scrollTop = 80
    await feed.pull(300)
    assert.strictEqual(calls, 0, 'the other container is scrolled')
    outer.scrollTop = 0
    await feed.pull(300)
    assert.strictEqual(calls, 1)
    assert.strictEqual(outer.style.overscrollBehaviorY, 'contain', 'it contains its overscroll')

    const page = new Feed('window')
    assert.dom(page.element).hasAttribute('data-scroll', 'window')
    assert.strictEqual(style(page.element).overflowY, 'visible')
    assert.strictEqual(document.documentElement.style.overscrollBehaviorY, 'contain')
    await page.refresh()
    assert.strictEqual(calls, 2)
  })

  test('the window gets its overscroll back when the component goes', async function (assert) {
    class State {
      @tracked shown = true
    }
    const state = new State()
    await render(
      <template>
        {{#if state.shown}}<PullToRefresh @scroll="window">Short</PullToRefresh>{{/if}}
      </template>,
    )
    assert.strictEqual(document.documentElement.style.overscrollBehaviorY, 'contain')
    state.shown = false
    await settled()
    assert.strictEqual(document.documentElement.style.overscrollBehaviorY, '')
  })

  test('it can go while a refresh is in progress', async function (assert) {
    class State {
      @tracked shown = true
    }
    const state = new State()
    const refresh = new Refresh()
    await render(
      <template>
        {{#if state.shown}}
          <PullToRefresh @onRefresh={{refresh.run}} style="height: 100px">Feed</PullToRefresh>
        {{/if}}
      </template>,
    )
    await new Feed().refresh()
    state.shown = false
    await settled()
    await refresh.finish()
    assert.false(new Feed().exists, 'and nothing fails')
  })

  test('right to left, the indicator stays in the middle', async function (assert) {
    const refresh = new Refresh()
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <PullToRefresh @onRefresh={{refresh.run}} style="height: 200px" as |pull|>
            <Button {{on "click" pull.refresh}}>تحديث</Button>
            <div style="height: 600px">المحتوى</div>
          </PullToRefresh>
        </DirectionProvider>
      </template>,
    )
    const feed = new Feed()
    await feed.refresh()
    const root = feed.element.getBoundingClientRect()
    const indicator = feed.indicator.getBoundingClientRect()
    assert.ok(
      Math.abs(indicator.left - root.left - (root.right - indicator.right)) <= 16,
      'centred (but for the scroll bar)',
    )
    await refresh.finish()
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('every built-in string goes through the translator', async function (assert) {
      const refresh = new Refresh()
      await render(
        <template>
          <PullToRefresh @onRefresh={{refresh.run}} style="height: 100px">⟦feed⟧</PullToRefresh>
        </template>,
      )
      const feed = new Feed()
      await feed.refresh()
      assert.notStrictEqual(feed.announcement, '')
      assert.deepEqual(unlocalized(), [])
      await refresh.finish()
      assert.notStrictEqual(feed.announcement, '')
      assert.deepEqual(unlocalized(), [])
    })

    test('@refreshingLabel and @updatedLabel word the announcements', async function (assert) {
      const refresh = new Refresh()
      await render(
        <template>
          <PullToRefresh
            @onRefresh={{refresh.run}}
            @refreshingLabel="Loading mail"
            @updatedLabel="Mail is current"
            style="height: 100px"
          >⟦feed⟧</PullToRefresh>
        </template>,
      )
      const feed = new Feed()
      await feed.refresh()
      assert.strictEqual(feed.announcement, 'Loading mail')
      await refresh.finish()
      assert.strictEqual(feed.announcement, 'Mail is current')
    })
  })
})
