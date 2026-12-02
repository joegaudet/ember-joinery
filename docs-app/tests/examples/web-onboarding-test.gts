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
    assert.strictEqual(flow.progress.value, 25)
    assert.strictEqual(text(flow.status), 'Step 1 of 4')
    assert.strictEqual(style(flow.status).position, 'static', 'the live region shows')
    assert.dom(flow.heading).hasText('Name your workspace')
    assert.false(flow.button('back').exists, 'the first step has no Back')
    assert.strictEqual(style(flow.actions).position, 'static', 'the buttons are in the column')
    assert.strictEqual(flow.inputs[0]!.label, 'Workspace name')
    await flow.inputs[0]!.fillIn('Fernbank Labs')

    await flow.button('continue').click()
    assert.strictEqual(text(flow.status), 'Step 2 of 4')
    assert.strictEqual(flow.progress.value, 50)
    assert.dom(flow.heading).hasText('Invite your team').isFocused('focus goes to the heading')
    assert.strictEqual(flow.inputs.length, 1)
    await flow.inputs[0]!.fillIn('grace@fernbank.test')
    await flow.button('add-invite').click()
    assert.deepEqual(
      flow.inputs.map(input => input.label),
      ['Teammate 1', 'Teammate 2'],
      'the email field repeats',
    )
    await a11yAudit()

    await flow.button('continue').click()
    assert.dom(flow.heading).hasText('Pick a plan')
    assert.deepEqual(flow.plan.options, ['starter', 'team', 'business'])
    assert.strictEqual(flow.plan.value, 'team')
    await flow.plan.choose('business')
    await a11yAudit()

    await flow.button('continue').click()
    assert.strictEqual(text(flow.status), 'Step 4 of 4')
    assert.strictEqual(flow.progress.value, 100)
    assert.dom(flow.heading).hasText('You are all set')
    const summary = flow.summary
    assert.true(summary.includes('Fernbank Labs'))
    assert.true(summary.includes('1 invitation'))
    assert.true(summary.includes('Business'))

    await flow.button('back').click()
    assert.strictEqual(text(flow.status), 'Step 3 of 4')
    assert.strictEqual(flow.plan.value, 'business', 'the step keeps its answer')
    await a11yAudit()
  })

  test('Skip goes to the next step without an answer', async function (assert) {
    await render(<template><WebOnboarding /></template>)
    const flow = new Onboarding()
    assert.false(flow.button('skip').exists, 'the workspace needs a name')
    await flow.button('continue').click()
    await flow.button('skip').click()
    assert.dom(flow.heading).hasText('Pick a plan').isFocused()
    await a11yAudit()
  })

  test('on a phone: the buttons are in a sticky bar at the bottom', async function (assert) {
    const page = await phoneFrame('web-onboarding')
    const flow = new Onboarding({ within: page })
    assert.strictEqual(style(flow.actions).position, 'sticky')
    assert.dom(flow.actions).hasClass('jn-material')
    const bar = flow.actions.getBoundingClientRect()
    assert.strictEqual(bar.width, 375, 'the full width')
    assert.strictEqual(Math.round(bar.bottom), 800, 'at the bottom of the screen')
    // A button's size is a transition (`transition-all`), so this waits for its end.
    const next = flow.button('continue').element
    await waitUntil(() => next.getBoundingClientRect().height >= 44)
    assert.true(next.getBoundingClientRect().height >= 44, 'a touch target')
    await flow.button('continue').click()
    assert.strictEqual(text(flow.status), 'Step 2 of 4')
    await flow.button('back').click()
    assert.strictEqual(text(flow.status), 'Step 1 of 4')
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: Back is on the right of Continue', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebOnboarding /></DirectionProvider>
      </template>,
    )
    const flow = new Onboarding()
    await flow.button('continue').click()
    assert.true(
      flow.button('back').element.getBoundingClientRect().left >=
        flow.button('continue').element.getBoundingClientRect().right,
    )
    await a11yAudit()
  })

  test('glass: the header is a material, and the bar of buttons is one on a phone', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><WebOnboarding /></div>
      </template>,
    )
    const flow = new Onboarding()
    assert.true(getComputedStyle(flow.header, '::before').backdropFilter.includes('blur'))
    assert.dom(flow.actions).hasClass('jn-material')
    assert.strictEqual(
      getComputedStyle(flow.actions, '::before').display,
      'none',
      'in a wide window the buttons are a plain row, which draws no glass',
    )
    flow.removeGlass()
    assert.strictEqual(getComputedStyle(flow.header, '::before').content, 'none', 'opaque')
    await a11yAudit()
  })
})
