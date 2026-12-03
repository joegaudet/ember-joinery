import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SeparatorHarness, the } from '@ember-joinery/test-support'
import SeparatorDemo from 'docs-app/examples/separator-demo'

module('Example | separator-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a line between a heading and its text, which assistive technology skips', async function () {
    await render(<template><SeparatorDemo /></template>)
    const separator = new SeparatorHarness()
    await separator.read('orientation').should.equal('horizontal')
    await separator.read('isDecorative').should.be.true()
    const line = getComputedStyle(separator.element)
    await the(line.height).should.equal('1px')
    // the full width of the column
    await the(line.width).should.equal(getComputedStyle(separator.element.parentElement!).width)
    await the(
      getRootElement().textContent!.includes('The Foundation for your Design System'),
    ).should.be.true()
    await a11yAudit()
  })
})
