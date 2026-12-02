import { Field, FieldDescription, FieldLabel } from '@ember-joinery/ember'
import { MaskedInput } from '@ember-joinery/maskito'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const masks = {
  phone: {
    mask: ['(', /\d/, /\d/, /\d/, ')', ' ', /\d/, /\d/, /\d/, '-', /\d/, /\d/, /\d/, /\d/],
  },
  'postal code': { mask: [/[A-Za-z]/, /\d/, /[A-Za-z]/, ' ', /\d/, /[A-Za-z]/, /\d/] },
  none: null,
}

const hints = {
  phone: 'Ten digits: the area code, then the number.',
  'postal code': 'A letter, a digit, a letter, then a space and the same again.',
  none: 'Any text.',
}

type MaskName = keyof typeof masks

const maskFor = (name: MaskName) => masks[name]
const hintFor = (name: MaskName) => hints[name]

export const story = {
  name: 'Joinery Add-ons/Maskito/Masked Input',
  props: createStoryProps({
    mask: {
      type: 'select',
      label: 'Mask',
      defaultValue: 'phone',
      options: ['phone', 'postal code', 'none'],
    },
    label: { type: 'string', label: 'Label', defaultValue: 'Phone' },
    placeholder: { type: 'string', label: 'Placeholder', defaultValue: '(555) 555-5555' },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
  }),
  actions: createStoryActions({
    onValueChange: (value: string) => `value: ${value}`,
  }),
}

export const template = <template>
  <Field style="max-width: 20rem;">
    <FieldLabel for="story-masked-input">{{story.props.label}}</FieldLabel>
    <MaskedInput
      id="story-masked-input"
      @name="masked"
      @mask={{maskFor story.props.mask}}
      @onValueChange={{story.actions.onValueChange}}
      placeholder={{story.props.placeholder}}
      disabled={{story.props.disabled}}
      aria-describedby="story-masked-input-hint"
    />
    <FieldDescription id="story-masked-input-hint">{{hintFor story.props.mask}}</FieldDescription>
  </Field>
</template>
