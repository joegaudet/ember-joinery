import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  InputHarness,
  ProgressHarness,
  RadioGroupHarness,
  child,
  the,
} from '@ember-joinery/test-support'
import WebOnboarding from 'docs-app/examples/web-onboarding'
import { Example } from 'docs-app/components/example'

const text = (element: Element | null) => (element?.textContent ?? '').replace(/\s+/g, ' ').trim()
const style = (element: Element) => element.ownerDocument.defaultView!.getComputedStyle(element)

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  await click('[data-test-example-width="375"]')
  const body = () =>
    (find('iframe[width="375"]') as HTMLIFrameElement | null)?.contentDocument?.body
  await waitUntil(() => body()?.querySelector('[data-onboarding-actions]'))
  return body()!
}

/** The flow, as a page object: the step indicator, the step and the buttons. */
class Onboarding extends AppShellHarness {
  @child(ProgressHarness) declare progress: ProgressHarness
  @child(RadioGroupHarness) declare plan: RadioGroupHarness

  /** The polite live region: "Step 2 of 4". */
  get status(): HTMLElement {
    return this.main.querySelector<HTMLElement>('[role="status"]')!
  }

  get heading(): HTMLElement {
    return this.main.querySelector('h1')!
  }

  get inputs(): InputHarness[] {
    return this.findAll(InputHarness)
  }

  /** The bar that holds Back, Skip and Continue. */
  get actions(): HTMLElement {
    return this.main.querySelector<HTMLElement>('[data-onboarding-actions]')!
  }

  /** The summary of the answers on the last step. */
  get summary(): string {
    return text(this.main.querySelector('dl'))
  }

  /** Takes away the glass that the test's wrapper asks for. */
  removeGlass(): void {
    this.element.closest('[data-jn-material]')!.removeAttribute('data-jn-material')
  }

  button(name: 'back' | 'skip' | 'continue' | 'add-invite'): ButtonHarness {
    return new ButtonHarness({ name, within: this.main })
  }
}

module('Example | web-onboarding', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: four steps, one at a time, with a step indicator', async function (assert) {
    await render(<template><WebOnboarding /></template>)
    const flow = new Onboarding()
    await flow.progress.read('value').should.equal(25)
    await the(text(flow.status)).should.equal('Step 1 of 4')
    // the live region shows
    await the(style(flow.status).position).should.equal('static')
    await flow.textOf('heading').should.equal('Name your workspace')
    // the first step has no Back
    await flow.button('back').read('exists').should.be.false()
    // the buttons are in the column
    await the(style(flow.actions).position).should.equal('static')
    await flow.inputs[0]!.read('label').should.equal('Workspace name')
    await flow.inputs[0]!.fillIn('Fernbank Labs')

    await flow.button('continue').click()
    await the(text(flow.status)).should.equal('Step 2 of 4')
    await flow.progress.read('value').should.equal(50)
    assert.dom(flow.heading).hasText('Invite your team').isFocused('focus goes to the heading')
    await flow.read('inputs').should.have.length(1)
    await flow.inputs[0]!.fillIn('grace@fernbank.test')
    await flow.button('add-invite').click()
    // the email field repeats
    await the(flow.inputs.map(input => input.label)).should.eql(['Teammate 1', 'Teammate 2'])
    await a11yAudit()

    await flow.button('continue').click()
    await flow.textOf('heading').should.equal('Pick a plan')
    await flow.plan.read('options').should.eql(['starter', 'team', 'business'])
    await flow.plan.read('value').should.equal('team')
    await flow.plan.choose('business')
    await a11yAudit()

    await flow.button('continue').click()
    await the(text(flow.status)).should.equal('Step 4 of 4')
    await flow.progress.read('value').should.equal(100)
    await flow.textOf('heading').should.equal('You are all set')
    const summary = flow.summary
    await the(summary.includes('Fernbank Labs')).should.be.true()
    await the(summary.includes('1 invitation')).should.be.true()
    await the(summary.includes('Business')).should.be.true()

    await flow.button('back').click()
    await the(text(flow.status)).should.equal('Step 3 of 4')
    // the step keeps its answer
    await flow.plan.read('value').should.equal('business')
    await a11yAudit()
  })

  test('Skip goes to the next step without an answer', async function (assert) {
    await render(<template><WebOnboarding /></template>)
    const flow = new Onboarding()
    // the workspace needs a name
    await flow.button('skip').read('exists').should.be.false()
    await flow.button('continue').click()
    await flow.button('skip').click()
    assert.dom(flow.heading).hasText('Pick a plan').isFocused()
    await a11yAudit()
  })

  test('on a phone: the buttons are in a sticky bar at the bottom', async function () {
    const page = await phoneFrame('web-onboarding')
    const flow = new Onboarding({ within: page })
    await the(style(flow.actions).position).should.equal('sticky')
    await flow.classesOf('actions').should.include('jn-material')
    const bar = flow.actions.getBoundingClientRect()
    // the full width
    await the(bar.width).should.equal(375)
    // at the bottom of the screen
    await the(Math.round(bar.bottom)).should.equal(800)
    // A button's size is a transition (`transition-all`), so this waits for its end.
    const next = flow.button('continue').element
    await waitUntil(() => next.getBoundingClientRect().height >= 44)
    // a touch target
    await the(next.getBoundingClientRect().height >= 44).should.be.true()
    await flow.button('continue').click()
    await the(text(flow.status)).should.equal('Step 2 of 4')
    await flow.button('back').click()
    await the(text(flow.status)).should.equal('Step 1 of 4')
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: Back is on the right of Continue', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebOnboarding /></DirectionProvider>
      </template>,
    )
    const flow = new Onboarding()
    await flow.button('continue').click()
    await the(
      flow.button('back').element.getBoundingClientRect().left >=
        flow.button('continue').element.getBoundingClientRect().right,
    ).should.be.true()
    await a11yAudit()
  })

  test('glass: the header is a material, and the bar of buttons is one on a phone', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebOnboarding /></div>
      </template>,
    )
    const flow = new Onboarding()
    await the(
      getComputedStyle(flow.header, '::before').backdropFilter.includes('blur'),
    ).should.be.true()
    await flow.classesOf('actions').should.include('jn-material')
    // in a wide window the buttons are a plain row, which draws no glass
    await flow.styleOf('actions', 'display', '::before').should.equal('none')
    flow.removeGlass()
    // opaque
    await flow.styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})
