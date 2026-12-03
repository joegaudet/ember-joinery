import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ContextMenuHarness, typeKeys } from '@ember-joinery/test-support'
import ContextMenuGroups from 'docs-app/examples/context-menu-groups'

/** The context menu, with the groups in its content. */
class GroupedMenu extends ContextMenuHarness {
  get groups(): Element[] {
    return Array.from(this.content?.querySelectorAll('[role=group]') ?? [])
  }
}

module('Example | context-menu-groups', function (hooks) {
  setupRenderingTest(hooks)

  test('File and Edit groups with their labels, set apart by separators', async function () {
    await render(<template><ContextMenuGroups /></template>)
    const menu = new GroupedMenu()
    await menu.open()
    await menu.read('labels').should.eql(['File', 'Edit'])
    await menu
      .read('items')
      .should.eql([
        'New File',
        'Open File',
        'Save',
        'Undo',
        'Redo',
        'Cut',
        'Copy',
        'Paste',
        'Delete',
      ])
    await menu.read('separators').should.equal(3)
    await menu.read('groups').should.have.length(4)
    await menu.read('shortcut', 'Delete').should.equal('⌫')
    await menu.read('variant', 'Delete').should.equal('destructive')
    await a11yAudit()
    await typeKeys('p')
    await menu.read('highlighted').should.equal('Paste')
    await a11yAudit()
  })
})
