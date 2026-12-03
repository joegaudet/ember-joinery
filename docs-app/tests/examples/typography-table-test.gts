import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { find, findAll, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyTable from 'docs-app/examples/typography-table'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.
module('Example | typography-table', function (hooks) {
  setupRenderingTest(hooks)

  test('a bordered table, with every other row shaded', async function (assert) {
    await render(<template><TypographyTable /></template>)
    assert.dom('th').exists({ count: 2 })
    await the(findAll('th').map(th => th.textContent!.trim())).should.eql([
      "King's Treasury",
      "People's happiness",
    ])
    assert.dom('tbody tr').exists({ count: 3 })
    const th = getComputedStyle(find('th')!)
    // font-bold
    await the(th.fontWeight).should.equal('700')
    // text-left
    await the(th.textAlign).should.equal('left')
    // border
    await the(th.borderTopWidth).should.equal('1px')
    // px-4
    await the(th.paddingLeft).should.equal('16px')
    // py-2
    await the(th.paddingTop).should.equal('8px')
    const [first, second] = findAll('tbody tr')
    // even:bg-muted
    await the(getComputedStyle(second!).backgroundColor).should.not.equal(
      getComputedStyle(first!).backgroundColor,
    )
    // w-full
    await the(find('table')!.offsetWidth).should.equal(find('div')!.clientWidth)
    await a11yAudit()
  })
})
