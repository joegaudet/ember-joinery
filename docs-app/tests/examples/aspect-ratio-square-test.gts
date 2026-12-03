import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AspectRatioHarness, the } from '@ember-joinery/test-support'
import AspectRatioSquare from 'docs-app/examples/aspect-ratio-square'

/** The aspect ratio, with the photo inside it. */
class PhotoFrame extends AspectRatioHarness {
  get image(): HTMLImageElement | null {
    return this.element.querySelector('img')
  }
}

module('Example | aspect-ratio-square', function (hooks) {
  setupRenderingTest(hooks)

  test('a square photo, 12rem across', async function () {
    await render(<template><AspectRatioSquare /></template>)
    const photo = new PhotoFrame()
    await the([photo.width, photo.height]).should.eql([192, 192])
    await photo.read('ratio').should.equal(1)
    await photo.attributeOf('image', 'alt').should.equal('Photo')
    await a11yAudit()
  })
})
