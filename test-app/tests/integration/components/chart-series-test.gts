import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { modifier } from 'ember-modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TrendingUp } from 'lucide'
import {
  ChartContainer,
  ChartLegendContent,
  ChartTooltipContent,
  type ChartConfig,
} from '@ember-joinery/chart'
import { ChartHarness } from '@ember-joinery/chart/test-support'

// The data of shadcn's bar and pie chart examples.
const chartData = [
  { month: 'January', desktop: 186, mobile: 80 },
  { month: 'February', desktop: 305, mobile: 200 },
  { month: 'March', desktop: 237, mobile: 120 },
]

const browsers = [
  { browser: 'chrome', visitors: 275, fill: 'var(--color-chrome)' },
  { browser: 'safari', visitors: 200, fill: 'var(--color-safari)' },
]

const red = { light: '#ff0000', dark: '#0000ff' }
const green = { light: '#00ff00', dark: '#ffff00' }

/** The value of `--color-<key>` where the element is, when the render puts it in the page. */
function probe(colors: string[], key: string) {
  return modifier((element: Element) => {
    colors.push(getComputedStyle(element).getPropertyValue(`--color-${key}`).trim())
  })
}

module('Integration | components | chart series', function (hooks) {
  setupRenderingTest(hooks)

  test('chart.Series gives the config: the colours in the first render, the labels in the tooltip and the legend', async function (assert) {
    const colors: string[] = []
    const record = probe(colors, 'desktop')
    await render(
      <template>
        <ChartContainer style="width: 400px" as |chart|>
          <chart.Series @key="desktop" @label="Desktop" @color="#2563eb" />
          <chart.Series @key="mobile" @label="Mobile" @color="#60a5fa" />
          <chart.BarChart @data={{chartData}} as |c|>
            <c.ChartTooltip @content={{component ChartTooltipContent}} />
            <c.ChartLegend @content={{component ChartLegendContent}} />
            <c.Bar @dataKey="desktop" @fill="var(--color-desktop)" />
            <c.Bar @dataKey="mobile" @fill="var(--color-mobile)" />
          </chart.BarChart>
          <span {{record}}></span>
        </ChartContainer>
      </template>,
    )
    const chart = new ChartHarness()
    assert.deepEqual(colors, ['#2563eb'], 'the colour is there when the first render ends')
    assert.strictEqual(chart.color('desktop'), '#2563eb')
    assert.strictEqual(chart.color('mobile'), '#60a5fa')
    assert.deepEqual(chart.legend?.labels, ['Desktop', 'Mobile'])
    await chart.hover(1)
    assert.deepEqual(chart.tooltip?.names, ['Desktop', 'Mobile'])
    await chart.unhover()
    await a11yAudit()
  })

  test('chart.Series renders no DOM, and the colour style follows the block', async function (assert) {
    await render(
      <template>
        <ChartContainer @name="series" style="width: 300px" as |chart|>
          <chart.Series @key="desktop" @label="Desktop" @color="#2563eb" />
          <chart.BarChart @data={{chartData}} as |c|>
            <c.Bar @dataKey="desktop" @fill="var(--color-desktop)" />
          </chart.BarChart>
        </ChartContainer>
      </template>,
    )
    const chart = new ChartHarness('series')
    const elements = [...chart.element.children]
    assert.deepEqual(
      elements.map(element => element.tagName),
      ['DIV', 'STYLE'],
      "recharts' wrapper, then the colour style",
    )
    await a11yAudit()
  })

  test('a declaration replaces the @config entry of its key', async function (assert) {
    const config = {
      desktop: { label: 'Desktop', color: '#ff0000', icon: TrendingUp },
      mobile: { label: 'Mobile', color: '#00ff00' },
    } satisfies ChartConfig
    await render(
      <template>
        <ChartContainer @config={{config}} style="width: 400px" as |chart|>
          <chart.Series @key="desktop" @label="Computer" @color="#0000ff" />
          <chart.BarChart @data={{chartData}} as |c|>
            <c.ChartLegend @content={{component ChartLegendContent}} />
            <c.Bar @dataKey="desktop" @fill="var(--color-desktop)" />
            <c.Bar @dataKey="mobile" @fill="var(--color-mobile)" />
          </chart.BarChart>
        </ChartContainer>
      </template>,
    )
    const chart = new ChartHarness()
    assert.strictEqual(chart.color('desktop'), '#0000ff', 'the colour of the declaration')
    assert.strictEqual(chart.color('mobile'), '#00ff00', 'the colour of @config')
    const legend = chart.legend!
    assert.deepEqual(legend.labels, ['Computer', 'Mobile'])
    assert.notStrictEqual(
      legend.items[0]!.swatch,
      null,
      'the whole entry is replaced: the icon of @config is gone',
    )
    await a11yAudit()
  })

  test('a declaration with an @icon puts the icon in place of the legend swatch', async function (assert) {
    await render(
      <template>
        <ChartContainer style="width: 400px" as |chart|>
          <chart.Series
            @key="desktop"
            @label="Desktop"
            @color="var(--chart-1)"
            @icon={{TrendingUp}}
          />
          <chart.BarChart @data={{chartData}} as |c|>
            <c.ChartLegend @content={{component ChartLegendContent}} />
            <c.Bar @dataKey="desktop" @fill="var(--color-desktop)" />
          </chart.BarChart>
        </ChartContainer>
      </template>,
    )
    const legend = new ChartHarness().legend!
    assert.strictEqual(legend.items[0]!.swatch, null, 'an icon in place of the swatch')
    assert.dom(legend.element.querySelector('svg')).exists()
    await a11yAudit()
  })

  test('a declaration that the block adds, changes or removes later changes the config', async function (assert) {
    class State {
      @tracked showMobile = false
      @tracked desktopLabel = 'Desktop'
      @tracked desktopColor = '#ff0000'
    }
    const state = new State()
    await render(
      <template>
        <ChartContainer style="width: 400px" as |chart|>
          <chart.Series
            @key="desktop"
            @label={{state.desktopLabel}}
            @color={{state.desktopColor}}
          />
          {{#if state.showMobile}}
            <chart.Series @key="mobile" @label="Mobile" @color="#00ff00" />
          {{/if}}
          <chart.BarChart @data={{chartData}} as |c|>
            <c.ChartLegend @content={{component ChartLegendContent}} />
            <c.Bar @dataKey="desktop" @fill="var(--color-desktop)" />
            <c.Bar @dataKey="mobile" @fill="var(--color-mobile)" />
          </chart.BarChart>
        </ChartContainer>
      </template>,
    )
    const chart = new ChartHarness()
    assert.deepEqual(chart.legend?.labels, ['Desktop', ''], 'no config entry for mobile: no label')
    assert.strictEqual(chart.color('mobile'), '')

    state.showMobile = true
    await rerender()
    assert.deepEqual(chart.legend?.labels, ['Desktop', 'Mobile'])
    assert.strictEqual(chart.color('mobile'), '#00ff00')

    state.desktopLabel = 'Computer'
    state.desktopColor = '#0000ff'
    await rerender()
    assert.deepEqual(chart.legend?.labels, ['Computer', 'Mobile'])
    assert.strictEqual(chart.color('desktop'), '#0000ff')

    state.showMobile = false
    await rerender()
    assert.deepEqual(chart.legend?.labels, ['Computer', ''])
    assert.strictEqual(chart.color('mobile'), '')
    await a11yAudit()
  })

  test('pie categories with @theme colours take the dark colour in the dark theme', async function (assert) {
    class Theme {
      @tracked dark = false
    }
    const theme = new Theme()
    await render(
      <template>
        <div class={{if theme.dark "dark"}}>
          <ChartContainer style="width: 250px; height: 250px" as |chart|>
            <chart.Series @key="visitors" @label="Visitors" />
            <chart.Series @key="chrome" @label="Chrome" @theme={{red}} />
            <chart.Series @key="safari" @label="Safari" @theme={{green}} />
            <chart.PieChart as |c|>
              <c.Pie @data={{browsers}} @dataKey="visitors" @nameKey="browser" />
              <c.ChartLegend @content={{component ChartLegendContent nameKey="browser"}} />
            </chart.PieChart>
          </ChartContainer>
        </div>
      </template>,
    )
    const chart = new ChartHarness()
    const fills = () => chart.sectors('visitors').map(sector => getComputedStyle(sector).fill)
    const swatches = () =>
      chart.legend!.items.map(item => getComputedStyle(item.swatch!).backgroundColor)
    assert.deepEqual(chart.legend!.labels, ['Chrome', 'Safari'], 'the labels of the categories')
    assert.deepEqual(fills(), ['rgb(255, 0, 0)', 'rgb(0, 255, 0)'], 'the light colours')
    assert.deepEqual(swatches(), ['rgb(255, 0, 0)', 'rgb(0, 255, 0)'])

    theme.dark = true
    await rerender()
    assert.deepEqual(fills(), ['rgb(0, 0, 255)', 'rgb(255, 255, 0)'], 'the dark colours')
    assert.deepEqual(swatches(), ['rgb(0, 0, 255)', 'rgb(255, 255, 0)'])

    theme.dark = false
    await rerender()
    await a11yAudit()
  })

  test('a chart with @config and no declaration renders as before', async function (assert) {
    const config = {
      desktop: { label: 'Desktop', color: '#2563eb' },
    } satisfies ChartConfig
    await render(
      <template>
        <ChartContainer @config={{config}} style="width: 300px" as |chart|>
          <chart.BarChart @data={{chartData}} as |c|>
            <c.ChartLegend @content={{component ChartLegendContent}} />
            <c.Bar @dataKey="desktop" @fill="var(--color-desktop)" />
          </chart.BarChart>
        </ChartContainer>
      </template>,
    )
    const chart = new ChartHarness()
    assert.strictEqual(chart.color('desktop'), '#2563eb')
    assert.deepEqual(chart.legend?.labels, ['Desktop'])
    await a11yAudit()
  })
})
