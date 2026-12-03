import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, the } from '@ember-joinery/test-support'
import ButtonAsChild from 'docs-app/examples/button-aschild'

module('Example | button-aschild', function (hooks) {
  setupRenderingTest(hooks)

  test('a link that looks like a button', async function (assert) {
    await render(<template><ButtonAsChild /></template>)
    const login = new ButtonHarness()
    assert.dom(login.element).hasTagName('a').hasAttribute('href', '/login')
    await login.read('label').should.equal('Login')
    // the link and nothing else
    await the(getRootElement().textContent!.trim()).should.equal('Login')
    await login.read('variant').should.equal('default')
    // styled as a button
    await login.styleOf('element', 'display').should.equal('inline-flex')
    await a11yAudit()
  })
})
