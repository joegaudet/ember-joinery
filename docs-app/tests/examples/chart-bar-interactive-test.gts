import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartBarInteractive from 'docs-app/examples/chart-bar-interactive'

/** The card, with the two buttons in its header that choose the chart. */
class InteractiveCard extends CardHarness {
  get desktop(): HTMLButtonElement {
    return this.header.querySelectorAll('button')[0]!
  }

  get mobile(): HTMLButtonElement {
    return this.header.querySelectorAll('button')[1]!
  }

  async showMobile(): Promise<void> {
    await click(this.mobile)
  }
}

module('Example | chart-bar-interactive', function (hooks) {
  setupRenderingTest(hooks)

  test('the buttons switch the bars between desktop and mobile', async function () {
    await render(<template><ChartBarInteractive /></template>)
    const card = new InteractiveCard()
    await card.read('title').should.equal('Bar Chart - Interactive')
    const chart = card.find(ChartHarness)
    await card.textOf('desktop').should.equal('Desktop 24,828')
    await card.textOf('mobile').should.equal('Mobile 25,010')
    await card.attributeOf('desktop', 'data-active').should.equal('true')
    await the(chart.series[0]!.key).should.equal('desktop')
    await chart.read('bars', 'desktop').should.have.length(91)

    await card.showMobile()
    await card.attributeOf('mobile', 'data-active').should.equal('true')
    await card.attributeOf('desktop', 'data-active').should.equal('false')
    // the chart shows mobile
    await the(chart.series[0]!.key).should.equal('mobile')
    await the(chart.series[0]!.fill).should.equal('var(--color-mobile)')
    // minTickGap={{32}} drops the ticks that would crowd
    await the(chart.xTicks.length < 91).should.be.true()

    await chart.hover(0)
    // nameKey="views"
    await chart.tooltip!.read('names').should.eql(['Page Views'])
    // labelFormatter adds the year
    await the(chart.tooltip!.label!.endsWith('2024')).should.be.true()
    await a11yAudit()
  })
})
