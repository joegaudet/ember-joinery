import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { find, findAll, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import TypographyRtl from 'docs-app/examples/typography-rtl'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.
module('Example | typography-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, the logical classes put the rules and indents on the right', async function (assert) {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><TypographyRtl /></DirectionProvider>
      </template>,
    )
    assert.dom('h1').hasText('فرض الضرائب على الضحك: سجلات ضريبة النكتة')
    await the(findAll('h3')).should.have.length(3)

    const quote = getComputedStyle(find('blockquote')!)
    // border-s-2, on the right
    await the(quote.borderRightWidth).should.equal('2px')
    await the(quote.borderLeftWidth).should.equal('0px')
    // ps-6, on the right
    await the(quote.paddingRight).should.equal('24px')
    // ms-6, on the right
    await the(getComputedStyle(find('ul')!).marginRight).should.equal('24px')

    const cell = find('td')!
    const row = cell.parentElement!.getBoundingClientRect()
    // the first column is on the right
    await the(cell.getBoundingClientRect().right === row.right).should.be.true()
    await the(find('a')!.textContent).should.equal('خطة عبقرية')
    await a11yAudit()
  })
})
