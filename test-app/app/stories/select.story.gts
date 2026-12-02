import { Select } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  value: {
    type: 'select',
    label: 'Value',
    defaultValue: '',
    options: ['', 'apple', 'banana', 'blueberry', 'grapes'],
  },
  placeholder: { type: 'string', label: 'Placeholder', defaultValue: 'Select a fruit' },
  size: { type: 'select', label: 'Size', defaultValue: 'default', options: ['default', 'sm'] },
  open: { type: 'boolean', label: 'Open', defaultValue: false },
  disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
})

export const story = {
  name: 'Joinery/Select',
  props,
  actions: createStoryActions({
    onValueChange: (value: string) => {
      props.value = value as typeof props.value
      return `value: ${value}`
    },
    onOpenChange: (open: boolean) => {
      props.open = open
      return `open: ${open}`
    },
  }),
}

export const template = <template>
  <Select
    @value={{story.props.value}}
    @onValueChange={{story.actions.onValueChange}}
    @open={{story.props.open}}
    @onOpenChange={{story.actions.onOpenChange}}
    @disabled={{story.props.disabled}}
    as |s|
  >
    <s.Trigger @size={{story.props.size}} style="width: 12rem;" aria-label="Fruit">
      <s.Value @placeholder={{story.props.placeholder}} />
    </s.Trigger>
    <s.Content>
      <s.Group>
        <s.Label>Fruits</s.Label>
        <s.Item @value="apple">Apple</s.Item>
        <s.Item @value="banana">Banana</s.Item>
        <s.Item @value="blueberry">Blueberry</s.Item>
        <s.Item @value="grapes">Grapes</s.Item>
      </s.Group>
    </s.Content>
  </Select>
</template>
