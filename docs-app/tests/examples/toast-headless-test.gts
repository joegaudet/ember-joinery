import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ToasterHarness, setupToaster } from '@ember-joinery/test-support'
import ToastHeadless from 'docs-app/examples/toast-headless'

module('Example | toast-headless', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('its own Toaster shows the saving toast, then the outcome', async function (assert) {
    await render(<template><ToastHeadless /></template>)
    await click('button')

    const toaster = new ToasterHarness()
    await toaster.read('label').should.equal('Saving alt+T')
    await toaster.read('positions').should.eql(['bottom-center'])
    const toast = toaster.toast()
    await toast.read('isLoading').should.be.true()
    await toast.read('title').should.equal('Saving…')

    await toaster.waitForToast('Saved')
    // the same toast, now the outcome
    await toast.read('type').should.equal('success')
    assert.dom(toast.icon!.querySelector('svg')).exists("sonner's own success icon")
    await a11yAudit()
  })
})
