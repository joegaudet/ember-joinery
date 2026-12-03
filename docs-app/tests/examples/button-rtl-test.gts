import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { ButtonHarness, IconHarness, SpinnerHarness, the } from '@ember-joinery/test-support'
import ButtonRtl from 'docs-app/examples/button-rtl'

module('Example | button-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, the end is on the left', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><ButtonRtl /></DirectionProvider>
      </template>,
    )
    const [button, remove, submit, add, loading] = ButtonHarness.findAll()
    await button!.read('label').should.equal('زر')
    await remove!.read('variant').should.equal('destructive')
    await add!.read('label').should.equal('إضافة')

    // The icon at the inline end is on the left, mirrored, with the narrower padding beside it.
    const arrow = submit!.find(IconHarness).element
    const box = submit!.element.getBoundingClientRect()
    // the icon is on the left
    await the(arrow.getBoundingClientRect().left < box.left + box.width / 2).should.be.true()
    // rtl:rotate-180
    await the(getComputedStyle(arrow).rotate).should.equal('180deg')
    await submit!.styleOf('element', 'padding-left').should.equal('8px')
    await submit!.styleOf('element', 'padding-right').should.equal('10px')

    await loading!.read('isDisabled').should.be.true()
    await loading!.find(SpinnerHarness).read('label').should.equal('جاري التحميل')
    await a11yAudit()
  })
})
