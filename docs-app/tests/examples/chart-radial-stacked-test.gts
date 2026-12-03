import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { PolarChartHarness } from '@ember-joinery/chart/test-support'
import ChartRadialStacked from 'docs-app/examples/chart-radial-stacked'

module('Example | chart-radial-stacked', function (hooks) {
  setupRenderingTest(hooks)

  test('mobile and desktop stacked, the total in the middle', async function (assert) {
    await render(<template><ChartRadialStacked /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radial Chart - Stacked')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(PolarChartHarness)
    assert.dom(chart.radialBars('mobile')[0]).hasAttribute('fill', 'var(--color-mobile)')
    assert.dom(chart.radialBars('desktop')[0]).hasAttribute('fill', 'var(--color-desktop)')
    await chart.seriesFor('desktop').classesOf().should.include('stroke-transparent')
    await chart.textOf('radiusAxis').should.equal('1,830Visitors')
    await chart.hover(0)
    await the(chart.tooltip?.names).should.eql(['Desktop', 'Mobile'])
    await the(chart.tooltip?.entryValues).should.eql(['1,260', '570'])
    await a11yAudit()
  })
})
