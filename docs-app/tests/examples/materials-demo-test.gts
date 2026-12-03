import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SwitchHarness } from '@ember-joinery/test-support'
import MaterialsDemo from 'docs-app/examples/materials-demo'

/** The material elements of the example, in order. */
const materials = () => [...getRootElement().querySelectorAll<HTMLElement>('.jn-material')]
const blur = (element: HTMLElement) => getComputedStyle(element, '::before').backdropFilter

module('Example | materials-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('the four thicknesses are glass until the switch turns it off', async function (assert) {
    await render(<template><MaterialsDemo /></template>)
    const glass = new SwitchHarness()
    assert.true(glass.isChecked)
    assert.deepEqual(
      materials().map(material => material.dataset['material']),
      ['ultrathin', 'thin', 'regular', 'thick'],
    )
    assert.deepEqual(
      materials().map(material => /blur\((\d+)px\)/.exec(blur(material))?.[1]),
      ['12', '20', '30', '40'],
      'thicker blurs more',
    )
    await glass.toggle()
    assert.deepEqual(
      materials().map(material => getComputedStyle(material, '::before').content),
      ['none', 'none', 'none', 'none'],
      'opaque: no blur layer',
    )
    await a11yAudit()
  })
})
