import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, StatusBarHarness } from '@ember-joinery/test-support'
import StatusBarDemo from 'docs-app/examples/status-bar-demo'

module('Example | status-bar-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('Save puts a message in the live item', async function (assert) {
    await render(<template><StatusBarDemo /></template>)
    const bar = new StatusBarHarness()

    assert.deepEqual(bar.items, ['main', '', 'Line 12, Column 4', 'UTF-8'])
    assert.strictEqual(bar.liveText, '')

    await new ButtonHarness().click()
    assert.strictEqual(bar.liveText, 'Saved', 'assistive technology announces it')
    await a11yAudit()
  })
})
