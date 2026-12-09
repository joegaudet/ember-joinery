import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, getRootElement, render, settled, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  CardHarness,
  DropdownMenuHarness,
  EmptyHarness,
  Harness,
  PageHarness,
  SheetHarness,
  child,
  setupSystemRail,
  the,
} from '@ember-joinery/test-support'
import WebStacked from 'docs-app/examples/web-stacked'
import { Example } from 'docs-app/components/example'

const texts = (links: Iterable<Element>) => [...links].map(link => link.textContent?.trim())

/** The guide's example frame, with its width switcher. */
class Frame extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The document of the frame at 375px, once it shows. */
  get phoneDocument(): Document | null | undefined {
    return this.element.querySelector<HTMLIFrameElement>('iframe[width="375"]')?.contentDocument
  }

  /** Shows the example at 375px, and waits for the page title in the frame. */
  async showPhone(): Promise<HTMLElement> {
    await click(this.element.querySelector('[data-test-example-width="375"]')!)
    await waitUntil(() => this.phoneDocument?.querySelector('[data-jn-page-title]'))
    return this.phoneDocument!.body
  }
}

/** Renders the example in its 375px frame, and gives the body of the frame's document. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new Frame().showPhone()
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

  /** The text of each link of the primary navigation. */
  get navTexts(): (string | undefined)[] {
    return texts(this.navLinks)
  }

  /** The links of the navigation in the phone's menu. */
  get menuLinks(): HTMLAnchorElement[] {
    return [...this.menu.content!.querySelectorAll<HTMLAnchorElement>('nav a')]
  }

  /** The text of each link in the phone's menu. */
  get menuTexts(): (string | undefined)[] {
    return texts(this.menuLinks)
  }

  /** A link of the primary navigation, by its text. */
  link(label: string, within: Element = this.nav): HTMLAnchorElement {
    const links = [...within.querySelectorAll<HTMLAnchorElement>('a')]
    return links.find(link => link.textContent?.trim() === label)!
  }

  /** Clicks a link of the primary navigation, or of the element given, by its text. */
  async follow(label: string, within: Element = this.nav): Promise<void> {
    await click(this.link(label, within))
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

module('Example | web-stacked', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a sticky header with the navigation, a page, and a footer', async function () {
    await render(<template><WebStacked /></template>)
    const app = new Shell()
    // no sidebar
    await app.read('has', 'sidebar').should.be.false()
    // the page scrolls
    await app.read('isFullscreen').should.be.false()
    await app.styleOf('header', 'position').should.equal('sticky')
    await app.textOf('header').should.include('Fernway')
    await app.read('navTexts').should.eql(['Home', 'Projects', 'Team', 'Billing'])
    await app.attributeOf(app.link('Home'), 'aria-current').should.equal('page')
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

    await app.follow('Team')
    await app.page.read('title').should.equal('Team')
    await app.attributeOf(app.link('Team'), 'aria-current').should.equal('page')
    await app.attributeOf(app.link('Home'), 'aria-current').should.be.null()
    await app.page.find(EmptyHarness).read('title').should.equal('No teammates yet')

    await app.user.open()
    await app.user.read('items').should.eql(['Profile', 'Settings', 'Log out'])
    await app.user.close()
    await a11yAudit()
  })

  test('on a phone: a menu button opens a sheet with the same links', async function () {
    const page = await phoneFrame('web-stacked')
    const app = new Shell({ within: page })
    // no link row
    await app.styleOf('nav', 'display').should.equal('none')
    await app.menu.attributeOf('trigger', 'aria-label').should.equal('Open menu')
    const trigger = await app.menu.boxOf('trigger')
    // a touch target of 44px
    await the(trigger.height >= 44).should.be.true()
    await app.menu.read('isOpen').should.be.false()

    await app.menu.open()
    await app.menu.read('isOpen').should.be.true()
    await app.read('menuTexts').should.eql(['Home', 'Projects', 'Team', 'Billing'])
    await app.follow('Projects', app.menu.content!)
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
    const nav = await app.boxOf('nav')
    const user = await app.user.boxOf('trigger')
    // the navigation is on the right of the user menu
    await the(nav.left >= user.right).should.be.true()
    const home = await app.boxOf(app.link('Home'))
    const billing = await app.boxOf(app.link('Billing'))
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
    // the header blurs what scrolls under it
    await new Shell().styleOf('header', 'backdrop-filter', '::before').should.include('blur')
    await a11yAudit()

    await render(<template><WebStacked /></template>)
    // no glass without the attribute
    await new Shell().styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-stacked | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const rail = setupSystemRail(hooks)

  test('the menu button and New project go to the rail, and come back without it', async function (assert) {
    await render(<template><WebStacked /></template>)
    const app = new Shell()
    assert.true(app.hasShellToolbar)
    assert.deepEqual(railNames(app.shellToolbar.controls), ['Open menu'])
    assert.deepEqual(railNames(app.shellToolbar.items), ['New project'])
    assert.notOk(buttonNames(app.header).includes('Open menu'), 'not in the header')
    assert.notOk(buttonNames(app.main).includes('New project'), 'not in the page')
    await a11yAudit()

    rail.set(false)
    await settled()
    assert.false(app.hasShellToolbar)
    assert.ok(buttonNames(app.header).includes('Open menu'), 'back in the header')
    assert.ok(buttonNames(app.main).includes('New project'), 'back in the page')
  })
})
