import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BadgeHarness, ButtonHarness, CardHarness, the } from '@ember-joinery/test-support'
import ThemingScopedTokens from 'docs-app/examples/theming-scoped-tokens'

module('Example | theming-scoped-tokens', function (hooks) {
  setupRenderingTest(hooks)

  test('tokens set on one card reach every component inside it, and no further', async function () {
    await render(<template><ThemingScopedTokens /></template>)
    const [plain, blue] = CardHarness.findAll()
    await plain!.read('title').should.equal('Default')
    await blue!.read('title').should.equal('Blue')

    const background = (element: Element) => getComputedStyle(element).backgroundColor
    const blueSave = blue!.find(ButtonHarness)
    const plainSave = plain!.find(ButtonHarness)
    // its --primary
    await the(background(blueSave.element)).should.equal('oklch(0.488 0.243 264.376)')
    await the(background(plainSave.element)).should.not.equal(background(blueSave.element))
    // the badge takes it too
    await the(background(blue!.find(BadgeHarness).element)).should.equal(
      'oklch(0.488 0.243 264.376)',
    )

    const radius = (card: CardHarness) =>
      parseFloat(getComputedStyle(card.element).borderTopLeftRadius)
    // and its --radius rounds it more
    await the(radius(blue!) > radius(plain!)).should.be.true()
    await a11yAudit()
  })
})
