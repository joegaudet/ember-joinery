import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, DialogHarness, the } from '@ember-joinery/test-support'
import DialogStickyFooter from 'docs-app/examples/dialog-sticky-footer'

/** The dialog, with its scrolled text and its footer. */
class StickyFooterDialog extends DialogHarness {
  /** The box that scrolls the text. */
  get scroller(): HTMLElement {
    return this.content!.querySelector('.overflow-y-auto')!
  }

  /** Whether the text is taller than its box. */
  get overflows(): boolean {
    return this.scroller.scrollHeight > this.scroller.clientHeight
  }

  /** The footer. */
  get footer(): HTMLElement {
    return this.content!.querySelector('[data-slot="dialog-footer"]')!
  }
}

module('Example | dialog-sticky-footer', function (hooks) {
  setupRenderingTest(hooks)

  test('the content scrolls, and the footer stays in view', async function () {
    await render(<template><DialogStickyFooter /></template>)
    const dialog = new StickyFooterDialog()
    await dialog.open()
    await dialog.read('label').should.equal('Sticky Footer')

    // the text is taller than its box
    await dialog.read('overflows').should.be.true()
    const footer = await dialog.boxOf('footer')
    // the footer is on screen
    await the(footer.bottom <= window.innerHeight).should.be.true()
    await a11yAudit()

    const close = dialog.findAll(ButtonHarness).find(button => button.text === 'Close')!
    await close.click()
    // the footer's Close closes it
    await dialog.read('isOpen').should.be.false()
    await a11yAudit()
  })
})
