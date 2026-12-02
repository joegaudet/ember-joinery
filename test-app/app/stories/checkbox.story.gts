import { Checkbox, Label } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  label: { type: 'string', label: 'Label', defaultValue: 'Accept terms and conditions' },
  checked: { type: 'boolean', label: 'Checked', defaultValue: false },
  indeterminate: { type: 'boolean', label: 'Indeterminate', defaultValue: false },
  disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
  required: { type: 'boolean', label: 'Required', defaultValue: false },
})

export const story = {
  name: 'Joinery/Checkbox',
  parameters: { layout: 'centered' },
  props,
  actions: createStoryActions({
    onCheckedChange: (checked: boolean | 'indeterminate') => {
      props.checked = checked === true
      props.indeterminate = checked === 'indeterminate'
      return `checked: ${checked}`
    },
  }),
}

export const template = <template>
  <div style="display: flex; align-items: center; gap: 0.5rem;">
    <Checkbox
      id="story-checkbox"
      @checked={{if story.props.indeterminate "indeterminate" story.props.checked}}
      @onCheckedChange={{story.actions.onCheckedChange}}
      @disabled={{story.props.disabled}}
      @required={{story.props.required}}
    />
    <Label for="story-checkbox">{{story.props.label}}</Label>
  </div>
</template>
