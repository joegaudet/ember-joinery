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
    assert.false(app.has('sidebar'), 'no sidebar')
    assert.false(app.isFullscreen, 'the page scrolls')
    assert.strictEqual(getComputedStyle(app.header).position, 'sticky')
    assert.dom(app.header).includesText('Fernway')
    assert.deepEqual(texts(app.navLinks), ['Home', 'Projects', 'Team', 'Billing'])
    assert.dom(app.link('Home')).hasAttribute('aria-current', 'page')
    assert.strictEqual(app.count('main'), 1)
    assert.strictEqual(app.count('h1'), 1)

    assert.strictEqual(app.page.title, 'Home')
    assert.strictEqual(app.cards.length, 9, 'a grid of cards')
    assert.strictEqual(getComputedStyle(app.page.element).maxWidth, '1152px', 'max-w-6xl')
    assert.strictEqual(getComputedStyle(app.footer).position, 'static', 'the footer does not stick')
    assert.dom(app.footer).doesNotHaveClass('jn-material')

    await click(app.link('Team'))
    assert.strictEqual(app.page.title, 'Team')
    assert.dom(app.link('Team')).hasAttribute('aria-current', 'page')
    assert.dom(app.link('Home')).doesNotHaveAttribute('aria-current')
    assert.strictEqual(app.page.find(EmptyHarness).title, 'No teammates yet')

    await app.user.open()
    assert.deepEqual(app.user.items, ['Profile', 'Settings', 'Log out'])
    await app.user.close()
    await a11yAudit()
  })

  test('on a phone: a menu button opens a sheet with the same links', async function (assert) {
    const page = await phoneFrame('web-stacked')
    const view = page.ownerDocument.defaultView!
    const app = new Shell({ within: page })
    assert.strictEqual(view.getComputedStyle(app.nav).display, 'none', 'no link row')
    assert.strictEqual(app.menu.trigger.getAttribute('aria-label'), 'Open menu')
    assert.ok(app.menu.trigger.getBoundingClientRect().height >= 44, 'a touch target of 44px')
    assert.false(app.menu.isOpen)

    await app.menu.open()
    assert.true(app.menu.isOpen)
    assert.deepEqual(texts(app.menuLinks), ['Home', 'Projects', 'Team', 'Billing'])
    await click(app.link('Projects', app.menu.content!))
    await waitUntil(() => !app.menu.isOpen)
    assert.strictEqual(app.page.title, 'Projects', 'a link closes the sheet and shows its screen')

    await app.menu.open()
    await app.menu.close()
    assert.false(app.menu.isOpen)
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the navigation starts at the right', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebStacked /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const nav = app.nav.getBoundingClientRect()
    const user = app.user.trigger.getBoundingClientRect()
    assert.ok(nav.left >= user.right, 'the navigation is on the right of the user menu')
    const home = app.link('Home').getBoundingClientRect()
    const billing = app.link('Billing').getBoundingClientRect()
    assert.ok(home.left >= billing.right, 'and its first link is the rightmost')
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><WebStacked /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().header, '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the header blurs what scrolls under it')
    await a11yAudit()

    await render(<template><WebStacked /></template>)
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    await a11yAudit()
  })
})
