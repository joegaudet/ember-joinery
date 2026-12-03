import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ToolbarHarness, the } from '@ember-joinery/test-support'
import ToolbarThirds from 'docs-app/examples/toolbar-thirds'

module('Example | toolbar-thirds', function (hooks) {
  setupRenderingTest(hooks)

  test("a window's toolbar in thirds, with the views centred", async function (assert) {
    await render(<template><ToolbarThirds /></template>)
    const toolbar = new ToolbarHarness()
    await toolbar.read('size').should.equal('lg')
    await toolbar.read('labels').should.eql(['Back', 'Day', 'Week', 'Month', 'Search', 'Inspector'])
    const middle = (element: Element) => {
      const { left, right } = element.getBoundingClientRect()
      return (left + right) / 2
    }
    // the centre third is in the middle
    await the(
      Math.abs(middle(toolbar.part('center')) - middle(toolbar.element)) < 2,
    ).should.be.true()
    assert.dom(toolbar.part('leading')).includesText('March 2026')
    await a11yAudit()
  })
})
