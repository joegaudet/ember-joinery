import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AppShellHarness, ButtonHarness } from '@ember-joinery/test-support'
import AppShellDemo from 'docs-app/examples/app-shell-demo'

module('Example | app-shell-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a header over a sidebar, the content and an aside', async function (assert) {
    await render(<template><AppShellDemo /></template>)
    const shell = new AppShellHarness()
    assert.strictEqual(shell.layout, 'default')
    assert.dom(shell.header).includesText('Acme')
    assert.strictEqual(shell.find(ButtonHarness).label, 'Notifications')
    assert.dom(shell.sidebar).hasAttribute('aria-label', 'Main')
    assert
      .dom(shell.sidebar.querySelector('[aria-current="page"]'))
      .hasText('Home', 'the current link is marked')
    assert.dom(shell.main.querySelector('h1')).hasText('Orders')
    assert.dom(shell.aside).includesText('Activity')

    await shell.skipToMain()
    assert.true(shell.mainHasFocus, 'the skip link goes to the content')
    await a11yAudit()
  })
})
