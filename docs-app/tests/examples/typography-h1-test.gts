import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { find, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyH1 from 'docs-app/examples/typography-h1'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.
module('Example | typography-h1', function (hooks) {
  setupRenderingTest(hooks)

  test('a centred, extra-bold page title', async function (assert) {
    await render(<template><TypographyH1 /></template>)
    assert.dom('h1').hasText('Taxing Laughter: The Joke Tax Chronicles')
    const style = getComputedStyle(find('h1')!)
    // text-4xl
    await the(style.fontSize).should.equal('36px')
    // font-extrabold
    await the(style.fontWeight).should.equal('800')
    await the(style.textAlign).should.equal('center')
    // tracking-tight
    await the(style.letterSpacing).should.equal('-0.9px')
    // text-balance
    await the(style.textWrapStyle).should.equal('balance')
    // scroll-m-20
    await the(style.scrollMarginTop).should.equal('80px')
    await a11yAudit()
  })
})
