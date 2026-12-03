import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { NativeFormHarness } from '@ember-joinery/test-support'
import NativeFormDemo from 'docs-app/examples/native-form-demo'

/** The form, with the JSON that the example shows after it. */
class ShownForm extends NativeFormHarness {
  get shown(): unknown {
    return JSON.parse(this.element.parentElement!.querySelector('pre')!.textContent!)
  }
}

module('Example | native-form-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('every change hands over the whole form, shown as JSON', async function () {
    await render(<template><NativeFormDemo /></template>)
    const form = new ShownForm()

    await form.read('shown').should.eql({ firstName: 'Gwen' })
    await form.fillIn('firstName', 'Miles')
    await form.read('shown').should.eql({ firstName: 'Miles', universe: null })
    await form.choose('universe', '616')
    await form.read('shown').should.eql({ firstName: 'Miles', universe: '616' })
    await form.read('entries').should.eql({ firstName: 'Miles', universe: '616' })
    await a11yAudit()
  })
})
