import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { find, findAll, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyList from 'docs-app/examples/typography-list'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.
module('Example | typography-list', function (hooks) {
  setupRenderingTest(hooks)

  test('a bulleted list', async function () {
    await render(<template><TypographyList /></template>)
    await the(findAll('li').map(li => li.textContent!.trim())).should.eql([
      '1st level of puns: 5 gold coins',
      '2nd level of jokes: 10 gold coins',
      '3rd level of one-liners : 20 gold coins',
    ])
    const style = getComputedStyle(find('ul')!)
    // list-disc
    await the(style.listStyleType).should.equal('disc')
    // ml-6
    await the(style.marginLeft).should.equal('24px')
    // [&>li]:mt-2
    await the(getComputedStyle(find('li')!).marginTop).should.equal('8px')
    await a11yAudit()
  })
})
