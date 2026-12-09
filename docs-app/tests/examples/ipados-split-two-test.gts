import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, getRootElement, render, settled, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  DocumentHarness,
  NavigationBarHarness,
  SplitViewHarness,
  child,
  setupSystemRail,
  the,
} from '@ember-joinery/test-support'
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

  /** Whether the plants are taller than the box that scrolls them. */
  get detailScrolls(): boolean {
    const scroller = this.detail.firstElementChild!
    return scroller.scrollHeight > scroller.clientHeight
  }

  /** The height of the back button, which grows in a transition. */
  get backHeight(): number {
    return this.backButton?.getBoundingClientRect().height ?? 0
  }

  /** Takes away the request for glass of the element around the example. */
  dropGlass(): void {
    this.element.parentElement!.closest('[data-jn-material]')!.removeAttribute('data-jn-material')
  }
}

/** The guide's example: its width switcher, and the frame that shows the example at 375px. */
class ExampleFrame extends DocumentHarness {
  get phoneWidth(): HTMLElement | null {
    return getRootElement().querySelector('[data-test-example-width="375"]')
  }

  get phone(): HTMLIFrameElement | null {
    return getRootElement().querySelector('iframe[width="375"]')
  }

  /** Switches to 375px, and gives the frame's body once `selector` is in it. */
  async phoneBody(selector: string): Promise<HTMLElement> {
    await click(this.phoneWidth!)
    await waitUntil(() => this.phone?.contentDocument?.querySelector(selector))
    return this.phone!.contentDocument!.body
  }
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new ExampleFrame().phoneBody('[data-jn-split-view]')
}

module('Example | ipados-split-two', function (hooks) {
  setupRenderingTest(hooks)

  test('the tablet layout: a sidebar of collections beside the plants', async function () {
    await render(<template><IpadosSplitTwo /></template>)
    const view = new Greenhouse()
    await view.read('mode').should.equal('tile')
    await view.read('columnNames').should.eql(['sidebar', 'detail'])
    await view.tagNameOf('sidebar').should.equal('nav')
    await view.attributeOf('sidebar', 'aria-label').should.equal('Collections')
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
    // the plants scroll below the bar
    await view.read('detailScrolls').should.be.true()

    await view.pick('Herbs')
    await view.read('current').should.equal('Herbs')
    await view.detailBar.read('title').should.equal('Herbs')
    await view.read('plants').should.eql(['Basil', 'Chives', 'Mint', 'Rosemary'])
    await a11yAudit()

    await view.pick('Archive')
    await view.read('plants').should.eql([])
    // an empty state
    await view.textOf('detail').should.include('No plants')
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
    const link = await view.boxOf(view.links[0]!)
    await the(link.height >= 44).should.be.true()

    await view.pick('Herbs')
    await view.read('compactColumn').should.equal('detail')
    await view.detailBar.read('title').should.equal('Herbs')
    // a compact view has no sidebar toggle
    await view.read('sidebarToggle').should.be.null()
    // A button's size is a transition (`transition-all`), so this waits for its end.
    await waitUntil(() => view.backHeight >= 44)
    const back = await view.boxOf('backButton')
    // a touch target
    await the(back.width >= 44).should.be.true()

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
    const sidebar = await view.boxOf('sidebar')
    const detail = await view.boxOf('detail')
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
    for (const bar of [view.sidebarBar, view.detailBar]) {
      await bar.styleOf('element', 'backdrop-filter', '::before').should.include('blur')
    }
    view.dropGlass()
    await view.detailBar.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

const labelOf = (element: Element) => element.getAttribute('aria-label')

module('Example | ipados-split-two | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const rail = setupSystemRail(hooks)

  test('the sidebar toggle and "Add plant" are in the rail, and in the bar without it', async function () {
    await render(<template><IpadosSplitTwo /></template>)
    const view = new Greenhouse()
    await view.read('hasShellToolbar').should.be.true()
    await the(view.shellToolbar.controls.length).should.equal(1)
    await the(view.shellToolbar.controls[0]!.contains(view.sidebarToggle)).should.be.true()
    await the(view.shellToolbar.items.map(labelOf)).should.eql(['Add plant'])
    await the(view.detailBar.leading!.contains(view.sidebarToggle)).should.be.false()
    await the(view.detailBar.element.querySelector('[aria-label="Add plant"]')).should.be.null()
    // the toggle in the rail works
    await view.toggleSidebar()
    await view.read('visibility').should.equal('detail-only')
    await view.toggleSidebar()
    await view.read('visibility').should.equal('all')
    await a11yAudit()

    rail.set(false)
    await settled()
    await view.read('hasShellToolbar').should.be.false()
    await the(view.detailBar.leading!.contains(view.sidebarToggle)).should.be.true()
    await the(
      view.detailBar.trailing!.querySelector('[aria-label="Add plant"]'),
    ).should.not.be.null()
    await a11yAudit()
  })
})
