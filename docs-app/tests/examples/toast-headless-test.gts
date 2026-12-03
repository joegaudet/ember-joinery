import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, ToasterHarness, setupToaster } from '@ember-joinery/test-support'
import ToastHeadless from 'docs-app/examples/toast-headless'

/** The rendered example as a whole, with its own Save button. */
class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The Save button. */
  get save(): HTMLElement {
    return this.element.querySelector('button')!
  }
}

/** The toaster, with the icon of its newest toast. */
class HeadlessToaster extends ToasterHarness {
  /** The SVG in the newest toast's icon. */
  get successIcon(): SVGElement | null {
    return this.toast().icon?.querySelector('svg') ?? null
  }
}

module('Example | toast-headless', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('its own Toaster shows the saving toast, then the outcome', async function () {
    await render(<template><ToastHeadless /></template>)
    await click(new Example().save)

    const toaster = new HeadlessToaster()
    await toaster.read('label').should.equal('Saving alt+T')
    await toaster.read('positions').should.eql(['bottom-center'])
    const toast = toaster.toast()
    await toast.read('isLoading').should.be.true()
    await toast.read('title').should.equal('Saving…')

    await toaster.waitForToast('Saved')
    // the same toast, now the outcome
    await toast.read('type').should.equal('success')
    // sonner's own success icon
    await toaster.locate('successIcon').should.not.be.absent()
    await a11yAudit()
  })
})
