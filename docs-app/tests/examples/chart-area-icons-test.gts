import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartAreaIcons from 'docs-app/examples/chart-area-icons'

module('Example | chart-area-icons', function (hooks) {
  setupRenderingTest(hooks)

  test("the legend shows the config's icons", async function () {
    await render(<template><ChartAreaIcons /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Area Chart - Icons')
    await card.read('description').should.equal('Showing total visitors for the last 6 months')
    const chart = card.find(ChartHarness)
    const legend = chart.legend!
    await legend.read('labels').should.eql(['Desktop', 'Mobile'])
    // an icon for each, in place of the swatch
    await the(legend.items.every(item => item.swatch === null)).should.be.true()
    await the(legend.element.querySelectorAll('svg')).should.have.length(2)
    await a11yAudit()
  })
})
