import { Form } from '@ember-formwright/ember'
import { FieldGroup } from '@ember-joinery/ember'
import { setupJoineryForms } from '@ember-joinery/formwright'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

// Registers Joinery's controls and layouts with Formwright, as an app does once at boot.
setupJoineryForms()

const model = { value: 1200 as number | null }

export const story = {
  name: 'Joinery Add-ons/Formwright/Currency',
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'Budget' },
    hint: { type: 'string', label: 'Hint', defaultValue: 'The most you can spend.' },
    required: { type: 'boolean', label: 'Required', defaultValue: false },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
    currency: {
      type: 'select',
      label: 'Currency',
      defaultValue: 'USD',
      options: ['USD', 'EUR', 'GBP', 'JPY', 'CAD'],
    },
    locale: {
      type: 'select',
      label: 'Locale',
      defaultValue: 'en-US',
      options: ['en-US', 'fr-FR', 'de-DE', 'ja-JP', 'en-GB'],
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
        @control="currency"
        @currency={{story.props.currency}}
        @locale={{story.props.locale}}
        @label={{story.props.label}}
        @hint={{story.props.hint}}
        @required={{story.props.required}}
        @disabled={{story.props.disabled}}
      />
    </FieldGroup>
  </Form>
</template>
