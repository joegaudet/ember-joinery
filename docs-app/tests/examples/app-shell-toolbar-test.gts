import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AppShellHarness, SwitchHarness } from '@ember-joinery/test-support'
import AppShellToolbar from 'docs-app/examples/app-shell-toolbar'

const texts = (elements: Element[]) => elements.map(element => element.textContent!.trim())

/** The studio's shell: a page object, with the trigger of its sidebar. */
class Studio extends AppShellHarness {
  /** Whether the header holds the sidebar trigger. */
  get headerHasTrigger(): boolean {
    return this.header.querySelector('[data-sidebar="trigger"]') !== null
  }
}

module('Example | app-shell-toolbar', function (hooks) {
  setupRenderingTest(hooks)

  test('the page actions are in the rail, and in place without it', async function (assert) {
    await render(<template><AppShellToolbar /></template>)
    const shell = new Studio()
    assert.true(shell.hasShellToolbar)
    const rail = shell.shellToolbar
    assert.strictEqual(rail.label, 'Toolbar')
    assert.deepEqual(texts(rail.items), ['New post', 'Refresh'])
    assert.strictEqual(rail.controls.length, 1, 'the sidebar trigger is in the rail')
    assert.false(shell.headerHasTrigger, 'and not in the header')
    await a11yAudit()

    await new SwitchHarness().toggle()
    assert.false(shell.hasShellToolbar)
    assert.dom(shell.main).includesText('New post', 'the actions are in place')
    assert.true(shell.headerHasTrigger, 'the trigger is back in the header')
    await a11yAudit()
  })
})
