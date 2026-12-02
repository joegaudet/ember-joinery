import { NativeSelect } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  value: {
    type: 'select',
    label: 'Value',
    defaultValue: 'in-progress',
    options: ['', 'todo', 'in-progress', 'done', 'cancelled'],
  },
  size: { type: 'select', label: 'Size', defaultValue: 'default', options: ['default', 'sm'] },
  disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
  invalid: { type: 'boolean', label: 'Invalid', defaultValue: false },
})

const isValue = (value: string): value is typeof props.value =>
  (props.__controls.value.options as readonly string[]).includes(value)

export const story = {
  name: 'Joinery/Native Select',
  parameters: { layout: 'centered' },
  props,
  actions: createStoryActions({
    onValueChange: (value: string) => {
      if (isValue(value)) props.value = value
      return `value: ${value}`
    },
  }),
}

export const template = <template>
  <NativeSelect
    aria-label="Status"
    @value={{story.props.value}}
    @onValueChange={{story.actions.onValueChange}}
    @size={{story.props.size}}
    disabled={{story.props.disabled}}
    aria-invalid={{if story.props.invalid "true"}}
    as |s|
  >
    <s.Option @value="">Select status</s.Option>
    <s.Option @value="todo">Todo</s.Option>
    <s.Option @value="in-progress">In Progress</s.Option>
    <s.Option @value="done">Done</s.Option>
    <s.Option @value="cancelled">Cancelled</s.Option>
  </NativeSelect>
</template>
