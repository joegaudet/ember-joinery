import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AppShellHarness, the } from '@ember-joinery/test-support'
import AppShellAlt from 'docs-app/examples/app-shell-alt'

module('Example | app-shell-alt', function (hooks) {
  setupRenderingTest(hooks)

  test('the sidebar runs the full height, beside the header', async function () {
    await render(<template><AppShellAlt /></template>)
    const shell = new AppShellHarness()
    await shell.read('layout').should.equal('alt')
    const top = (element: Element) => element.getBoundingClientRect().top
    // they start together
    await the(Math.abs(top(shell.sidebar) - top(shell.header)) <= 1).should.be.true()
    // the header is beside the sidebar
    await the(
      shell.sidebar.getBoundingClientRect().right <= shell.header.getBoundingClientRect().left + 1,
    ).should.be.true()
    await a11yAudit()
  })
})
