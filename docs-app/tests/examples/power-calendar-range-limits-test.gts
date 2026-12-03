import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { formatDateRange, toIsoDate } from '@ember-joinery/power-calendar'
import { PowerCalendarHarness } from '@ember-joinery/power-calendar/test-support'
import PowerCalendarRangeLimits from 'docs-app/examples/power-calendar-range-limits'

const day = (offset: number) => {
  const today = new Date()
  return new Date(today.getFullYear(), today.getMonth(), today.getDate() + offset)
}

/** The calendar, with the summary that the example shows under it. */
class NightsCalendar extends PowerCalendarHarness {
  get summary(): string {
    return getRootElement().querySelector('p[aria-live]')!.textContent!.trim()
  }
}

module('Example | power-calendar-range-limits', function (hooks) {
  setupRenderingTest(hooks)

  test('one to seven nights, from today on', async function () {
    await render(<template><PowerCalendarRangeLimits /></template>)
    const nights = new NightsCalendar('nights')
    await nights.read('summary').should.equal('One to seven nights')
    if (new Date().getDate() > 1) {
      // yesterday is past
      await nights.read('isDayDisabled', toIsoDate(day(-1))).should.be.true()
    }

    const start = toIsoDate(day(1))
    await nights.select(start)
    await nights.goTo(toIsoDate(day(1)))
    // the first night is too close to be the last
    await nights.read('isDayDisabled', start).should.be.true()
    await nights.goTo(toIsoDate(day(9)))
    // eight nights is too many
    await nights.read('isDayDisabled', toIsoDate(day(9))).should.be.true()

    await nights.select(toIsoDate(day(4)))
    const range = { from: day(1), to: day(4) }
    await nights
      .read('summary')
      .should.equal(formatDateRange(range, { locale: 'en-US', format: { dateStyle: 'medium' } }))
    await a11yAudit()
  })
})
