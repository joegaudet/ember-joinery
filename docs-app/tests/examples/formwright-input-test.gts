import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FormHarness, field } from '@ember-formwright/test-support'
import { Toaster } from '@ember-joinery/ember'
import { ToasterHarness, setupToaster, the } from '@ember-joinery/test-support'
import { InputFieldHarness } from '@ember-joinery/formwright/test-support'
import FormwrightInput from 'docs-app/examples/formwright-input'

class ProfileForm extends FormHarness {
  static override formName = 'profile'
  @field(InputFieldHarness) declare username: InputFieldHarness
}

module('Example | formwright-input', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('the username is checked against every rule, and saved once it passes', async function () {
    await render(
      <template>
        <FormwrightInput />
        <Toaster />
      </template>,
    )
    const profile = new ProfileForm()
    await the(profile.username.label).should.equal('Username')
    await profile.username.attributeOf('control', 'autocomplete').should.equal('username')

    await profile.username.fillIn('a b')
    await profile.submit()
    await the(profile.username.errors).should.eql([
      'Username can only contain letters, numbers, and underscores.',
    ])
    await the(profile.username.isInvalid).should.be.true()
    await a11yAudit()

    await profile.username.fillIn('shadcn')
    await the(profile.username.isInvalid).should.be.false()
    await profile.submit()
    await the(JSON.parse(new ToasterHarness().toast().description!)).should.eql({
      username: 'shadcn',
    })
    await a11yAudit()
  })
})
