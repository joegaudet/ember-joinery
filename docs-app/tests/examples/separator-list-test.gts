import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { findAll, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SeparatorHarness, the } from '@ember-joinery/test-support'
import SeparatorList from 'docs-app/examples/separator-list'

module('Example | separator-list', function (hooks) {
  setupRenderingTest(hooks)

  test('horizontal lines between the items of a list', async function () {
    await render(<template><SeparatorList /></template>)
    const separators = SeparatorHarness.findAll()
    await the(separators).should.have.length(2)
    const lists = findAll('dl')
    await the(lists.map(list => list.textContent!.replace(/\s+/g, ' ').trim())).should.eql([
      'Item 1 Value 1',
      'Item 2 Value 2',
      'Item 3 Value 3',
    ])
    for (const [index, separator] of separators.entries()) {
      await separator.read('orientation').should.equal('horizontal')
      await separator.styleOf('element', 'height').should.equal('1px')
      // Each line sits between two items, with the column's gap-2 on either side.
      const above = lists[index]!.getBoundingClientRect()
      const below = lists[index + 1]!.getBoundingClientRect()
      const line = separator.element.getBoundingClientRect()
      // `line ${index + 1} is between`
      await the(above.bottom <= line.top && line.bottom <= below.top).should.be.true()
    }
    // m-0, as preflight's
    await the(getComputedStyle(lists[0]!).marginTop).should.equal('0px')
    await a11yAudit()
  })
})
