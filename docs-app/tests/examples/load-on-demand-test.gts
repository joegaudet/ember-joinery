import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DocumentHarness, Harness } from '@ember-joinery/test-support'
import LoadOnDemand from 'docs-app/examples/load-on-demand'

class RevenueHarness extends Harness {
  static component = 'revenue'

  get caption() {
    return this.element.querySelector('figcaption')!.textContent!.trim()
  }

  get total() {
    return this.part('total').textContent!.trim()
  }
}

/** The test's page: the loading state, while there is one. */
class ExamplePage extends DocumentHarness {
  get status(): Element | null {
    return getRootElement().querySelector('[role="status"]')
  }
}

module('Example | load-on-demand', function (hooks) {
  setupRenderingTest(hooks)

  test('the summary renders once its code has loaded', async function () {
    await render(<template><LoadOnDemand /></template>)
    // render() waits for the import; the loading state came and went.
    const revenue = new RevenueHarness()
    // with the argument the block gave it
    await revenue.read('caption').should.equal('Revenue in 2026')
    await revenue.read('total').should.equal('$1.2M, up 14%')
    await new ExamplePage().locate('status').should.be.absent()
    await a11yAudit()
  })
})
