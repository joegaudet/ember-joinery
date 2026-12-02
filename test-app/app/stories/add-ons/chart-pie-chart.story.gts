import { ChartContainer, ChartLegendContent, ChartTooltipContent } from '@ember-joinery/chart'
import { createStoryProps } from '@jig-ts/ember'
import { browserConfig, browsers } from './chart-data.ts'

export const story = {
  name: 'Joinery Add-ons/Chart/Pie Chart',
  props: createStoryProps({
    innerRadius: { type: 'number', label: 'Inner radius', defaultValue: 60, min: 0, max: 100 },
    paddingAngle: { type: 'number', label: 'Padding angle', defaultValue: 0, min: 0, max: 10 },
    cornerRadius: { type: 'number', label: 'Corner radius', defaultValue: 0, min: 0, max: 12 },
    labels: { type: 'boolean', label: 'Labels', defaultValue: false },
    legend: { type: 'boolean', label: 'Legend', defaultValue: true },
  }),
}

export const template = <template>
  <ChartContainer
    @config={{browserConfig}}
    style="height: 320px; aspect-ratio: 1; margin: 0 auto;"
    as |chart|
  >
    <chart.PieChart @title="Visitors by browser" as |c|>
      <c.ChartTooltip @cursor={{false}} @content={{component ChartTooltipContent hideLabel=true}} />
      <c.Pie
        @data={{browsers}}
        @dataKey="visitors"
        @nameKey="browser"
        @innerRadius={{story.props.innerRadius}}
        @paddingAngle={{story.props.paddingAngle}}
        @cornerRadius={{story.props.cornerRadius}}
        @label={{story.props.labels}}
      />
      {{#if story.props.legend}}
        <c.ChartLegend @content={{component ChartLegendContent nameKey="browser"}} />
      {{/if}}
    </chart.PieChart>
  </ChartContainer>
</template>
