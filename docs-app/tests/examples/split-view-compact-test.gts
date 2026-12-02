import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, SplitViewHarness } from '@ember-joinery/test-support'
import SplitViewCompact from 'docs-app/examples/split-view-compact'

/** The settings view: a page object, with the button in its list. */
class Settings extends SplitViewHarness {
  /** The Notifications button in the sidebar. */
  get notifications(): ButtonHarness {
    return new ButtonHarness({ within: this.sidebar })
  }
}

module('Example | split-view-compact', function (hooks) {
  setupRenderingTest(hooks)

  test('one column at a time: the list, then the detail, then back', async function (assert) {
    await render(
      <template>
        <div style="width: 900px"><SplitViewCompact /></div>
      </template>,
    )
    const view = new Settings()

    assert.true(view.isCompact)
    assert.deepEqual(view.columnNames, ['sidebar'])
    await view.notifications.click()
    assert.deepEqual(view.columnNames, ['detail'])
    assert.dom(view.backButton).hasText('Settings')
    await a11yAudit()
    await view.back()
    assert.strictEqual(view.compactColumn, 'sidebar')
  })
})
