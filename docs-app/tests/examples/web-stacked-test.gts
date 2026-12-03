import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  CardHarness,
  DropdownMenuHarness,
  EmptyHarness,
  PageHarness,
  SheetHarness,
  child,
  the,
} from '@ember-joinery/test-support'
import WebStacked from 'docs-app/examples/web-stacked'
import { Example } from 'docs-app/components/example'

const texts = (links: Iterable<Element>) => [...links].map(link => link.textContent?.trim())

/** Renders the example in its 375px frame, and gives the body of the frame's document. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  await click('[data-test-example-width="375"]')
  const frame = () => find('iframe[width="375"]') as HTMLIFrameElement | null
  await waitUntil(() => frame()?.contentDocument?.querySelector('[data-jn-page-title]'))
  return frame()!.contentDocument!.body
}

/** The shell, as a page object: the frame, its page, the phone's menu and the user menu. */
class Shell extends AppShellHarness {
  @child(PageHarness) declare page: PageHarness
  @child(SheetHarness) declare menu: SheetHarness
  @child(DropdownMenuHarness) declare user: DropdownMenuHarness

  /** The cards of the page. */
  get cards(): CardHarness[] {
    return this.page.findAll(CardHarness)
  }

  /** The number of `<main>` and of `<h1>` elements in the shell. */
  count(tag: 'main' | 'h1'): number {
    return this.element.querySelectorAll(tag).length
  }

  /** The primary navigation, in the header. */
  get nav(): HTMLElement {
    return this.header.querySelector<HTMLElement>('nav[aria-label="Primary"]')!
  }

  /** The links of the primary navigation. */
  get navLinks(): HTMLAnchorElement[] {
    return [...this.nav.querySelectorAll<HTMLAnchorElement>('a')]
  }

  /** The links of the navigation in the phone's menu. */
  get menuLinks(): HTMLAnchorElement[] {
    return [...this.menu.content!.querySelectorAll<HTMLAnchorElement>('nav a')]
  }

  /** A link of the primary navigation, by its text. */
  link(label: string, within: Element = this.nav): HTMLAnchorElement {
    const links = [...within.querySelectorAll<HTMLAnchorElement>('a')]
    return links.find(link => link.textContent?.trim() === label)!
  }
}

module('Example | web-stacked', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a sticky header with the navigation, a page, and a footer', async function (assert) {
    await render(<template><WebStacked /></template>)
    const app = new Shell()
    // no sidebar
    await the(app.has('sidebar')).should.be.false()
    // the page scrolls
    await app.read('isFullscreen').should.be.false()
    await app.styleOf('header', 'position').should.equal('sticky')
    await app.textOf('header').should.include('Fernway')
    await the(texts(app.navLinks)).should.eql(['Home', 'Projects', 'Team', 'Billing'])
    assert.dom(app.link('Home')).hasAttribute('aria-current', 'page')
    await app.read('count', 'main').should.equal(1)
    await app.read('count', 'h1').should.equal(1)

    await app.page.read('title').should.equal('Home')
    // a grid of cards
    await app.read('cards').should.have.length(9)
    // max-w-6xl
    await app.page.styleOf('element', 'max-width').should.equal('1152px')
    // the footer does not stick
    await app.styleOf('footer', 'position').should.equal('static')
    await app.classesOf('footer').should.not.include('jn-material')

    await click(app.link('Team'))
    await app.page.read('title').should.equal('Team')
    assert.dom(app.link('Team')).hasAttribute('aria-current', 'page')
    assert.dom(app.link('Home')).doesNotHaveAttribute('aria-current')
    await app.page.find(EmptyHarness).read('title').should.equal('No teammates yet')

    await app.user.open()
    await app.user.read('items').should.eql(['Profile', 'Settings', 'Log out'])
    await app.user.close()
    await a11yAudit()
  })

  test('on a phone: a menu button opens a sheet with the same links', async function () {
    const page = await phoneFrame('web-stacked')
    const view = page.ownerDocument.defaultView!
    const app = new Shell({ within: page })
    // no link row
    await the(view.getComputedStyle(app.nav).display).should.equal('none')
    await the(app.menu.trigger.getAttribute('aria-label')).should.equal('Open menu')
    // a touch target of 44px
    await the(app.menu.trigger.getBoundingClientRect().height >= 44).should.be.true()
    await app.menu.read('isOpen').should.be.false()

    await app.menu.open()
    await app.menu.read('isOpen').should.be.true()
    await the(texts(app.menuLinks)).should.eql(['Home', 'Projects', 'Team', 'Billing'])
    await click(app.link('Projects', app.menu.content!))
    await waitUntil(() => !app.menu.isOpen)
    // a link closes the sheet and shows its screen
    await app.page.read('title').should.equal('Projects')

    await app.menu.open()
    await app.menu.close()
    await app.menu.read('isOpen').should.be.false()
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the navigation starts at the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebStacked /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const nav = app.nav.getBoundingClientRect()
    const user = app.user.trigger.getBoundingClientRect()
    // the navigation is on the right of the user menu
    await the(nav.left >= user.right).should.be.true()
    const home = app.link('Home').getBoundingClientRect()
    const billing = app.link('Billing').getBoundingClientRect()
    // and its first link is the rightmost
    await the(home.left >= billing.right).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebStacked /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().header, '::before')
    // the header blurs what scrolls under it
    await the(bar().backdropFilter.includes('blur')).should.be.true()
    await a11yAudit()

    await render(<template><WebStacked /></template>)
    // no glass without the attribute
    await the(bar().content).should.equal('none')
    await a11yAudit()
  })
})
