import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  EmptyHarness,
  ItemHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  PageHarness,
  TabBarHarness,
  TooltipHarness,
  child,
} from '@ember-joinery/test-support'
import WebRail from 'docs-app/examples/web-rail'
import { Example } from 'docs-app/components/example'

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
  @child(TabBarHarness) declare tabs: TabBarHarness
  @child(NavigationStackHarness) declare stack: NavigationStackHarness
  @child(NavigationBarHarness) declare bar: NavigationBarHarness

  /** The number of `<main>` and of `<h1>` elements in the shell. */
  count(tag: 'main' | 'h1'): number {
    return this.element.querySelectorAll(tag).length
  }

  /** The items of the page. */
  get items(): ItemHarness[] {
    return this.page.findAll(ItemHarness)
  }

  /** The text of a link, without the count at its end. */
  label(link: Element): string {
    return link.querySelector('span')!.textContent!.trim()
  }

  /** The rail: the list of the apps. */
  get rail(): HTMLElement {
    return this.sidebar.querySelector<HTMLElement>('ul[aria-label="Apps"]')!
  }

  /** The first-tier links, in the rail. */
  get apps(): HTMLElement[] {
    return [...this.rail.querySelectorAll<HTMLElement>('a')]
  }

  /** The second-tier list: beside the rail, or the first screen of a phone's tab. */
  get viewList(): HTMLElement {
    const region = this.has('sidebar') ? this.sidebar : this.main
    return region.querySelector<HTMLElement>('ul:not([aria-label="Apps"])')!
  }

  get views(): HTMLElement[] {
    return [...this.viewList.querySelectorAll<HTMLElement>('a')]
  }

  get appLabels(): string[] {
    return this.apps.map(link => this.label(link))
  }

  get viewLabels(): string[] {
    return this.views.map(link => this.label(link))
  }

  link(links: HTMLElement[], text: string): HTMLElement {
    return links.find(link => this.label(link) === text)!
  }
}

module('Example | web-rail', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a rail of apps, the views of the app beside it, and the content', async function (assert) {
    await render(<template><WebRail /></template>)
    const app = new Shell()
    assert.strictEqual(app.layout, 'alt', 'the rail runs the full height')
    assert.true(app.isFullscreen)
    assert.dom(app.header).includesText('Northwind Suite')
    assert.strictEqual(app.count('main'), 1)
    assert.strictEqual(app.count('h1'), 1)

    assert.deepEqual(app.appLabels, ['Mail', 'Calendar', 'Files', 'Settings'])
    assert.dom(app.link(app.apps, 'Mail')).hasAttribute('aria-current', 'page')
    assert.ok(app.rail.getBoundingClientRect().width <= 64, 'the rail is narrow')
    assert.dom(app.viewList).hasAttribute('aria-label', 'Mail')
    assert.deepEqual(app.viewLabels, ['Inbox', 'Drafts', 'Sent', 'Archive'])
    assert.dom(app.link(app.views, 'Inbox')).hasAttribute('aria-current', 'page')
    assert.strictEqual(app.page.title, 'Inbox')
    assert.strictEqual(app.items.length, 14)

    const tip = app.find(TooltipHarness)
    await tip.focus()
    assert.strictEqual(tip.text, 'Mail', 'a tooltip names each icon of the rail')
    await tip.blur()

    await click(app.link(app.apps, 'Files'))
    assert.dom(app.link(app.apps, 'Files')).hasAttribute('aria-current', 'page')
    assert.dom(app.link(app.apps, 'Mail')).doesNotHaveAttribute('aria-current')
    assert.deepEqual(
      app.viewLabels,
      ['Recent', 'Shared with me', 'Trash'],
      'the second tier changes with the app',
    )
    assert.strictEqual(app.page.title, 'Recent', 'an app opens on its first view')
    assert.dom(app.header).includesText('Upload')

    await click(app.link(app.views, 'Trash'))
    assert.strictEqual(app.page.title, 'Trash')
    assert.strictEqual(app.page.find(EmptyHarness).title, 'Trash is empty')
    await a11yAudit()
  })

  test('on a phone: the rail is a tab bar, and each tab opens on its views', async function (assert) {
    const app = new Shell({ within: await phoneFrame('web-rail') })
    assert.false(app.has('sidebar'), 'no rail')
    assert.false(app.has('header'), 'no desktop header')
    assert.true(app.footer.contains(app.tabs.element), 'the tab bar is in the footer')
    assert.deepEqual(app.tabs.labels, ['Mail', 'Calendar', 'Files', 'Settings'])
    assert.strictEqual(app.tabs.current, 'Mail')
    assert.strictEqual(app.bar.title, 'Mail')
    assert.strictEqual(app.stack.depth, 0)
    assert.deepEqual(app.viewLabels, ['Inbox', 'Drafts', 'Sent', 'Archive'])

    await app.tabs.select('Calendar')
    assert.strictEqual(app.tabs.current, 'Calendar')
    assert.strictEqual(app.bar.title, 'Calendar')
    assert.deepEqual(app.viewLabels, ['Today', 'This week', 'Invitations'])
    const row = app.link(app.views, 'Today')
    assert.ok(row.getBoundingClientRect().height >= 44, 'a touch target of 44px')

    await click(row)
    assert.strictEqual(app.stack.depth, 1, 'a view is on the stack')
    assert.strictEqual(app.bar.title, 'Today')
    assert.strictEqual(app.stack.backLabel, 'Calendar')
    assert.strictEqual(app.items.length, 5)
    assert.strictEqual(app.count('h1'), 1)

    await app.stack.back()
    assert.strictEqual(app.stack.depth, 0)
    assert.strictEqual(app.bar.title, 'Calendar', 'back returns to the list of views')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the rail is on the right, then the views, then the content', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebRail /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const rail = app.rail.getBoundingClientRect()
    const views = app.viewList.getBoundingClientRect()
    const content = app.page.element.getBoundingClientRect()
    assert.ok(rail.left >= views.right - 1, 'the rail starts where the views end')
    assert.ok(views.left >= content.right - 2, 'the views start where the content ends')
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><WebRail /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().header, '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the header blurs what scrolls under it')
    assert.dom(new Shell().sidebar).hasClass('jn-material', 'the sidebar is a material')
    await a11yAudit()

    await render(<template><WebRail /></template>)
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    await a11yAudit()
  })
})
