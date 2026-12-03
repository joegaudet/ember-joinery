import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { find, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyH4 from 'docs-app/examples/typography-h4'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.
module('Example | typography-h4', function (hooks) {
  setupRenderingTest(hooks)

  test('a minor heading', async function (assert) {
    await render(<template><TypographyH4 /></template>)
    assert.dom('h4').hasText('People stopped telling jokes')
    const style = getComputedStyle(find('h4')!)
    // text-xl
    await the(style.fontSize).should.equal('20px')
    // font-semibold
    await the(style.fontWeight).should.equal('600')
    await a11yAudit()
  })
})
