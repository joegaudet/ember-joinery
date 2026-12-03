import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, InputHarness, the } from '@ember-joinery/test-support'
import InputRequired from 'docs-app/examples/input-required'

module('Example | input-required', function (hooks) {
  setupRenderingTest(hooks)

  test('a required input, its label marked with a red star', async function () {
    await render(<template><InputRequired /></template>)
    const field = new FieldHarness()
    const input = field.find(InputHarness)

    await input.read('isRequired').should.be.true()
    await field.read('label').should.equal('Required Field *')
    await field.read('description').should.equal('This field must be filled out.')
    const star = field.labelElement!.querySelector('span')!
    // the star stands out, text-destructive
    await the(getComputedStyle(star).color).should.not.equal(
      await field.styleOf('labelElement', 'color'),
    )
    // empty, it is invalid
    await the(input.control.checkValidity).should.be.false()
    await input.fillIn('Something')
    await the(input.control.checkValidity).should.be.true()
    await a11yAudit()
  })
})
