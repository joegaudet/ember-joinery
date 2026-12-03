import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { NativeSelect } from '@ember-joinery/ember'
import { NativeSelectHarness, the } from '@ember-joinery/test-support'
import NativeSelectInvalid from 'docs-app/examples/native-select-invalid'

module('Example | native-select-invalid', function (hooks) {
  setupRenderingTest(hooks)

  test('a select marked invalid, with the destructive border and ring', async function () {
    await render(
      <template>
        <NativeSelectInvalid />
        <NativeSelect @name="valid" aria-label="Valid" as |s|>
          <s.Option @value="">For comparison</s.Option>
        </NativeSelect>
      </template>,
    )
    const [fruit] = NativeSelectHarness.findAll()
    const valid = new NativeSelectHarness('valid')
    // aria-invalid="true"
    await fruit!.read('isInvalid').should.be.true()
    await valid.read('isInvalid').should.be.false()
    const invalidStyle = getComputedStyle(fruit!.control)
    const validStyle = getComputedStyle(valid.control)
    // its border
    await the(invalidStyle.borderTopColor).should.not.equal(validStyle.borderTopColor)
    // and its ring
    await the(invalidStyle.boxShadow).should.not.equal(validStyle.boxShadow)

    await fruit!.select('banana')
    // it still works
    await fruit!.read('value').should.equal('banana')
    await a11yAudit()
  })
})
