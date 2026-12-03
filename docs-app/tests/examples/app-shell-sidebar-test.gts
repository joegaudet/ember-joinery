import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AppShellHarness, SidebarHarness } from '@ember-joinery/test-support'
import AppShellSidebar from 'docs-app/examples/app-shell-sidebar'

module('Example | app-shell-sidebar', function (hooks) {
  setupRenderingTest(hooks)

  test("Joinery's Sidebar starts under the shell's header, and its trigger collapses it", async function (assert) {
    await render(<template><AppShellSidebar /></template>)
    const shell = new AppShellHarness()
    const sidebar = new SidebarHarness()
    assert.deepEqual(sidebar.menuButtonLabels, ['Home', 'Inbox', 'Settings'])
    assert.true(shell.header.contains(sidebar.trigger), 'the trigger is in the header')
    assert.strictEqual(
      getComputedStyle(sidebar.container!).top,
      getComputedStyle(shell.header).height,
      'the sidebar starts below the header',
    )
    assert.strictEqual(sidebar.state, 'expanded')
    await sidebar.toggle()
    assert.strictEqual(sidebar.state, 'collapsed')
    assert.strictEqual(sidebar.collapsible, 'icon', 'down to its icons')
    await a11yAudit()
  })
})
