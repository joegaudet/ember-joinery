import { Form } from '@ember-formwright/ember'
import { FieldGroup } from '@ember-joinery/ember'
import { setupJoineryForms } from '@ember-joinery/formwright'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

// Registers Joinery's controls and layouts with Formwright, as an app does once at boot.
setupJoineryForms()

const plans = [
  {
    value: 'starter',
    title: 'Starter (100K tokens/month)',
    description: 'For everyday use with basic features.',
  },
  {
    value: 'pro',
    title: 'Pro (1M tokens/month)',
    description: 'For advanced AI usage with more features.',
  },
  {
    value: 'enterprise',
    title: 'Enterprise (Unlimited tokens)',
    description: 'For large teams and heavy usage.',
  },
]
const model = { value: 'starter' as string | null }

export const story = {
  name: 'Joinery Add-ons/Formwright/Radio Group',
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'Plan' },
    hint: {
      type: 'string',
      label: 'Hint',
      defaultValue: 'You can upgrade or downgrade your plan at any time.',
    },
    required: { type: 'boolean', label: 'Required', defaultValue: false },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
    variant: { type: 'select', label: 'Variant', defaultValue: 'list', options: ['list', 'card'] },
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
        @control="radio"
        @options={{plans}}
        @optionLabel="title"
        @storeKey={{true}}
        @label={{story.props.label}}
        @hint={{story.props.hint}}
        @required={{story.props.required}}
        @disabled={{story.props.disabled}}
        as |field|
      >
        <field.Control @variant={{story.props.variant}} @optionDescription="description" />
      </f.Field>
    </FieldGroup>
  </Form>
</template>
