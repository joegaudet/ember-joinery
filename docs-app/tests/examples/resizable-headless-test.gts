import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ResizableHarness } from '@ember-joinery/test-support'
import ResizableHeadless from 'docs-app/examples/resizable-headless'

module('Example | resizable-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('it opens with the saved layout, saves each change, and the file list collapses', async function (assert) {
    await render(<template><ResizableHeadless /></template>)
    const layout = new ResizableHarness()
    // the saved layout
    await layout.read('sizes').should.eql([30, 70])
    assert.dom('output').hasText('30% · 70%')

    await layout.press(0, 'ArrowRight')
    assert.dom('output').hasText('35% · 65%', 'saved')

    await click(layout.panel('files').querySelector('button')!)
    await layout.read('isCollapsed', 'files').should.be.true()
    await layout.read('sizes').should.eql([0, 100])
    assert.dom('output').hasText('0% · 100%')

    await layout.press(0, 'Enter')
    // Enter on the handle opens it again
    await layout.read('isCollapsed', 'files').should.be.false()
    // to the size it had
    await layout.read('sizes').should.eql([35, 65])
    await a11yAudit()
  })
})
