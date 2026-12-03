import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartDemo from 'docs-app/examples/chart-demo'

module('Example | chart-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('the buttons switch the bars between desktop and mobile', async function (assert) {
    await render(<template><ChartDemo /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Bar Chart - Interactive')
    const chart = card.find(ChartHarness)
    const [desktop, mobile] = Array.from(card.header.querySelectorAll('button'))
    await the(desktop!.textContent!.replace(/\s+/g, ' ').trim()).should.equal('Desktop 7,324')
    await the(mobile!.textContent!.replace(/\s+/g, ' ').trim()).should.equal('Mobile 7,250')
    assert.dom(desktop).hasAttribute('data-active', 'true')
    await the(chart.series[0]!.key).should.equal('desktop')

    await click(mobile!)
    assert.dom(mobile).hasAttribute('data-active', 'true')
    assert.dom(desktop).hasAttribute('data-active', 'false')
    // the chart shows mobile
    await the(chart.series[0]!.key).should.equal('mobile')
    await the(chart.series[0]!.fill).should.equal('var(--color-mobile)')
    // minTickGap={{32}} drops the ticks that would crowd
    await the(chart.xTicks.length < 30).should.be.true()

    await chart.hover(0)
    // nameKey="views"
    await chart.tooltip!.read('names').should.eql(['Page Views'])
    // labelFormatter adds the year
    await the(chart.tooltip!.label!.endsWith('2024')).should.be.true()
    await a11yAudit()
  })
})
