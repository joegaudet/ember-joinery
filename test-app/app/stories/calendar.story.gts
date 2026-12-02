import { Calendar } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

/** An ISO date as local midnight (`new Date('2026-12-01')` is UTC, a day early west of it). */
const toDate = (iso: string): Date => new Date(`${iso}T00:00`)
const toIso = (date: Date): string =>
  `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`

const props = createStoryProps({
  mode: {
    type: 'select',
    label: 'Mode',
    defaultValue: 'single',
    options: ['single', 'multiple', 'range'],
  },
  month: {
    type: 'date',
    label: 'Month',
    defaultValue: '2026-12-01',
    description: 'Any day of the month shown.',
  },
  captionLayout: {
    type: 'select',
    label: 'Caption layout',
    defaultValue: 'label',
    options: ['label', 'dropdown', 'dropdown-months', 'dropdown-years'],
  },
  numberOfMonths: { type: 'number', label: 'Months', defaultValue: 1, min: 1, max: 3 },
  showOutsideDays: { type: 'boolean', label: 'Outside days', defaultValue: true },
  showWeekNumber: { type: 'boolean', label: 'Week numbers', defaultValue: false },
  buttonVariant: {
    type: 'select',
    label: 'Button variant',
    defaultValue: 'ghost',
    options: ['default', 'secondary', 'outline', 'ghost'],
  },
})

export const story = {
  name: 'Joinery/Calendar',
  parameters: { layout: 'centered' },
  props,
  actions: createStoryActions({
    onValueChange: (value: unknown) => `value: ${JSON.stringify(value)}`,
    onMonthChange: (month: Date) => {
      props.month = toIso(month)
      return `month: ${props.month}`
    },
  }),
}

export const template = <template>
  <Calendar
    @mode={{story.props.mode}}
    @month={{toDate story.props.month}}
    @onMonthChange={{story.actions.onMonthChange}}
    @onValueChange={{story.actions.onValueChange}}
    @captionLayout={{story.props.captionLayout}}
    @numberOfMonths={{story.props.numberOfMonths}}
    @showOutsideDays={{story.props.showOutsideDays}}
    @showWeekNumber={{story.props.showWeekNumber}}
    @buttonVariant={{story.props.buttonVariant}}
    style="border: 1px solid #e4e4e7; border-radius: 0.5rem;"
  />
</template>
