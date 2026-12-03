import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonGroupHarness, IconHarness, InputHarness, the } from '@ember-joinery/test-support'
import ButtonGroupInput from 'docs-app/examples/button-group-input'

module('Example | button-group-input', function (hooks) {
  setupRenderingTest(hooks)

  test('a search input joined to its search button', async function () {
    await render(<template><ButtonGroupInput /></template>)
    const group = new ButtonGroupHarness()
    const input = group.find(InputHarness)
    const [search] = group.buttons
    await group.read('buttons').should.have.length(1)
    await input.read('placeholder').should.equal('Search...')
    // the placeholder names it
    await input.read('label').should.equal('Search...')
    await search!.read('label').should.equal('Search')
    await search!.read('variant').should.equal('outline')
    await search!.find(IconHarness).read('isDecorative').should.be.true()

    const field = getComputedStyle(input.element)
    const button = getComputedStyle(search!.element)
    // the input takes the room: [&>input]:flex-1
    await the(field.flexGrow).should.equal('1')
    // joined: the input’s end is square
    await the(field.borderTopRightRadius).should.equal('0px')
    // and the button’s start
    await the(button.borderTopLeftRadius).should.equal('0px')
    // one border between them
    await the(button.borderLeftWidth).should.equal('0px')
    // side by side
    await the(Math.round(input.element.getBoundingClientRect().right)).should.equal(
      Math.round(search!.element.getBoundingClientRect().left),
    )

    await input.fillIn('avatars')
    await input.read('value').should.equal('avatars')
    await a11yAudit()
  })
})
