import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { EmptyHarness, InputGroupHarness, KbdHarness } from '@ember-joinery/test-support'
import EmptyInputGroup from 'docs-app/examples/empty-input-group'

module('Example | empty-input-group', function (hooks) {
  setupRenderingTest(hooks)

  test('a 404 page with a search field in its content', async function (assert) {
    await render(<template><EmptyInputGroup /></template>)
    const empty = new EmptyHarness()
    assert.strictEqual(empty.title, '404 - Not Found')
    const search = empty.find(InputGroupHarness)
    assert.strictEqual(search.placeholder, 'Try searching for pages...')
    assert.strictEqual(search.find(KbdHarness).label, '/')
    assert.dom('a[href="#"]').hasText('Contact support')
    await search.fillIn('pricing')
    assert.strictEqual(search.value, 'pricing')
    await a11yAudit()
  })
})
