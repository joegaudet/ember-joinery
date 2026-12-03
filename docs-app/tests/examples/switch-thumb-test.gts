import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { IconHarness, SwitchHarness, the } from '@ember-joinery/test-support'
import SwitchThumb from 'docs-app/examples/switch-thumb'

module('Example | switch-thumb', function (hooks) {
  setupRenderingTest(hooks)

  test('the thumb shows a sun, and a moon once it is on', async function () {
    await render(<template><SwitchThumb /></template>)
    const darkMode = new SwitchHarness()
    const icon = () => darkMode.find(IconHarness)
    const drawing = () => icon().element.querySelector('path')!.getAttribute('d')

    await darkMode.read('label').should.equal('Dark mode')
    // the icon is inside the thumb
    await the(darkMode.thumb!.contains(icon().element)).should.be.true()
    await icon().read('isDecorative').should.be.true()
    const sun = drawing()
    // size-3
    await icon().styleOf('element', 'width').should.equal('12px')

    await darkMode.toggle()
    await darkMode.read('isChecked').should.be.true()
    // a different icon
    await the(drawing()).should.not.equal(sun)
    // lucide's moon
    await the(drawing()).should.equal('M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z')
    await a11yAudit()
  })
})
