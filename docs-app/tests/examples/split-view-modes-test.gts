import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SplitViewHarness, pressKey } from '@ember-joinery/test-support'
import SplitViewModes from 'docs-app/examples/split-view-modes'

const box = (element: Element) => element.getBoundingClientRect()

module('Example | split-view-modes', function (hooks) {
  setupRenderingTest(hooks)

  test('overlay: the sidebar comes over the detail, and Escape closes it', async function (assert) {
    await render(
      <template>
        <div style="width: 900px"><SplitViewModes /></div>
      </template>,
    )
    const view = new SplitViewHarness('overlay')

    assert.strictEqual(view.sidebarLayout, 'hidden')
    await view.toggleSidebar()
    assert.strictEqual(view.sidebarLayout, 'overlaid')
    assert.ok(view.backdrop)
    assert.dom(view.sidebar).isFocused()
    await a11yAudit()
    await pressKey('Escape')
    assert.strictEqual(view.sidebarLayout, 'hidden')
    assert.dom(view.sidebarToggle).isFocused()
  })

  test('displace: the sidebar pushes the detail off the edge', async function (assert) {
    await render(
      <template>
        <div style="width: 900px"><SplitViewModes /></div>
      </template>,
    )
    const view = new SplitViewHarness('displace')

    await view.toggleSidebar()
    assert.strictEqual(view.sidebarLayout, 'displaced')
    assert.ok(box(view.detail).right > box(view.element).right + 50)
    await a11yAudit()
  })
})
