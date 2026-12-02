import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, NavigationBarHarness } from '@ember-joinery/test-support'
import NavigationBarActions from 'docs-app/examples/navigation-bar-actions'

/** The new contact's bar: a page object, with the labels of its buttons. */
class NewContactBar extends NavigationBarHarness {
  /** The label of each button in the bar, in order. */
  get buttonLabels(): string[] {
    return this.findAll(ButtonHarness).map(button => button.label)
  }
}

module('Example | navigation-bar-actions', function (hooks) {
  setupRenderingTest(hooks)

  test('actions on each side of the title, and a hard edge', async function (assert) {
    await render(<template><NavigationBarActions /></template>)
    const bar = new NewContactBar()

    assert.strictEqual(bar.title, 'New contact')
    assert.dom(bar.element).hasAttribute('data-scroll-edge', 'hard')
    assert.deepEqual(bar.buttonLabels, ['Cancel', 'More', 'Done'])
    assert.dom(bar.leading).hasText('Cancel')
    assert.dom(bar.trailing).hasText('Done')
    await a11yAudit()
  })
})
