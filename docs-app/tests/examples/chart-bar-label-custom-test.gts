import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartBarLabelCustom from 'docs-app/examples/chart-bar-label-custom'

module('Example | chart-bar-label-custom', function (hooks) {
  setupRenderingTest(hooks)

  test('each month inside its bar and its value past the end', async function (assert) {
    await render(<template><ChartBarLabelCustom /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Bar Chart - Custom Label')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    const [months, values] = chart.labelLists('desktop')
    await the(months).should.eql(['January', 'February', 'March', 'April', 'May', 'June'])
    await the(values).should.eql(['186', '305', '237', '73', '209', '214'])
    // the y-axis is hidden
    await chart.read('yTicks').should.eql([])
    // no horizontal grid lines
    await the(chart.gridLines.horizontal).should.eql([])
    const texts = chart.surface.querySelectorAll('.recharts-label-list text')
    assert.dom(texts[0]).hasClass('fill-(--color-label)').hasAttribute('text-anchor', 'start')
    // the month in the background colour (the config's --color-label)
    await the(getComputedStyle(texts[0]!).fill).should.equal(
      await card.styleOf('element', 'background-color'),
    )

    await chart.hover(0)
    await chart.tooltip!.read('indicator').should.equal('line')
    await chart.tooltip!.read('label').should.equal('January')
    await a11yAudit()
  })
})
