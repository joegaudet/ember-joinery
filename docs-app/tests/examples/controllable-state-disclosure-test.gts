import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, child } from '@ember-joinery/test-support'
import ControllableStateDisclosure from 'docs-app/examples/controllable-state-disclosure'

/** One disclosure: its state is read from `aria-expanded`, as a screen reader reads it. */
class DisclosureHarness extends Harness {
  static component = 'disclosure'

  get trigger() {
    return this.part('trigger')
  }

  get isOpen() {
    return this.trigger.getAttribute('aria-expanded') === 'true'
  }

  async toggle() {
    await click(this.trigger)
  }
}

/** The whole example, as a page object: two disclosures, and the parent's own controls. */
class ExampleHarness extends Harness {
  static component = 'controllable-state-example'

  @child(DisclosureHarness, 'uncontrolled') declare uncontrolled: DisclosureHarness
  @child(DisclosureHarness, 'controlled') declare controlled: DisclosureHarness

  /** What the parent says the controlled one is: `open` or `closed`. */
  get parentState() {
    return this.part('state').textContent!.trim()
  }

  async closeFromOutside() {
    await click(this.part('close'))
  }
}

module('Example | controllable-state-disclosure', function (hooks) {
  setupRenderingTest(hooks)

  test('one disclosure keeps its own state, the other its parent’s', async function () {
    await render(<template><ControllableStateDisclosure /></template>)
    const example = new ExampleHarness()

    // @defaultOpen starts it open
    await example.uncontrolled.read('isOpen').should.be.true()
    await example.uncontrolled.toggle()
    // it changes itself
    await example.uncontrolled.read('isOpen').should.be.false()

    await example.controlled.read('isOpen').should.be.false()
    await example.controlled.toggle()
    // the parent took the change
    await example.controlled.read('isOpen').should.be.true()
    await example.read('parentState').should.equal('open')

    await example.closeFromOutside()
    // and the parent can close it
    await example.controlled.read('isOpen').should.be.false()
    await example.read('parentState').should.equal('closed')
    await a11yAudit()
  })
})
