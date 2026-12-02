import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  InputHarness,
  ItemHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  TabBarHarness,
  child,
} from '@ember-joinery/test-support'
import IosTabs from 'docs-app/examples/ios-tabs'
import { Example } from 'docs-app/components/example'

/** The shell, as a page object: the frame, the tab bar, and the stack of the current tab. */
class Shell extends AppShellHarness {
  @child(TabBarHarness) declare tabs: TabBarHarness
  @child(NavigationStackHarness) declare stack: NavigationStackHarness
  @child(NavigationBarHarness) declare bar: NavigationBarHarness

  get rows(): ItemHarness[] {
    return this.findAll(ItemHarness)
  }

  /** A row, by its title. */
  row(title: string): ItemHarness {
    return this.rows.find(row => row.title === title)!
  }
  /** The number of `main` landmarks in the shell. */
  get mainLandmarks(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `h1` headings in the shell. */
  get topHeadings(): number {
    return this.element.querySelectorAll('h1').length
  }
}

const scrolled = (element: Element) =>
  new Promise(resolve => element.addEventListener('scroll', resolve, { once: true }))

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{760}} />
    </template>,
  )
  await click('[data-test-example-width="375"]')
  const frame = () => find('iframe[width="375"]') as HTMLIFrameElement | null
  await waitUntil(() => frame()?.contentDocument?.querySelector('[data-test-jn="item"]'))
  return frame()!.contentDocument!.body
}

module('Example | ios-tabs', function (hooks) {
  setupRenderingTest(hooks)

  test('the wide layout: a centred column, four tabs with a stack each, and a search', async function (assert) {
    await render(<template><IosTabs /></template>)
    const app = new Shell()
    assert.true(app.isFullscreen, 'only the content scrolls')
    const frame = getComputedStyle(app.element)
    assert.strictEqual(frame.maxWidth, '480px', 'a column of 30rem at most')
    assert.strictEqual(frame.marginLeft, frame.marginRight, 'in the centre')
    assert.strictEqual(frame.borderLeftWidth, '1px', 'with a border at each side')
    assert.strictEqual(app.mainLandmarks, 1)
    assert.strictEqual(app.topHeadings, 1)

    assert.true(app.footer.contains(app.tabs.element), 'the tab bar is in the footer')
    assert.dom(app.footer).doesNotHaveClass('jn-material', 'the capsule is the material')
    assert.strictEqual(app.tabs.variant, 'floating')
    assert.deepEqual(app.tabs.labels, ['Listen', 'Browse', 'Radio', 'Library'])
    assert.strictEqual(app.tabs.current, 'Listen')
    assert.dom(app.tabs.search).hasAttribute('aria-label', 'Search')
    assert.dom(app.tabs.accessory).includesText('Low Tide')
    assert.strictEqual(app.bar.title, 'Listen')
    assert.strictEqual(app.bar.largeTitle, 'Listen')

    await app.row('Morning Mix').click()
    assert.strictEqual(app.stack.depth, 1)
    assert.strictEqual(app.bar.title, 'Morning Mix')
    assert.strictEqual(app.stack.backLabel, 'Listen')

    await app.tabs.select('Library')
    assert.strictEqual(app.tabs.current, 'Library')
    assert.strictEqual(app.stack.depth, 0, 'each tab has its own stack')
    assert.strictEqual(app.bar.title, 'Library')

    await app.tabs.select('Listen')
    assert.strictEqual(app.bar.title, 'Morning Mix', 'a tab keeps its screen')
    await app.tabs.select('Listen')
    assert.strictEqual(app.stack.depth, 0, 'the current tab goes back to its first screen')

    await click(app.tabs.search!)
    assert.strictEqual(app.tabs.current, null)
    assert.dom(app.tabs.search).hasAttribute('aria-current', 'page')
    assert.strictEqual(app.bar.title, 'Search')
    const search = app.find(InputHarness)
    assert.strictEqual(search.label, 'Search music')
    await search.fillIn('tide')
    assert.deepEqual(
      app.rows.map(row => row.title),
      ['Low Tide', 'Tidewater FM'],
    )
    await a11yAudit()
  })

  test('a scroll down makes the tab bar small, and the mini player plays and stops', async function (assert) {
    await render(<template><IosTabs /></template>)
    const app = new Shell()
    // A short window, so the list scrolls at each size of the test's browser.
    app.element.style.height = '400px'
    assert.false(app.tabs.isMinimized)
    app.main.scrollTop = 40
    await scrolled(app.main)
    app.main.scrollTop = 300
    await waitUntil(() => app.tabs.isMinimized)
    assert.true(app.tabs.isMinimized)

    const player = new ButtonHarness({ within: app.tabs.accessory! })
    assert.strictEqual(player.label, 'Pause')
    await player.click()
    assert.strictEqual(player.label, 'Play')
    await a11yAudit()
  })

  test('on a phone: the tab bar changes the screen, a row pushes a screen and Back returns', async function (assert) {
    const page = await phoneFrame('ios-tabs')
    const view = page.ownerDocument.defaultView!
    const app = new Shell({ within: page })
    assert.strictEqual(app.element.getBoundingClientRect().width, 375, 'the full width')
    assert.strictEqual(view.getComputedStyle(app.element).borderLeftWidth, '0px', 'no border')
    for (const item of [...app.tabs.items, app.tabs.search!]) {
      const { width, height } = item.getBoundingClientRect()
      assert.ok(width >= 44 && height >= 44, 'a tab is a 44px target')
    }
    const bar = app.tabs.part('surface').getBoundingClientRect()
    const content = app.main.getBoundingClientRect()
    assert.ok(bar.top < content.bottom, 'the content scrolls under the tab bar')

    await app.tabs.select('Radio')
    assert.strictEqual(app.tabs.current, 'Radio')
    assert.strictEqual(app.bar.title, 'Radio')

    await app.row('Tidewater FM').click()
    assert.strictEqual(app.stack.depth, 1)
    assert.strictEqual(app.bar.title, 'Tidewater FM')
    assert.ok(app.stack.backButton!.getBoundingClientRect().height >= 44, 'Back is 44px')

    await app.stack.back()
    assert.strictEqual(app.stack.depth, 0)
    assert.strictEqual(app.bar.title, 'Radio')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the first tab is at the right', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IosTabs /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const first = app.tabs.item('Listen').getBoundingClientRect()
    const last = app.tabs.item('Library').getBoundingClientRect()
    const search = app.tabs.search!.getBoundingClientRect()
    assert.ok(first.left >= last.right, 'the first tab is on the right of the last')
    assert.ok(search.right <= last.left, 'and the search is on the left of the tabs')

    await app.row('Morning Mix').click()
    const back = app.stack.backButton!.getBoundingClientRect()
    const title = app.bar.titleElement!.getBoundingClientRect()
    assert.ok(back.left >= title.right, 'Back is on the right of the title')
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><IosTabs /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().tabs.part('surface'), '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the tab bar blurs what scrolls under it')
    await a11yAudit()

    await render(<template><IosTabs /></template>)
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    await a11yAudit()
  })
})
