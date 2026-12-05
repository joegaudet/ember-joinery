import { module, test } from 'qunit'
import { exampleNames, loadExample } from 'docs-app/examples/index'

/**
 * The template form is the default in the guide (docs/prd/2026-12-04-template-configuration):
 * every example that can declare its configuration in the template does. The upstream shape
 * stays in one place for each component, so a reader who ports from shadcn finds it.
 */
async function examplesWhere(match: (source: string) => boolean): Promise<string[]> {
  const found: string[] = []
  for (const name of exampleNames()) {
    const example = (await loadExample(name))!
    const sources = [example.source, ...example.files.map(file => file.source)]
    if (sources.some(match)) found.push(name)
  }
  return found
}

module('Unit | the template form is the default', function () {
  test('the charts declare their series: one example keeps the config object', async function (assert) {
    const withConfig = await examplesWhere(source => /<ChartContainer\b[^>]*@config=/.test(source))
    assert.deepEqual(
      withConfig,
      ['chart-pie-interactive'],
      'only the example whose ChartStyle outside the chart needs the config object',
    )
    const withoutSeries = await examplesWhere(
      source => source.includes('<ChartContainer') && !/\.Series\s+@key=/.test(source),
    )
    assert.deepEqual(withoutSeries, withConfig, 'every other chart declares chart.Series')
  })
})
