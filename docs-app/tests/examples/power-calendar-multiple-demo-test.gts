import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { PowerCalendarHarness } from '@ember-joinery/power-calendar/test-support'
import PowerCalendarMultipleDemo from 'docs-app/examples/power-calendar-multiple-demo'

/** The rendered example as a whole, with the live count under the calendar. */
class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The live text that counts the chosen days. */
  get count(): HTMLElement {
    return this.element.querySelector('p[aria-live]')!
  }
}

module('Example | power-calendar-multiple-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('up to three days, each press adding or removing one', async function () {
    await render(<template><PowerCalendarMultipleDemo /></template>)
    const days = new PowerCalendarHarness('days')
    const example = new Example()

    await days.read('kind').should.equal('multiple')
    await days.read('selected').should.eql(['2026-03-03', '2026-03-10'])
    await example.textOf('count').should.equal('2 of 3 days chosen')

    await days.select('2026-03-17')
    await example.textOf('count').should.equal('3 of 3 days chosen')
    // no fourth
    await days.read('isDayDisabled', '2026-03-24').should.be.true()

    await days.select('2026-03-03')
    await days.read('selected').should.eql(['2026-03-10', '2026-03-17'])
    await days.read('isDayDisabled', '2026-03-24').should.be.false()
    await a11yAudit()
  })
})
