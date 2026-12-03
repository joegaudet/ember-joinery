import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  FieldHarness,
  InputHarness,
  SelectHarness,
  the,
} from '@ember-joinery/test-support'
import InputForm from 'docs-app/examples/input-form'

module('Example | input-form', function (hooks) {
  setupRenderingTest(hooks)

  test('name, email, phone, country and address, then Cancel and Submit', async function (assert) {
    await render(<template><InputForm /></template>)
    const fields = new FieldHarness().element.closest('form')!
    const labels = [...fields.querySelectorAll('[data-slot="field-label"]')].map(label =>
      label.textContent!.trim(),
    )
    await the(labels).should.eql(['Name', 'Email', 'Phone', 'Country', 'Address'])

    const inputs = new InputHarness().element.closest('form')!
    assert.dom('#form-name', inputs).hasAttribute('required')
    assert.dom('#form-email', inputs).hasAttribute('type', 'email')
    assert.dom('#form-phone', inputs).hasAttribute('type', 'tel')

    const country = new SelectHarness()
    await country.read('label').should.equal('Country')
    await country.read('valueText').should.equal('United States')
    const phone = inputs.querySelector<HTMLElement>('#form-phone')!
    // the select fills its column, as the phone input does
    await the(country.trigger.offsetWidth).should.equal(phone.offsetWidth)
    await country.open()
    await country.read('optionTexts').should.eql(['United States', 'United Kingdom', 'Canada'])
    await a11yAudit()
    await country.pressOption('ca')
    await country.read('valueText').should.equal('Canada')

    const cancel = new ButtonHarness({ index: 0 })
    await cancel.read('text').should.equal('Cancel')
    await cancel.read('variant').should.equal('outline')
    await new ButtonHarness({ index: 1 }).read('text').should.equal('Submit')
    await a11yAudit()
  })
})
