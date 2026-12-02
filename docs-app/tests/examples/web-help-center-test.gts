import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AccordionHarness,
  AppShellHarness,
  BreadcrumbHarness,
  ButtonHarness,
  InputHarness,
  PageHarness,
  child,
} from '@ember-joinery/test-support'
import WebHelpCenter from 'docs-app/examples/web-help-center'
import { Example } from 'docs-app/components/example'

const text = (element: Element | null) => (element?.textContent ?? '').replace(/\s+/g, ' ').trim()
const links = (within: Element | null) => [...(within?.querySelectorAll<HTMLElement>('a') ?? [])]

/** The help center, as a page object: the home screen and a category's page. */
class HelpCenter extends AppShellHarness {
  @child(InputHarness) declare search: InputHarness
  @child(AccordionHarness) declare faq: AccordionHarness
  @child(PageHarness) declare page: PageHarness
  @child(BreadcrumbHarness) declare breadcrumb: BreadcrumbHarness

  get title(): string {
    return text(this.main.querySelector('h1'))
  }

  /** The category cards. */
  get categories(): HTMLElement[] {
    return links(this.main.querySelector('nav[aria-label="Categories"]'))
  }

  /** The titles in a list of articles: `popular` or `results`. */
  articles(list: 'popular' | 'results'): string[] {
    return links(this.main.querySelector(`[data-help-${list}]`)).map(text)
  }

  get back(): ButtonHarness {
    return new ButtonHarness({ name: 'back', within: this.main })
  }

  async pick(category: string): Promise<void> {
    await click(this.categories.find(card => text(card.querySelector('h3')) === category)!)
  }
}

module('Example | web-help-center', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a header, a search, categories, articles and questions', async function (assert) {
    await render(<template><WebHelpCenter /></template>)
    const shell = new HelpCenter()
    assert.strictEqual(getComputedStyle(shell.header).position, 'sticky')
    assert.strictEqual(new ButtonHarness({ within: shell.header }).text, 'Contact support')
    assert.false(shell.has('sidebar'), 'no sidebar')
    assert.strictEqual(getComputedStyle(shell.footer).position, 'static', 'a plain footer')
    assert.strictEqual(shell.title, 'How can we help?')
    assert.strictEqual(shell.search.label, 'Search the help center')
    assert.deepEqual(
      shell.categories.map(card => text(card.querySelector('h3'))),
      ['Get started', 'Account', 'Billing', 'Team', 'Integrations', 'Security'],
    )
    const [first, second] = shell.categories.map(card => card.getBoundingClientRect())
    assert.strictEqual(first!.top, second!.top, 'a grid')
    assert.strictEqual(shell.articles('popular').length, 6)

    assert.strictEqual(shell.faq.itemValues.length, 5)
    assert.deepEqual(shell.faq.openValues, [])
    await shell.faq.toggle(shell.faq.itemValues[1]!)
    assert.true(shell.faq.isShown(shell.faq.itemValues[1]!))

    await shell.search.fillIn('invoice')
    assert.deepEqual(shell.articles('results'), [
      'Download an invoice',
      'Change the address on an invoice',
    ])
    await shell.search.fillIn('zzz')
    assert.dom('[data-help-results]', shell.main).hasText('No article matches “zzz”.')
    await a11yAudit()
  })

  test('a category shows its articles in a page, with a breadcrumb and a back link', async function (assert) {
    await render(<template><WebHelpCenter /></template>)
    const shell = new HelpCenter()
    await shell.pick('Billing')
    assert.strictEqual(shell.page.title, 'Billing')
    assert.strictEqual(shell.title, 'Billing', 'the one h1')
    assert.deepEqual(shell.breadcrumb.items, ['Help center', 'Billing'])
    assert.strictEqual(shell.breadcrumb.current, 'Billing')
    assert.true(links(shell.page.body).length >= 5, 'its articles')
    await a11yAudit()

    await shell.breadcrumb.clickLink('Help center')
    assert.strictEqual(shell.title, 'How can we help?')
    await shell.pick('Team')
    await shell.back.click()
    assert.strictEqual(shell.title, 'How can we help?', 'back to the home screen')
    await a11yAudit()
  })

  test('on a phone: one column, and a category is a screen with a back button', async function (assert) {
    await render(
      <template>
        <Example
          @name="web-help-center"
          @title="web-help-center"
          @block={{true}}
          @blockHeight={{800}}
        />
      </template>,
    )
    await click('[data-test-example-width="375"]')
    const frame = () => find('iframe[width="375"]') as HTMLIFrameElement | null
    await waitUntil(() => frame()?.contentDocument?.querySelector('nav[aria-label="Categories"] a'))
    const shell = new HelpCenter({ within: frame()!.contentDocument!.body })
    const [first, second] = shell.categories.map(card => card.getBoundingClientRect())
    assert.strictEqual(first!.left, second!.left, 'one column')
    assert.true(second!.top > first!.top)

    await shell.pick('Account')
    assert.strictEqual(shell.page.title, 'Account')
    assert.true(shell.page.nav.contains(shell.back.element), "the back link is in the page's nav")
    // A button's size is a transition (`transition-all`), so this waits for its end.
    const back = shell.back.element
    await waitUntil(() => back.getBoundingClientRect().height >= 44)
    assert.true(back.getBoundingClientRect().height >= 44, 'a touch target')
    await shell.back.click()
    assert.strictEqual(shell.title, 'How can we help?')
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the product name is on the right of the header', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebHelpCenter /></DirectionProvider>
      </template>,
    )
    const shell = new HelpCenter()
    const name = shell.header.querySelector('[data-help-product]')!.getBoundingClientRect()
    const contact = new ButtonHarness({ within: shell.header }).element.getBoundingClientRect()
    assert.true(name.left >= contact.right)
    await a11yAudit()
  })

  test('glass: the header is a material', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><WebHelpCenter /></div>
      </template>,
    )
    const shell = new HelpCenter()
    assert.true(getComputedStyle(shell.header, '::before').backdropFilter.includes('blur'))
    assert.dom(shell.footer).doesNotHaveClass('jn-material', 'the footer is content')
    find('[data-jn-material]')!.removeAttribute('data-jn-material')
    assert.strictEqual(getComputedStyle(shell.header, '::before').content, 'none', 'opaque')
    await a11yAudit()
  })
})
