import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BubbleHarness, ButtonHarness, CollapsibleHarness, the } from '@ember-joinery/test-support'
import BubbleCollapsible from 'docs-app/examples/bubble-collapsible'

/**
 * The audits, but for the contrast of the Show more button: upstream's example draws it
 * `text-muted-foreground` on the muted bubble's `--muted`, under the 4.5:1 WCAG AA asks of its
 * 14px text (the Bubble page's Accessibility notes say so). One audit runs every other rule on
 * it; the other checks the contrast of everything else.
 */
const ALL_BUT_CONTRAST = { rules: { 'color-contrast': { enabled: false } } }
const BUT_SHOW_MORE = {
  include: [['#ember-testing-container']],
  exclude: [['[data-slot="bubble-content"] [data-slot="collapsible-trigger"]']],
}

module('Example | bubble-collapsible', function (hooks) {
  setupRenderingTest(hooks)

  test('a long bubble shows a preview, and Show more reveals the rest', async function () {
    await render(<template><BubbleCollapsible /></template>)
    const [, long] = BubbleHarness.findAll()
    const more = new CollapsibleHarness()
    const button = more.find(ButtonHarness)

    await long!.read('align').should.equal('end')
    await more.read('isOpen').should.be.false()
    await button.read('label').should.equal('Show more')
    await button.read('variant').should.equal('link')
    const text = () => more.content!.querySelector('div')!
    const shown = () => text().textContent!
    await the(
      shown().startsWith('The accessibility review found two focus states'),
    ).should.be.true()
    // a preview: the first 180 characters, and "..."
    await the(shown()).should.have.length(183)
    await the(shown().endsWith('...')).should.be.true()
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_SHOW_MORE, { runOnly: ['color-contrast'] })

    await more.open()
    await more.read('isOpen').should.be.true()
    await button.read('label').should.equal('Show less')
    // the whole text
    await the(shown().endsWith('choose their own focus treatment later.')).should.be.true()
    // whitespace-pre-line keeps its paragraphs apart
    await the(getComputedStyle(text()).whiteSpace).should.equal('pre-line')
    const line = Number.parseFloat(getComputedStyle(text()).lineHeight)
    // four paragraphs, with blank lines between them
    await the(text().offsetHeight > line * 8).should.be.true()
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_SHOW_MORE, { runOnly: ['color-contrast'] })

    await button.click()
    // Show less hides it again
    await more.read('isOpen').should.be.false()
    await button.read('label').should.equal('Show more')
  })
})
