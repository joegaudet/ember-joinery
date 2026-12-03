import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, ComboboxHarness } from '@ember-joinery/test-support'
import ComboboxPopup from 'docs-app/examples/combobox-popup'

module('Example | combobox-popup', function (hooks) {
  setupRenderingTest(hooks)

  test('a button opens a popup with its own search, and shows the country chosen', async function (assert) {
    await render(<template><ComboboxPopup /></template>)
    const combobox = new ComboboxHarness()
    const button = new ButtonHarness()
    await button.read('variant').should.equal('outline')
    // the Button is the trigger
    await button.read('element').should.equal(combobox.trigger)
    assert.dom(combobox.trigger).hasText('Select country').hasAttribute('role', 'combobox')

    await combobox.pressTrigger()
    await combobox.read('isOpen').should.be.true()
    // focus goes to the search
    await combobox.isFocusedAt('input').should.be.true()
    await combobox.read('items').should.have.length(20)
    await a11yAudit()

    await combobox.type('ger')
    await combobox.read('items').should.eql(['Germany', 'Nigeria'])
    await combobox.pressItem('Germany')
    await combobox.read('isOpen').should.be.false()
    assert.dom(combobox.trigger).hasText('Germany').isFocused()
    await a11yAudit()
  })
})
