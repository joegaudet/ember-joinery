import { Form } from '@ember-formwright/ember'
import { FieldGroup } from '@ember-joinery/ember'
import { setupJoineryForms } from '@ember-joinery/formwright'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

// Registers Joinery's controls and layouts with Formwright, as an app does once at boot.
setupJoineryForms()

const groupsFor = (layout: string) => layout.split('+').map(Number)
const model = { value: '' }

export const story = {
  name: 'Joinery Add-ons/Formwright/Input OTP',
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'Verification code' },
    hint: {
      type: 'string',
      label: 'Hint',
      defaultValue: 'Enter the six digits we sent to your phone.',
    },
    required: { type: 'boolean', label: 'Required', defaultValue: false },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
    maxLength: { type: 'number', label: 'Max length', defaultValue: 6, min: 4, max: 8 },
    groups: {
      type: 'select',
      label: 'Groups',
      defaultValue: '3+3',
      options: ['6', '3+3', '2+2+2', '4', '4+4'],
    },
  }),
  actions: createStoryActions({
    onChange: (path: string, value: unknown) => `${path}: ${JSON.stringify(value)}`,
    onComplete: (code: string) => `complete: ${code}`,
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
        @control="input-otp"
        @maxLength={{story.props.maxLength}}
        @label={{story.props.label}}
        @hint={{story.props.hint}}
        @required={{story.props.required}}
        @disabled={{story.props.disabled}}
        as |field|
      >
        <field.Control
          @groups={{groupsFor story.props.groups}}
          @onComplete={{story.actions.onComplete}}
        />
      </f.Field>
    </FieldGroup>
  </Form>
</template>
