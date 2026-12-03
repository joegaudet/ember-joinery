import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DocumentHarness, TabBarHarness, tab } from '@ember-joinery/test-support'
import TabBarDemo from 'docs-app/examples/tab-bar-demo'

/** The example's page: the heading of the section on show. It is beside the bar, not in it. */
class ExamplePage extends DocumentHarness {
  get sectionHeading(): HTMLHeadingElement | null {
    return getRootElement().querySelector('h3')
  }
}

module('Example | tab-bar-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('three sections, and a click moves the current one', async function () {
    await render(<template><TabBarDemo /></template>)
    const bar = new TabBarHarness()
    await bar.read('label').should.equal('Tabs')
    await bar.read('variant').should.equal('bar')
    await bar.read('labels').should.eql(['Home', 'Inbox', 'Settings'])
    await bar.read('current').should.equal('Home')
    await bar.select('Inbox')
    await bar.read('current').should.equal('Inbox')
    await new ExamplePage().textOf('sectionHeading').should.equal('Inbox')
    await a11yAudit()
  })

  test('Tab reaches the first link', async function () {
    await render(<template><TabBarDemo /></template>)
    await tab()
    const bar = new TabBarHarness()
    await bar.isFocusedAt(bar.items[0]!).should.be.true()
    await a11yAudit()
  })
})
