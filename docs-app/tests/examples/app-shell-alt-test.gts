import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AppShellHarness } from '@ember-joinery/test-support'
import AppShellAlt from 'docs-app/examples/app-shell-alt'

module('Example | app-shell-alt', function (hooks) {
  setupRenderingTest(hooks)

  test('the sidebar runs the full height, beside the header', async function (assert) {
    await render(<template><AppShellAlt /></template>)
    const shell = new AppShellHarness()
    assert.strictEqual(shell.layout, 'alt')
    const top = (element: Element) => element.getBoundingClientRect().top
    assert.ok(Math.abs(top(shell.sidebar) - top(shell.header)) <= 1, 'they start together')
    assert.ok(
      shell.sidebar.getBoundingClientRect().right <= shell.header.getBoundingClientRect().left + 1,
      'the header is beside the sidebar',
    )
    await a11yAudit()
  })
})
