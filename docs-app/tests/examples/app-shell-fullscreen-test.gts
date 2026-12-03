import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AppShellHarness, the } from '@ember-joinery/test-support'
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
    await shell.read('isFullscreen').should.be.true()
    await shell.attributeOf('element', 'data-jn-material').should.equal('glass')
    await shell.styleOf('main', 'overflow-y').should.equal('auto')
    // the photos overflow the content
    await the(shell.main.scrollHeight > shell.main.clientHeight).should.be.true()
    for (const bar of [shell.header, shell.footer]) {
      assert.dom(bar).hasClass('jn-material').hasAttribute('data-scroll-edge', 'soft')
      // the bar blurs what scrolls under it
      await the(getComputedStyle(bar, '::before').backdropFilter.includes('blur')).should.be.true()
    }
    // the current tab is marked
    await shell.textOf('currentTab').should.equal('Home')
    await a11yAudit()
  })
})
