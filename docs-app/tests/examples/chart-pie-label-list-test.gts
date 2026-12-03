import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartPieLabelList from 'docs-app/examples/chart-pie-label-list'

module('Example | chart-pie-label-list', function (hooks) {
  setupRenderingTest(hooks)

  test("each sector named inside it, by its browser's config label", async function (assert) {
    await render(<template><ChartPieLabelList /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Pie Chart - Label List')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    await chart
      .read('labels', 'visitors')
      .should.eql(['Chrome', 'Safari', 'Firefox', 'Edge', 'Other'])
    const [label] = chart.surface.querySelectorAll('.recharts-label-list text')
    assert.dom(label).hasClass('fill-background').hasAttribute('font-size', '12')
    // in the background colour
    await the(getComputedStyle(label!).fill).should.equal(
      await card.styleOf('element', 'background-color'),
    )

    await chart.hover(3)
    await chart.tooltip!.read('names').should.eql(['Visitors'])
    await chart.tooltip!.read('entryValues').should.eql(['173'])
    await a11yAudit()
  })
})
