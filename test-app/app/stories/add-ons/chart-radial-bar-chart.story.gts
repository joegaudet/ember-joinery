import { ChartContainer, ChartTooltipContent } from '@ember-joinery/chart'
import { createStoryProps } from '@jig-ts/ember'
import { browserConfig, browsers } from './chart-data.ts'

export const story = {
  name: 'Joinery Add-ons/Chart/Radial Bar Chart',
  props: createStoryProps({
    innerRadius: { type: 'number', label: 'Inner radius', defaultValue: 30, min: 0, max: 100 },
    outerRadius: { type: 'number', label: 'Outer radius', defaultValue: 110, min: 50, max: 160 },
    startAngle: { type: 'number', label: 'Start angle', defaultValue: 0, min: -360, max: 360 },
    endAngle: { type: 'number', label: 'End angle', defaultValue: 360, min: -360, max: 360 },
    background: { type: 'boolean', label: 'Background', defaultValue: true },
    cornerRadius: { type: 'number', label: 'Corner radius', defaultValue: 0, min: 0, max: 10 },
  }),
}

export const template = <template>
  <ChartContainer
    @config={{browserConfig}}
    style="height: 320px; aspect-ratio: 1; margin: 0 auto;"
    as |chart|
  >
    <chart.RadialBarChart
      @title="Visitors by browser"
      @data={{browsers}}
      @innerRadius={{story.props.innerRadius}}
      @outerRadius={{story.props.outerRadius}}
      @startAngle={{story.props.startAngle}}
      @endAngle={{story.props.endAngle}}
      as |c|
    >
      <c.ChartTooltip
        @cursor={{false}}
        @content={{component ChartTooltipContent hideLabel=true nameKey="browser"}}
      />
      <c.RadialBar
        @dataKey="visitors"
        @background={{story.props.background}}
        @cornerRadius={{story.props.cornerRadius}}
      />
    </chart.RadialBarChart>
  </ChartContainer>
</template>
