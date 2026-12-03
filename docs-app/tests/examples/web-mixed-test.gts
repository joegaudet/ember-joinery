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
  the,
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
    await app.read('layout').should.equal('default')
    await app.read('isFullscreen').should.be.true()
    await app.textOf('header').should.include('Tallybook')
    // the user menu is in the header
    await the(app.header.contains(app.user.trigger)).should.be.true()
    await app.read('count', 'main').should.equal(1)
    await app.read('count', 'h1').should.equal(1)

    await the(app.sections.map(text)).should.eql(['Projects', 'Billing', 'Team', 'Settings'])
    assert.dom(app.link(app.sections, 'Projects')).hasAttribute('aria-current', 'page')
    await app.attributeOf('sidebar', 'aria-label').should.equal('Projects')
    await the(app.pages.map(text)).should.eql(['All projects', 'Archived', 'Templates'])
    assert.dom(app.link(app.pages, 'All projects')).hasAttribute('aria-current', 'page')
    await app.page.read('title').should.equal('All projects')
    await app.page.find(TableHarness).read('rowCount').should.equal(14)

    await click(app.link(app.sections, 'Billing'))
    assert.dom(app.link(app.sections, 'Billing')).hasAttribute('aria-current', 'page')
    assert.dom(app.link(app.sections, 'Projects')).doesNotHaveAttribute('aria-current')
    // the sidebar changes with the section
    await the(app.pages.map(text)).should.eql(['Invoices', 'Payment methods', 'Plans'])
    // a section opens on its first page
    await app.page.read('title').should.equal('Invoices')

    await click(app.link(app.pages, 'Plans'))
    await app.page.read('title').should.equal('Plans')
    assert.dom(app.link(app.pages, 'Plans')).hasAttribute('aria-current', 'page')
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
    await the(app.footer.contains(app.tabs.element)).should.be.true()
    await app.tabs.read('labels').should.eql(['Projects', 'Billing', 'Team', 'Settings'])
    await app.tabs.read('current').should.equal('Projects')
    await app.bar.read('title').should.equal('Projects')
    await app.stack.read('depth').should.equal(0)
    // the first screen has no back button
    await app.stack.read('backButton').should.be.null()

    await app.tabs.select('Billing')
    await app.tabs.read('current').should.equal('Billing')
    await app.bar.read('title').should.equal('Billing')
    await the(app.pages.map(text)).should.eql(['Invoices', 'Payment methods', 'Plans'])
    const row = app.link(app.pages, 'Invoices')
    // a touch target of 44px
    await the(row.getBoundingClientRect().height >= 44).should.be.true()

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
    const nav = app.sidebar.getBoundingClientRect()
    const content = app.page.element.getBoundingClientRect()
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
    const bar = () => getComputedStyle(new Shell().header, '::before')
    // the header blurs what scrolls under it
    await the(bar().backdropFilter.includes('blur')).should.be.true()
    // the sidebar is a material
    await new Shell().classesOf('sidebar').should.include('jn-material')
    await a11yAudit()

    await render(<template><WebMixed /></template>)
    // no glass without the attribute
    await the(bar().content).should.equal('none')
    await a11yAudit()
  })
})
