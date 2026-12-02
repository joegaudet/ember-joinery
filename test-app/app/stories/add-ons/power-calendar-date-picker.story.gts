import { Field, FieldLabel } from '@ember-joinery/ember'
import { DatePicker } from '@ember-joinery/power-calendar'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const checkIn = new Date(2026, 2, 14)

export const story = {
  name: 'Joinery Add-ons/Power Calendar/Date Picker',
  props: createStoryProps({
    trigger: {
      type: 'select',
      label: 'Trigger',
      defaultValue: 'button',
      options: ['button', 'input'],
    },
    placeholder: { type: 'string', label: 'Placeholder', defaultValue: 'Pick a day' },
    locale: {
      type: 'select',
      label: 'Locale',
      defaultValue: 'en-US',
      options: ['en-US', 'en-GB', 'fr-FR', 'de-DE', 'ja-JP'],
    },
    iconPosition: {
      type: 'select',
      label: 'Icon position',
      defaultValue: 'inline-start',
      options: ['inline-start', 'inline-end'],
    },
    align: {
      type: 'select',
      label: 'Align',
      defaultValue: 'start',
      options: ['start', 'center', 'end'],
    },
    side: {
      type: 'select',
      label: 'Side',
      defaultValue: 'bottom',
      options: ['top', 'right', 'bottom', 'left'],
    },
    invalid: { type: 'boolean', label: 'Invalid', defaultValue: false },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
  }),
  actions: createStoryActions({
    onValueChange: (date: Date | undefined) => `value: ${date?.toDateString() ?? 'none'}`,
    onOpenChange: (open: boolean) => `open: ${open}`,
  }),
}

export const template = <template>
  <Field style="max-width: 18rem;">
    <FieldLabel for="story-date-picker">Check-in</FieldLabel>
    <DatePicker
      @name="check-in"
      @id="story-date-picker"
      @defaultValue={{checkIn}}
      @onValueChange={{story.actions.onValueChange}}
      @onOpenChange={{story.actions.onOpenChange}}
      @trigger={{story.props.trigger}}
      @placeholder={{story.props.placeholder}}
      @locale={{story.props.locale}}
      @iconPosition={{story.props.iconPosition}}
      @align={{story.props.align}}
      @side={{story.props.side}}
      @invalid={{story.props.invalid}}
      @disabled={{story.props.disabled}}
    />
  </Field>
</template>
