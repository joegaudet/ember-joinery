import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AppShellHarness, ButtonHarness, child } from '@ember-joinery/test-support'
import AppShellDemo from 'docs-app/examples/app-shell-demo'

/** The shop's shell: a page object, with its button, its current link and its heading. */
class Shop extends AppShellHarness {
  @child(ButtonHarness) declare notifications: ButtonHarness

  /** The link in the sidebar that has `aria-current="page"`. */
  get currentLink(): HTMLElement | null {
    return this.sidebar.querySelector('[aria-current="page"]')
  }

  /** The heading of the content. */
  get heading(): HTMLElement | null {
    return this.main.querySelector('h1')
  }
}

module('Example | app-shell-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a header over a sidebar, the content and an aside', async function (assert) {
    await render(<template><AppShellDemo /></template>)
    const shell = new Shop()
    assert.strictEqual(shell.layout, 'default')
    assert.dom(shell.header).includesText('Acme')
    assert.strictEqual(shell.notifications.label, 'Notifications')
    assert.dom(shell.sidebar).hasAttribute('aria-label', 'Main')
    assert.dom(shell.currentLink).hasText('Home', 'the current link is marked')
    assert.dom(shell.heading).hasText('Orders')
    assert.dom(shell.aside).includesText('Activity')

    await shell.skipToMain()
    assert.true(shell.mainHasFocus, 'the skip link goes to the content')
    await a11yAudit()
  })
})
