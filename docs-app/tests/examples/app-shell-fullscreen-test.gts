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

  /** Whether the content holds more than it shows. */
  get contentOverflows(): boolean {
    return this.main.scrollHeight > this.main.clientHeight
  }
}

module('Example | app-shell-fullscreen', function (hooks) {
  setupRenderingTest(hooks)

  test('only the content scrolls, under glass bars', async function () {
    await render(<template><AppShellFullscreen /></template>)
    const shell = new Photos()
    await shell.read('isFullscreen').should.be.true()
    await shell.attributeOf('element', 'data-jn-material').should.equal('glass')
    await shell.styleOf('main', 'overflow-y').should.equal('auto')
    // the photos overflow the content
    await shell.read('contentOverflows').should.be.true()
    for (const bar of [shell.header, shell.footer]) {
      await shell.classesOf(bar).should.include('jn-material')
      await shell.attributeOf(bar, 'data-scroll-edge').should.equal('soft')
      // the bar blurs what scrolls under it
      await shell.styleOf(bar, 'backdrop-filter', '::before').should.include('blur')
    }
    // the current tab is marked
    await shell.textOf('currentTab').should.equal('Home')
    await a11yAudit()
  })
})
