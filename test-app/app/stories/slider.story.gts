import { array } from '@ember/helper'
import { Slider } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  value: { type: 'number', label: 'Value', defaultValue: 75, min: 0, max: 100 },
  min: { type: 'number', label: 'Min', defaultValue: 0 },
  max: { type: 'number', label: 'Max', defaultValue: 100 },
  step: { type: 'number', label: 'Step', defaultValue: 1, min: 1 },
  orientation: {
    type: 'select',
    label: 'Orientation',
    defaultValue: 'horizontal',
    options: ['horizontal', 'vertical'],
  },
  inverted: { type: 'boolean', label: 'Inverted', defaultValue: false },
  disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
})

export const story = {
  name: 'Joinery/Slider',
  props,
  actions: createStoryActions({
    onValueChange: (value: number[]) => {
      props.value = value[0] ?? props.min
      return `value: ${value.join(', ')}`
    },
    onValueCommit: (value: number[]) => `commit: ${value.join(', ')}`,
  }),
}

export const template = <template>
  <div style="width: 20rem;">
    <Slider
      @value={{array story.props.value}}
      @onValueChange={{story.actions.onValueChange}}
      @onValueCommit={{story.actions.onValueCommit}}
      @min={{story.props.min}}
      @max={{story.props.max}}
      @step={{story.props.step}}
      @orientation={{story.props.orientation}}
      @inverted={{story.props.inverted}}
      @disabled={{story.props.disabled}}
    />
  </div>
</template>
