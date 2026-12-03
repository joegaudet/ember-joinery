import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SheetHarness, TraceLineHarness, the } from '@ember-joinery/test-support'
import TraceSheet from 'docs-app/examples/trace-sheet'

module('Example | trace-sheet', function (hooks) {
  setupRenderingTest(hooks)

  test('a row that opens a sheet listing the files read', async function () {
    await render(<template><TraceSheet /></template>)
    const line = new TraceLineHarness()
    await line.read('title').should.equal('Explored 4 files')
    const sheet = new SheetHarness()
    const trigger = line.control!
    // the line sits in the sheet trigger
    await the(trigger).should.equal(sheet.trigger)
    // through the sheet's root
    await the(getComputedStyle(trigger).display).should.equal('flex')
    // as wide as its line
    await the(trigger.getBoundingClientRect().width).should.equal(
      line.element.getBoundingClientRect().width,
    )
    // rounded, for the focus ring
    await the(getComputedStyle(trigger).borderRadius).should.equal('8px')
    await line.click()
    await sheet.read('isOpen').should.be.true()
    await sheet.read('label').should.equal('Explored 4 files')
    await the(sheet.content!.querySelectorAll('li')).should.have.length(4)
    await a11yAudit()
  })
})
