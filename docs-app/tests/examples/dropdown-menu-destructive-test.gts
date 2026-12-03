import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, DropdownMenuHarness, the } from '@ember-joinery/test-support'
import DropdownMenuDestructive from 'docs-app/examples/dropdown-menu-destructive'

/** The colour a token resolves to, as computed styles report colours. */
function token(name: string): string {
  const probe = document.createElement('div')
  probe.style.setProperty('color', `var(${name})`)
  document.querySelector('[data-style]')!.append(probe)
  const color = getComputedStyle(probe).color
  probe.remove()
  return color
}

module('Example | dropdown-menu-destructive', function (hooks) {
  setupRenderingTest(hooks)

  test('Delete is set apart, in the destructive colour', async function () {
    await render(<template><DropdownMenuDestructive /></template>)
    const menu = new DropdownMenuHarness()
    await new ButtonHarness().read('label').should.equal('Actions')
    await menu.open()
    await menu.read('items').should.eql(['Edit', 'Share', 'Delete'])
    await menu.read('separators').should.equal(1)
    await menu.read('variant', 'Delete').should.equal('destructive')
    await the(getComputedStyle(menu.item('Delete')).color).should.equal(token('--destructive'))
    await menu.read('variant', 'Edit').should.equal('default')
    await a11yAudit()
  })
})
