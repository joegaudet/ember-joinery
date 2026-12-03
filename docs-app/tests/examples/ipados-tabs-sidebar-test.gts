import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  NavigationStackHarness,
  PageHarness,
  SidebarHarness,
  TabBarHarness,
  child,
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
  await waitUntil(() => frame()?.contentDocument?.querySelector('[data-jn-app-shell-footer]'))
  return frame()!.contentDocument!.body
}

module('Example | ipados-tabs-sidebar', function (hooks) {
  setupRenderingTest(hooks)

  test('the tablet layout: a capsule of tabs at the top, over the content', async function (assert) {
    await render(<template><IpadosTabsSidebar /></template>)
    const shell = new Larder()
    assert.true(shell.isFullscreen)
    assert.false(shell.has('sidebar'))
    assert.false(shell.has('footer'))
    assert.true(shell.header.contains(shell.tabs.element), 'the tabs are in the header')
    assert.strictEqual(shell.tabs.placement, 'top')
    assert.strictEqual(shell.tabs.variant, 'floating')
    assert.strictEqual(shell.tabs.label, 'Sections')
    assert.deepEqual(shell.tabs.labels, ['Today', 'Recipes', 'Plans', 'Shopping'])
    assert.strictEqual(shell.tabs.current, 'Today')
    assert.strictEqual(shell.showSidebar.label, 'Show sidebar')
    const capsule = shell.tabs.part('surface')
    const button = shell.showSidebar.element.getBoundingClientRect()
    assert.true(button.right <= capsule.getBoundingClientRect().left, 'the button is beside it')
    assert.strictEqual(shell.page.title, 'Today')
    assert.dom(shell.page.titleElement).hasTagName('h1')
    assert.strictEqual(shell.recipes.length, 4)
    await a11yAudit()

    await shell.tabs.select('Recipes')
    assert.strictEqual(shell.tabs.current, 'Recipes')
    assert.strictEqual(shell.page.title, 'Recipes')
    assert.strictEqual(shell.recipes.length, 16)
    assert.true(shell.main.scrollHeight > shell.main.clientHeight, 'the recipes scroll')
    await shell.tabs.select('Plans')
    assert.deepEqual(shell.recipes, [])
    assert.true((shell.page.body.textContent ?? '').includes('You have no plan for this week.'))
    await a11yAudit()
  })

  test('the sidebar replaces the tab bar, and a button in it goes back', async function (assert) {
    await render(<template><IpadosTabsSidebar /></template>)
    const shell = new Larder()
    await shell.showSidebar.click()
    assert.true(shell.has('sidebar'))
    assert.false(shell.has('header'), 'the tab bar goes')
    assert.false(shell.tabs.exists)
    assert.deepEqual(shell.nav.menuButtonLabels, [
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
    assert.deepEqual(shell.nav.groupLabels, ['Collections'])
    const current = () => shell.nav.menuButtons.filter(candidate => candidate.isActive)
    assert.deepEqual(
      current().map(candidate => candidate.label),
      ['Today'],
    )
    assert.dom(current()[0]!.element).hasAttribute('aria-current', 'page')
    assert.true(shell.page.isHeaderSticky, 'the title is a bar')
    await a11yAudit()

    await shell.nav.menuButtons.find(candidate => candidate.label === 'Soups')!.click()
    assert.strictEqual(shell.page.title, 'Soups')
    assert.strictEqual(shell.recipes.length, 4)
    assert.deepEqual(
      current().map(candidate => candidate.label),
      ['Soups'],
    )
    await a11yAudit()

    await shell.showTabBar.click()
    assert.false(shell.has('sidebar'))
    assert.strictEqual(shell.tabs.current, 'Recipes', 'a collection is a part of the recipes')
    assert.strictEqual(shell.page.title, 'Soups', 'the screen stays')
    await a11yAudit()
  })

  test('a recipe opens as the second screen of the stack', async function (assert) {
    await render(<template><IpadosTabsSidebar /></template>)
    const shell = new Larder()
    const stack = new NavigationStackHarness()
    assert.strictEqual(stack.depth, 0)
    assert.strictEqual(stack.backButton, null)
    await shell.open('Leek and potato soup')
    assert.strictEqual(stack.depth, 1)
    assert.strictEqual(stack.direction, 'push')
    assert.strictEqual(shell.page.title, 'Leek and potato soup')
    assert.strictEqual(stack.backLabel, 'Today')
    assert.strictEqual(shell.tabs.current, 'Today', 'the section stays current')
    await a11yAudit()
    await stack.back()
    assert.strictEqual(stack.depth, 0)
    assert.strictEqual(shell.page.title, 'Today')
    await a11yAudit()
  })

  test('on a phone: the tab bar is at the bottom, and a recipe has a back button', async function (assert) {
    const page = await phoneFrame('ipados-tabs-sidebar')
    const shell = new Larder({ within: page })
    const stack = new NavigationStackHarness({ within: page })
    assert.false(shell.has('header'), 'no capsule at the top')
    assert.false(shell.has('sidebar'))
    assert.true(shell.footer.contains(shell.tabs.element))
    assert.strictEqual(shell.tabs.placement, 'bottom')
    assert.strictEqual(shell.tabs.variant, 'bar')
    assert.deepEqual(shell.tabs.labels, ['Today', 'Recipes', 'Plans', 'Shopping'])
    const bar = shell.tabs.element.getBoundingClientRect()
    assert.true(bar.bottom > 750 && bar.bottom <= 800, 'at the bottom of the screen')
    assert.true(shell.tabs.item('Recipes').getBoundingClientRect().height >= 44, 'a touch target')

    await shell.tabs.select('Recipes')
    assert.strictEqual(shell.tabs.current, 'Recipes')
    assert.strictEqual(shell.page.title, 'Recipes')
    assert.true(shell.links[0]!.getBoundingClientRect().height >= 44, 'a touch target')

    await shell.open('Chickpea curry')
    assert.strictEqual(stack.depth, 1)
    assert.strictEqual(shell.page.title, 'Chickpea curry')
    assert.strictEqual(stack.backLabel, 'Recipes')
    const back = stack.backButton!
    // A button's size is a transition (`transition-all`), so this waits for its end.
    await waitUntil(() => back.getBoundingClientRect().height >= 44)
    await stack.back()
    assert.strictEqual(stack.depth, 0)
    assert.strictEqual(shell.page.title, 'Recipes')
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the sidebar and the sidebar button are on the right', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IpadosTabsSidebar /></DirectionProvider>
      </template>,
    )
    const shell = new Larder()
    const middle = () => {
      const main = shell.main.getBoundingClientRect()
      return main.left + main.width / 2
    }
    assert.true(shell.showSidebar.element.getBoundingClientRect().left > middle())
    await shell.showSidebar.click()
    assert.true(
      shell.sidebar.getBoundingClientRect().left >= shell.main.getBoundingClientRect().right - 1,
      'the sidebar starts where the content ends',
    )
    await a11yAudit()
  })

  test('glass: the capsule of tabs, the sidebar button and the sidebar are materials', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><IpadosTabsSidebar /></div>
      </template>,
    )
    const shell = new Larder()
    const blurs = (element: Element) =>
      getComputedStyle(element, '::before').backdropFilter.includes('blur')
    const capsule = shell.tabs.part('surface')
    assert.true(blurs(capsule))
    assert.true(blurs(shell.showSidebar.element.parentElement!))
    assert.strictEqual(getComputedStyle(shell.header, '::before').content, 'none', 'a clear header')
    await a11yAudit()
    await shell.showSidebar.click()
    assert.true(blurs(shell.sidebar))
    shell.dropGlass()
    assert.strictEqual(getComputedStyle(shell.sidebar, '::before').content, 'none', 'opaque')
    await a11yAudit()
  })
})
