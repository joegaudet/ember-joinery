import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, NavigationBarHarness } from '@ember-joinery/test-support'
import NavigationBarDemo from 'docs-app/examples/navigation-bar-demo'

module('Example | navigation-bar-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a bar with a back button, a title and an action', async function (assert) {
    await render(<template><NavigationBarDemo /></template>)
    const bar = new NavigationBarHarness()

    assert.strictEqual(bar.title, 'Ada Lovelace')
    assert.dom(bar.titleElement).hasTagName('h1')
    assert.false(bar.hasLargeTitle)
    assert.true(bar.isSticky)
    const [back, edit] = bar.findAll(ButtonHarness)
    assert.strictEqual(back!.text, 'Contacts')
    assert.true(bar.leading!.contains(back!.element))
    assert.strictEqual(edit!.text, 'Edit')
    assert.true(bar.trailing!.contains(edit!.element))
    await a11yAudit()
  })
})
