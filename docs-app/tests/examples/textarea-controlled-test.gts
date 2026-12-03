import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { find, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, TextareaHarness, the } from '@ember-joinery/test-support'
import TextareaControlled from 'docs-app/examples/textarea-controlled'

module('Example | textarea-controlled', function (hooks) {
  setupRenderingTest(hooks)

  test('the parent owns the message: it counts it, and clears it', async function () {
    await render(<template><TextareaControlled /></template>)
    const message = new TextareaHarness('message')
    const left = () => find('[data-test-left]')!.textContent!.trim()

    await message.read('label').should.equal('Message')
    await the(left()).should.equal('280')
    await message.fillIn('Hello')
    // @onValueChange told the parent
    await the(left()).should.equal('275')

    await new ButtonHarness('clear').click()
    // and @value empties it
    await message.read('value').should.equal('')
    await the(left()).should.equal('280')
    await a11yAudit()
  })
})
