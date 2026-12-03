import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SwitchHarness, the } from '@ember-joinery/test-support'
import MaterialsDemo from 'docs-app/examples/materials-demo'

/** The material elements of the example, in order. */
const materials = () => [...getRootElement().querySelectorAll<HTMLElement>('.jn-material')]
const blur = (element: HTMLElement) => getComputedStyle(element, '::before').backdropFilter

module('Example | materials-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('the four thicknesses are glass until the switch turns it off', async function () {
    await render(<template><MaterialsDemo /></template>)
    const glass = new SwitchHarness()
    await glass.read('isChecked').should.be.true()
    await the(materials().map(material => material.dataset['material'])).should.eql([
      'ultrathin',
      'thin',
      'regular',
      'thick',
    ])
    // thicker blurs more
    await the(materials().map(material => /blur\((\d+)px\)/.exec(blur(material))?.[1])).should.eql([
      '12',
      '20',
      '30',
      '40',
    ])
    await glass.toggle()
    // opaque: no blur layer
    await the(
      materials().map(material => getComputedStyle(material, '::before').content),
    ).should.eql(['none', 'none', 'none', 'none'])
    await a11yAudit()
  })
})
