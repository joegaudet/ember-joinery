import { Sector } from '@ember-joinery/chart'
import { createStoryProps } from '@jig-ts/ember'

const colors = [
  'var(--chart-1)',
  'var(--chart-2)',
  'var(--chart-3)',
  'var(--chart-4)',
  'var(--chart-5)',
]

export const story = {
  name: 'Joinery Add-ons/Chart/Sector',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    innerRadius: { type: 'number', label: 'Inner radius', defaultValue: 40, min: 0, max: 100 },
    outerRadius: { type: 'number', label: 'Outer radius', defaultValue: 90, min: 1, max: 100 },
    startAngle: { type: 'number', label: 'Start angle', defaultValue: 0, min: -360, max: 360 },
    endAngle: { type: 'number', label: 'End angle', defaultValue: 120, min: -360, max: 360 },
    cornerRadius: { type: 'number', label: 'Corner radius', defaultValue: 4, min: 0, max: 30 },
    fill: { type: 'select', label: 'Fill', defaultValue: 'var(--chart-3)', options: colors },
  }),
}

export const template = <template>
  <svg width="200" height="200" viewBox="0 0 200 200" role="img" aria-label="A sector of a ring">
    <Sector
      @cx={{100}}
      @cy={{100}}
      @innerRadius={{story.props.innerRadius}}
      @outerRadius={{story.props.outerRadius}}
      @startAngle={{story.props.startAngle}}
      @endAngle={{story.props.endAngle}}
      @cornerRadius={{story.props.cornerRadius}}
      fill={{story.props.fill}}
    />
  </svg>
</template>
