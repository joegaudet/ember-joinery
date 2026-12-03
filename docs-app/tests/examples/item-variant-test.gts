import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ItemHarness, the } from '@ember-joinery/test-support'
import ItemVariant from 'docs-app/examples/item-variant'

module('Example | item-variant', function (hooks) {
  setupRenderingTest(hooks)

  test('default, outline and muted', async function () {
    await render(<template><ItemVariant /></template>)
    const items = ItemHarness.findAll()
    await the(items.map(item => item.variant)).should.eql(['default', 'outline', 'muted'])
    await the(items.map(item => item.title)).should.eql([
      'Default Variant',
      'Outline Variant',
      'Muted Variant',
    ])
    for (const item of items) await item.read('mediaVariant').should.equal('icon')
    const [plain, outline, muted] = items.map(item => getComputedStyle(item.element))
    // no border to see
    await the(plain!.borderTopColor).should.equal('rgba(0, 0, 0, 0)')
    // a visible border
    await the(outline!.borderTopColor).should.not.equal('rgba(0, 0, 0, 0)')
    // a muted background
    await the(muted!.backgroundColor).should.not.equal('rgba(0, 0, 0, 0)')
    await a11yAudit()
  })
})
