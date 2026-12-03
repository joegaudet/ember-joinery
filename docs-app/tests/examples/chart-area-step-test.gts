import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness, ChartTooltipHarness } from '@ember-joinery/chart/test-support'
import ChartAreaStep from 'docs-app/examples/chart-area-step'

/** The chart's tooltip, with the icons it shows in place of the indicators. */
class IconTooltip extends ChartTooltipHarness {
  get icon(): SVGSVGElement | null {
    return this.element.querySelector('svg')
  }

  get icons(): SVGSVGElement[] {
    return Array.from(this.element.querySelectorAll('svg'))
  }
}

module('Example | chart-area-step', function (hooks) {
  setupRenderingTest(hooks)

  test('steps between the points, and the config icon in the tooltip', async function () {
    await render(<template><ChartAreaStep /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Area Chart - Step')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(ChartHarness)
    const area = chart.seriesFor('desktop')
    // type="step": no curves
    await the(area.path!.includes('C')).should.be.false()
    const [first, second] = area.points
    // one step per month
    await the(first && second && first.y !== second.y).should.be.true()
    await chart.hover(0)
    const [item] = chart.tooltip!.items
    // the config's icon in place of the indicator
    await the(item!.indicator).should.be.null()
    await chart.find(IconTooltip).locate('icon').should.not.be.absent()
    await a11yAudit()
  })
})
