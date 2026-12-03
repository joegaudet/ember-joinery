import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DocumentHarness, SwitchHarness } from '@ember-joinery/test-support'
import MaterialsDemo from 'docs-app/examples/materials-demo'

/** The example's page: its material elements, in order, and the blur layer of each. */
class MaterialsPage extends DocumentHarness {
  get materials(): HTMLElement[] {
    return [...getRootElement().querySelectorAll<HTMLElement>('.jn-material')]
  }

  /** The `data-material` of each material. */
  get thicknesses(): (string | undefined)[] {
    return this.materials.map(material => material.dataset['material'])
  }

  /** The blur radius, in px, of each material's `::before` layer. */
  get blurs(): (string | undefined)[] {
    return this.materials.map(
      material =>
        /blur\((\d+)px\)/.exec(getComputedStyle(material, '::before').backdropFilter)?.[1],
    )
  }

  /** The `content` of each material's `::before` layer: `none` when there is no layer. */
  get layers(): string[] {
    return this.materials.map(material => getComputedStyle(material, '::before').content)
  }
}

module('Example | materials-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('the four thicknesses are glass until the switch turns it off', async function () {
    await render(<template><MaterialsDemo /></template>)
    const glass = new SwitchHarness()
    const page = new MaterialsPage()
    await glass.read('isChecked').should.be.true()
    await page.read('thicknesses').should.eql(['ultrathin', 'thin', 'regular', 'thick'])
    // thicker blurs more
    await page.read('blurs').should.eql(['12', '20', '30', '40'])
    await glass.toggle()
    // opaque: no blur layer
    await page.read('layers').should.eql(['none', 'none', 'none', 'none'])
    await a11yAudit()
  })
})
