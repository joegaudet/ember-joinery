import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render, settled, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  DocumentHarness,
  DropdownMenuHarness,
  EmptyHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  PageHarness,
  TabBarHarness,
  TableHarness,
  child,
  setupSystemRail,
  the,
} from '@ember-joinery/test-support'
import WebMixed from 'docs-app/examples/web-mixed'
import { Example } from 'docs-app/components/example'

const text = (element: Element) => element.textContent!.trim()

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

/** Renders the example in its 375px frame, and gives the body of the frame's document. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new GuideFrame().phoneBody('[data-test-jn="tab-bar"]')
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

  get sectionNames(): string[] {
    return this.sections.map(text)
  }

  get pageNames(): string[] {
    return this.pages.map(text)
  }

  /** Whether the user menu is in the header. */
  get userMenuInHeader(): boolean {
    return this.header.contains(this.user.trigger)
  }

  /** Whether the tab bar is in the footer. */
  get tabsInFooter(): boolean {
    return this.footer.contains(this.tabs.element)
  }

  link(links: HTMLElement[], label: string): HTMLElement {
    return links.find(link => text(link) === label)!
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

module('Example | web-mixed', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: the sections in the header, and the pages of a section in the sidebar', async function () {
    await render(<template><WebMixed /></template>)
    const app = new Shell()
    await app.read('layout').should.equal('default')
    await app.read('isFullscreen').should.be.true()
    await app.textOf('header').should.include('Tallybook')
    // the user menu is in the header
    await app.read('userMenuInHeader').should.be.true()
    await app.read('count', 'main').should.equal(1)
    await app.read('count', 'h1').should.equal(1)

    await app.read('sectionNames').should.eql(['Projects', 'Billing', 'Team', 'Settings'])
    await app.attributeOf(app.link(app.sections, 'Projects'), 'aria-current').should.equal('page')
    await app.attributeOf('sidebar', 'aria-label').should.equal('Projects')
    await app.read('pageNames').should.eql(['All projects', 'Archived', 'Templates'])
    await app.attributeOf(app.link(app.pages, 'All projects'), 'aria-current').should.equal('page')
    await app.page.read('title').should.equal('All projects')
    await app.page.find(TableHarness).read('rowCount').should.equal(14)

    await click(app.link(app.sections, 'Billing'))
    await app.attributeOf(app.link(app.sections, 'Billing'), 'aria-current').should.equal('page')
    await app.attributeOf(app.link(app.sections, 'Projects'), 'aria-current').should.be.null()
    // the sidebar changes with the section
    await app.read('pageNames').should.eql(['Invoices', 'Payment methods', 'Plans'])
    // a section opens on its first page
    await app.page.read('title').should.equal('Invoices')

    await click(app.link(app.pages, 'Plans'))
    await app.page.read('title').should.equal('Plans')
    await app.attributeOf(app.link(app.pages, 'Plans'), 'aria-current').should.equal('page')
    await app.page.find(EmptyHarness).read('title').should.equal('Nothing in Plans yet')

    await app.user.open()
    await app.user.read('items').should.eql(['Profile', 'Notifications', 'Log out'])
    await app.user.close()
    await a11yAudit()
  })

  test('on a phone: a tab bar for the sections, and a stack in each tab', async function () {
    const app = new Shell({ within: await phoneFrame('web-mixed') })
    // no desktop header
    await the(app.has('header')).should.be.false()
    // no sidebar
    await the(app.has('sidebar')).should.be.false()
    // the tab bar is in the footer
    await app.read('tabsInFooter').should.be.true()
    await app.tabs.read('labels').should.eql(['Projects', 'Billing', 'Team', 'Settings'])
    await app.tabs.read('current').should.equal('Projects')
    await app.bar.read('title').should.equal('Projects')
    await app.stack.read('depth').should.equal(0)
    // the first screen has no back button
    await app.stack.read('backButton').should.be.null()

    await app.tabs.select('Billing')
    await app.tabs.read('current').should.equal('Billing')
    await app.bar.read('title').should.equal('Billing')
    await app.read('pageNames').should.eql(['Invoices', 'Payment methods', 'Plans'])
    const row = app.link(app.pages, 'Invoices')
    // a touch target of 44px
    await the((await app.boxOf(row)).height >= 44).should.be.true()

    await click(row)
    // a page is on the stack
    await app.stack.read('depth').should.equal(1)
    await app.bar.read('title').should.equal('Invoices')
    await app.stack.read('backLabel').should.equal('Billing')
    await app.page.find(TableHarness).read('rowCount').should.equal(6)
    await app.read('count', 'h1').should.equal(1)

    await app.stack.back()
    await app.stack.read('depth').should.equal(0)
    // back returns to the list of pages
    await app.bar.read('title').should.equal('Billing')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right of the content', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebMixed /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const nav = await app.boxOf('sidebar')
    const content = await app.page.boxOf()
    // the sidebar starts where the content ends
    await the(nav.left >= content.right - 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebMixed /></div>
      </template>,
    )
    // the header blurs what scrolls under it
    await new Shell().styleOf('header', 'backdrop-filter', '::before').should.match(/blur/)
    // the sidebar is a material
    await new Shell().classesOf('sidebar').should.include('jn-material')
    await a11yAudit()

    await render(<template><WebMixed /></template>)
    // no glass without the attribute
    await new Shell().styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-mixed | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const rail = setupSystemRail(hooks)

  test('the page action goes to the rail, and comes back without it', async function (assert) {
    await render(<template><WebMixed /></template>)
    const app = new Shell()
    assert.true(app.hasShellToolbar)
    assert.deepEqual(app.shellToolbar.controls, [], 'no controls: the app has no trigger')
    assert.deepEqual(railNames(app.shellToolbar.items), ['New project'])
    assert.notOk(buttonNames(app.main).includes('New project'), 'not in the page')
    await a11yAudit()

    rail.set(false)
    await settled()
    assert.false(app.hasShellToolbar)
    assert.ok(buttonNames(app.main).includes('New project'), 'back in the page')
  })
})
