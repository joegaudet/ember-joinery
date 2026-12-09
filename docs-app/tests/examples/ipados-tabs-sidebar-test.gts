import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render, settled, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  DocumentHarness,
  NavigationStackHarness,
  PageHarness,
  SidebarHarness,
  TabBarHarness,
  child,
  setupSystemRail,
  the,
} from '@ember-joinery/test-support'
import IpadosTabsSidebar from 'docs-app/examples/ipados-tabs-sidebar'
import { Example } from 'docs-app/components/example'

/** The recipe app, as a page object: its navigation (tabs or a sidebar) and its screen. */
class Larder extends AppShellHarness {
  @child(TabBarHarness) declare tabs: TabBarHarness
  @child(SidebarHarness) declare nav: SidebarHarness
  @child(PageHarness) declare page: PageHarness
  @child(ButtonHarness, 'show-sidebar') declare showSidebar: ButtonHarness
  @child(ButtonHarness, 'show-tab-bar') declare showTabBar: ButtonHarness

  get links(): HTMLAnchorElement[] {
    return [...this.main.querySelectorAll<HTMLAnchorElement>('a[data-recipe]')]
  }

  /** The name of each recipe in the list, in order. */
  get recipes(): string[] {
    return this.links.map(link => link.dataset['recipe']!)
  }

  async open(name: string): Promise<void> {
    await click(this.links.find(link => link.dataset['recipe'] === name)!)
  }

  /** Whether the content is taller than its box, so that it scrolls. */
  get mainScrolls(): boolean {
    return this.main.scrollHeight > this.main.clientHeight
  }

  /** The element around the sidebar button, which is the material. */
  get sidebarButtonWrapper(): HTMLElement {
    return this.showSidebar.element.parentElement!
  }

  /** The height of an element on the page. */
  heightOf(element: Element): number {
    return element.getBoundingClientRect().height
  }

  /** Takes away the request for glass of the element around the example. */
  dropGlass(): void {
    this.element.parentElement!.closest('[data-jn-material]')!.removeAttribute('data-jn-material')
  }
}

/** The guide's example frame: its width switcher, and the page in its 375px frame. */
class GuideFrame extends DocumentHarness {
  get phone(): HTMLIFrameElement | null {
    return this.element.querySelector<HTMLIFrameElement>('iframe[width="375"]')
  }

  /** Shows the example at 375px, and gives the frame's body once `ready` renders in it. */
  async phoneBody(ready: string): Promise<HTMLElement> {
    await click(this.element.querySelector<HTMLElement>('[data-test-example-width="375"]')!)
    await waitUntil(() => this.phone?.contentDocument?.querySelector(ready))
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
  return new GuideFrame().phoneBody('[data-jn-app-shell-footer]')
}

module('Example | ipados-tabs-sidebar', function (hooks) {
  setupRenderingTest(hooks)

  test('the tablet layout: a capsule of tabs at the top, over the content', async function () {
    await render(<template><IpadosTabsSidebar /></template>)
    const shell = new Larder()
    await shell.read('isFullscreen').should.be.true()
    await the(shell.has('sidebar')).should.be.false()
    await the(shell.has('footer')).should.be.false()
    // the tabs are in the header
    await the(shell.header.contains(shell.tabs.element)).should.be.true()
    await shell.tabs.read('placement').should.equal('top')
    await shell.tabs.read('variant').should.equal('floating')
    await shell.tabs.read('label').should.equal('Sections')
    await shell.tabs.read('labels').should.eql(['Today', 'Recipes', 'Plans', 'Shopping'])
    await shell.tabs.read('current').should.equal('Today')
    await shell.showSidebar.read('label').should.equal('Show sidebar')
    const capsule = await shell.tabs.boxOf(shell.tabs.part('surface'))
    const button = await shell.showSidebar.boxOf()
    // the button is beside it
    await the(button.right <= capsule.left).should.be.true()
    await shell.page.read('title').should.equal('Today')
    await shell.page.tagNameOf('titleElement').should.equal('h1')
    await shell.read('recipes').should.have.length(4)
    await a11yAudit()

    await shell.tabs.select('Recipes')
    await shell.tabs.read('current').should.equal('Recipes')
    await shell.page.read('title').should.equal('Recipes')
    await shell.read('recipes').should.have.length(16)
    // the recipes scroll
    await shell.read('mainScrolls').should.be.true()
    await shell.tabs.select('Plans')
    await shell.read('recipes').should.eql([])
    await shell.page.textOf('body').should.include('You have no plan for this week.')
    await a11yAudit()
  })

  test('the sidebar replaces the tab bar, and a button in it goes back', async function () {
    await render(<template><IpadosTabsSidebar /></template>)
    const shell = new Larder()
    await shell.showSidebar.click()
    await the(shell.has('sidebar')).should.be.true()
    // the tab bar goes
    await the(shell.has('header')).should.be.false()
    await shell.tabs.read('exists').should.be.false()
    await shell.nav
      .read('menuButtonLabels')
      .should.eql([
        'Today',
        'Recipes',
        'Plans',
        'Shopping',
        'Weeknight',
        'Soups',
        'Baking',
        'Preserves',
        'For guests',
      ])
    await shell.nav.read('groupLabels').should.eql(['Collections'])
    const current = () => shell.nav.menuButtons.filter(candidate => candidate.isActive)
    await the(current().map(candidate => candidate.label)).should.eql(['Today'])
    await current()[0]!.attributeOf('element', 'aria-current').should.equal('page')
    // the title is a bar
    await shell.page.read('isHeaderSticky').should.be.true()
    await a11yAudit()

    await shell.nav.menuButtons.find(candidate => candidate.label === 'Soups')!.click()
    await shell.page.read('title').should.equal('Soups')
    await shell.read('recipes').should.have.length(4)
    await the(current().map(candidate => candidate.label)).should.eql(['Soups'])
    await a11yAudit()

    await shell.showTabBar.click()
    await the(shell.has('sidebar')).should.be.false()
    // a collection is a part of the recipes
    await shell.tabs.read('current').should.equal('Recipes')
    // the screen stays
    await shell.page.read('title').should.equal('Soups')
    await a11yAudit()
  })

  test('a recipe opens as the second screen of the stack', async function () {
    await render(<template><IpadosTabsSidebar /></template>)
    const shell = new Larder()
    const stack = new NavigationStackHarness()
    await stack.read('depth').should.equal(0)
    await stack.read('backButton').should.be.null()
    await shell.open('Leek and potato soup')
    await stack.read('depth').should.equal(1)
    await stack.read('direction').should.equal('push')
    await shell.page.read('title').should.equal('Leek and potato soup')
    await stack.read('backLabel').should.equal('Today')
    // the section stays current
    await shell.tabs.read('current').should.equal('Today')
    await a11yAudit()
    await stack.back()
    await stack.read('depth').should.equal(0)
    await shell.page.read('title').should.equal('Today')
    await a11yAudit()
  })

  test('on a phone: the tab bar is at the bottom, and a recipe has a back button', async function () {
    const page = await phoneFrame('ipados-tabs-sidebar')
    const shell = new Larder({ within: page })
    const stack = new NavigationStackHarness({ within: page })
    // no capsule at the top
    await the(shell.has('header')).should.be.false()
    await the(shell.has('sidebar')).should.be.false()
    await the(shell.footer.contains(shell.tabs.element)).should.be.true()
    await shell.tabs.read('placement').should.equal('bottom')
    await shell.tabs.read('variant').should.equal('bar')
    await shell.tabs.read('labels').should.eql(['Today', 'Recipes', 'Plans', 'Shopping'])
    const bar = await shell.tabs.boxOf()
    // at the bottom of the screen
    await the(bar.bottom > 750 && bar.bottom <= 800).should.be.true()
    // a touch target
    const recipesTab = await shell.tabs.boxOf(shell.tabs.item('Recipes'))
    await the(recipesTab.height >= 44).should.be.true()

    await shell.tabs.select('Recipes')
    await shell.tabs.read('current').should.equal('Recipes')
    await shell.page.read('title').should.equal('Recipes')
    // a touch target
    await the((await shell.boxOf(shell.links[0]!)).height >= 44).should.be.true()

    await shell.open('Chickpea curry')
    await stack.read('depth').should.equal(1)
    await shell.page.read('title').should.equal('Chickpea curry')
    await stack.read('backLabel').should.equal('Recipes')
    const back = stack.backButton!
    // A button's size is a transition (`transition-all`), so this waits for its end.
    await waitUntil(() => shell.heightOf(back) >= 44)
    await stack.back()
    await stack.read('depth').should.equal(0)
    await shell.page.read('title').should.equal('Recipes')
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the sidebar and the sidebar button are on the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IpadosTabsSidebar /></DirectionProvider>
      </template>,
    )
    const shell = new Larder()
    const main = await shell.boxOf('main')
    const middle = main.left + main.width / 2
    await the((await shell.showSidebar.boxOf()).left > middle).should.be.true()
    await shell.showSidebar.click()
    // the sidebar starts where the content ends
    await the(
      (await shell.boxOf('sidebar')).left >= (await shell.boxOf('main')).right - 1,
    ).should.be.true()
    await a11yAudit()
  })

  test('glass: the capsule of tabs, the sidebar button and the sidebar are materials', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><IpadosTabsSidebar /></div>
      </template>,
    )
    const shell = new Larder()
    await shell.tabs
      .styleOf(shell.tabs.part('surface'), 'backdrop-filter', '::before')
      .should.include('blur')
    await shell
      .styleOf('sidebarButtonWrapper', 'backdrop-filter', '::before')
      .should.include('blur')
    // a clear header
    await shell.styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
    await shell.showSidebar.click()
    await shell.styleOf('sidebar', 'backdrop-filter', '::before').should.include('blur')
    shell.dropGlass()
    // opaque
    await shell.styleOf('sidebar', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | ipados-tabs-sidebar | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const rail = setupSystemRail(hooks)

  test('the sidebar button is in the rail, and beside the tabs without it', async function () {
    await render(<template><IpadosTabsSidebar /></template>)
    const shell = new Larder()
    await shell.read('hasShellToolbar').should.be.true()
    await the(shell.shellToolbar.controls.length).should.equal(1)
    await the(shell.shellToolbar.controls[0]!.contains(shell.showSidebar.element)).should.be.true()
    await the(shell.header.contains(shell.showSidebar.element)).should.be.false()
    // the tabs stay in the header
    await the(shell.header.contains(shell.tabs.element)).should.be.true()
    await a11yAudit()
    await shell.showSidebar.click()
    await the(shell.has('sidebar')).should.be.true()
    // the rail has no sidebar button now: the sidebar has its own button back
    await the(shell.shellToolbar.controls.length).should.equal(0)
    await shell.showTabBar.click()

    rail.set(false)
    await settled()
    await shell.read('hasShellToolbar').should.be.false()
    await the(shell.header.contains(shell.showSidebar.element)).should.be.true()
    await a11yAudit()
  })
})
