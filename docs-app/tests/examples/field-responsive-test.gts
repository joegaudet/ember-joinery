import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  FieldHarness,
  FieldSetHarness,
  Harness,
  InputHarness,
  the,
} from '@ember-joinery/test-support'
import FieldResponsive from 'docs-app/examples/field-responsive'

/** The test's root, with the box that sets the example's width. */
class Page extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** Sets the width of the box, and waits for the next frame. */
  async resize(width: string): Promise<void> {
    this.element.querySelector<HTMLElement>('[data-test-width]')!.style.width = width
    await new Promise(requestAnimationFrame)
  }
}

module('Example | field-responsive', function (hooks) {
  setupRenderingTest(hooks)

  test('the label and its input side by side in a wide group, stacked in a narrow one', async function () {
    await render(
      <template>
        <div data-test-width style="width: 512px"><FieldResponsive /></div>
      </template>,
    )
    const profile = new FieldSetHarness()
    const [name, actions] = FieldHarness.findAll()

    await profile.read('legend').should.equal('Profile')
    await profile.read('description').should.equal('Fill in your profile information.')
    await name!.read('label').should.equal('Name')
    await name!.read('description').should.equal('Provide your full name for identification')
    await name!.find(InputHarness).read('isRequired').should.be.true()
    await the(actions!.findAll(ButtonHarness).map(button => button.text)).should.eql([
      'Submit',
      'Cancel',
    ])
    // wide: side by side
    await name!.styleOf('element', 'flex-direction').should.equal('row')

    await new Page().resize('320px')
    // narrow: stacked
    await name!.styleOf('element', 'flex-direction').should.equal('column')
    await a11yAudit()
  })
})
