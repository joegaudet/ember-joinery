import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DropdownMenuHarness } from '@ember-joinery/test-support'
import DropdownMenuCheckboxes from 'docs-app/examples/dropdown-menu-checkboxes'

module('Example | dropdown-menu-checkboxes', function (hooks) {
  setupRenderingTest(hooks)

  test('checkbox items toggle, but the disabled one', async function (assert) {
    await render(<template><DropdownMenuCheckboxes /></template>)
    const menu = new DropdownMenuHarness()
    await menu.open()
    await menu.read('labels').should.eql(['Appearance'])
    await menu.read('items').should.eql(['Status Bar', 'Activity Bar', 'Panel'])
    await menu.read('isChecked', 'Status Bar').should.be.true()
    await menu.read('isChecked', 'Activity Bar').should.be.false()
    await menu.read('isDisabled', 'Activity Bar').should.be.true()
    await menu.read('isChecked', 'Panel').should.be.false()
    assert.dom('svg', menu.item('Status Bar')).exists('a check mark')
    assert.dom('svg', menu.item('Panel')).doesNotExist()
    await a11yAudit()

    await menu.select('Panel')
    await menu.open()
    await menu.read('isChecked', 'Panel').should.be.true()
    await menu.select('Status Bar')
    await menu.open()
    await menu.read('isChecked', 'Status Bar').should.be.false()
    await a11yAudit()
  })
})
