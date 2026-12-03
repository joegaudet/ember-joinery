import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DialogHarness, tab, the } from '@ember-joinery/test-support'
import DialogScrollableContent from 'docs-app/examples/dialog-scrollable-content'

module('Example | dialog-scrollable-content', function (hooks) {
  setupRenderingTest(hooks)

  test('the text scrolls under the header, and a keyboard can reach it', async function (assert) {
    await render(<template><DialogScrollableContent /></template>)
    const dialog = new DialogHarness()
    await dialog.open()
    const scroller = dialog.content!.querySelector('.overflow-y-auto')!
    // it scrolls
    await the(scroller.scrollHeight > scroller.clientHeight).should.be.true()
    assert.dom(scroller).isFocused('the scrolling text takes focus first')
    await tab()
    // then the close button
    await dialog.isFocusedAt('closeButton').should.be.true()
    await a11yAudit()

    await dialog.close()
    await dialog.read('isOpen').should.be.false()
    await a11yAudit()
  })
})
