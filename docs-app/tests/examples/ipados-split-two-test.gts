import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { NavigationBarHarness, SplitViewHarness, child, the } from '@ember-joinery/test-support'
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
    await view.read('mode').should.equal('tile')
    await view.read('columnNames').should.eql(['sidebar', 'detail'])
    assert.dom(view.sidebar).hasTagName('nav').hasAttribute('aria-label', 'Collections')
    await view.tagNameOf('detail').should.equal('main')
    await view.read('groups').should.eql(['Library', 'Rooms', 'Kinds'])
    await view.read('collections').should.have.length(16)
    await the(view.collections.slice(0, 3)).should.eql(['All plants', 'Needs water', 'Favourites'])
    await view.read('current').should.equal('All plants')

    await view.sidebarBar.read('title').should.equal('Greenhouse')
    await view.sidebarBar.tagNameOf('titleElement').should.equal('h2')
    await view.detailBar.read('hasLargeTitle').should.be.true()
    await view.detailBar.read('title').should.equal('All plants')
    await view.detailBar.read('largeTitle').should.equal('All plants')
    // the one main heading
    await view.detailBar.tagNameOf('titleElement').should.equal('h1')
    await view.detailBar.read('isSticky').should.be.true()
    await view.read('plants').should.have.length(18)
    const scroller = view.detail.firstElementChild!
    // the plants scroll below the bar
    await the(scroller.scrollHeight > scroller.clientHeight).should.be.true()

    await view.pick('Herbs')
    await view.read('current').should.equal('Herbs')
    await view.detailBar.read('title').should.equal('Herbs')
    await view.read('plants').should.eql(['Basil', 'Chives', 'Mint', 'Rosemary'])
    await a11yAudit()

    await view.pick('Archive')
    await view.read('plants').should.eql([])
    // an empty state
    await the(text(view.detail).includes('No plants')).should.be.true()
    await a11yAudit()
  })

  test('the toggle in the bar of the detail hides and shows the sidebar', async function () {
    await render(<template><IpadosSplitTwo /></template>)
    const view = new Greenhouse()
    await the(view.detailBar.leading!.contains(view.sidebarToggle)).should.be.true()
    await view.toggleSidebar()
    await view.read('visibility').should.equal('detail-only')
    await view.read('columnNames').should.eql(['detail'])
    await a11yAudit()
    await view.toggleSidebar()
    await view.read('visibility').should.equal('all')
    await view.read('current').should.equal('All plants')
    await a11yAudit()
  })

  test('on a phone: one column at a time, and a back button', async function () {
    const page = await phoneFrame('ipados-split-two')
    const view = new Greenhouse({ within: page })
    await waitUntil(() => view.isCompact)
    // the collections first
    await view.read('compactColumn').should.equal('sidebar')
    await view.read('backButton').should.be.null()
    // a touch target
    await the(view.links[0]!.getBoundingClientRect().height >= 44).should.be.true()

    await view.pick('Herbs')
    await view.read('compactColumn').should.equal('detail')
    await view.detailBar.read('title').should.equal('Herbs')
    // a compact view has no sidebar toggle
    await view.read('sidebarToggle').should.be.null()
    const back = view.backButton!
    // A button's size is a transition (`transition-all`), so this waits for its end.
    await waitUntil(() => back.getBoundingClientRect().height >= 44)
    // a touch target
    await the(back.getBoundingClientRect().width >= 44).should.be.true()

    await view.back()
    await view.read('compactColumn').should.equal('sidebar')
    await view.read('current').should.equal('Herbs')
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right of the detail', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IpadosSplitTwo /></DirectionProvider>
      </template>,
    )
    const view = new Greenhouse()
    const sidebar = view.sidebar.getBoundingClientRect()
    const detail = view.detail.getBoundingClientRect()
    // the sidebar starts where the detail ends
    await the(sidebar.left >= detail.right - 2).should.be.true()
    await a11yAudit()
  })

  test('glass: the bar of each column is a material', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><IpadosSplitTwo /></div>
      </template>,
    )
    const view = new Greenhouse()
    for (const bar of [view.sidebarBar.element, view.detailBar.element]) {
      await the(getComputedStyle(bar, '::before').backdropFilter.includes('blur')).should.be.true()
    }
    view.dropGlass()
    await view.detailBar.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})
