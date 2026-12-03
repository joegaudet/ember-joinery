import { module, test } from 'qunit'
import { Harness, the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import MaterialsSurfaces from 'docs-app/examples/materials-surfaces'

/** The rendered example as a whole, with its surfaces. */
class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The surfaces of the example, in order. */
  get surfaces(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('.jn-material')]
  }

  /** The material of each surface, in order. */
  get materials(): (string | undefined)[] {
    return this.surfaces.map(surface => surface.dataset['material'])
  }

  /** The element that holds the surfaces. */
  get surfaceRoot(): HTMLElement {
    return this.surfaces[0]!.parentElement!
  }
}

module('Example | materials-surfaces', function (hooks) {
  setupRenderingTest(hooks)

  test('each surface is a material of its own colour', async function () {
    await render(<template><MaterialsSurfaces /></template>)
    const example = new Example()
    const surfaces = example.surfaces
    await example.read('materials').should.eql(['bar', 'sidebar', 'sheet', 'popover', 'hud'])
    for (const surface of surfaces) {
      // each surface is glass
      await example.styleOf(surface, 'backdrop-filter', '::before').should.include('blur')
    }
    const colour = async (surface: HTMLElement) =>
      (await example.styleOf(surface, '--jn-material-color')).trim()
    const token = async (name: string) => (await example.styleOf('surfaceRoot', name)).trim()
    await the(await colour(surfaces[1]!)).should.equal(await token('--sidebar'))
    await the(await colour(surfaces[3]!)).should.equal(await token('--popover'))
    await a11yAudit()
  })
})
