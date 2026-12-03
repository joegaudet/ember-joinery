import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, the } from '@ember-joinery/test-support'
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

const stylesheet = () => document.head.querySelector('style[data-test-head-stylesheet]')

module('Example | head-stylesheet', function (hooks) {
  setupRenderingTest(hooks)

  test('the stylesheet is in <head> while it is wanted', async function () {
    await render(<template><HeadStylesheet /></template>)
    const contrast = new ContrastHarness()
    await contrast.read('isOn').should.be.false()
    await the(Boolean(stylesheet())).should.be.false()
    await contrast.read('outlined').should.be.false()

    await contrast.toggle()
    await contrast.read('isOn').should.be.true()
    // in <head>
    await the(Boolean(stylesheet())).should.be.true()
    // and styling the page
    await contrast.read('outlined').should.be.true()

    await contrast.toggle()
    // gone again
    await the(Boolean(stylesheet())).should.be.false()
    await contrast.read('outlined').should.be.false()
    await a11yAudit()
  })
})
