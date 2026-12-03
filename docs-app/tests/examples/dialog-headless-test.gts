import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DialogHarness, tab } from '@ember-joinery/test-support'
import DialogHeadless from 'docs-app/examples/dialog-headless'

/** The dialog, with the field and the Save button of its own content. */
class HeadlessDialog extends DialogHarness {
  get field(): HTMLInputElement | null {
    return this.content?.querySelector('input') ?? null
  }

  get save(): HTMLButtonElement {
    return this.content!.querySelectorAll('button')[1]!
  }

  async pressSave(): Promise<void> {
    await click(this.save)
  }
}

module('Example | dialog-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('the behaviour, with your own look', async function () {
    await render(<template><DialogHeadless /></template>)
    const dialog = new HeadlessDialog()
    await dialog.open()

    await dialog.read('isInTopLayer').should.be.true()
    await dialog.read('isModal').should.be.true()
    await dialog.read('label').should.equal('Edit profile')
    // focus moves to the field
    await dialog.isFocusedAt('field').should.be.true()
    await tab()
    await tab()
    await tab()
    // and Tab goes round
    await dialog.isFocusedAt('field').should.be.true()
    await a11yAudit()

    await dialog.pressSave()
    // Save is a Close part
    await dialog.read('isOpen').should.be.false()
    await dialog.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })
})
