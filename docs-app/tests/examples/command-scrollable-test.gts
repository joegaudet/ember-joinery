import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, CommandDialogHarness, the } from '@ember-joinery/test-support'
import CommandManyItems from 'docs-app/examples/command-scrollable'

module('Example | command-scrollable', function (hooks) {
  setupRenderingTest(hooks)

  test('a long list scrolls, and the selection stays in view', async function () {
    await render(<template><CommandManyItems /></template>)
    await new ButtonHarness().click()
    const command = new CommandDialogHarness().command
    await command.read('headings').should.eql(['Navigation', 'Actions', 'View', 'Account', 'Tools'])
    await command.read('status').should.equal('23 results')
    const list = command.list
    // the list scrolls
    await the(list.scrollHeight > list.clientHeight).should.be.true()
    await the(list.scrollTop).should.equal(0)
    await a11yAudit()

    await command.press('End')
    await command.read('selected').should.equal('Code Editor')
    // the last item scrolled into view
    await the(list.scrollTop > 0).should.be.true()
    const item = command.item('Code Editor').getBoundingClientRect()
    const box = list.getBoundingClientRect()
    // all of it
    await the(item.bottom <= box.bottom + 1).should.be.true()

    await command.press('Home')
    // and back to the top, heading and all
    await the(list.scrollTop).should.equal(0)
    await a11yAudit()
  })
})
