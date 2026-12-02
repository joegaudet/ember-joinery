import { Rating } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  value: {
    type: 'number',
    label: 'Value',
    defaultValue: 3.5,
    min: 0,
    max: 10,
    step: 0.5,
  },
  max: { type: 'number', label: 'Max', defaultValue: 5, min: 1, max: 10 },
  step: { type: 'select', label: 'Step', defaultValue: '0.5', options: ['1', '0.5'] },
  size: {
    type: 'select',
    label: 'Size',
    defaultValue: 'default',
    options: ['sm', 'default', 'lg'],
  },
  readonly: { type: 'boolean', label: 'Read only', defaultValue: false },
  interactive: { type: 'boolean', label: 'Interactive', defaultValue: true },
  disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
})

export const story = {
  name: 'Joinery/Rating',
  props,
  actions: createStoryActions({
    onValueChange: (value: number) => {
      props.value = value
      return `value: ${value}`
    },
  }),
}

const toNumber = (value: string) => Number(value)

export const template = <template>
  <Rating
    @value={{story.props.value}}
    @onValueChange={{story.actions.onValueChange}}
    @max={{story.props.max}}
    @step={{toNumber story.props.step}}
    @size={{story.props.size}}
    @readonly={{story.props.readonly}}
    @interactive={{story.props.interactive}}
    @disabled={{story.props.disabled}}
  >
    <:label>Rate this recipe</:label>
  </Rating>
</template>
