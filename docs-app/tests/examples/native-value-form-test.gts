import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, Harness, InputHarness } from '@ember-joinery/test-support'
import NativeValueForm from 'docs-app/examples/native-value-form'

/** The rendered example, with the line that tells what the parent heard. */
class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  get heard(): HTMLElement | null {
    return this.element.querySelector('[data-test-heard]')
  }
}

module('Example | native-value-form', function (hooks) {
  setupRenderingTest(hooks)

  test('an input of your own keeps its value, reports it, and resets with its form', async function () {
    await render(<template><NativeValueForm /></template>)
    const name = new InputHarness('name')
    const example = new Example()

    // from defaultValue
    await name.read('value').should.equal('Ada')
    // with Joinery's look
    await name.styleOf('element', 'height').should.equal('32px')

    await name.fillIn('Grace')
    // onValueChange told the parent
    await example.textOf('heard').should.equal('Grace')

    await new ButtonHarness('reset').click()
    // the reset puts the default back
    await name.read('value').should.equal('Ada')
    // and says so
    await example.textOf('heard').should.equal('Ada')
    await a11yAudit()
  })
})
