import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, CardHarness, InputHarness, child, the } from '@ember-joinery/test-support'
import CardDemo from 'docs-app/examples/card-demo'

/** The login card: a page object, with its fields and buttons declared. */
class LoginCard extends CardHarness {
  @child(ButtonHarness, { index: 0 }) declare signUp: ButtonHarness
  @child(InputHarness, { index: 0 }) declare email: InputHarness
  @child(InputHarness, { index: 1 }) declare password: InputHarness
  @child(ButtonHarness, { index: 1 }) declare login: ButtonHarness
  @child(ButtonHarness, { index: 2 }) declare google: ButtonHarness

  /** The "Forgot your password?" link. */
  get forgot(): HTMLAnchorElement {
    return this.content.querySelector('a')!
  }
}

module('Example | card-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a login form in a card, with sign up in the header and two buttons in the footer', async function () {
    await render(<template><CardDemo /></template>)
    const card = new LoginCard()
    await card.read('title').should.equal('Login to your account')
    await card.read('description').should.equal('Enter your email below to login to your account')
    // sign up is the header's action
    await the(card.action.contains(card.signUp.element)).should.be.true()
    await card.signUp.read('label').should.equal('Sign Up')
    await card.signUp.read('variant').should.equal('link')

    // its label names it
    await card.email.read('label').should.equal('Email')
    await card.email.read('type').should.equal('email')
    await card.email.read('placeholder').should.equal('m@example.com')
    await card.email.read('isRequired').should.be.true()
    await card.password.read('label').should.equal('Password')
    await card.password.read('type').should.equal('password')
    await card.password.read('isRequired').should.be.true()

    await card.email.fillIn('ada@example.com')
    await card.password.fillIn('secret')
    await card.email.read('value').should.equal('ada@example.com')
    await card.password.read('value').should.equal('secret')

    const field = card.password.element.getBoundingClientRect()
    const forgot = card.forgot.getBoundingClientRect()
    await the(card.forgot.textContent?.trim()).should.equal('Forgot your password?')
    // ml-auto: the link sits at the end
    await the(Math.abs(forgot.right - field.right) < 1).should.be.true()

    await card.login.read('label').should.equal('Login')
    await card.google.read('label').should.equal('Login with Google')
    await card.google.read('variant').should.equal('outline')
    const login = card.login.element
    const google = card.google.element
    // flex-col: one under the other
    await the(
      google.getBoundingClientRect().top >= login.getBoundingClientRect().bottom,
    ).should.be.true()
    // w-full
    await the(login.offsetWidth).should.equal(card.footer.clientWidth - 32)
    await the(google.offsetWidth).should.equal(login.offsetWidth)
    await a11yAudit()
  })
})
