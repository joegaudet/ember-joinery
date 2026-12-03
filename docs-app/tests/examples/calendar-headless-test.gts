import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CalendarHarness, Harness } from '@ember-joinery/test-support'
import CalendarHeadless from 'docs-app/examples/calendar-headless'

/** The rendered example, with the line that counts the days off. */
class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  get summary(): HTMLParagraphElement | null {
    return this.element.querySelector('p')
  }
}

module('Example | calendar-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('up to five weekdays, with classes of its own', async function () {
    await render(<template><CalendarHeadless /></template>)
    const calendar = new CalendarHarness()
    const example = new Example()
    await calendar.classesOf().should.include('rounded-lg')
    await calendar.classesOf().should.not.include('rdp-root')
    await calendar.read('mode').should.equal('multiple')

    const now = new Date()
    const weekdays = Array.from(
      { length: 28 },
      (_, i) => new Date(now.getFullYear(), now.getMonth(), i + 1),
    )
      .filter(date => date.getDay() !== 0 && date.getDay() !== 6)
      .slice(0, 6)
    const weekend = Array.from(
      { length: 7 },
      (_, i) => new Date(now.getFullYear(), now.getMonth(), i + 1),
    ).find(date => date.getDay() === 6)!
    // weekends are disabled
    await calendar.read('isDisabled', weekend).should.be.true()
    await calendar.selectAll(...weekdays.slice(0, 2))
    await example.textOf('summary').should.equal('2 days off')
    await calendar.selectAll(...weekdays.slice(2, 5))
    await calendar.read('selectedDays').should.have.length(5)
    await calendar.select(weekdays[5]!)
    // a sixth starts again, past @max
    await example.textOf('summary').should.equal('1 day off')
    await a11yAudit()
  })
})
