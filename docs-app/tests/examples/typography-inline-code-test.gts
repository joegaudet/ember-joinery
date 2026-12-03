import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { find, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyInlineCode from 'docs-app/examples/typography-inline-code'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.
module('Example | typography-inline-code', function (hooks) {
  setupRenderingTest(hooks)

  test('code in a monospace font, on a muted chip', async function (assert) {
    await render(<template><TypographyInlineCode /></template>)
    assert.dom('code').hasText('@radix-ui/react-alert-dialog')
    const style = getComputedStyle(find('code')!)
    // font-mono
    await the(/mono/i.test(style.fontFamily)).should.be.true()
    // text-sm
    await the(style.fontSize).should.equal('14px')
    // font-semibold
    await the(style.fontWeight).should.equal('600')
    // rounded
    await the(style.borderTopLeftRadius).should.equal('4px')
    // px-[0.3rem]
    await the(style.paddingLeft).should.equal('4.8px')
    // bg-muted
    await the(style.backgroundColor).should.not.equal('rgba(0, 0, 0, 0)')
    await a11yAudit()
  })
})
