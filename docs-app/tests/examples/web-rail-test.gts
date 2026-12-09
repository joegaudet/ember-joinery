import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, getRootElement, render, settled, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  EmptyHarness,
  Harness,
  ItemHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  PageHarness,
  TabBarHarness,
  TooltipHarness,
  child,
  setupSystemRail,
  the,
} from '@ember-joinery/test-support'
import WebRail from 'docs-app/examples/web-rail'
import { Example } from 'docs-app/components/example'

/** The guide's example block: its width switcher, and the frame that it renders in. */
class ExampleBlock extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The body of the frame at `width` once it shows `ready`, or `null` until then. */
  frameBody(width: number, ready: string): HTMLElement | null {
    const frame = this.element.querySelector<HTMLIFrameElement>(`iframe[width="${width}"]`)
    const body = frame?.contentDocument?.body
    return body?.querySelector(ready) ? body : null
  }

  /** Shows the example at `width`, and gives the body of its frame once it shows `ready`. */
  async showAt(width: number, ready: string): Promise<HTMLElement> {
    await click(this.element.querySelector(`[data-test-example-width="${width}"]`)!)
    await waitUntil(() => this.frameBody(width, ready))
    return this.frameBody(width, ready)!
  }
}

/** Renders the example in its 375px frame, and gives the body of the frame's document. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new ExampleBlock().showAt(375, '[data-test-jn="tab-bar"]')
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

  /** Whether the tab bar is inside the footer. */
  get tabBarInFooter(): boolean {
    return this.footer.contains(this.tabs.element)
  }
}

/** The accessible name of each element: its `aria-label`, else its text. */
const railNames = (elements: Iterable<Element>) =>
  [...elements].map(
    element =>
      element.getAttribute('aria-label') || (element.textContent ?? '').replace(/\s+/g, ' ').trim(),
  )

/** The names of the buttons in `region`. */
const buttonNames = (region: Element) => railNames(region.querySelectorAll('button'))

module('Example | web-rail', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a rail of apps, the views of the app beside it, and the content', async function () {
    await render(<template><WebRail /></template>)
    const app = new Shell()
    // the rail runs the full height
    await app.read('layout').should.equal('alt')
    await app.read('isFullscreen').should.be.true()
    await app.textOf('header').should.include('Northwind Suite')
    await app.read('count', 'main').should.equal(1)
    await app.read('count', 'h1').should.equal(1)

    await app.read('appLabels').should.eql(['Mail', 'Calendar', 'Files', 'Settings'])
    await app.attributeOf(app.link(app.apps, 'Mail'), 'aria-current').should.equal('page')
    // the rail is narrow
    await the((await app.boxOf('rail')).width <= 64).should.be.true()
    await app.attributeOf('viewList', 'aria-label').should.equal('Mail')
    await app.read('viewLabels').should.eql(['Inbox', 'Drafts', 'Sent', 'Archive'])
    await app.attributeOf(app.link(app.views, 'Inbox'), 'aria-current').should.equal('page')
    await app.page.read('title').should.equal('Inbox')
    await app.read('items').should.have.length(14)

    const tip = app.find(TooltipHarness)
    await tip.focus()
    // a tooltip names each icon of the rail
    await tip.read('text').should.equal('Mail')
    await tip.blur()

    await click(app.link(app.apps, 'Files'))
    await app.attributeOf(app.link(app.apps, 'Files'), 'aria-current').should.equal('page')
    await app.attributeOf(app.link(app.apps, 'Mail'), 'aria-current').should.be.null()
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
    await app.read('tabBarInFooter').should.be.true()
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
    await the((await app.boxOf(row)).height >= 44).should.be.true()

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
    const rail = await app.boxOf('rail')
    const views = await app.boxOf('viewList')
    const content = await app.page.boxOf()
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
    // the header blurs what scrolls under it
    await new Shell().styleOf('header', 'backdrop-filter', '::before').should.include('blur')
    // the sidebar is a material
    await new Shell().classesOf('sidebar').should.include('jn-material')
    await a11yAudit()

    await render(<template><WebRail /></template>)
    // no glass without the attribute
    await new Shell().styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-rail | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const rail = setupSystemRail(hooks)

  test('the header action goes to the rail, and comes back without it', async function (assert) {
    await render(<template><WebRail /></template>)
    const app = new Shell()
    assert.true(app.hasShellToolbar)
    assert.deepEqual(app.shellToolbar.controls, [], 'no controls: the app has no trigger')
    assert.deepEqual(railNames(app.shellToolbar.items), ['New message'])
    assert.notOk(buttonNames(app.header).includes('New message'), 'not in the header')
    await a11yAudit()

    rail.set(false)
    await settled()
    assert.false(app.hasShellToolbar)
    assert.ok(buttonNames(app.header).includes('New message'), 'back in the header')
  })
})
