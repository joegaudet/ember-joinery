import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { session, type MemoryAdapter } from '@ember-joinery/auth'
import { AlertHarness, ButtonHarness } from '@ember-joinery/test-support'
import AuthConfirmWithPasskeyExample from 'docs-app/examples/auth-confirm-with-passkey'

module('Example | auth-confirm-with-passkey', function (hooks) {
  setupRenderingTest(hooks)

  test('a passkey confirms the delete, and a closed prompt keeps the draft', async function () {
    await render(<template><AuthConfirmWithPasskeyExample /></template>)
    const adapter = session(this.owner).adapter as MemoryAdapter
    const remove = new ButtonHarness({ name: 'delete' })
    const outcome = new AlertHarness({ name: 'outcome' })

    adapter.nextPasskey = 'cancel'
    await remove.click()
    await outcome.read('title').should.equal('Draft kept')
    await outcome.read('description').should.equal('You closed the prompt.')
    await a11yAudit()

    adapter.nextPasskey = 'ok'
    await remove.click()
    await outcome.read('title').should.equal('Draft deleted')
    await outcome.read('role').should.equal('status')
    await a11yAudit()
  })

  test('a passkey that the site does not accept keeps the draft', async function () {
    await render(<template><AuthConfirmWithPasskeyExample /></template>)
    const adapter = session(this.owner).adapter as MemoryAdapter
    adapter.nextPasskey = 'refuse'
    await new ButtonHarness({ name: 'delete' }).click()
    const outcome = new AlertHarness({ name: 'outcome' })
    await outcome.read('description').should.equal('The site did not accept that passkey.')
    await a11yAudit()
  })
})
