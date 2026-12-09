import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, getRootElement, render, settled, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AccordionHarness,
  AppShellHarness,
  BreadcrumbHarness,
  ButtonHarness,
  Harness,
  InputHarness,
  ItemHarness,
  PageHarness,
  child,
  setupSystemRail,
  the,
} from '@ember-joinery/test-support'
import WebHelpCenter from 'docs-app/examples/web-help-center'
import { Example } from 'docs-app/components/example'

/** The `aria-label` of each element, or its text. */
const names = (elements: Element[]) =>
  elements.map(element => element.getAttribute('aria-label') ?? element.textContent!.trim())

/** The names of the buttons in an element. */
const buttons = (within: Element) => names([...within.querySelectorAll('button')])

const text = (element: Element | null) => (element?.textContent ?? '').replace(/\s+/g, ' ').trim()

/** The guide's example frame, with its width switcher. */
class Frame extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The document of the frame at 375px, once it shows. */
  get phoneDocument(): Document | null | undefined {
    return this.element.querySelector<HTMLIFrameElement>('iframe[width="375"]')?.contentDocument
  }

  /** Shows the example at 375px, and waits for the category links in the frame. */
  async showPhone(): Promise<HTMLElement> {
    await click(this.element.querySelector('[data-test-example-width="375"]')!)
    await waitUntil(() => this.phoneDocument?.querySelector('nav[aria-label="Categories"] a'))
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

/** The help center, as a page object: the home screen and a category's page. */
class HelpCenter extends AppShellHarness {
  @child(InputHarness) declare search: InputHarness
  @child(AccordionHarness) declare faq: AccordionHarness
  @child(PageHarness) declare page: PageHarness
  @child(BreadcrumbHarness) declare breadcrumb: BreadcrumbHarness

  /** The links in an element of the shell. */
  links(within: Element | null): HTMLElement[] {
    return [...(within?.querySelectorAll<HTMLElement>('a') ?? [])]
  }

  get title(): string {
    return text(this.main.querySelector('h1'))
  }

  /** The category cards: the items of the "Categories" navigation. */
  get categories(): ItemHarness[] {
    const nav = this.main.querySelector('nav[aria-label="Categories"]')
    return this.findAll(ItemHarness).filter(item => nav?.contains(item.element))
  }

  /** The live region that shows the results of the search. */
  get results(): HTMLElement {
    return this.main.querySelector<HTMLElement>('[data-help-results]')!
  }

  /** The links of the articles on a category's page. */
  get pageArticles(): HTMLElement[] {
    return this.links(this.page.body)
  }

  /** The product name, at the start of the header. */
  get productName(): HTMLElement {
    return this.header.querySelector<HTMLElement>('[data-help-product]')!
  }

  get contact(): ButtonHarness {
    return new ButtonHarness({ within: this.header })
  }

  /** Removes `data-jn-material` from the element around the shell that has it. */
  dropMaterial(): void {
    this.element.closest('[data-jn-material]')!.removeAttribute('data-jn-material')
  }

  /** The titles in a list of articles: `popular` or `results`. */
  articles(list: 'popular' | 'results'): string[] {
    return this.links(this.main.querySelector(`[data-help-${list}]`)).map(text)
  }

  get back(): ButtonHarness {
    return new ButtonHarness({ name: 'back', within: this.main })
  }

  /** Whether the back button is in the page's nav. */
  get backInPageNav(): boolean {
    return this.page.nav.contains(this.back.element)
  }

  /** The height of the back button, in pixels. */
  get backHeight(): number {
    return this.back.element.getBoundingClientRect().height
  }

  async pick(category: string): Promise<void> {
    await this.categories.find(card => card.title === category)!.click()
  }
}

module('Example | web-help-center', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a header, a search, categories, articles and questions', async function () {
    await render(<template><WebHelpCenter /></template>)
    const shell = new HelpCenter()
    await shell.styleOf('header', 'position').should.equal('sticky')
    await shell.contact.read('text').should.equal('Contact support')
    // no sidebar
    await shell.read('has', 'sidebar').should.be.false()
    // a plain footer
    await shell.styleOf('footer', 'position').should.equal('static')
    await shell.read('title').should.equal('How can we help?')
    await shell.search.read('label').should.equal('Search the help center')
    await the(shell.categories.map(card => card.title)).should.eql([
      'Get started',
      'Account',
      'Billing',
      'Team',
      'Integrations',
      'Security',
    ])
    const [first, second] = await Promise.all(shell.categories.map(card => card.boxOf()))
    // a grid
    await the(first!.top).should.equal(second!.top)
    await shell.read('articles', 'popular').should.have.length(6)

    await shell.faq.read('itemValues').should.have.length(5)
    await shell.faq.read('openValues').should.eql([])
    await shell.faq.toggle(shell.faq.itemValues[1]!)
    await shell.faq.read('isShown', shell.faq.itemValues[1]!).should.be.true()

    await shell.search.fillIn('invoice')
    await shell
      .read('articles', 'results')
      .should.eql(['Download an invoice', 'Change the address on an invoice'])
    await shell.search.fillIn('zzz')
    await shell.textOf('results').should.equal('No article matches “zzz”.')
    await a11yAudit()
  })

  test('a category shows its articles in a page, with a breadcrumb and a back link', async function () {
    await render(<template><WebHelpCenter /></template>)
    const shell = new HelpCenter()
    await shell.pick('Billing')
    await shell.page.read('title').should.equal('Billing')
    // the one h1
    await shell.read('title').should.equal('Billing')
    await shell.breadcrumb.read('items').should.eql(['Help center', 'Billing'])
    await shell.breadcrumb.read('current').should.equal('Billing')
    // its articles
    await the(shell.pageArticles.length >= 5).should.be.true()
    await a11yAudit()

    await shell.breadcrumb.clickLink('Help center')
    await shell.read('title').should.equal('How can we help?')
    await shell.pick('Team')
    await shell.back.click()
    // back to the home screen
    await shell.read('title').should.equal('How can we help?')
    await a11yAudit()
  })

  test('on a phone: one column, and a category is a screen with a back button', async function () {
    const shell = new HelpCenter({ within: await phoneFrame('web-help-center') })
    const [first, second] = await Promise.all(shell.categories.map(card => card.boxOf()))
    // one column
    await the(first!.left).should.equal(second!.left)
    await the(second!.top > first!.top).should.be.true()

    await shell.pick('Account')
    await shell.page.read('title').should.equal('Account')
    // the back link is in the page's nav
    await shell.read('backInPageNav').should.be.true()
    // A button's size is a transition (`transition-all`), so this waits for its end.
    await waitUntil(() => shell.backHeight >= 44)
    const back = await shell.back.boxOf()
    // a touch target
    await the(back.height >= 44).should.be.true()
    await shell.back.click()
    await shell.read('title').should.equal('How can we help?')
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the product name is on the right of the header', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebHelpCenter /></DirectionProvider>
      </template>,
    )
    const shell = new HelpCenter()
    const name = await shell.boxOf('productName')
    const contact = await shell.contact.boxOf()
    await the(name.left >= contact.right).should.be.true()
    await a11yAudit()
  })

  test('glass: the header is a material', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebHelpCenter /></div>
      </template>,
    )
    const shell = new HelpCenter()
    await shell.styleOf('header', 'backdrop-filter', '::before').should.include('blur')
    // the footer is content
    await shell.classesOf('footer').should.not.include('jn-material')
    shell.dropMaterial()
    // opaque
    await shell.styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-help-center | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const rail = setupSystemRail(hooks)

  test('Contact support goes to the rail, and comes back without it', async function (assert) {
    await render(<template><WebHelpCenter /></template>)
    const app = new HelpCenter()
    assert.true(app.hasShellToolbar)
    assert.deepEqual(app.shellToolbar.controls, [], 'the app has no controls for the rail')
    assert.deepEqual(names(app.shellToolbar.items), ['Contact support'])
    assert.deepEqual(buttons(app.header), [], 'not in the header')
    await a11yAudit()

    rail.set(false)
    await settled()
    assert.false(app.hasShellToolbar)
    assert.deepEqual(buttons(app.header), ['Contact support'], 'back in the header')
  })
})
