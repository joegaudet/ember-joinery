import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  ItemHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  child,
} from '@ember-joinery/test-support'
import IosStack from 'docs-app/examples/ios-stack'
import { Example } from 'docs-app/components/example'

/** The shell, as a page object: the frame, its stack, its bar and the rows of the screen. */
class Shell extends AppShellHarness {
  @child(NavigationStackHarness) declare stack: NavigationStackHarness
  @child(NavigationBarHarness) declare bar: NavigationBarHarness

  get rows(): ItemHarness[] {
    return this.findAll(ItemHarness)
  }

  /** A row, by its title. */
  row(title: string): ItemHarness {
    return this.rows.find(row => row.title === title)!
  }

  /** The names of the buttons in the bar, the back button first. */
  get actions(): string[] {
    return this.barButtons.map(button => button.label)
  }

  /** The buttons in the bar, the back button first. */
  get barButtons(): ButtonHarness[] {
    return this.bar.findAll(ButtonHarness)
  }
  /** The number of `main` landmarks in the shell. */
  get mainLandmarks(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `h1` headings in the shell. */
  get topHeadings(): number {
    return this.element.querySelectorAll('h1').length
  }
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{760}} />
    </template>,
  )
  await click('[data-test-example-width="375"]')
  const frame = () => find('iframe[width="375"]') as HTMLIFrameElement | null
  await waitUntil(() => frame()?.contentDocument?.querySelector('[data-test-jn="item"]'))
  return frame()!.contentDocument!.body
}

module('Example | ios-stack', function (hooks) {
  setupRenderingTest(hooks)

  test('the wide layout: the phone layout in a centred column, and a stack of three levels', async function (assert) {
    await render(<template><IosStack /></template>)
    const app = new Shell()
    assert.true(app.isFullscreen, 'only the content scrolls')
    const frame = getComputedStyle(app.element)
    assert.strictEqual(frame.maxWidth, '480px', 'a column of 30rem at most')
    assert.strictEqual(frame.marginLeft, frame.marginRight, 'in the centre')
    assert.strictEqual(frame.borderLeftWidth, '1px', 'with a border at each side')
    assert.strictEqual(frame.borderRightWidth, '1px')
    assert.strictEqual(app.mainLandmarks, 1)
    assert.strictEqual(app.topHeadings, 1)

    assert.strictEqual(app.stack.depth, 0)
    assert.strictEqual(app.bar.title, 'Trails')
    assert.true(app.bar.hasLargeTitle)
    assert.strictEqual(app.bar.largeTitle, 'Trails')
    assert.true(app.bar.isSticky)
    assert.strictEqual(app.stack.backButton, null, 'no back button on the first screen')
    assert.deepEqual(app.actions, ['Add a trail'])
    assert.strictEqual(app.rows.length, 12)

    await app.row('Cedar Hollow Loop').click()
    assert.strictEqual(app.stack.depth, 1)
    assert.strictEqual(app.stack.direction, 'push')
    assert.strictEqual(app.bar.title, 'Cedar Hollow Loop', 'an inline title')
    assert.false(app.bar.hasLargeTitle)
    assert.strictEqual(app.stack.backLabel, 'Trails')
    assert.deepEqual(app.actions, ['Trails', 'Share trail', 'Save trail'])
    assert.true(app.mainHasFocus, 'focus goes to the new screen')

    await app.row('Mill Bridge').click()
    assert.strictEqual(app.stack.depth, 2)
    assert.strictEqual(app.bar.title, 'Mill Bridge')
    assert.strictEqual(app.topHeadings, 1)

    await app.stack.back()
    assert.strictEqual(app.stack.depth, 1)
    assert.strictEqual(app.stack.direction, 'pop')
    assert.strictEqual(app.bar.title, 'Cedar Hollow Loop')
    await app.stack.back()
    assert.strictEqual(app.stack.depth, 0)
    assert.strictEqual(app.bar.title, 'Trails')
    await a11yAudit()
  })

  test('on a phone: the column fills the screen, a row pushes a screen and Back returns', async function (assert) {
    const page = await phoneFrame('ios-stack')
    const view = page.ownerDocument.defaultView!
    const app = new Shell({ within: page })
    assert.strictEqual(app.element.getBoundingClientRect().width, 375, 'the full width')
    assert.strictEqual(view.getComputedStyle(app.element).borderLeftWidth, '0px', 'no border')
    const row = app.row('Cedar Hollow Loop')
    assert.ok(row.element.getBoundingClientRect().height >= 44, 'a row is a 44px target')

    await row.click()
    assert.strictEqual(app.stack.depth, 1)
    assert.strictEqual(app.bar.title, 'Cedar Hollow Loop')
    assert.ok(app.stack.backButton!.getBoundingClientRect().height >= 44, 'and so is Back')
    for (const button of app.barButtons) {
      assert.ok(button.element.getBoundingClientRect().width >= 44, `${button.label} is 44px`)
    }

    await app.stack.back()
    assert.strictEqual(app.stack.depth, 0)
    assert.strictEqual(app.bar.title, 'Trails')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: Back is at the right of the title', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IosStack /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const row = app.row('Cedar Hollow Loop')
    const text = row.content.getBoundingClientRect()
    const chevron = row.actions.getBoundingClientRect()
    assert.ok(text.left >= chevron.right, 'the text of a row is on the right of its chevron')

    await row.click()
    const back = app.stack.backButton!.getBoundingClientRect()
    const title = app.bar.titleElement!.getBoundingClientRect()
    const actions = app.bar.trailing!.getBoundingClientRect()
    assert.ok(back.left >= title.right, 'Back is on the right of the title')
    assert.ok(actions.right <= title.left, 'and the actions are on its left')
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><IosStack /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().bar.element, '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the bar blurs what scrolls under it')
    await a11yAudit()

    await render(<template><IosStack /></template>)
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    await a11yAudit()
  })
})
