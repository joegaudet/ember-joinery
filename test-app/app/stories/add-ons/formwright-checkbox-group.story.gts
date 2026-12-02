import { Form } from '@ember-formwright/ember'
import { FieldGroup } from '@ember-joinery/ember'
import { setupJoineryForms } from '@ember-joinery/formwright'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

// Registers Joinery's controls and layouts with Formwright, as an app does once at boot.
setupJoineryForms()

const tasks = [
  { value: 'push', label: 'Push notifications' },
  { value: 'email', label: 'Email notifications' },
  { value: 'sms', label: 'Text messages' },
]
const model = { value: ['push'] as string[] }

export const story = {
  name: 'Joinery Add-ons/Formwright/Checkbox Group',
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'Tasks' },
    hint: {
      type: 'string',
      label: 'Hint',
      defaultValue: "Get notified when tasks you've created have updates.",
    },
    required: { type: 'boolean', label: 'Required', defaultValue: false },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
    max: { type: 'number', label: 'Max chosen', defaultValue: 3, min: 1, max: 3 },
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
        @control="checkbox-group"
        @options={{tasks}}
        @storeKey={{true}}
        @max={{story.props.max}}
        @label={{story.props.label}}
        @hint={{story.props.hint}}
        @required={{story.props.required}}
        @disabled={{story.props.disabled}}
      />
    </FieldGroup>
  </Form>
</template>
