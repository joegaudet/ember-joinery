import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, the } from '@ember-joinery/test-support'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import ChartPieLabel from 'docs-app/examples/chart-pie-label'

module('Example | chart-pie-label', function (hooks) {
  setupRenderingTest(hooks)

  test("each sector's value outside it, with a line to it", async function (assert) {
    await render(<template><ChartPieLabel /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Pie Chart - Label')
    await card.read('description').should.equal('January - June 2024')
    const chart = card.find(ChartHarness)
    await chart.read('labels', 'visitors').should.eql(['275', '200', '187', '173', '90'])
    const lines = chart.labelLines('visitors')
    await the(lines).should.have.length(5)
    assert.dom(lines[0]).hasAttribute('stroke', 'var(--color-chrome)')
    const [label] = chart.surface.querySelectorAll('.recharts-pie-label-text')
    // the container's class turns the labels the foreground colour
    await the(getComputedStyle(label!).fill).should.equal(await card.styleOf('element', 'color'))

    await chart.hover(2)
    await chart.tooltip!.read('names').should.eql(['Firefox'])
    await a11yAudit()
  })
})
