import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { SelectHarness, the } from '@ember-joinery/test-support'
import SelectRtl from 'docs-app/examples/select-rtl'

/** A select, with the check mark of each option. */
class Select extends SelectHarness {
  /** The check mark of the option with this value. */
  indicator(value: string): HTMLElement | null {
    return this.option(value).querySelector<HTMLElement>('.jn-select-item-indicator')
  }
}

module('Example | select-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, in Arabic, the chosen fruit fills the trigger', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><SelectRtl /></DirectionProvider>
      </template>,
    )
    const select = new Select()
    await select.read('valueText').should.equal('اختر فاكهة')
    await select.attributeOf('trigger', 'dir').should.equal('rtl')
    await select.open()
    await select.attributeOf('content', 'dir').should.equal('rtl')
    await select.attributeOf('content', 'data-lang').should.equal('ar')
    await select.read('groups').should.eql(['الفواكه', 'الخضروات'])
    const option = await select.boxOf(select.option('banana'))
    const indicator = await select.boxOf(select.indicator('banana'))
    // the check mark is at the left, the end right to left
    await the(indicator.left < option.left + 20).should.be.true()
    await select.pressOption('banana')
    await select.read('valueText').should.equal('موز')
    await select.read('value').should.equal('banana')
    await a11yAudit()
  })
})
