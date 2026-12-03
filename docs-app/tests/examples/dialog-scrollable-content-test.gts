import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DialogHarness, tab } from '@ember-joinery/test-support'
import DialogScrollableContent from 'docs-app/examples/dialog-scrollable-content'

/** The dialog, with the text that scrolls in it. */
class Dialog extends DialogHarness {
  get scroller(): HTMLElement | null {
    return this.content?.querySelector<HTMLElement>('.overflow-y-auto') ?? null
  }

  /** Whether the text is taller than its box. */
  get scrolls(): boolean {
    const scroller = this.scroller
    return Boolean(scroller && scroller.scrollHeight > scroller.clientHeight)
  }
}

module('Example | dialog-scrollable-content', function (hooks) {
  setupRenderingTest(hooks)

  test('the text scrolls under the header, and a keyboard can reach it', async function () {
    await render(<template><DialogScrollableContent /></template>)
    const dialog = new Dialog()
    await dialog.open()
    // it scrolls
    await dialog.read('scrolls').should.be.true()
    // the scrolling text takes focus first
    await dialog.isFocusedAt('scroller').should.be.true()
    await tab()
    // then the close button
    await dialog.isFocusedAt('closeButton').should.be.true()
    await a11yAudit()

    await dialog.close()
    await dialog.read('isOpen').should.be.false()
    await a11yAudit()
  })
})
