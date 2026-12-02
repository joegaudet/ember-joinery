import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputHarness, PageHarness } from '@ember-joinery/test-support'
import PageSettings from 'docs-app/examples/page-settings'

module('Example | page-settings', function (hooks) {
  setupRenderingTest(hooks)

  test('a settings page keeps its form in a readable column', async function (assert) {
    await render(<template><PageSettings /></template>)
    const page = new PageHarness()
    assert.strictEqual(page.variant, 'settings')
    assert.strictEqual(page.title, 'Profile')
    assert.strictEqual(getComputedStyle(page.body).maxWidth, '816px')
    const [name, email] = page.findAll(InputHarness)
    assert.strictEqual(name!.label, 'Name')
    assert.strictEqual(name!.value, 'Ada Lovelace')
    assert.strictEqual(email!.label, 'Email')
    assert.strictEqual(email!.type, 'email')
    await a11yAudit()
  })
})
