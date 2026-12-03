import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DocumentHarness, DrawerHarness, the } from '@ember-joinery/test-support'
import DrawerScaleBackground from 'docs-app/examples/drawer-scale-background'

/** The page, with the wrapper that the drawer scales and the inline styles it sets. */
class Page extends DocumentHarness {
  get wrapper(): HTMLElement {
    return document.querySelector<HTMLElement>('[data-vaul-drawer-wrapper]')!
  }

  /** The wrapper's inline transform. */
  get transform(): string {
    return this.wrapper.style.transform
  }

  /** The scale in the wrapper's inline transform. */
  get scale(): number {
    return Number(/^scale\(([\d.]+)\)/.exec(this.transform)?.[1])
  }

  /** The wrapper's inline border radius. */
  get radius(): string {
    return this.wrapper.style.borderRadius
  }

  /** The body's inline background colour. */
  get bodyBackground(): string {
    return this.body.style.backgroundColor
  }
}

module('Example | drawer-scale-background', function (hooks) {
  setupRenderingTest(hooks)

  test('the page behind scales back while it is open', async function () {
    await render(<template><DrawerScaleBackground /></template>)
    const page = new Page()
    const drawer = new DrawerHarness()
    const body = await page.read('bodyBackground')
    await drawer.open()
    const scale = await page.read('scale')
    // scaled back
    await the(scale > 0.9 && scale < 1).should.be.true()
    // with rounded corners
    await page.read('radius').should.equal('8px')
    // and the body left alone
    await page.read('bodyBackground').should.equal(body)
    await a11yAudit()

    await drawer.pressEscape()
    // as it was, once it closes
    await page.read('transform').should.equal('')
    await a11yAudit()
  })
})
