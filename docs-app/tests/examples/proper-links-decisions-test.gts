import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness } from '@ember-joinery/test-support'
import ProperLinksDecisions from 'docs-app/examples/proper-links-decisions'

class DecisionsHarness extends Harness {
  static component = 'link-decisions'

  decision(label: string) {
    return this.part('link', label).querySelector('[data-test-jn-part="decision"]')!.textContent
  }
}

module('Example | proper-links-decisions', function (hooks) {
  setupRenderingTest(hooks)

  test('the router takes links to the app; the browser keeps the rest', async function () {
    await render(<template><ProperLinksDecisions /></template>)
    const table = new DecisionsHarness()
    await table.read('decision', 'A page in the app').should.equal('The router')
    await table.read('decision', 'A heading on this page').should.equal('The browser')
    await table.read('decision', 'In a new tab').should.equal('The browser')
    await table.read('decision', 'A download').should.equal('The browser')
    await table.read('decision', 'Another site').should.equal('The browser')
    await a11yAudit()
  })
})
