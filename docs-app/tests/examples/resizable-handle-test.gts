import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ResizableHarness } from '@ember-joinery/test-support'
import ResizableHandleExample from 'docs-app/examples/resizable-handle'

/** The layout, with the grip icon on a handle. */
class GripLayout extends ResizableHarness {
  grip(index = 0): HTMLElement | null {
    return this.handle(index).querySelector('.jn-resizable-handle-icon')
  }
}

module('Example | resizable-handle', function (hooks) {
  setupRenderingTest(hooks)

  test('a sidebar and the content, with a grip on the handle', async function () {
    await render(<template><ResizableHandleExample /></template>)
    const layout = new GripLayout()
    await layout.read('sizes').should.eql([25, 75])
    // the grip, h-6
    await layout.styleOf(layout.grip(0), 'height').should.equal('24px')

    await layout.press(0, 'End')
    // End: the sidebar takes all it can
    await layout.read('sizes').should.eql([100, 0])
    await layout.press(0, 'Home')
    await layout.read('sizes').should.eql([0, 100])
    await layout.doubleClick(0)
    // a double-click restores the default
    await layout.read('sizes').should.eql([25, 75])
    await a11yAudit()
  })
})
