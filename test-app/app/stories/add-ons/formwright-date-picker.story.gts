import { Form } from '@ember-formwright/ember'
import { FieldGroup } from '@ember-joinery/ember'
import { setupJoineryForms } from '@ember-joinery/formwright'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

// Registers Joinery's controls and layouts with Formwright, as an app does once at boot.
setupJoineryForms()

const model = { value: new Date(1990, 4, 17) as Date | null }

export const story = {
  name: 'Joinery Add-ons/Formwright/Date Picker',
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'Date of birth' },
    hint: {
      type: 'string',
      label: 'Hint',
      defaultValue: 'Your date of birth is used to calculate your age.',
    },
    required: { type: 'boolean', label: 'Required', defaultValue: false },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
    placeholder: { type: 'string', label: 'Placeholder', defaultValue: 'Select date' },
    locale: {
      type: 'select',
      label: 'Locale',
      defaultValue: 'en-US',
      options: ['en-US', 'en-GB', 'fr-FR', 'de-DE', 'ja-JP'],
    },
    captionLayout: {
      type: 'select',
      label: 'Caption layout',
      defaultValue: 'dropdown',
      options: ['label', 'dropdown', 'dropdown-months', 'dropdown-years'],
    },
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
        @control="date-picker"
        @placeholder={{story.props.placeholder}}
        @locale={{story.props.locale}}
        @label={{story.props.label}}
        @hint={{story.props.hint}}
        @required={{story.props.required}}
        @disabled={{story.props.disabled}}
        as |field|
      >
        <field.Control @captionLayout={{story.props.captionLayout}} />
      </f.Field>
    </FieldGroup>
  </Form>
</template>
