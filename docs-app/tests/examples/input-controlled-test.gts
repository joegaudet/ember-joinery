import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { find, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputHarness, the } from '@ember-joinery/test-support'
import InputControlled from 'docs-app/examples/input-controlled'

module('Example | input-controlled', function (hooks) {
  setupRenderingTest(hooks)

  test('the parent owns the username, and keeps it lower case without spaces', async function () {
    await render(<template><InputControlled /></template>)
    const username = new InputHarness('username')
    const profile = () => find('[data-test-username]')!.textContent!.trim()

    // it shows @value
    await username.read('value').should.equal('ada')
    await username.read('label').should.equal('Username')

    await username.fillIn('Grace Hopper')
    // it shows what the parent made of it
    await username.read('value').should.equal('gracehopper')
    await the(profile()).should.equal('example.com/@gracehopper')
    await a11yAudit()
  })
})
