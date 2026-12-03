import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DropdownMenuHarness } from '@ember-joinery/test-support'
import DropdownMenuCheckboxes from 'docs-app/examples/dropdown-menu-checkboxes'

/** The menu, with the check mark of each item. */
class CheckboxMenu extends DropdownMenuHarness {
  checkMark(item: string): SVGElement | null {
    return this.item(item).querySelector('svg')
  }
}

module('Example | dropdown-menu-checkboxes', function (hooks) {
  setupRenderingTest(hooks)

  test('checkbox items toggle, but the disabled one', async function () {
    await render(<template><DropdownMenuCheckboxes /></template>)
    const menu = new CheckboxMenu()
    await menu.open()
    await menu.read('labels').should.eql(['Appearance'])
    await menu.read('items').should.eql(['Status Bar', 'Activity Bar', 'Panel'])
    await menu.read('isChecked', 'Status Bar').should.be.true()
    await menu.read('isChecked', 'Activity Bar').should.be.false()
    await menu.read('isDisabled', 'Activity Bar').should.be.true()
    await menu.read('isChecked', 'Panel').should.be.false()
    // a check mark
    await menu.locate(menu.checkMark('Status Bar')).should.not.be.absent()
    await menu.locate(menu.checkMark('Panel')).should.be.absent()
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
