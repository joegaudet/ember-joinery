import { Label, Switch } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  checked: { type: 'boolean', label: 'Checked', defaultValue: false },
  label: { type: 'string', label: 'Label', defaultValue: 'Airplane Mode' },
  size: { type: 'select', label: 'Size', defaultValue: 'default', options: ['default', 'sm'] },
  disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
})

export const story = {
  name: 'Joinery/Switch',
  props,
  actions: createStoryActions({
    onCheckedChange: (checked: boolean) => {
      props.checked = checked
      return `checked: ${checked}`
    },
  }),
}

export const template = <template>
  <div style="display: flex; align-items: center; gap: 0.5rem;">
    <Switch
      id="switch-story"
      @checked={{story.props.checked}}
      @onCheckedChange={{story.actions.onCheckedChange}}
      @size={{story.props.size}}
      @disabled={{story.props.disabled}}
    />
    <Label for="switch-story">{{story.props.label}}</Label>
  </div>
</template>
