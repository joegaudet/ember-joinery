import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { FieldHarness, ProgressHarness, the } from '@ember-joinery/test-support'
import ProgressRtl from 'docs-app/examples/progress-rtl'

/** The field, with the two parts of its label: the title and the percentage. */
class UploadField extends FieldHarness {
  get labelTitle(): HTMLElement | null {
    return this.labelElement?.querySelectorAll('span')[0] ?? null
  }

  get labelPercent(): HTMLElement | null {
    return this.labelElement?.querySelectorAll('span')[1] ?? null
  }
}

module('Example | progress-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, the label at the right and the percentage at the left', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><ProgressRtl /></DirectionProvider>
      </template>,
    )
    const field = new UploadField()
    const upload = field.find(ProgressHarness)

    await upload.read('value').should.equal(66)
    await upload.read('label').should.equal('تقدم الرفع ٦٦%')
    const title = await field.boxOf('labelTitle')
    const percent = await field.boxOf('labelPercent')
    // right to left, the title first
    await the(title.left > percent.right).should.be.true()
    await a11yAudit()
  })
})
