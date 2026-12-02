import { Form } from '@ember-formwright/ember'
import { FieldGroup } from '@ember-joinery/ember'
import { setupJoineryForms } from '@ember-joinery/formwright'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

// Registers Joinery's controls and layouts with Formwright, as an app does once at boot.
setupJoineryForms()

const model = { value: 3.5 as number | null }

export const story = {
  name: 'Joinery Add-ons/Formwright/Rating',
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'Rating' },
    hint: { type: 'string', label: 'Hint', defaultValue: 'How would you rate it overall?' },
    required: { type: 'boolean', label: 'Required', defaultValue: false },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
    step: { type: 'select', label: 'Step', defaultValue: '0.5', options: ['1', '0.5'] },
    size: {
      type: 'select',
      label: 'Size',
      defaultValue: 'default',
      options: ['sm', 'default', 'lg'],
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
        @control="rating"
        @step={{story.props.step}}
        @label={{story.props.label}}
        @hint={{story.props.hint}}
        @required={{story.props.required}}
        @disabled={{story.props.disabled}}
        as |field|
      >
        <field.Control @size={{story.props.size}} />
      </f.Field>
    </FieldGroup>
  </Form>
</template>
