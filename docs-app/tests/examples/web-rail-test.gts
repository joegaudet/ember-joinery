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
  the,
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
    // the rail runs the full height
    await app.read('layout').should.equal('alt')
    await app.read('isFullscreen').should.be.true()
    await app.textOf('header').should.include('Northwind Suite')
    await app.read('count', 'main').should.equal(1)
    await app.read('count', 'h1').should.equal(1)

    await app.read('appLabels').should.eql(['Mail', 'Calendar', 'Files', 'Settings'])
    assert.dom(app.link(app.apps, 'Mail')).hasAttribute('aria-current', 'page')
    // the rail is narrow
    await the(app.rail.getBoundingClientRect().width <= 64).should.be.true()
    await app.attributeOf('viewList', 'aria-label').should.equal('Mail')
    await app.read('viewLabels').should.eql(['Inbox', 'Drafts', 'Sent', 'Archive'])
    assert.dom(app.link(app.views, 'Inbox')).hasAttribute('aria-current', 'page')
    await app.page.read('title').should.equal('Inbox')
    await app.read('items').should.have.length(14)

    const tip = app.find(TooltipHarness)
    await tip.focus()
    // a tooltip names each icon of the rail
    await tip.read('text').should.equal('Mail')
    await tip.blur()

    await click(app.link(app.apps, 'Files'))
    assert.dom(app.link(app.apps, 'Files')).hasAttribute('aria-current', 'page')
    assert.dom(app.link(app.apps, 'Mail')).doesNotHaveAttribute('aria-current')
    // the second tier changes with the app
    await app.read('viewLabels').should.eql(['Recent', 'Shared with me', 'Trash'])
    // an app opens on its first view
    await app.page.read('title').should.equal('Recent')
    await app.textOf('header').should.include('Upload')

    await click(app.link(app.views, 'Trash'))
    await app.page.read('title').should.equal('Trash')
    await app.page.find(EmptyHarness).read('title').should.equal('Trash is empty')
    await a11yAudit()
  })

  test('on a phone: the rail is a tab bar, and each tab opens on its views', async function () {
    const app = new Shell({ within: await phoneFrame('web-rail') })
    // no rail
    await the(app.has('sidebar')).should.be.false()
    // no desktop header
    await the(app.has('header')).should.be.false()
    // the tab bar is in the footer
    await the(app.footer.contains(app.tabs.element)).should.be.true()
    await app.tabs.read('labels').should.eql(['Mail', 'Calendar', 'Files', 'Settings'])
    await app.tabs.read('current').should.equal('Mail')
    await app.bar.read('title').should.equal('Mail')
    await app.stack.read('depth').should.equal(0)
    await app.read('viewLabels').should.eql(['Inbox', 'Drafts', 'Sent', 'Archive'])

    await app.tabs.select('Calendar')
    await app.tabs.read('current').should.equal('Calendar')
    await app.bar.read('title').should.equal('Calendar')
    await app.read('viewLabels').should.eql(['Today', 'This week', 'Invitations'])
    const row = app.link(app.views, 'Today')
    // a touch target of 44px
    await the(row.getBoundingClientRect().height >= 44).should.be.true()

    await click(row)
    // a view is on the stack
    await app.stack.read('depth').should.equal(1)
    await app.bar.read('title').should.equal('Today')
    await app.stack.read('backLabel').should.equal('Calendar')
    await app.read('items').should.have.length(5)
    await app.read('count', 'h1').should.equal(1)

    await app.stack.back()
    await app.stack.read('depth').should.equal(0)
    // back returns to the list of views
    await app.bar.read('title').should.equal('Calendar')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the rail is on the right, then the views, then the content', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebRail /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const rail = app.rail.getBoundingClientRect()
    const views = app.viewList.getBoundingClientRect()
    const content = app.page.element.getBoundingClientRect()
    // the rail starts where the views end
    await the(rail.left >= views.right - 1).should.be.true()
    // the views start where the content ends
    await the(views.left >= content.right - 2).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebRail /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().header, '::before')
    // the header blurs what scrolls under it
    await the(bar().backdropFilter.includes('blur')).should.be.true()
    // the sidebar is a material
    await new Shell().classesOf('sidebar').should.include('jn-material')
    await a11yAudit()

    await render(<template><WebRail /></template>)
    // no glass without the attribute
    await the(bar().content).should.equal('none')
    await a11yAudit()
  })
})
