import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness } from '@ember-joinery/test-support'
import PresenceFade from 'docs-app/examples/presence-fade'

/** The example: a toggle button, and the panel it shows and hides. */
class FadingPanelHarness extends Harness {
  static component = 'fading-panel'

  get toggle() {
    return this.part('toggle')
  }

  /** The panel, or `null` once it has gone. */
  get panel() {
    return this.queryPart('panel')
  }

  get isOpen() {
    return this.toggle.getAttribute('aria-expanded') === 'true'
  }

  async press() {
    await click(this.toggle)
  }
}

module('Example | presence-fade', function (hooks) {
  setupRenderingTest(hooks)

  test('the panel animates out, then goes', async function () {
    await render(<template><PresenceFade /></template>)
    const example = new FadingPanelHarness()
    await example.attributeOf('panel', 'data-state').should.equal('open')

    // click() waits until the page settles, and Presence holds that until the exit ends.
    await example.press()
    await example.read('isOpen').should.be.false()
    // gone once its exit animation ended
    await example.read('panel').should.be.null()
    await example.textOf('toggle').should.equal('Show')

    await example.press()
    await example.locate('panel').should.not.be.absent()
    await example.attributeOf('panel', 'data-state').should.equal('open')
    await a11yAudit()
  })
})
