import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CommandDialogHarness, the } from '@ember-joinery/test-support'
import CommandHeadlessDialog from 'docs-app/examples/command-headless-dialog'

module('Example | command-headless-dialog', function (hooks) {
  setupRenderingTest(hooks)

  test('⌘K opens the palette, and choosing a command closes it', async function (assert) {
    await render(<template><CommandHeadlessDialog /></template>)
    const palette = new CommandDialogHarness()
    await palette.read('isOpen').should.be.false()

    await palette.pressHotkey('mod+k')
    await palette.read('isOpen').should.be.true()
    await palette.read('label').should.equal('Command Palette')
    await palette.command.read('hasFocus').should.be.true()
    // @overlayClass
    await the(palette.overlay!.classList.contains('bg-black/40')).should.be.true()
    await a11yAudit()

    await palette.command.search('theme')
    await palette.command.press('Enter')
    await palette.read('isOpen').should.be.false()
    assert.dom('[data-test-ran]').hasText('Toggle Theme')

    await click('button')
    // the button opens it too
    await palette.read('isOpen').should.be.true()
    await palette.pressEscape()
    await palette.read('isOpen').should.be.false()
    assert.dom('button').isFocused()
    await a11yAudit()
  })
})
