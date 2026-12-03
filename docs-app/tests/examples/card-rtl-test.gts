import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { ButtonHarness, CardHarness, InputHarness, child, the } from '@ember-joinery/test-support'
import CardRtl from 'docs-app/examples/card-rtl'

/** The login card, in Arabic: a page object, with its fields and buttons declared. */
class LoginCard extends CardHarness {
  @child(ButtonHarness, { index: 0 }) declare signUp: ButtonHarness
  @child(InputHarness, { index: 0 }) declare email: InputHarness
  @child(InputHarness, { index: 1 }) declare password: InputHarness
  @child(ButtonHarness, { index: 1 }) declare login: ButtonHarness

  /** The "Forgot your password?" link. */
  get forgot(): HTMLAnchorElement {
    return this.content.querySelector('a')!
  }
}

module('Example | card-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, the header action and the link on the left', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><CardRtl /></DirectionProvider>
      </template>,
    )
    const card = new LoginCard()
    await card.read('title').should.equal('تسجيل الدخول إلى حسابك')
    await card.signUp.read('label').should.equal('إنشاء حساب')
    // its label names it
    await card.email.read('label').should.equal('البريد الإلكتروني')
    await card.email.read('placeholder').should.equal('m@example.com')
    await card.password.read('label').should.equal('كلمة المرور')
    await card.login.read('label').should.equal('تسجيل الدخول')

    const title = card.part('title').getBoundingClientRect()
    const action = card.action.getBoundingClientRect()
    // the header's action is on the left of the title
    await the(action.right <= title.left + 1).should.be.true()

    const field = card.password.element.getBoundingClientRect()
    const forgot = card.forgot.getBoundingClientRect()
    // ms-auto: the link sits at the end, on the left
    await the(Math.abs(forgot.left - field.left) < 1).should.be.true()
    await card.email.styleOf('control', 'direction').should.equal('rtl')

    await card.email.fillIn('ada@example.com')
    await card.email.read('value').should.equal('ada@example.com')
    await a11yAudit()
  })
})
