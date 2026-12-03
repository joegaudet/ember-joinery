import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { find, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyH2 from 'docs-app/examples/typography-h2'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.
module('Example | typography-h2', function (hooks) {
  setupRenderingTest(hooks)

  test('a section heading with a rule under it', async function (assert) {
    await render(<template><TypographyH2 /></template>)
    assert.dom('h2').hasText('The People of the Kingdom')
    const style = getComputedStyle(find('h2')!)
    // text-3xl
    await the(style.fontSize).should.equal('30px')
    // font-semibold
    await the(style.fontWeight).should.equal('600')
    // border-b
    await the(style.borderBottomWidth).should.equal('1px')
    // pb-2
    await the(style.paddingBottom).should.equal('8px')
    // first:mt-0
    await the(style.marginTop).should.equal('0px')
    await a11yAudit()
  })
})
