import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AlertHarness, the } from '@ember-joinery/test-support'
import AlertColors from 'docs-app/examples/alert-colors'

module('Example | alert-colors', function (hooks) {
  setupRenderingTest(hooks)

  test('utility classes give it amber colours, over its own', async function () {
    await render(<template><AlertColors /></template>)
    const alert = new AlertHarness()
    await alert.read('title').should.equal('Your subscription will expire in 3 days.')
    await alert.read('variant').should.equal('default')
    const probe = document.createElement('span')
    probe.className = 'bg-amber-50 text-amber-900 border-amber-200'
    alert.element.append(probe)
    const amber = getComputedStyle(probe)
    const style = getComputedStyle(alert.element)
    // bg-amber-50 wins
    await the(style.backgroundColor).should.equal(amber.backgroundColor)
    // text-amber-900 wins
    await the(style.color).should.equal(amber.color)
    // border-amber-200 wins
    await the(style.borderTopColor).should.equal(amber.borderTopColor)
    probe.remove()
    await a11yAudit()
  })
})
