import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, DropdownMenuHarness } from '@ember-joinery/test-support'
import DropdownMenuDestructive from 'docs-app/examples/dropdown-menu-destructive'

/** The menu, with the colours of the theme's tokens. */
class Menu extends DropdownMenuHarness {
  /** The colour a token resolves to, as computed styles report colours. */
  token(name: string): string {
    const probe = document.createElement('div')
    probe.style.setProperty('color', `var(${name})`)
    document.querySelector('[data-style]')!.append(probe)
    const color = getComputedStyle(probe).color
    probe.remove()
    return color
  }
}

module('Example | dropdown-menu-destructive', function (hooks) {
  setupRenderingTest(hooks)

  test('Delete is set apart, in the destructive colour', async function () {
    await render(<template><DropdownMenuDestructive /></template>)
    const menu = new Menu()
    await new ButtonHarness().read('label').should.equal('Actions')
    await menu.open()
    await menu.read('items').should.eql(['Edit', 'Share', 'Delete'])
    await menu.read('separators').should.equal(1)
    await menu.read('variant', 'Delete').should.equal('destructive')
    const destructive = await menu.read('token', '--destructive')
    await menu.styleOf(menu.item('Delete'), 'color').should.equal(destructive)
    await menu.read('variant', 'Edit').should.equal('default')
    await a11yAudit()
  })
})
