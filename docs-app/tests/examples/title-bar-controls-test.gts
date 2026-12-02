import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TitleBarHarness } from '@ember-joinery/test-support'
import TitleBarControls from 'docs-app/examples/title-bar-controls'

module('Example | title-bar-controls', function (hooks) {
  setupRenderingTest(hooks)

  test('room for the native controls, and an inactive mock window', async function (assert) {
    await render(<template><TitleBarControls /></template>)
    const start = new TitleBarHarness('start')
    const mock = new TitleBarHarness('mock')

    assert.strictEqual(start.controls, 'start')
    assert.strictEqual(start.trafficLights, null, 'a real app draws no controls')
    assert.strictEqual(getComputedStyle(start.element).paddingInlineStart, '78px')
    assert.dom(start.trailing).hasAttribute('data-no-drag')

    assert.strictEqual(mock.controls, 'none')
    assert.true(mock.isInactive)
    assert.ok(mock.trafficLights, 'a mock window draws decorative controls')
    await a11yAudit()
  })
})
