import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DrawerHarness, the } from '@ember-joinery/test-support'
import DrawerScaleBackground from 'docs-app/examples/drawer-scale-background'

module('Example | drawer-scale-background', function (hooks) {
  setupRenderingTest(hooks)

  test('the page behind scales back while it is open', async function () {
    await render(<template><DrawerScaleBackground /></template>)
    const page = document.querySelector<HTMLElement>('[data-vaul-drawer-wrapper]')!
    const drawer = new DrawerHarness()
    const body = document.body.style.backgroundColor
    await drawer.open()
    const scale = Number(/^scale\(([\d.]+)\)/.exec(page.style.transform)?.[1])
    // scaled back
    await the(scale > 0.9 && scale < 1).should.be.true()
    // with rounded corners
    await the(page.style.borderRadius).should.equal('8px')
    // and the body left alone
    await the(document.body.style.backgroundColor).should.equal(body)
    await a11yAudit()

    await drawer.pressEscape()
    // as it was, once it closes
    await the(page.style.transform).should.equal('')
    await a11yAudit()
  })
})
