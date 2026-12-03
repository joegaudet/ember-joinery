import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, PageHarness, child } from '@ember-joinery/test-support'
import PageDemo from 'docs-app/examples/page-demo'

/** The contacts page: a page object, with its buttons declared. */
class ContactsPage extends PageHarness {
  @child(ButtonHarness, { index: 0 }) declare back: ButtonHarness
  @child(ButtonHarness, { index: 1 }) declare add: ButtonHarness

  /** The contacts: the list items in the body. */
  get contacts(): HTMLElement[] {
    return [...this.body.querySelectorAll<HTMLElement>('li')]
  }
}

module('Example | page-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a header with a back button, a title, a description and an action', async function (assert) {
    await render(<template><PageDemo /></template>)
    const page = new ContactsPage()
    assert.strictEqual(page.title, 'Contacts')
    // Under the guide page's own h1, and the theme builder's h3 cards, the title is an h2.
    assert.strictEqual(page.titleElement.tagName, 'H2')
    assert.strictEqual(page.description, 'Everyone you have talked to.')
    assert.strictEqual(page.back.label, 'Back')
    assert.true(page.nav.contains(page.back.element), 'the back button is the nav')
    assert.strictEqual(page.add.label, 'Add contact')
    assert.true(page.actions.contains(page.add.element), 'the add button is an action')
    assert.strictEqual(page.contacts.length, 3)
    await a11yAudit()
  })
})
