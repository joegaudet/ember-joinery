import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import { CardHarness, QuestionnaireHarness, setupToaster, the } from '@ember-joinery/test-support'
import QuestionnaireCard from 'docs-app/examples/questionnaire-card'

module('Example | questionnaire-card', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test("each question is the card's title, and names its item", async function (assert) {
    await render(
      <template>
        <QuestionnaireCard />
        <Toaster />
      </template>,
    )
    const q = new QuestionnaireHarness()
    const card = new CardHarness()
    await card.read('exists').should.be.true()
    const title = q.item().querySelector('[data-slot="questionnaire-title"]')!
    assert.dom(title).hasClass('jn-card-title').hasClass('jn-questionnaire-title')
    assert.dom(q.item()).hasAttribute('aria-labelledby', title.id)
    await q.read('title').should.equal('What should the agent work on?')
    await q.read('describedBy').should.equal('Choose the task that should be handled next.')
    // number shortcuts
    await q.read('shortcut', 'docs').should.equal('3')
    await q.read('progressText').should.equal('Question 1 of 2')
    await q.focusChoice('fix')
    await q.press('2')
    await q.read('isChecked', 'refactor').should.be.true()
    await q.next()
    await q.read('title').should.equal('What should the final handoff include?')
    await a11yAudit()
  })

  test('two cards on a page name their items by ids of their own', async function () {
    await render(
      <template>
        <QuestionnaireCard />
        <QuestionnaireCard />
        <Toaster />
      </template>,
    )
    const cards = QuestionnaireHarness.findAll()
    await the(cards).should.have.length(2)
    const ids = cards.flatMap(q =>
      q.itemNames.map(name => q.item(name).getAttribute('aria-labelledby')),
    )
    // four items, four ids
    await the(new Set(ids).size).should.equal(4)
    for (const q of cards) {
      for (const name of q.itemNames) {
        const item = q.item(name)
        const title = item.querySelector('[data-slot="questionnaire-title"]')!
        // `${name}: its own title`
        await the(item.getAttribute('aria-labelledby')).should.equal(title.id)
      }
    }
    await a11yAudit()
  })
})
