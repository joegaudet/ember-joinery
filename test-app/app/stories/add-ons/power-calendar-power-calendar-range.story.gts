import { PowerCalendarRange, type DateRange } from '@ember-joinery/power-calendar'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const stay: DateRange = { from: new Date(2026, 10, 12), to: new Date(2026, 10, 16) }

export const story = {
  name: 'Joinery Add-ons/Power Calendar/Power Calendar Range',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'Stay' },
    minRange: { type: 'number', label: 'Min range (days)', defaultValue: 0, min: 0, max: 30 },
    maxRange: { type: 'number', label: 'Max range (days)', defaultValue: 14, min: 1, max: 60 },
    proximitySelection: { type: 'boolean', label: 'Proximity selection', defaultValue: false },
    locale: {
      type: 'select',
      label: 'Locale',
      defaultValue: 'en-US',
      options: ['en-US', 'en-GB', 'fr-FR', 'de-DE', 'ja-JP'],
    },
    startOfWeek: { type: 'number', label: 'Start of week', defaultValue: 0, min: 0, max: 6 },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
  }),
  actions: createStoryActions({
    onValueChange: (range: DateRange) =>
      `range: ${range.from?.toDateString() ?? '…'} – ${range.to?.toDateString() ?? '…'}`,
  }),
}

export const template = <template>
  <PowerCalendarRange
    @name="stay"
    @label={{story.props.label}}
    @defaultValue={{stay}}
    @onValueChange={{story.actions.onValueChange}}
    @minRange={{story.props.minRange}}
    @maxRange={{story.props.maxRange}}
    @proximitySelection={{story.props.proximitySelection}}
    @locale={{story.props.locale}}
    @startOfWeek={{story.props.startOfWeek}}
    @disabled={{story.props.disabled}}
    style="border: 1px solid var(--border); border-radius: 0.5rem;"
  />
</template>
