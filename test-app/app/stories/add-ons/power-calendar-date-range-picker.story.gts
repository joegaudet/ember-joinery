import { Field, FieldDescription, FieldLabel } from '@ember-joinery/ember'
import { DateRangePicker, type DateRange } from '@ember-joinery/power-calendar'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const stay: DateRange = { from: new Date(2026, 0, 20), to: new Date(2026, 1, 9) }

export const story = {
  name: 'Joinery Add-ons/Power Calendar/Date Range Picker',
  props: createStoryProps({
    trigger: {
      type: 'select',
      label: 'Trigger',
      defaultValue: 'button',
      options: ['button', 'input'],
    },
    placeholder: { type: 'string', label: 'Placeholder', defaultValue: 'Check-in – check-out' },
    locale: {
      type: 'select',
      label: 'Locale',
      defaultValue: 'en-US',
      options: ['en-US', 'en-GB', 'fr-FR', 'de-DE', 'ja-JP'],
    },
    minRange: { type: 'number', label: 'Min range (days)', defaultValue: 0, min: 0, max: 30 },
    maxRange: { type: 'number', label: 'Max range (days)', defaultValue: 30, min: 1, max: 90 },
    invalid: { type: 'boolean', label: 'Invalid', defaultValue: false },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
  }),
  actions: createStoryActions({
    onValueChange: (range: DateRange | undefined) =>
      range ? `range: ${range.from?.toDateString()} – ${range.to?.toDateString()}` : 'cleared',
    onOpenChange: (open: boolean) => `open: ${open}`,
  }),
}

export const template = <template>
  <Field style="max-width: 20rem;">
    <FieldLabel for="story-date-range-picker">Stay</FieldLabel>
    <DateRangePicker
      @name="stay"
      @id="story-date-range-picker"
      @defaultValue={{stay}}
      @onValueChange={{story.actions.onValueChange}}
      @onOpenChange={{story.actions.onOpenChange}}
      @trigger={{story.props.trigger}}
      @placeholder={{story.props.placeholder}}
      @locale={{story.props.locale}}
      @minRange={{story.props.minRange}}
      @maxRange={{story.props.maxRange}}
      @invalid={{story.props.invalid}}
      @disabled={{story.props.disabled}}
      @describedBy="story-date-range-picker-hint"
    />
    <FieldDescription id="story-date-range-picker-hint">Click the first night, then the last.</FieldDescription>
  </Field>
</template>
