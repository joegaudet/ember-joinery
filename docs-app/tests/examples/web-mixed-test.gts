import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  DropdownMenuHarness,
  EmptyHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  PageHarness,
  TabBarHarness,
  TableHarness,
  child,
} from '@ember-joinery/test-support'
import WebMixed from 'docs-app/examples/web-mixed'
import { Example } from 'docs-app/components/example'

const text = (element: Element) => element.textContent!.trim()

/** Renders the example in its 375px frame, and gives the body of the frame's document. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  await click('[data-test-example-width="375"]')
  const frame = () => find('iframe[width="375"]') as HTMLIFrameElement | null
  await waitUntil(() => frame()?.contentDocument?.querySelector('[data-test-jn="tab-bar"]'))
  return frame()!.contentDocument!.body
}

/** The shell, as a page object: the frame is its root. */
class Shell extends AppShellHarness {
  @child(PageHarness) declare page: PageHarness
  @child(DropdownMenuHarness) declare user: DropdownMenuHarness
  @child(TabBarHarness) declare tabs: TabBarHarness
  @child(NavigationStackHarness) declare stack: NavigationStackHarness
  @child(NavigationBarHarness) declare bar: NavigationBarHarness

  /** The number of `<main>` and of `<h1>` elements in the shell. */
  count(tag: 'main' | 'h1'): number {
    return this.element.querySelectorAll(tag).length
  }

  /** The level-1 links, in the header. */
  get sections(): HTMLElement[] {
    return [...this.header.querySelectorAll<HTMLElement>('nav a')]
  }

  /** The level-2 links: in the sidebar, or in the first screen of a phone's tab. */
  get pages(): HTMLElement[] {
    const region = this.has('sidebar') ? this.sidebar : this.main
    return [...region.querySelectorAll<HTMLElement>('ul a')]
  }

  link(links: HTMLElement[], label: string): HTMLElement {
    return links.find(link => text(link) === label)!
  }
}

module('Example | web-mixed', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: the sections in the header, and the pages of a section in the sidebar', async function (assert) {
    await render(<template><WebMixed /></template>)
    const app = new Shell()
    assert.strictEqual(app.layout, 'default')
    assert.true(app.isFullscreen)
    assert.dom(app.header).includesText('Tallybook')
    assert.true(app.header.contains(app.user.trigger), 'the user menu is in the header')
    assert.strictEqual(app.count('main'), 1)
    assert.strictEqual(app.count('h1'), 1)

    assert.deepEqual(app.sections.map(text), ['Projects', 'Billing', 'Team', 'Settings'])
    assert.dom(app.link(app.sections, 'Projects')).hasAttribute('aria-current', 'page')
    assert.dom(app.sidebar).hasAttribute('aria-label', 'Projects')
    assert.deepEqual(app.pages.map(text), ['All projects', 'Archived', 'Templates'])
    assert.dom(app.link(app.pages, 'All projects')).hasAttribute('aria-current', 'page')
    assert.strictEqual(app.page.title, 'All projects')
    assert.strictEqual(app.page.find(TableHarness).rowCount, 14)

    await click(app.link(app.sections, 'Billing'))
    assert.dom(app.link(app.sections, 'Billing')).hasAttribute('aria-current', 'page')
    assert.dom(app.link(app.sections, 'Projects')).doesNotHaveAttribute('aria-current')
    assert.deepEqual(
      app.pages.map(text),
      ['Invoices', 'Payment methods', 'Plans'],
      'the sidebar changes with the section',
    )
    assert.strictEqual(app.page.title, 'Invoices', 'a section opens on its first page')

    await click(app.link(app.pages, 'Plans'))
    assert.strictEqual(app.page.title, 'Plans')
    assert.dom(app.link(app.pages, 'Plans')).hasAttribute('aria-current', 'page')
    assert.strictEqual(app.page.find(EmptyHarness).title, 'Nothing in Plans yet')

    await app.user.open()
    assert.deepEqual(app.user.items, ['Profile', 'Notifications', 'Log out'])
    await app.user.close()
    await a11yAudit()
  })

  test('on a phone: a tab bar for the sections, and a stack in each tab', async function (assert) {
    const app = new Shell({ within: await phoneFrame('web-mixed') })
    assert.false(app.has('header'), 'no desktop header')
    assert.false(app.has('sidebar'), 'no sidebar')
    assert.true(app.footer.contains(app.tabs.element), 'the tab bar is in the footer')
    assert.deepEqual(app.tabs.labels, ['Projects', 'Billing', 'Team', 'Settings'])
    assert.strictEqual(app.tabs.current, 'Projects')
    assert.strictEqual(app.bar.title, 'Projects')
    assert.strictEqual(app.stack.depth, 0)
    assert.strictEqual(app.stack.backButton, null, 'the first screen has no back button')

    await app.tabs.select('Billing')
    assert.strictEqual(app.tabs.current, 'Billing')
    assert.strictEqual(app.bar.title, 'Billing')
    assert.deepEqual(app.pages.map(text), ['Invoices', 'Payment methods', 'Plans'])
    const row = app.link(app.pages, 'Invoices')
    assert.ok(row.getBoundingClientRect().height >= 44, 'a touch target of 44px')

    await click(row)
    assert.strictEqual(app.stack.depth, 1, 'a page is on the stack')
    assert.strictEqual(app.bar.title, 'Invoices')
    assert.strictEqual(app.stack.backLabel, 'Billing')
    assert.strictEqual(app.page.find(TableHarness).rowCount, 6)
    assert.strictEqual(app.count('h1'), 1)

    await app.stack.back()
    assert.strictEqual(app.stack.depth, 0)
    assert.strictEqual(app.bar.title, 'Billing', 'back returns to the list of pages')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right of the content', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebMixed /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const nav = app.sidebar.getBoundingClientRect()
    const content = app.page.element.getBoundingClientRect()
    assert.ok(nav.left >= content.right - 1, 'the sidebar starts where the content ends')
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><WebMixed /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().header, '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the header blurs what scrolls under it')
    assert.dom(new Shell().sidebar).hasClass('jn-material', 'the sidebar is a material')
    await a11yAudit()

    await render(<template><WebMixed /></template>)
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    await a11yAudit()
  })
})
