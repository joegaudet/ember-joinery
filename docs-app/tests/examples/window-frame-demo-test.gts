import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  StatusBarHarness,
  TitleBarHarness,
  ToolbarHarness,
  WindowFrameHarness,
  child,
} from '@ember-joinery/test-support'
import WindowFrameDemo from 'docs-app/examples/window-frame-demo'

/** The inbox window: a page object, with the title bar over the sidebar and the one over the body. */
class InboxWindow extends WindowFrameHarness {
  @child(TitleBarHarness, { index: 0 }) declare sidebarBar: TitleBarHarness
  @child(TitleBarHarness, { index: 1 }) declare mainBar: TitleBarHarness
}

module('Example | window-frame-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a mock window with a full-height sidebar, a body and a status bar', async function (assert) {
    await render(<template><WindowFrameDemo /></template>)
    const frame = new InboxWindow()
    const { sidebarBar, mainBar } = frame

    assert.strictEqual(frame.label, 'Inbox')
    assert.strictEqual(frame.variant, 'window')
    assert.false(frame.isFill)
    assert.true(frame.hasFullHeightSidebar)
    assert.ok(sidebarBar.trafficLights, 'the mock controls are over the sidebar')
    assert.ok(frame.sidebar.contains(sidebarBar.element))
    assert.strictEqual(mainBar.title, 'Inbox')
    assert.deepEqual(mainBar.find(ToolbarHarness).labels, ['Reply', 'Archive'])
    assert.dom(frame.body).containsText('Welcome to Joinery')
    assert.deepEqual(frame.find(StatusBarHarness).items, ['3 messages', 'Updated now'])
    assert.strictEqual(
      Math.round(frame.sidebar.getBoundingClientRect().top),
      Math.round(frame.titleBar.getBoundingClientRect().top),
      'the sidebar runs beside the title bar',
    )
    await a11yAudit()
  })
})
