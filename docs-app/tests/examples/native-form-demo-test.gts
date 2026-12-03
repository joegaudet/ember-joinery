import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { NativeFormHarness, the } from '@ember-joinery/test-support'
import NativeFormDemo from 'docs-app/examples/native-form-demo'

module('Example | native-form-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('every change hands over the whole form, shown as JSON', async function () {
    await render(<template><NativeFormDemo /></template>)
    const form = new NativeFormHarness()
    const shown = () => JSON.parse(form.element.parentElement!.querySelector('pre')!.textContent!)

    await the(shown()).should.eql({ firstName: 'Gwen' })
    await form.fillIn('firstName', 'Miles')
    await the(shown()).should.eql({ firstName: 'Miles', universe: null })
    await form.choose('universe', '616')
    await the(shown()).should.eql({ firstName: 'Miles', universe: '616' })
    await form.read('entries').should.eql({ firstName: 'Miles', universe: '616' })
    await a11yAudit()
  })
})
