import { Field, FieldDescription, FieldError, FieldLabel, Input } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Field',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'Email' },
    description: {
      type: 'string',
      label: 'Description',
      defaultValue: 'We never share your email.',
    },
    orientation: {
      type: 'select',
      label: 'Orientation',
      defaultValue: 'vertical',
      options: ['vertical', 'horizontal', 'responsive'],
    },
    invalid: { type: 'boolean', label: 'Invalid', defaultValue: false },
    error: { type: 'string', label: 'Error message', defaultValue: 'Enter a valid email address.' },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
  }),
}

export const template = <template>
  <Field
    @orientation={{story.props.orientation}}
    @invalid={{story.props.invalid}}
    @disabled={{story.props.disabled}}
    style="width: 360px"
  >
    <FieldLabel for="field-story-email">{{story.props.label}}</FieldLabel>
    <Input
      id="field-story-email"
      type="email"
      placeholder="you@example.com"
      disabled={{story.props.disabled}}
      aria-invalid={{if story.props.invalid "true"}}
    />
    <FieldDescription>{{story.props.description}}</FieldDescription>
    {{#if story.props.invalid}}
      <FieldError>{{story.props.error}}</FieldError>
    {{/if}}
  </Field>
</template>
