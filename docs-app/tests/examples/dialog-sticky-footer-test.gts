import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, DialogHarness, the } from '@ember-joinery/test-support'
import DialogStickyFooter from 'docs-app/examples/dialog-sticky-footer'

module('Example | dialog-sticky-footer', function (hooks) {
  setupRenderingTest(hooks)

  test('the content scrolls, and the footer stays in view', async function () {
    await render(<template><DialogStickyFooter /></template>)
    const dialog = new DialogHarness()
    await dialog.open()
    await dialog.read('label').should.equal('Sticky Footer')

    const scroller = dialog.content!.querySelector('.overflow-y-auto')!
    // the text is taller than its box
    await the(scroller.scrollHeight > scroller.clientHeight).should.be.true()
    const footer = dialog.content!.querySelector('[data-slot="dialog-footer"]')!
    // the footer is on screen
    await the(footer.getBoundingClientRect().bottom <= window.innerHeight).should.be.true()
    await a11yAudit()

    const close = dialog.findAll(ButtonHarness).find(button => button.text === 'Close')!
    await close.click()
    // the footer's Close closes it
    await dialog.read('isOpen').should.be.false()
    await a11yAudit()
  })
})
