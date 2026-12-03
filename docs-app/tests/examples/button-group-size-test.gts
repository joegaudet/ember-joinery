import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonGroupHarness, the } from '@ember-joinery/test-support'
import ButtonGroupSize from 'docs-app/examples/button-group-size'

module('Example | button-group-size', function (hooks) {
  setupRenderingTest(hooks)

  test('three groups, sized by their buttons', async function () {
    await render(<template><ButtonGroupSize /></template>)
    const groups = ButtonGroupHarness.findAll()
    await the(groups).should.have.length(3)
    await the(groups.map(group => group.buttons.map(button => button.size))).should.eql([
      ['sm', 'sm', 'sm', 'icon-sm'],
      ['default', 'default', 'default', 'icon'],
      ['lg', 'lg', 'lg', 'icon-lg'],
    ])
    await the(groups.map(group => getComputedStyle(group.element).height)).should.eql([
      '28px',
      '32px',
      '36px',
    ])
    await the(groups.map(group => group.buttons.at(-1)!.label)).should.eql(['Add', 'Add', 'Add'])
    await a11yAudit()
  })
})
