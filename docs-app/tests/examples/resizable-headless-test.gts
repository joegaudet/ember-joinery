import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ResizableHarness } from '@ember-joinery/test-support'
import ResizableHeadless from 'docs-app/examples/resizable-headless'

/** The layout, with the saved sizes that the example shows under it. */
class SavedLayout extends ResizableHarness {
  get saved(): HTMLOutputElement {
    return getRootElement().querySelector('output')!
  }

  /** Presses the Hide button in the file list. */
  async hideFiles(): Promise<void> {
    await click(this.panel('files').querySelector('button')!)
  }
}

module('Example | resizable-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('it opens with the saved layout, saves each change, and the file list collapses', async function () {
    await render(<template><ResizableHeadless /></template>)
    const layout = new SavedLayout()
    // the saved layout
    await layout.read('sizes').should.eql([30, 70])
    await layout.textOf('saved').should.equal('30% · 70%')

    await layout.press(0, 'ArrowRight')
    // saved
    await layout.textOf('saved').should.equal('35% · 65%')

    await layout.hideFiles()
    await layout.read('isCollapsed', 'files').should.be.true()
    await layout.read('sizes').should.eql([0, 100])
    await layout.textOf('saved').should.equal('0% · 100%')

    await layout.press(0, 'Enter')
    // Enter on the handle opens it again
    await layout.read('isCollapsed', 'files').should.be.false()
    // to the size it had
    await layout.read('sizes').should.eql([35, 65])
    await a11yAudit()
  })
})
