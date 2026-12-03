import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DropdownMenuHarness, pressKey, the } from '@ember-joinery/test-support'
import DropdownMenuCheckboxesIcons from 'docs-app/examples/dropdown-menu-checkboxes-icons'

module('Example | dropdown-menu-checkboxes-icons', function (hooks) {
  setupRenderingTest(hooks)

  test('notification preferences, each with an icon and a check while on', async function (assert) {
    await render(<template><DropdownMenuCheckboxesIcons /></template>)
    const menu = new DropdownMenuHarness()
    await menu.openWithKeyboard()
    await menu.read('label').should.equal('Notifications')
    await menu.read('labels').should.eql(['Notification Preferences'])
    await menu
      .read('items')
      .should.eql(['Email notifications', 'SMS notifications', 'Push notifications'])
    await the(menu.items.map(item => menu.isChecked(item))).should.eql([true, false, true])
    assert.dom('svg', menu.item('SMS notifications')).exists({ count: 1 }, 'its icon, no check')
    assert.dom('svg', menu.item('Email notifications')).exists({ count: 2 }, 'its icon and a check')
    await a11yAudit()

    await pressKey('ArrowDown')
    await pressKey('Enter')
    await menu.open()
    // Enter toggled it
    await menu.read('isChecked', 'SMS notifications').should.be.true()
    await a11yAudit()
  })
})
