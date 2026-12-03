import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputHarness, PageHarness, child } from '@ember-joinery/test-support'
import PageSettings from 'docs-app/examples/page-settings'

/** The profile page: a page object, with its two inputs. */
class ProfilePage extends PageHarness {
  @child(InputHarness, { index: 0 }) declare name: InputHarness
  @child(InputHarness, { index: 1 }) declare email: InputHarness
}

module('Example | page-settings', function (hooks) {
  setupRenderingTest(hooks)

  test('a settings page keeps its form in a readable column', async function (assert) {
    await render(<template><PageSettings /></template>)
    const page = new ProfilePage()
    assert.strictEqual(page.variant, 'settings')
    assert.strictEqual(page.title, 'Profile')
    assert.strictEqual(getComputedStyle(page.body).maxWidth, '816px')
    assert.strictEqual(page.name.label, 'Name')
    assert.strictEqual(page.name.value, 'Ada Lovelace')
    assert.strictEqual(page.email.label, 'Email')
    assert.strictEqual(page.email.type, 'email')
    await a11yAudit()
  })
})
