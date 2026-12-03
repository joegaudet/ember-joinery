import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CommandDialogHarness, DocumentHarness } from '@ember-joinery/test-support'
import CommandHeadlessDialog from 'docs-app/examples/command-headless-dialog'

/** The example's page: the button that opens the palette, and the line that shows the command that ran. */
class ExamplePage extends DocumentHarness {
  get openButton(): HTMLButtonElement {
    return getRootElement().querySelector('button')!
  }

  get ran(): HTMLElement | null {
    return getRootElement().querySelector('[data-test-ran]')
  }
}

module('Example | command-headless-dialog', function (hooks) {
  setupRenderingTest(hooks)

  test('⌘K opens the palette, and choosing a command closes it', async function () {
    await render(<template><CommandHeadlessDialog /></template>)
    const palette = new CommandDialogHarness()
    const page = new ExamplePage()
    await palette.read('isOpen').should.be.false()

    await palette.pressHotkey('mod+k')
    await palette.read('isOpen').should.be.true()
    await palette.read('label').should.equal('Command Palette')
    await palette.command.read('hasFocus').should.be.true()
    // @overlayClass
    await palette.classesOf('overlay').should.include('bg-black/40')
    await a11yAudit()

    await palette.command.search('theme')
    await palette.command.press('Enter')
    await palette.read('isOpen').should.be.false()
    await page.textOf('ran').should.equal('Toggle Theme')

    await click(page.openButton)
    // the button opens it too
    await palette.read('isOpen').should.be.true()
    await palette.pressEscape()
    await palette.read('isOpen').should.be.false()
    await page.isFocusedAt('openButton').should.be.true()
    await a11yAudit()
  })
})
