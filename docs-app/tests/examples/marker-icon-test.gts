import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { MarkerHarness, the } from '@ember-joinery/test-support'
import MarkerIcon from 'docs-app/examples/marker-icon'

module('Example | marker-icon', function (hooks) {
  setupRenderingTest(hooks)

  test('an icon beside the text, in a separator, and stacked above it with flex-col', async function () {
    await render(<template><MarkerIcon /></template>)
    const [inline, separator, stacked] = MarkerHarness.findAll()
    for (const marker of [inline!, separator!, stacked!]) {
      await marker.read('hasIcon').should.be.true()
      await marker.attributeOf('icon', 'aria-hidden').should.equal('true')
      await the(getComputedStyle(marker.icon.querySelector('svg')!).width).should.equal('16px')
    }
    await separator!.read('variant').should.equal('separator')

    await stacked!.styleOf('element', 'flex-direction').should.equal('column')
    // the icon above the text
    await the(
      stacked!.icon.getBoundingClientRect().bottom <= stacked!.content.getBoundingClientRect().top,
    ).should.be.true()
    await stacked!.read('text').should.equal('Syncing completed')
    await a11yAudit()
  })
})
