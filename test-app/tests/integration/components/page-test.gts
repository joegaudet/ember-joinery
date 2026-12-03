import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, Page } from '@ember-joinery/ember'
import { ButtonHarness, PageHarness } from '@ember-joinery/test-support'

const box = (element: Element) => element.getBoundingClientRect()

/** How much the test container is drawn scaled down: a rendered box is that much smaller. */
function scale(): number {
  const container = getRootElement() as HTMLElement
  return container.getBoundingClientRect().width / container.offsetWidth
}
const style = (element: Element) => getComputedStyle(element)

/** A page whose body holds a paragraph: a page object, with that paragraph. */
class ParagraphPage extends PageHarness {
  /** The first paragraph in the body. */
  get paragraph(): HTMLElement {
    return this.body.querySelector('p')!
  }
}

module('Integration | components | page', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a header with its nav, title, description and actions, over a body', async function (assert) {
    await render(
      <template>
        <Page @name="contacts" as |page|>
          <page.Header>
            <page.Nav><Button @variant="ghost" @name="back">Back</Button></page.Nav>
            <page.Title>Contacts</page.Title>
            <page.Description>Everyone you have talked to.</page.Description>
            <page.Actions><Button @name="add">Add contact</Button></page.Actions>
            <page.HeaderFooter>Filters</page.HeaderFooter>
          </page.Header>
          <page.Body><p>No contacts yet.</p></page.Body>
        </Page>
      </template>,
    )
    const page = new PageHarness('contacts')
    assert
      .dom(page.element)
      .hasTagName('div')
      .hasAttribute('data-jn-page')
      .hasAttribute('data-variant', 'panel')
      .hasAttribute('data-test-jn-wrapper')
    assert.strictEqual(page.variant, 'panel')
    assert.strictEqual(page.title, 'Contacts')
    assert.strictEqual(page.description, 'Everyone you have talked to.')
    assert.dom(page.header).hasTagName('header')
    assert.dom(page.titleElement).hasTagName('h1')
    assert.false(page.isHeaderSticky)
    assert.strictEqual(
      page.find(ButtonHarness, 'add').label,
      'Add contact',
      'what it holds is found',
    )

    assert.ok(box(page.nav).right <= box(page.titleElement).left, 'the nav is before the title')
    assert.ok(box(page.actions).left >= box(page.titleElement).right, 'the actions are after it')
    assert.ok(
      box(page.headerFooter).top >= box(page.actions).bottom - 1,
      'the footer runs under them',
    )
    assert.ok(box(page.body).top >= box(page.header).bottom - 1, 'the body is under the header')
    assert.strictEqual(style(page.titleElement).fontWeight, '600', 'the style sheet styles it')
    assert.strictEqual(style(page.body).paddingLeft, '24px')
    assert.strictEqual(style(page.header).borderBottomWidth, '1px')
    await a11yAudit()
  })

  test('a header without a nav or actions leaves no gap for them', async function (assert) {
    await render(
      <template>
        <Page as |page|>
          <page.Header><page.Title @as="h2">Inbox</page.Title></page.Header>
          <page.Body>Mail</page.Body>
        </Page>
      </template>,
    )
    const page = new PageHarness()
    assert.dom(page.titleElement).hasTagName('h2', '@as picks the heading level')
    assert.strictEqual(
      Math.round((box(page.titleElement).left - box(page.header).left) / scale()),
      Math.round(parseFloat(style(page.header).paddingLeft)),
      'the title starts at the inset',
    )
    assert.strictEqual(page.description, '')
    await a11yAudit()
  })

  test('the settings variant keeps the body in a readable column', async function (assert) {
    await render(
      <template>
        <div style="width: 1200px">
          <Page @variant="settings" as |page|>
            <page.Header><page.Title>Settings</page.Title></page.Header>
            <page.Body><p>Profile</p></page.Body>
          </Page>
        </div>
      </template>,
    )
    const page = new ParagraphPage()
    assert.strictEqual(page.variant, 'settings')
    assert.strictEqual(style(page.body).maxWidth, '816px', '48rem and its insets')
    const middle = (element: Element) => (box(element).left + box(element).right) / 2
    assert.ok(Math.abs(middle(page.body) - middle(page.element)) < 1, 'centred')
    const content = page.paragraph
    assert.ok(
      Math.abs(box(page.titleElement).left - box(content).left) < 1,
      'the title lines up with the content',
    )
    await a11yAudit()
  })

  test('a sticky header is a material that stays at the top', async function (assert) {
    await render(
      <template>
        <Page @as="section" aria-label="Activity" as |page|>
          <page.Header @sticky={{true}}><page.Title>Activity</page.Title></page.Header>
          <page.Body>Events</page.Body>
        </Page>
      </template>,
    )
    const page = new PageHarness()
    assert.dom(page.element).hasTagName('section', '@as picks the page element')
    assert.true(page.isHeaderSticky)
    assert
      .dom(page.header)
      .hasClass('jn-material')
      .hasAttribute('data-material', 'bar')
      .hasAttribute('data-scroll-edge', 'hard')
    assert.strictEqual(style(page.header).position, 'sticky')
    assert.strictEqual(style(page.header).top, '0px', 'at the top, outside an app shell')
    await a11yAudit()
  })

  test('right to left, the actions are on the left', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Page as |page|>
            <page.Header>
              <page.Nav><Button @variant="ghost">رجوع</Button></page.Nav>
              <page.Title>جهات الاتصال</page.Title>
              <page.Actions><Button>إضافة</Button></page.Actions>
            </page.Header>
            <page.Body>لا شيء</page.Body>
          </Page>
        </DirectionProvider>
      </template>,
    )
    const page = new PageHarness()
    assert.ok(box(page.nav).left >= box(page.titleElement).right, 'the nav is on the right')
    assert.ok(box(page.actions).right <= box(page.titleElement).left, 'the actions on the left')
    await a11yAudit()
  })
})
