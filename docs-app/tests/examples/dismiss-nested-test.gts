import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, press, pressEscape, pressOutside } from '@ember-joinery/test-support'
import DismissNested from 'docs-app/examples/dismiss-nested'

/** The example: a button, its panel, and the nested panel the panel's button opens. */
class NestedPanelsHarness extends Harness {
  static component = 'nested-panels'

  get panel() {
    return this.queryPart('panel')
  }

  get morePanel() {
    return this.queryPart('more-panel')
  }

  async openBoth() {
    await click(this.part('trigger'))
    await click(this.part('more-trigger'))
  }
}

module('Example | dismiss-nested', function (hooks) {
  setupRenderingTest(hooks)

  test('Escape closes the top panel only', async function () {
    await render(<template><DismissNested /></template>)
    const panels = new NestedPanelsHarness()
    await panels.openBoth()

    await pressEscape()
    // the nested panel closed
    await panels.read('morePanel').should.be.null()
    // the first stayed
    await panels.locate('panel').should.not.be.absent()

    await pressEscape()
    await panels.read('panel').should.be.null()
    await a11yAudit()
  })

  test('a press in the nested panel is inside both; outside, it closes both', async function () {
    await render(<template><DismissNested /></template>)
    const panels = new NestedPanelsHarness()
    await panels.openBoth()

    await press(panels.morePanel!)
    await panels.locate('panel').should.not.be.absent()
    await panels.locate('morePanel').should.not.be.absent()

    await pressOutside()
    await panels.read('panel').should.be.null()
    await panels.read('morePanel').should.be.null()
    await a11yAudit()
  })
})
