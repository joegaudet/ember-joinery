import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { PolarChartHarness } from '@ember-joinery/chart/test-support'
import ChartRadialShape from 'docs-app/examples/chart-radial-shape'

module('Example | chart-radial-shape', function (hooks) {
  setupRenderingTest(hooks)

  test('a bar over two rings, its value in the middle', async function (assert) {
    await render(<template><ChartRadialShape /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radial Chart - Shape')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(PolarChartHarness)
    const grid = chart.polarGrid!
    await the(grid.radii).should.eql([86, 74])
    assert.dom(grid.rings[0]).hasClass('first:fill-muted').hasAttribute('stroke', 'none')
    await chart.read('radialBars', 'visitors').should.have.length(1)
    await chart.textOf('radiusAxis').should.equal('1,260Visitors')
    await a11yAudit()
  })
})
