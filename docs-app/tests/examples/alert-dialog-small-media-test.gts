import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AlertDialogHarness, IconHarness, the } from '@ember-joinery/test-support'
import AlertDialogSmallMedia from 'docs-app/examples/alert-dialog-small-media'

module('Example | alert-dialog-small-media', function (hooks) {
  setupRenderingTest(hooks)

  test('small, with a centred icon above its title', async function () {
    await render(<template><AlertDialogSmallMedia /></template>)
    const alert = new AlertDialogHarness()
    await alert.open()
    await alert.attributeOf('content', 'data-size').should.equal('sm')
    await alert.read('label').should.equal('Allow accessory to connect?')

    const media = alert.find(IconHarness).element.parentElement!.getBoundingClientRect()
    const content = alert.content!.getBoundingClientRect()
    // the icon is centred
    await the(
      Math.abs(media.left + media.width / 2 - (content.left + content.width / 2)) <= 1,
    ).should.be.true()
    await a11yAudit()

    await alert.cancel()
    await alert.read('isOpen').should.be.false()
    await a11yAudit()
  })
})
