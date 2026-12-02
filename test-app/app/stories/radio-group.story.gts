import { Label, RadioGroup } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  value: {
    type: 'select',
    label: 'Value',
    defaultValue: 'comfortable',
    options: ['default', 'comfortable', 'compact'],
  },
  orientation: {
    type: 'select',
    label: 'Orientation',
    defaultValue: 'vertical',
    options: ['vertical', 'horizontal'],
  },
  disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
  required: { type: 'boolean', label: 'Required', defaultValue: false },
})

export const story = {
  name: 'Joinery/Radio Group',
  props,
  actions: createStoryActions({
    onValueChange: (value: string) => {
      props.value = value as typeof props.value
      return `value: ${value}`
    },
  }),
}

const options = [
  { value: 'default', label: 'Default' },
  { value: 'comfortable', label: 'Comfortable' },
  { value: 'compact', label: 'Compact' },
]

const groupStyle = (orientation: string) =>
  `display: flex; gap: 0.75rem; flex-direction: ${orientation === 'horizontal' ? 'row' : 'column'};`

export const template = <template>
  <RadioGroup
    @value={{story.props.value}}
    @onValueChange={{story.actions.onValueChange}}
    @orientation={{story.props.orientation}}
    @disabled={{story.props.disabled}}
    @required={{story.props.required}}
    aria-label="Density"
    style={{groupStyle story.props.orientation}}
    as |group|
  >
    {{#each options as |option|}}
      <div style="display: flex; align-items: center; gap: 0.75rem;">
        <group.Item @value={{option.value}} id="radio-{{option.value}}" />
        <Label for="radio-{{option.value}}">{{option.label}}</Label>
      </div>
    {{/each}}
  </RadioGroup>
</template>
