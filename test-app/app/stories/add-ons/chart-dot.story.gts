import { Dot } from '@ember-joinery/chart'
import { createStoryProps } from '@jig-ts/ember'

const colors = [
  'var(--chart-1)',
  'var(--chart-2)',
  'var(--chart-3)',
  'var(--chart-4)',
  'var(--chart-5)',
]

export const story = {
  name: 'Joinery Add-ons/Chart/Dot',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    cx: { type: 'number', label: 'Centre x', defaultValue: 100, min: 0, max: 200 },
    cy: { type: 'number', label: 'Centre y', defaultValue: 100, min: 0, max: 200 },
    r: { type: 'number', label: 'Radius', defaultValue: 40, min: 1, max: 100 },
    fill: { type: 'select', label: 'Fill', defaultValue: 'var(--chart-1)', options: colors },
  }),
}

export const template = <template>
  <svg width="200" height="200" viewBox="0 0 200 200" role="img" aria-label="A dot">
    <Dot
      @cx={{story.props.cx}}
      @cy={{story.props.cy}}
      @r={{story.props.r}}
      fill={{story.props.fill}}
    />
  </svg>
</template>
