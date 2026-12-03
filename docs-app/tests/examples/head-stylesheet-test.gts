import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DocumentHarness, Harness } from '@ember-joinery/test-support'
import HeadStylesheet from 'docs-app/examples/head-stylesheet'

class ContrastHarness extends Harness {
  static component = 'contrast'

  get isOn() {
    return this.part('toggle').getAttribute('aria-pressed') === 'true'
  }

  get outlined() {
    return getComputedStyle(this.part('text')).outlineStyle === 'solid'
  }

  async toggle() {
    await click(this.part('toggle'))
  }
}

/** The page, with the example's stylesheet in `<head>`. */
class Page extends DocumentHarness {
  /** The example's stylesheet, or `null` when it is not in `<head>`. */
  get stylesheet(): HTMLStyleElement | null {
    return document.head.querySelector('style[data-test-head-stylesheet]')
  }
}

module('Example | head-stylesheet', function (hooks) {
  setupRenderingTest(hooks)

  test('the stylesheet is in <head> while it is wanted', async function () {
    await render(<template><HeadStylesheet /></template>)
    const contrast = new ContrastHarness()
    const page = new Page()
    await contrast.read('isOn').should.be.false()
    await page.locate('stylesheet').should.be.absent()
    await contrast.read('outlined').should.be.false()

    await contrast.toggle()
    await contrast.read('isOn').should.be.true()
    // in <head>
    await page.locate('stylesheet').should.not.be.absent()
    // and styling the page
    await contrast.read('outlined').should.be.true()

    await contrast.toggle()
    // gone again
    await page.locate('stylesheet').should.be.absent()
    await contrast.read('outlined').should.be.false()
    await a11yAudit()
  })
})
