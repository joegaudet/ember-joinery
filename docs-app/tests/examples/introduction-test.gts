import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness } from '@ember-joinery/test-support'
import Introduction from 'docs-app/examples/introduction'

/**
 * A harness drives a component the way a user does, and reads its state through ARIA, the way
 * a screen reader does. Joinery's components come with theirs (`ButtonHarness`…); this is
 * what one looks like inside, for the example's toggle.
 */
class ToggleButton extends Harness {
  static component = 'toggle' // its data-test-jn
  static named = 'bold' // its data-test-jn-name

  get isPressed() {
    return this.element.getAttribute('aria-pressed') === 'true'
  }

  async press() {
    await click(this.element)
  }
}

module('Example | introduction', function (hooks) {
  setupRenderingTest(hooks)

  test('pressing the toggle turns it on, and pressing it again turns it off', async function () {
    await render(<template><Introduction /></template>)
    const bold = new ToggleButton()

    await bold.textOf().should.equal('Bold')
    await bold.read('isPressed').should.be.false()

    await bold.press()
    await bold.read('isPressed').should.be.true()
    await bold.attributeOf('element', 'data-state').should.equal('on')

    await bold.press()
    await bold.read('isPressed').should.be.false()
    await bold.attributeOf('element', 'data-state').should.equal('off')

    await a11yAudit()
  })
})
