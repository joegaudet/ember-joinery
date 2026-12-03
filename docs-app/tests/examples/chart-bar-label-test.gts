import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartBarLabel from 'docs-app/examples/chart-bar-label'

module('Example | chart-bar-label', function (hooks) {
  setupRenderingTest(hooks)

  test("each bar's value above it", async function (assert) {
    await render(<template><ChartBarLabel /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Bar Chart - Label')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    await chart.read('labels', 'desktop').should.eql(['186', '305', '237', '73', '209', '214'])
    const [label] = chart.surface.querySelectorAll('.recharts-label-list text')
    assert.dom(label).hasClass('fill-foreground').hasAttribute('font-size', '12')
    const [bar] = chart.bars('desktop')
    // above the bar
    await the(
      label!.getBoundingClientRect().bottom <= bar!.getBoundingClientRect().top,
    ).should.be.true()
    // margin.top makes room for the labels
    await the(chart.plot.y).should.equal(20)
    await a11yAudit()
  })
})
