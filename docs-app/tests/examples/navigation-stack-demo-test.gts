import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  NavigationBarHarness,
  NavigationStackHarness,
} from '@ember-joinery/test-support'
import NavigationStackDemo from 'docs-app/examples/navigation-stack-demo'

module('Example | navigation-stack-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a contact pushes a screen, and the back button pops it', async function (assert) {
    await render(<template><NavigationStackDemo /></template>)
    const stack = new NavigationStackHarness('contacts')
    const bar = new NavigationBarHarness()

    assert.strictEqual(stack.depth, 0)
    assert.false(stack.canGoBack)
    assert.strictEqual(stack.backButton, null, 'no back button on the first screen')
    assert.strictEqual(bar.title, 'Contacts')

    await new ButtonHarness('Grace Hopper').click()
    assert.strictEqual(stack.depth, 1)
    assert.strictEqual(stack.direction, 'push')
    assert.strictEqual(bar.title, 'Grace Hopper')
    assert.strictEqual(stack.backLabel, 'Contacts')

    await new ButtonHarness('edit').click()
    assert.strictEqual(stack.depth, 2)
    assert.strictEqual(bar.title, 'Edit')
    assert.strictEqual(stack.backLabel, 'Grace Hopper')

    await stack.back()
    assert.strictEqual(stack.depth, 1)
    assert.strictEqual(stack.direction, 'pop')
    await stack.back()
    assert.strictEqual(stack.depth, 0)
    assert.strictEqual(bar.title, 'Contacts')
    await a11yAudit()
  })
})
