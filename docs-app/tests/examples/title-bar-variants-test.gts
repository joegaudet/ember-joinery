import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TitleBarHarness, ToolbarHarness } from '@ember-joinery/test-support'
import TitleBarVariants from 'docs-app/examples/title-bar-variants'

module('Example | title-bar-variants', function (hooks) {
  setupRenderingTest(hooks)

  test('unified, unified compact, and expanded with a toolbar row', async function (assert) {
    await render(<template><TitleBarVariants /></template>)
    const unified = new TitleBarHarness('unified')
    const compact = new TitleBarHarness('compact')
    const expanded = new TitleBarHarness('expanded')

    assert.strictEqual(unified.variant, 'unified')
    assert.strictEqual(compact.variant, 'unified-compact')
    assert.strictEqual(expanded.variant, 'expanded')
    assert.ok(
      compact.element.offsetHeight < unified.element.offsetHeight,
      'the compact bar is shorter',
    )
    assert.ok(
      expanded.element.offsetHeight > unified.element.offsetHeight,
      'the expanded bar has two rows',
    )
    assert.deepEqual(expanded.find(ToolbarHarness).labels, ['New', 'Open', 'Save'])
    await a11yAudit()
  })
})
