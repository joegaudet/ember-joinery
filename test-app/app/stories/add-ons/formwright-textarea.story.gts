import { Form } from '@ember-formwright/ember'
import { FieldGroup } from '@ember-joinery/ember'
import { setupJoineryForms } from '@ember-joinery/formwright'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

// Registers Joinery's controls and layouts with Formwright, as an app does once at boot.
setupJoineryForms()

const model = { value: '' }

export const story = {
  name: 'Joinery Add-ons/Formwright/Textarea',
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'More about you' },
    hint: { type: 'string', label: 'Hint', defaultValue: 'Tell us more about yourself.' },
    required: { type: 'boolean', label: 'Required', defaultValue: false },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
    placeholder: {
      type: 'string',
      label: 'Placeholder',
      defaultValue: "I'm a software engineer...",
    },
    maxLength: { type: 'number', label: 'Max length', defaultValue: 200, min: 10, max: 1000 },
    showCount: { type: 'boolean', label: 'Show count', defaultValue: true },
    rows: { type: 'number', label: 'Rows', defaultValue: 4, min: 2, max: 12 },
  }),
  actions: createStoryActions({
    onChange: (path: string, value: unknown) => `${path}: ${JSON.stringify(value)}`,
  }),
}

export const template = <template>
  <Form
    @model={{model}}
    @name="story"
    @onChange={{story.actions.onChange}}
    style="max-width: 24rem;"
    as |f|
  >
    <FieldGroup>
      <f.Field
        @for="value"
        @control="textarea"
        @placeholder={{story.props.placeholder}}
        @maxLength={{story.props.maxLength}}
        @showCount={{story.props.showCount}}
        @label={{story.props.label}}
        @hint={{story.props.hint}}
        @required={{story.props.required}}
        @disabled={{story.props.disabled}}
        as |field|
      >
        <field.Control @rows={{story.props.rows}} />
      </f.Field>
    </FieldGroup>
  </Form>
</template>
