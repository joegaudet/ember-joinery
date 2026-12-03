import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, InputOTPHarness, LabelHarness, the } from '@ember-joinery/test-support'
import InputOTPPattern from 'docs-app/examples/input-otp-pattern'

module('Example | input-otp-pattern', function (hooks) {
  setupRenderingTest(hooks)

  test('a labelled six-digit code that takes digits only', async function (assert) {
    await render(<template><InputOTPPattern /></template>)
    const field = new FieldHarness()
    const otp = field.find(InputOTPHarness)
    // the FieldLabel names it
    await otp.read('label').should.equal('Digits Only')
    await field.read('control').should.equal(otp.input)
    await otp.read('maxLength').should.equal(6)
    assert.dom(otp.input).hasAttribute('pattern', '^\\d+$').hasAttribute('inputmode', 'numeric')
    // w-fit: not the full width a Field takes by default
    await the(field.element.offsetWidth < field.element.parentElement!.clientWidth).should.be.true()

    await field.find(LabelHarness).click()
    // a press on the label focuses it
    await otp.read('isFocused').should.be.true()
    await otp.typeIn('12ab34')
    // letters are refused
    await otp.read('value').should.equal('1234')
    await a11yAudit()
  })
})
