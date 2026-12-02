import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { NavigationBarHarness, SplitViewHarness, child } from '@ember-joinery/test-support'
import IpadosSplitTwo from 'docs-app/examples/ipados-split-two'
import { Example } from 'docs-app/components/example'

const text = (element: Element | null) => (element?.textContent ?? '').replace(/\s+/g, ' ').trim()

/** The plant library, as a page object: the collections in the sidebar and the plants. */
class Greenhouse extends SplitViewHarness {
  @child(NavigationBarHarness, 'collections') declare sidebarBar: NavigationBarHarness
  @child(NavigationBarHarness, 'plants') declare detailBar: NavigationBarHarness

  get links(): HTMLAnchorElement[] {
    return [...this.element.querySelectorAll<HTMLAnchorElement>('a[data-collection]')]
  }

  /** The name of each collection, in order. */
  get collections(): string[] {
    return this.links.map(link => link.dataset['collection']!)
  }

  get groups(): string[] {
    return [...this.element.querySelectorAll('nav h3')].map(text)
  }

  /** The collection that is marked as the current page. */
  get current(): string | null {
    const link = this.links.find(candidate => candidate.getAttribute('aria-current') === 'page')
    return link?.dataset['collection'] ?? null
  }

  async pick(name: string): Promise<void> {
    await click(this.links.find(link => link.dataset['collection'] === name)!)
  }

  /** The name of each plant in the detail, in order. */
  get plants(): string[] {
    return [...this.element.querySelectorAll<HTMLElement>('[data-plant]')].map(
      plant => plant.dataset['plant']!,
    )
  }

  /** Takes away the request for glass of the element around the example. */
  dropGlass(): void {
    this.element.parentElement!.closest('[data-jn-material]')!.removeAttribute('data-jn-material')
  }
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  await click('[data-test-example-width="375"]')
  const frame = () => find('iframe[width="375"]') as HTMLIFrameElement | null
  await waitUntil(() => frame()?.contentDocument?.querySelector('[data-jn-split-view]'))
  return frame()!.contentDocument!.body
}

module('Example | ipados-split-two', function (hooks) {
  setupRenderingTest(hooks)

  test('the tablet layout: a sidebar of collections beside the plants', async function (assert) {
    await render(<template><IpadosSplitTwo /></template>)
    const view = new Greenhouse()
    assert.strictEqual(view.mode, 'tile')
    assert.deepEqual(view.columnNames, ['sidebar', 'detail'])
    assert.dom(view.sidebar).hasTagName('nav').hasAttribute('aria-label', 'Collections')
    assert.dom(view.detail).hasTagName('main')
    assert.deepEqual(view.groups, ['Library', 'Rooms', 'Kinds'])
    assert.strictEqual(view.collections.length, 16)
    assert.deepEqual(view.collections.slice(0, 3), ['All plants', 'Needs water', 'Favourites'])
    assert.strictEqual(view.current, 'All plants')

    assert.strictEqual(view.sidebarBar.title, 'Greenhouse')
    assert.dom(view.sidebarBar.titleElement).hasTagName('h2')
    assert.true(view.detailBar.hasLargeTitle)
    assert.strictEqual(view.detailBar.title, 'All plants')
    assert.strictEqual(view.detailBar.largeTitle, 'All plants')
    assert.dom(view.detailBar.titleElement).hasTagName('h1', 'the one main heading')
    assert.true(view.detailBar.isSticky)
    assert.strictEqual(view.plants.length, 18)
    const scroller = view.detail.firstElementChild!
    assert.true(scroller.scrollHeight > scroller.clientHeight, 'the plants scroll below the bar')

    await view.pick('Herbs')
    assert.strictEqual(view.current, 'Herbs')
    assert.strictEqual(view.detailBar.title, 'Herbs')
    assert.deepEqual(view.plants, ['Basil', 'Chives', 'Mint', 'Rosemary'])
    await a11yAudit()

    await view.pick('Archive')
    assert.deepEqual(view.plants, [])
    assert.true(text(view.detail).includes('No plants'), 'an empty state')
    await a11yAudit()
  })

  test('the toggle in the bar of the detail hides and shows the sidebar', async function (assert) {
    await render(<template><IpadosSplitTwo /></template>)
    const view = new Greenhouse()
    assert.true(view.detailBar.leading!.contains(view.sidebarToggle))
    await view.toggleSidebar()
    assert.strictEqual(view.visibility, 'detail-only')
    assert.deepEqual(view.columnNames, ['detail'])
    await a11yAudit()
    await view.toggleSidebar()
    assert.strictEqual(view.visibility, 'all')
    assert.strictEqual(view.current, 'All plants')
    await a11yAudit()
  })

  test('on a phone: one column at a time, and a back button', async function (assert) {
    const page = await phoneFrame('ipados-split-two')
    const view = new Greenhouse({ within: page })
    await waitUntil(() => view.isCompact)
    assert.strictEqual(view.compactColumn, 'sidebar', 'the collections first')
    assert.strictEqual(view.backButton, null)
    assert.true(view.links[0]!.getBoundingClientRect().height >= 44, 'a touch target')

    await view.pick('Herbs')
    assert.strictEqual(view.compactColumn, 'detail')
    assert.strictEqual(view.detailBar.title, 'Herbs')
    assert.strictEqual(view.sidebarToggle, null, 'a compact view has no sidebar toggle')
    const back = view.backButton!
    // A button's size is a transition (`transition-all`), so this waits for its end.
    await waitUntil(() => back.getBoundingClientRect().height >= 44)
    assert.true(back.getBoundingClientRect().width >= 44, 'a touch target')

    await view.back()
    assert.strictEqual(view.compactColumn, 'sidebar')
    assert.strictEqual(view.current, 'Herbs')
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right of the detail', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IpadosSplitTwo /></DirectionProvider>
      </template>,
    )
    const view = new Greenhouse()
    const sidebar = view.sidebar.getBoundingClientRect()
    const detail = view.detail.getBoundingClientRect()
    assert.true(sidebar.left >= detail.right - 2, 'the sidebar starts where the detail ends')
    await a11yAudit()
  })

  test('glass: the bar of each column is a material', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><IpadosSplitTwo /></div>
      </template>,
    )
    const view = new Greenhouse()
    for (const bar of [view.sidebarBar.element, view.detailBar.element]) {
      assert.true(getComputedStyle(bar, '::before').backdropFilter.includes('blur'))
    }
    view.dropGlass()
    assert.strictEqual(getComputedStyle(view.detailBar.element, '::before').content, 'none')
    await a11yAudit()
  })
})
