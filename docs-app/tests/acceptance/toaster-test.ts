import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { getRootElement, select, visit } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, ToasterHarness, press } from '@ember-joinery/test-support'

const FRAME = '[data-test-example="sonner-demo"]'

/** The Sonner page: the guide's toaster stage and the demo's frame controls. */
class PageHarness extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The stage the guide renders the toaster in. */
  get stage(): HTMLElement | null {
    return getRootElement().querySelector<HTMLElement>('.guide-toaster')
  }

  /** The demo frame's control with `data-test-example-<name>`. */
  control(name: string): HTMLElement | null {
    return getRootElement().querySelector<HTMLElement>(`${FRAME} [data-test-example-${name}]`)
  }

  /** The demo's button, in its preview. */
  get demoButton(): HTMLElement {
    return getRootElement().querySelector<HTMLElement>(
      `${FRAME} .example-preview [data-slot="button"]`,
    )!
  }
}

module('Acceptance | the guide’s Toaster', function (hooks) {
  setupApplicationTest(hooks)

  test('the examples’ toasts take the look of the preview they come from', async function () {
    await visit('/components/sonner.md')
    const page = new PageHarness()
    // Nova, until a preview lends its look
    await page.attributeOf('stage', 'data-style').should.equal('nova')
    await page.classesOf('stage').should.not.include('dark')

    await select(`${FRAME} [data-test-example-style]`, 'lyra')
    await page.locate(page.control('dark')).click()
    await page.locate(page.control('rtl')).click()
    await press(page.demoButton)
    const toaster = new ToasterHarness()
    await toaster.waitForToast('Event has been created')

    await page.attributeOf('stage', 'data-style').should.equal('lyra')
    await page.classesOf('stage').should.include('dark')
    await page.attributeOf('stage', 'dir').should.equal('rtl')
    // the preview's tokens: its base colour and radius
    await page.attributeOf('stage', 'style').should.include('--radius')
    // dark, as the preview is
    await toaster.read('theme').should.equal('dark')
    await toaster.attributeOf(toaster.lists[0]!, 'dir').should.equal('rtl')
    await a11yAudit()
  })
})
