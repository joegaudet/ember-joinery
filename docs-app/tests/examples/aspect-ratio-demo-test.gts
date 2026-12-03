import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AspectRatioHarness, the } from '@ember-joinery/test-support'
import AspectRatioDemo from 'docs-app/examples/aspect-ratio-demo'

module('Example | aspect-ratio-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a photo at 16:9, as wide as its max-w-sm column', async function (assert) {
    await render(<template><AspectRatioDemo /></template>)
    const photo = new AspectRatioHarness()
    // max-w-sm
    await photo.read('width').should.equal(384)
    // 384 × 9 / 16
    await photo.read('height').should.equal(216)
    const image = photo.element.querySelector('img')!
    assert.dom(image).hasAttribute('alt', 'Photo')
    // the image fills it
    await the([getComputedStyle(image).width, getComputedStyle(image).height]).should.eql([
      '384px',
      '216px',
    ])
    // rounded-lg
    await photo.styleOf('element', 'border-top-left-radius').should.equal('10px')
    await a11yAudit()
  })
})
