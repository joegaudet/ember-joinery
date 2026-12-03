import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { SelectHarness, the } from '@ember-joinery/test-support'
import SelectRtl from 'docs-app/examples/select-rtl'

module('Example | select-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, in Arabic, the chosen fruit fills the trigger', async function (assert) {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><SelectRtl /></DirectionProvider>
      </template>,
    )
    const select = new SelectHarness()
    await select.read('valueText').should.equal('اختر فاكهة')
    await select.attributeOf('trigger', 'dir').should.equal('rtl')
    await select.open()
    assert.dom(select.content).hasAttribute('dir', 'rtl').hasAttribute('data-lang', 'ar')
    await select.read('groups').should.eql(['الفواكه', 'الخضروات'])
    const option = select.option('banana')
    const indicator = option.querySelector('.jn-select-item-indicator')!
    // the check mark is at the left, the end right to left
    await the(
      indicator.getBoundingClientRect().left < option.getBoundingClientRect().left + 20,
    ).should.be.true()
    await select.pressOption('banana')
    await select.read('valueText').should.equal('موز')
    await select.read('value').should.equal('banana')
    await a11yAudit()
  })
})
