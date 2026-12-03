import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SelectHarness } from '@ember-joinery/test-support'
import SelectGroups from 'docs-app/examples/select-groups'

/** The select, with the separators in its content. */
class GroupedSelect extends SelectHarness {
  get separators(): Element[] {
    return Array.from(this.content?.querySelectorAll('[data-slot="select-separator"]') ?? [])
  }
}

module('Example | select-groups', function (hooks) {
  setupRenderingTest(hooks)

  test('fruits and vegetables, each a labelled group, a separator between', async function () {
    await render(<template><SelectGroups /></template>)
    const select = new GroupedSelect()
    await select.openWithKeyboard()
    await select.read('groups').should.eql(['Fruits', 'Vegetables'])
    await select.read('optionsIn', 'Fruits').should.eql(['apple', 'banana', 'blueberry'])
    await select.read('optionsIn', 'Vegetables').should.eql(['carrot', 'broccoli', 'spinach'])
    await select.read('separators').should.have.length(1)
    await select.pressKey('End')
    // End goes past the separator to the last option
    await select.isFocusedAt(select.option('spinach')).should.be.true()
    await select.pressKey('Enter')
    await select.read('valueText').should.equal('Spinach')
    await a11yAudit()
  })
})
