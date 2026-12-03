import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DocumentHarness, Harness, setupColorScheme, the } from '@ember-joinery/test-support'
import ColorSchemeModeToggle from 'docs-app/examples/color-scheme-mode-toggle'

/** The example's mode toggle: one pressed option, and a line saying what the page is. */
class ModeToggleHarness extends Harness {
  static component = 'mode-toggle'

  /** The option that is pressed: `light`, `dark` or `system`. */
  get chosen() {
    const option = this.parts('option').find(
      button => button.getAttribute('aria-pressed') === 'true',
    )
    return option?.getAttribute('data-test-jn-value')
  }

  get status() {
    return this.part('status').textContent!.trim()
  }

  async choose(preference: 'light' | 'dark' | 'system') {
    await click(this.part('option', preference))
  }
}

module('Example | color-scheme-mode-toggle', function (hooks) {
  setupRenderingTest(hooks)
  // Each test starts with nothing saved, on a system that prefers light.
  const system = setupColorScheme(hooks, { system: 'light' })

  test('it follows the system until you choose, and saves the choice', async function () {
    const page = new DocumentHarness()
    await render(<template><ColorSchemeModeToggle /></template>)
    const toggle = new ModeToggleHarness()
    await toggle.read('status').should.equal('The page is light.')
    // System is the default
    await toggle.read('chosen').should.equal('system')

    system.setSystem('dark')
    await settled()
    // the OS switched to dark mode
    await toggle.read('status').should.equal('The page is dark.')
    await page.classesOf('html').should.include('dark')

    await toggle.choose('light')
    await toggle.read('chosen').should.equal('light')
    await toggle.read('status').should.equal('The page is light.')
    await page.classesOf('html').should.not.include('dark')
    // saved for the next visit
    await the(system.stored).should.equal('light')
    await a11yAudit()
  })
})
