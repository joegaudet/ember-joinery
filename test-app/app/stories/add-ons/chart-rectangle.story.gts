import { Rectangle } from '@ember-joinery/chart'
import { createStoryProps } from '@jig-ts/ember'

const colors = [
  'var(--chart-1)',
  'var(--chart-2)',
  'var(--chart-3)',
  'var(--chart-4)',
  'var(--chart-5)',
]

export const story = {
  name: 'Joinery Add-ons/Chart/Rectangle',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    x: { type: 'number', label: 'x', defaultValue: 40, min: 0, max: 200 },
    y: { type: 'number', label: 'y', defaultValue: 30, min: 0, max: 200 },
    width: { type: 'number', label: 'Width', defaultValue: 160, min: 0, max: 240 },
    height: { type: 'number', label: 'Height', defaultValue: 140, min: 0, max: 200 },
    radius: { type: 'number', label: 'Radius', defaultValue: 12, min: 0, max: 60 },
    fill: { type: 'select', label: 'Fill', defaultValue: 'var(--chart-2)', options: colors },
  }),
}

export const template = <template>
  <svg width="240" height="200" viewBox="0 0 240 200" role="img" aria-label="A rounded rectangle">
    <Rectangle
      @x={{story.props.x}}
      @y={{story.props.y}}
      @width={{story.props.width}}
      @height={{story.props.height}}
      @radius={{story.props.radius}}
      fill={{story.props.fill}}
    />
  </svg>
</template>
