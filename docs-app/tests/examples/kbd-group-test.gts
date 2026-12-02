import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { KbdGroupHarness } from '@ember-joinery/test-support'
import KbdGroupExample from 'docs-app/examples/kbd-group'

module('Example | kbd-group', function (hooks) {
  setupRenderingTest(hooks)

  test('two shortcuts in a line of text', async function (assert) {
    await render(<template><KbdGroupExample /></template>)
    const group = new KbdGroupHarness()
    assert.deepEqual(group.keys, ['Ctrl + B', 'Ctrl + K'])
    assert.strictEqual(
      getRootElement().textContent!.replace(/\s+/g, ' ').trim(),
      'Use Ctrl + B Ctrl + K to open the command palette',
    )
    assert.strictEqual(getComputedStyle(group.element).display, 'inline-flex', 'in the line')
    await a11yAudit()
  })
})
