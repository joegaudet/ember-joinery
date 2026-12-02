import { Input, Label } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  value: { type: 'string', label: 'Value', defaultValue: '' },
  placeholder: { type: 'string', label: 'Placeholder', defaultValue: 'sk-...' },
  type: {
    type: 'select',
    label: 'Type',
    defaultValue: 'text',
    options: ['text', 'password', 'email', 'number', 'search'],
  },
  disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
  invalid: { type: 'boolean', label: 'Invalid', defaultValue: false },
})

export const story = {
  name: 'Joinery/Input',
  parameters: { layout: 'centered' },
  props,
  actions: createStoryActions({
    onValueChange: (value: string) => {
      props.value = value
      return `value: ${value}`
    },
  }),
}

export const template = <template>
  <div style="display: grid; gap: 8px; width: 320px">
    <Label for="input-story">API Key</Label>
    <Input
      id="input-story"
      type={{story.props.type}}
      placeholder={{story.props.placeholder}}
      disabled={{story.props.disabled}}
      aria-invalid={{if story.props.invalid "true"}}
      @value={{story.props.value}}
      @onValueChange={{story.actions.onValueChange}}
    />
  </div>
</template>
