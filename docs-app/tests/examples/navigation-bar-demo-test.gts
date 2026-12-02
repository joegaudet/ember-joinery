import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, NavigationBarHarness, child } from '@ember-joinery/test-support'
import NavigationBarDemo from 'docs-app/examples/navigation-bar-demo'

/** The contact's bar: a page object, with its back and edit buttons. */
class ContactBar extends NavigationBarHarness {
  @child(ButtonHarness, { index: 0 }) declare back: ButtonHarness
  @child(ButtonHarness, { index: 1 }) declare edit: ButtonHarness
}

module('Example | navigation-bar-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a bar with a back button, a title and an action', async function (assert) {
    await render(<template><NavigationBarDemo /></template>)
    const bar = new ContactBar()

    assert.strictEqual(bar.title, 'Ada Lovelace')
    assert.dom(bar.titleElement).hasTagName('h1')
    assert.false(bar.hasLargeTitle)
    assert.true(bar.isSticky)
    const { back, edit } = bar
    assert.strictEqual(back.text, 'Contacts')
    assert.true(bar.leading!.contains(back.element))
    assert.strictEqual(edit.text, 'Edit')
    assert.true(bar.trailing!.contains(edit.element))
    await a11yAudit()
  })
})
