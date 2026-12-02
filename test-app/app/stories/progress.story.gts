import { Progress } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Progress',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    value: { type: 'number', label: 'Value', defaultValue: 66, min: 0, max: 100 },
    max: { type: 'number', label: 'Max', defaultValue: 100, min: 1 },
    label: { type: 'string', label: 'Accessible name', defaultValue: 'Upload progress' },
  }),
}

export const template = <template>
  <Progress
    @value={{story.props.value}}
    @max={{story.props.max}}
    aria-label={{story.props.label}}
    style="width: 320px"
  />
</template>
