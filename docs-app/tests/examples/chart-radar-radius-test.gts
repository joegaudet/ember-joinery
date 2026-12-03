import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { PolarChartHarness } from '@ember-joinery/chart/test-support'
import ChartRadarRadius from 'docs-app/examples/chart-radar-radius'

module('Example | chart-radar-radius', function (hooks) {
  setupRenderingTest(hooks)

  test('a radius axis with its values', async function (assert) {
    await render(<template><ChartRadarRadius /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radar Chart - Radius Axis')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(PolarChartHarness)
    await chart.read('radiusTicks').should.eql(['0', '80', '160', '240', '320'])
    // no angle axis
    await chart.read('angleTicks').should.eql([])
    const [first] = Array.from(chart.radiusAxis!.querySelectorAll('text'))
    assert
      .dom(first)
      .hasAttribute('fill', 'var(--foreground)')
      .hasAttribute('text-anchor', 'middle')
    await chart.hover(1)
    await the(chart.tooltip?.entryValues).should.eql(['305', '200'])
    await a11yAudit()
  })
})
