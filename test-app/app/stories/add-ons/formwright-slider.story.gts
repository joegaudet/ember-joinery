import { Form } from '@ember-formwright/ember'
import { FieldGroup } from '@ember-joinery/ember'
import { setupJoineryForms } from '@ember-joinery/formwright'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

// Registers Joinery's controls and layouts with Formwright, as an app does once at boot.
setupJoineryForms()

const model = { value: [200, 800] as number | number[] | null }

export const story = {
  name: 'Joinery Add-ons/Formwright/Slider',
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'Price' },
    hint: {
      type: 'string',
      label: 'Hint',
      defaultValue: 'Between the lowest and the highest price.',
    },
    required: { type: 'boolean', label: 'Required', defaultValue: false },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
    min: { type: 'number', label: 'Min', defaultValue: 0 },
    max: { type: 'number', label: 'Max', defaultValue: 1000 },
    step: { type: 'number', label: 'Step', defaultValue: 10, min: 1 },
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
        @control="slider"
        @min={{story.props.min}}
        @max={{story.props.max}}
        @step={{story.props.step}}
        @label={{story.props.label}}
        @hint={{story.props.hint}}
        @required={{story.props.required}}
        @disabled={{story.props.disabled}}
      />
    </FieldGroup>
  </Form>
</template>
