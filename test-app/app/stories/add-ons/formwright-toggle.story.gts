import { Form } from '@ember-formwright/ember'
import { FieldGroup } from '@ember-joinery/ember'
import { setupJoineryForms } from '@ember-joinery/formwright'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

// Registers Joinery's controls and layouts with Formwright, as an app does once at boot.
setupJoineryForms()

const model = { value: false }

export const story = {
  name: 'Joinery Add-ons/Formwright/Toggle',
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'Small caps' },
    hint: {
      type: 'string',
      label: 'Hint',
      defaultValue: 'Show lower-case letters as small capitals.',
    },
    required: { type: 'boolean', label: 'Required', defaultValue: false },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
    text: { type: 'string', label: 'Text', defaultValue: 'Aa' },
    variant: {
      type: 'select',
      label: 'Variant',
      defaultValue: 'outline',
      options: ['default', 'outline'],
    },
    size: {
      type: 'select',
      label: 'Size',
      defaultValue: 'default',
      options: ['default', 'sm', 'lg'],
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
        @control="toggle"
        @label={{story.props.label}}
        @hint={{story.props.hint}}
        @required={{story.props.required}}
        @disabled={{story.props.disabled}}
        as |field|
      >
        <field.Control
          @variant={{story.props.variant}}
          @size={{story.props.size}}
        >{{story.props.text}}</field.Control>
      </f.Field>
    </FieldGroup>
  </Form>
</template>
