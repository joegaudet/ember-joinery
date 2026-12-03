import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CollapsibleHarness, SidebarHarness, the } from '@ember-joinery/test-support'
import SidebarGroupCollapsible from 'docs-app/examples/sidebar-group-collapsible'

module('Example | sidebar-group-collapsible', function (hooks) {
  setupRenderingTest(hooks)

  test("the group's label opens and closes it", async function (assert) {
    await render(<template><SidebarGroupCollapsible /></template>)
    const sidebar = new SidebarHarness()
    const help = sidebar.find(CollapsibleHarness)
    assert.dom(help.trigger).hasTagName('button').hasClass('jn-sidebar-group-label')
    // As upstream's asChild merges them, the CollapsibleTrigger's data-slot wins the label's.
    await help.attributeOf('trigger', 'data-slot').should.equal('collapsible-trigger')
    await help.attributeOf('trigger', 'data-sidebar').should.equal('group-label')
    await help.read('label').should.equal('Help')
    // open to start with
    await help.read('isOpen').should.be.true()
    await sidebar.read('menuButtonLabels').should.eql(['Support', 'Feedback'])
    const chevron = help.trigger.querySelector('svg')!
    // the chevron points up
    await the(getComputedStyle(chevron).rotate).should.equal('180deg')

    await help.toggle()
    await help.read('isOpen').should.be.false()
    // its menu is hidden
    await sidebar.read('menuButtonLabels').should.eql([])
    await a11yAudit()
  })
})
