import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import MaterialsSurfaces from 'docs-app/examples/materials-surfaces'

/** The surfaces of the example, in order. */
const materials = () => [...getRootElement().querySelectorAll<HTMLElement>('.jn-material')]

module('Example | materials-surfaces', function (hooks) {
  setupRenderingTest(hooks)

  test('each surface is a material of its own colour', async function (assert) {
    await render(<template><MaterialsSurfaces /></template>)
    const surfaces = materials()
    assert.deepEqual(
      surfaces.map(surface => surface.dataset['material']),
      ['bar', 'sidebar', 'sheet', 'popover', 'hud'],
    )
    for (const surface of surfaces) {
      assert.true(
        getComputedStyle(surface, '::before').backdropFilter.includes('blur'),
        `${surface.dataset['material']} is glass`,
      )
    }
    const root = getComputedStyle(surfaces[0]!.parentElement!)
    const colour = (surface: HTMLElement) =>
      getComputedStyle(surface).getPropertyValue('--jn-material-color').trim()
    assert.strictEqual(colour(surfaces[1]!), root.getPropertyValue('--sidebar').trim())
    assert.strictEqual(colour(surfaces[3]!), root.getPropertyValue('--popover').trim())
    await a11yAudit()
  })
})
