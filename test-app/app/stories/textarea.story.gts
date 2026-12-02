import { Label, Textarea } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  value: { type: 'string', label: 'Value', defaultValue: '', multiline: true },
  label: { type: 'string', label: 'Label', defaultValue: 'Your message' },
  placeholder: { type: 'string', label: 'Placeholder', defaultValue: 'Type your message here.' },
  disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
  invalid: { type: 'boolean', label: 'Invalid', defaultValue: false },
})

export const story = {
  name: 'Joinery/Textarea',
  props,
  actions: createStoryActions({
    onValueChange: (value: string) => {
      props.value = value
      return `value: ${value}`
    },
  }),
}

export const template = <template>
  <div style="display: grid; width: 24rem; gap: 0.5rem;">
    <Label for="textarea-story">{{story.props.label}}</Label>
    <Textarea
      id="textarea-story"
      @value={{story.props.value}}
      @onValueChange={{story.actions.onValueChange}}
      placeholder={{story.props.placeholder}}
      disabled={{story.props.disabled}}
      aria-invalid={{if story.props.invalid "true"}}
    />
  </div>
</template>
