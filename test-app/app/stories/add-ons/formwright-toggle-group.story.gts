import { Form } from '@ember-formwright/ember'
import { FieldGroup } from '@ember-joinery/ember'
import { setupJoineryForms } from '@ember-joinery/formwright'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

// Registers Joinery's controls and layouts with Formwright, as an app does once at boot.
setupJoineryForms()

const sizes = [
  { value: 's', label: 'Small' },
  { value: 'm', label: 'Medium' },
  { value: 'l', label: 'Large' },
]
const model = { value: 'm' as string | string[] | null }

export const story = {
  name: 'Joinery Add-ons/Formwright/Toggle Group',
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'Size' },
    hint: { type: 'string', label: 'Hint', defaultValue: 'The size of the text.' },
    required: { type: 'boolean', label: 'Required', defaultValue: false },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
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
    spacing: { type: 'number', label: 'Spacing', defaultValue: 0, min: 0, max: 4 },
    orientation: {
      type: 'select',
      label: 'Orientation',
      defaultValue: 'horizontal',
      options: ['horizontal', 'vertical'],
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
        @control="toggle-group"
        @options={{sizes}}
        @storeKey={{true}}
        @label={{story.props.label}}
        @hint={{story.props.hint}}
        @required={{story.props.required}}
        @disabled={{story.props.disabled}}
        as |field|
      >
        <field.Control
          @variant={{story.props.variant}}
          @size={{story.props.size}}
          @spacing={{story.props.spacing}}
          @orientation={{story.props.orientation}}
        />
      </f.Field>
    </FieldGroup>
  </Form>
</template>
