import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ComboboxHarness, the } from '@ember-joinery/test-support'
import ComboboxInputGroup from 'docs-app/examples/combobox-input-group'

module('Example | combobox-input-group', function (hooks) {
  setupRenderingTest(hooks)

  test('a globe addon before the input, and timezones in groups', async function (assert) {
    await render(<template><ComboboxInputGroup /></template>)
    const combobox = new ComboboxHarness()
    const addon = combobox.part('addon')
    assert
      .dom(addon)
      .hasClass('jn-input-group-addon')
      .hasClass('jn-input-group-addon-align-inline-start')
      .hasAttribute('data-align', 'inline-start')
    assert.dom('svg', addon).exists('the globe')
    const input = combobox.input!.getBoundingClientRect()
    // the addon comes first
    await the(addon.getBoundingClientRect().right <= input.left + 1).should.be.true()

    await click(addon)
    // a press on the addon focuses the input
    await combobox.read('isFocused').should.be.true()

    await combobox.open()
    await combobox.read('groups').should.eql(['Americas', 'Europe', 'Asia/Pacific'])
    await combobox.read('items').should.have.length(18)
    assert.dom('[data-slot="combobox-separator"]', combobox.content).doesNotExist()
    // w-60, or the input group’s width and more
    await the(combobox.content!.offsetWidth >= 240).should.be.true()
    await a11yAudit()

    await combobox.type('tokyo')
    await combobox.read('items').should.eql(['(GMT+9) Tokyo'])
    await combobox.pressKey('ArrowDown')
    await combobox.pressKey('Enter')
    await combobox.read('inputValue').should.equal('(GMT+9) Tokyo')
    await a11yAudit()
  })
})
