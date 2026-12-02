import { PowerCalendar } from '@ember-joinery/power-calendar'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

/** An ISO day (`2026-03-14`) as a local `Date`, or `undefined` when empty. */
const day = (iso: string) => (iso ? new Date(`${iso}T00:00:00`) : undefined)
/** A local `Date` as an ISO day. */
const iso = (date: Date | undefined) =>
  date
    ? `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`
    : ''

const props = createStoryProps({
  value: { type: 'date', label: 'Value', defaultValue: '2026-03-14' },
  label: { type: 'string', label: 'Label', defaultValue: 'Appointment day' },
  locale: {
    type: 'select',
    label: 'Locale',
    defaultValue: 'en-US',
    options: ['en-US', 'en-GB', 'fr-FR', 'de-DE', 'ja-JP'],
  },
  startOfWeek: { type: 'number', label: 'Start of week', defaultValue: 0, min: 0, max: 6 },
  weekdayFormat: {
    type: 'select',
    label: 'Weekday format',
    defaultValue: 'min',
    options: ['min', 'short', 'long'],
  },
  showDaysAround: { type: 'boolean', label: 'Show days around', defaultValue: true },
  required: { type: 'boolean', label: 'Required', defaultValue: false },
  disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
})

export const story = {
  name: 'Joinery Add-ons/Power Calendar/Power Calendar',
  parameters: { layout: 'centered' },
  props,
  actions: createStoryActions({
    onValueChange: (date: Date | undefined) => {
      props.value = iso(date)
      return `value: ${props.value || 'none'}`
    },
  }),
}

export const template = <template>
  <PowerCalendar
    @name="story"
    @label={{story.props.label}}
    @value={{day story.props.value}}
    @onValueChange={{story.actions.onValueChange}}
    @locale={{story.props.locale}}
    @startOfWeek={{story.props.startOfWeek}}
    @weekdayFormat={{story.props.weekdayFormat}}
    @showDaysAround={{story.props.showDaysAround}}
    @required={{story.props.required}}
    @disabled={{story.props.disabled}}
    style="border: 1px solid var(--border); border-radius: 0.5rem;"
  />
</template>
