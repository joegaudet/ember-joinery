import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BreadcrumbHarness, DropdownMenuHarness, child, the } from '@ember-joinery/test-support'
import BreadcrumbDropdown from 'docs-app/examples/breadcrumb-dropdown'

class ComponentsBreadcrumb extends BreadcrumbHarness {
  @child(DropdownMenuHarness) declare components: DropdownMenuHarness
}

module('Example | breadcrumb-dropdown', function (hooks) {
  setupRenderingTest(hooks)

  test('a crumb that opens a menu, between dot separators', async function (assert) {
    await render(<template><BreadcrumbDropdown /></template>)
    const breadcrumb = new ComponentsBreadcrumb()
    await breadcrumb.read('links').should.eql(['Home'])
    await breadcrumb.read('current').should.equal('Breadcrumb')
    const trigger = breadcrumb.components.trigger
    assert.dom(trigger).hasTagName('button').hasText('Components')
    // size-3.5
    await the(getComputedStyle(trigger.querySelector('svg')!).width).should.equal('14px')
    await a11yAudit()

    await breadcrumb.components.openWithKeyboard()
    await breadcrumb.components.read('items').should.eql(['Documentation', 'Themes', 'GitHub'])
    await breadcrumb.components.read('highlighted').should.equal('Documentation')
    await a11yAudit()
  })
})
