import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputGroupHarness, KbdHarness } from '@ember-joinery/test-support'
import InputGroupKbd from 'docs-app/examples/input-group-kbd'

module('Example | input-group-kbd', function (hooks) {
  setupRenderingTest(hooks)

  test('a search field with its shortcut at the end', async function (assert) {
    await render(<template><InputGroupKbd /></template>)
    const search = new InputGroupHarness()
    const shortcut = search.find(KbdHarness)
    assert.strictEqual(shortcut.label, '⌘K')
    assert.strictEqual(search.addon('inline-end'), shortcut.element.parentElement)
    assert.strictEqual(
      getComputedStyle(search.addon('inline-end')).marginRight,
      '-2.4px',
      'has-[>kbd]:me-[-0.15rem]: the key sits closer to the edge',
    )
    await a11yAudit()
  })
})
