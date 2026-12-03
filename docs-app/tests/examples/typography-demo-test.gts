import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { find, findAll, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyDemo from 'docs-app/examples/typography-demo'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.
module('Example | typography-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('the story, with every style on the page', async function (assert) {
    await render(<template><TypographyDemo /></template>)
    // one outline, in order
    await the(
      findAll('h1, h2, h3').map(heading => `${heading.tagName} ${heading.textContent!.trim()}`),
    ).should.eql([
      'H1 Taxing Laughter: The Joke Tax Chronicles',
      "H2 The King's Plan",
      'H3 The Joke Tax',
      "H3 Jokester's Revolt",
      "H3 The People's Rebellion",
    ])
    const [lead, plan] = findAll('p')
    // the lead is text-xl
    await the(getComputedStyle(lead!).fontSize).should.equal('20px')
    // mt-6 after the title
    await the(getComputedStyle(lead!).marginTop).should.equal('24px')

    // The link's text runs into the colon after it, with no space inside the link.
    await the(plan!.textContent!.replace(/\s+/g, ' ').trim()).should.equal(
      'The king thought long and hard, and finally came up with a brilliant plan: he would tax the jokes in the kingdom.',
    )
    const link = find('a')!
    await the(link.textContent).should.equal('a brilliant plan')
    await the(getComputedStyle(link).textDecorationLine).should.equal('underline')
    // font-medium
    await the(getComputedStyle(link).fontWeight).should.equal('500')

    await the(getComputedStyle(find('blockquote')!).fontStyle).should.equal('italic')
    assert.dom('ul li').exists({ count: 3 })
    assert.dom('tbody tr').exists({ count: 3 })
    await the(getComputedStyle(find('h2')!).borderBottomWidth).should.equal('1px')
    await a11yAudit()
  })
})
