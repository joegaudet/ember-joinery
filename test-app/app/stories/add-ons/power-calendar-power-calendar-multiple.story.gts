import { PowerCalendarMultiple } from '@ember-joinery/power-calendar'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const days = [new Date(2026, 2, 3), new Date(2026, 2, 10)]

export const story = {
  name: 'Joinery Add-ons/Power Calendar/Power Calendar Multiple',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'Workshop days' },
    maxLength: { type: 'number', label: 'Max length', defaultValue: 3, min: 1, max: 10 },
    locale: {
      type: 'select',
      label: 'Locale',
      defaultValue: 'en-US',
      options: ['en-US', 'en-GB', 'fr-FR', 'de-DE', 'ja-JP'],
    },
    startOfWeek: { type: 'number', label: 'Start of week', defaultValue: 0, min: 0, max: 6 },
    showDaysAround: { type: 'boolean', label: 'Show days around', defaultValue: true },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
  }),
  actions: createStoryActions({
    onValueChange: (dates: Date[]) =>
      `days: ${dates.map(date => date.toDateString()).join(', ') || 'none'}`,
  }),
}

export const template = <template>
  <PowerCalendarMultiple
    @name="days"
    @label={{story.props.label}}
    @defaultValue={{days}}
    @onValueChange={{story.actions.onValueChange}}
    @maxLength={{story.props.maxLength}}
    @locale={{story.props.locale}}
    @startOfWeek={{story.props.startOfWeek}}
    @showDaysAround={{story.props.showDaysAround}}
    @disabled={{story.props.disabled}}
    style="border: 1px solid var(--border); border-radius: 0.5rem;"
  />
</template>
