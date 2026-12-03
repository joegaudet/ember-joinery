import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  CardHarness,
  FieldHarness,
  InputHarness,
  child,
  the,
} from '@ember-joinery/test-support'
import Login01 from 'docs-app/examples/login-01'

/** The login card, as a page object: its fields, its buttons and its links. */
class LoginCard extends CardHarness {
  @child(FieldHarness, { index: 0 }) declare emailField: FieldHarness
  @child(FieldHarness, { index: 1 }) declare passwordField: FieldHarness
  @child(FieldHarness, { index: 2 }) declare actions: FieldHarness
  @child(InputHarness, { index: 0 }) declare email: InputHarness
  @child(InputHarness, { index: 1 }) declare password: InputHarness
  @child(ButtonHarness, { index: 0 }) declare login: ButtonHarness
  @child(ButtonHarness, { index: 1 }) declare google: ButtonHarness

  get form(): HTMLFormElement {
    return this.element.querySelector('form')!
  }

  /** Whether the form would submit now. */
  get isValid(): boolean {
    return this.form.checkValidity()
  }

  /** The "Forgot your password?" link, and the label row it sits in. */
  get forgot(): HTMLAnchorElement {
    return this.link('Forgot your password?')
  }

  get forgotRow(): HTMLElement {
    return this.forgot.parentElement!
  }

  /** The page around the card. */
  get page(): HTMLElement {
    return this.element.closest<HTMLElement>('.min-h-svh')!
  }

  /** The card's width as layout gives it, which the test container's scale() leaves alone. */
  get width(): number {
    return this.element.offsetWidth
  }

  /** A link in the card, by its text. */
  link(text: string): HTMLAnchorElement {
    const found = [...this.element.querySelectorAll('a')].find(a => a.textContent?.trim() === text)
    if (!found) throw new Error(`No link "${text}" in the login card`)
    return found
  }
}

module('Example | login-01', function (hooks) {
  setupRenderingTest(hooks)

  test('a simple login form: email, password, and two ways in', async function () {
    await render(<template><Login01 /></template>)
    const card = new LoginCard()
    await card.read('title').should.equal('Login to your account')
    await card.read('description').should.equal('Enter your email below to login to your account')

    await card.emailField.read('label').should.equal('Email')
    // the label names the input
    await card.email.read('label').should.equal('Email')
    await card.email.read('type').should.equal('email')
    await card.email.read('placeholder').should.equal('m@example.com')
    await card.email.read('isRequired').should.be.true()
    await card.passwordField.read('label').should.equal('Password')
    await card.password.read('label').should.equal('Password')
    await card.password.read('type').should.equal('password')
    await card.password.read('isRequired').should.be.true()

    const row = await card.boxOf('forgotRow')
    const forgot = await card.boxOf('forgot')
    // ml-auto: the link sits at the end of the label row
    await the(Math.abs(forgot.right - row.right) < 1).should.be.true()

    await card.login.read('label').should.equal('Login')
    await card.login.attributeOf('element', 'type').should.equal('submit')
    await card.google.read('label').should.equal('Login with Google')
    await card.google.read('variant').should.equal('outline')
    await card.google.attributeOf('element', 'type').should.equal('button')
    // the field stacks its buttons
    await the((await card.google.boxOf()).top >= (await card.login.boxOf()).bottom).should.be.true()
    await card.actions.read('description').should.equal("Don't have an account? Sign up")
    await card.attributeOf(card.link('Sign up'), 'href').should.equal('#')
    await a11yAudit()
  })

  test('the form asks for both fields before it submits', async function () {
    await render(<template><Login01 /></template>)
    const card = new LoginCard()
    // empty, it is invalid
    await card.read('isValid').should.be.false()

    await card.email.fillIn('not an email')
    await card.password.fillIn('secret')
    // the email has to be one
    await card.read('isValid').should.be.false()

    await card.email.fillIn('m@example.com')
    await card.read('isValid').should.be.true()
    await card.email.read('value').should.equal('m@example.com')
    await a11yAudit()
  })

  test('the card is centred on the page, no wider than max-w-sm', async function () {
    await render(<template><Login01 /></template>)
    const card = new LoginCard()
    const page = await card.boxOf('page')
    const box = await card.boxOf()
    // max-w-sm
    await the(card.width <= 384).should.be.true()
    // centred across the page
    await the(Math.abs(box.left - page.left - (page.right - box.right)) < 1).should.be.true()
    // and down it, which is at least the viewport tall (min-h-svh)
    await the(Math.abs(box.top - page.top - (page.bottom - box.bottom)) < 1).should.be.true()
    await a11yAudit()
  })
})
