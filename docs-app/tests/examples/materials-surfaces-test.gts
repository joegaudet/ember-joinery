import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import MaterialsSurfaces from 'docs-app/examples/materials-surfaces'

/** The surfaces of the example, in order. */
const materials = () => [...getRootElement().querySelectorAll<HTMLElement>('.jn-material')]

module('Example | materials-surfaces', function (hooks) {
  setupRenderingTest(hooks)

  test('each surface is a material of its own colour', async function () {
    await render(<template><MaterialsSurfaces /></template>)
    const surfaces = materials()
    await the(surfaces.map(surface => surface.dataset['material'])).should.eql([
      'bar',
      'sidebar',
      'sheet',
      'popover',
      'hud',
    ])
    for (const surface of surfaces) {
      // `${surface.dataset['material']} is glass`
      await the(
        getComputedStyle(surface, '::before').backdropFilter.includes('blur'),
      ).should.be.true()
    }
    const root = getComputedStyle(surfaces[0]!.parentElement!)
    const colour = (surface: HTMLElement) =>
      getComputedStyle(surface).getPropertyValue('--jn-material-color').trim()
    await the(colour(surfaces[1]!)).should.equal(root.getPropertyValue('--sidebar').trim())
    await the(colour(surfaces[3]!)).should.equal(root.getPropertyValue('--popover').trim())
    await a11yAudit()
  })
})
