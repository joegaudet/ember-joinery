import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { CardHarness, TabsHarness, the } from '@ember-joinery/test-support'
import TabsRtl from 'docs-app/examples/tabs-rtl'

module('Example | tabs-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, the tabs run from the right, and the left arrow moves forward', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><TabsRtl /></DirectionProvider>
      </template>,
    )
    const tabs = new TabsHarness()
    await the(tabs.tabValues.map(value => tabs.label(value))).should.eql([
      'نظرة عامة',
      'التحليلات',
      'التقارير',
      'الإعدادات',
    ])
    await tabs.read('selected').should.equal('overview')
    const card = new CardHarness({ within: tabs.panel! })
    await card.read('title').should.equal('نظرة عامة')
    await the(card.content.textContent!.trim()).should.equal('لديك ١٢ مشروعًا نشطًا و٣ مهام معلقة.')

    const first = tabs.trigger('overview').getBoundingClientRect()
    const second = tabs.trigger('analytics').getBoundingClientRect()
    // the first tab is on the right
    await the(first.left > second.left).should.be.true()
    const words = document.createRange()
    words.selectNodeContents(card.part('title'))
    const title = words.getBoundingClientRect()
    const box = card.element.getBoundingClientRect()
    // its title starts at the right
    await the(box.right - title.right < title.left - box.left).should.be.true()

    await tabs.focus('overview')
    await tabs.press('ArrowLeft')
    // left is forward, right to left
    await tabs.read('selected').should.equal('analytics')
    await new CardHarness({ within: tabs.panel! }).read('title').should.equal('التحليلات')
    await tabs.press('ArrowRight')
    await tabs.read('selected').should.equal('overview')
    await a11yAudit()
  })
})
