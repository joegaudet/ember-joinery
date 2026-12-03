import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { find, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographySmall from 'docs-app/examples/typography-small'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.
module('Example | typography-small', function (hooks) {
  setupRenderingTest(hooks)

  test('small, medium-weight text on one line height', async function (assert) {
    await render(<template><TypographySmall /></template>)
    assert.dom('small').hasText('Email address')
    const style = getComputedStyle(find('small')!)
    // text-sm
    await the(style.fontSize).should.equal('14px')
    // leading-none
    await the(style.lineHeight).should.equal('14px')
    // font-medium
    await the(style.fontWeight).should.equal('500')
    await a11yAudit()
  })
})
