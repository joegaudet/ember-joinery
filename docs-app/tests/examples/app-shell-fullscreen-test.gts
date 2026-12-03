import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AppShellHarness } from '@ember-joinery/test-support'
import AppShellFullscreen from 'docs-app/examples/app-shell-fullscreen'

/** The photos app's shell: a page object, with the current tab of its footer. */
class Photos extends AppShellHarness {
  /** The tab in the footer that has `aria-current="page"`. */
  get currentTab(): HTMLElement | null {
    return this.footer.querySelector('[aria-current="page"]')
  }
}

module('Example | app-shell-fullscreen', function (hooks) {
  setupRenderingTest(hooks)

  test('only the content scrolls, under glass bars', async function (assert) {
    await render(<template><AppShellFullscreen /></template>)
    const shell = new Photos()
    assert.true(shell.isFullscreen)
    assert.dom(shell.element).hasAttribute('data-jn-material', 'glass')
    assert.strictEqual(getComputedStyle(shell.main).overflowY, 'auto')
    assert.ok(shell.main.scrollHeight > shell.main.clientHeight, 'the photos overflow the content')
    for (const bar of [shell.header, shell.footer]) {
      assert.dom(bar).hasClass('jn-material').hasAttribute('data-scroll-edge', 'soft')
      assert.true(
        getComputedStyle(bar, '::before').backdropFilter.includes('blur'),
        'the bar blurs what scrolls under it',
      )
    }
    assert.dom(shell.currentTab).hasText('Home', 'the current tab is marked')
    await a11yAudit()
  })
})
