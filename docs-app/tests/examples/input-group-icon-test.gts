import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputGroupHarness, the } from '@ember-joinery/test-support'
import InputGroupIcon from 'docs-app/examples/input-group-icon'

module('Example | input-group-icon', function (hooks) {
  setupRenderingTest(hooks)

  test('icons at the start, at the end, and two together', async function (assert) {
    await render(<template><InputGroupIcon /></template>)
    const [search, email, card, starred] = InputGroupHarness.findAll()
    await search!.read('placeholder').should.equal('Search...')
    await the(email!.control.type).should.equal('email')
    await card!.read('aligns').should.eql(['inline-start', 'inline-end'])
    await starred!.read('aligns').should.eql(['inline-end'])
    // a star and an info icon in one addon
    await starred!.read('icons').should.have.length(2)
    for (const icon of starred!.icons) {
      // size-4
      await the(getComputedStyle(icon).width).should.equal('16px')
      assert.dom(icon).hasAttribute('aria-hidden', 'true')
    }
    const [star, info] = starred!.icons.map(icon => icon.getBoundingClientRect())
    // side by side, with a gap
    await the(star!.right < info!.left).should.be.true()
    await a11yAudit()
  })
})
