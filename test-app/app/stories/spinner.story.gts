import { Spinner } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Spinner',
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'Loading' },
    size: { type: 'number', label: 'Size (px)', defaultValue: 24, min: 12, max: 64 },
  }),
}

const sizeStyle = (size: number) => `width: ${size}px; height: ${size}px;`

export const template = <template>
  <Spinner @label={{story.props.label}} style={{sizeStyle story.props.size}} />
</template>
