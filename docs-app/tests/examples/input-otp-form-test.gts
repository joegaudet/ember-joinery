import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  CardHarness,
  FieldHarness,
  InputOTPHarness,
  the,
} from '@ember-joinery/test-support'
import InputOTPForm from 'docs-app/examples/input-otp-form'

module('Example | input-otp-form', function (hooks) {
  setupRenderingTest(hooks)

  test('a card to verify a login with a required six-digit code', async function () {
    await render(<template><InputOTPForm /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Verify your login')
    await card
      .read('description')
      .should.equal('Enter the verification code we sent to your email address: m@example.com.')

    const [code, footer] = FieldHarness.findAll()
    const otp = code!.find(InputOTPHarness)
    // the FieldLabel names it
    await otp.read('label').should.equal('Verification code')
    await otp.read('isRequired').should.be.true()
    await otp.read('groups').should.have.length(2)
    await otp.read('separators').should.have.length(1)
    const separator = otp.separators[0]!
    // a block, as upstream’s shows
    await the(getComputedStyle(separator).display).should.equal('block')
    // with lucide’s default size
    await the(getComputedStyle(separator.querySelector('svg')!).width).should.equal('24px')
    const slot = getComputedStyle(otp.slots[0]!)
    // h-12 on each slot
    await the(slot.height).should.equal('48px')
    // w-11
    await the(slot.width).should.equal('44px')
    // text-xl
    await the(slot.fontSize).should.equal('20px')
    await code!.read('description').should.equal('I no longer have access to this email address.')

    const [resend, verify] = ButtonHarness.findAll()
    await resend!.read('label').should.equal('Resend Code')
    await resend!.read('variant').should.equal('outline')
    await resend!.read('size').should.equal('xs')
    const centre = (rect: DOMRect) => rect.top + rect.height / 2
    const button = resend!.element.getBoundingClientRect()
    const label = code!.labelElement!.getBoundingClientRect()
    // beside the label, centred on it
    await the(Math.abs(centre(button) - centre(label)) <= 1).should.be.true()
    // justify-between: at the far end
    await the(button.left > label.right).should.be.true()
    await verify!.read('label').should.equal('Verify')
    await verify!.attributeOf('element', 'type').should.equal('submit')
    // w-full: as wide as its field
    await the(verify!.element.offsetWidth).should.equal(footer!.element.clientWidth)
    await footer!.read('text').should.equal('Verify Having trouble signing in? Contact support')

    await otp.typeIn('424242')
    await otp.read('isComplete').should.be.true()
    await otp.read('value').should.equal('424242')
    await a11yAudit()
  })
})
