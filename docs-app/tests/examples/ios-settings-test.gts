import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AlertDialogHarness,
  AppShellHarness,
  ItemHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  RadioGroupHarness,
  SwitchHarness,
  child,
} from '@ember-joinery/test-support'
import IosSettings from 'docs-app/examples/ios-settings'
import { Example } from 'docs-app/components/example'

/** The shell, as a page object: the frame, its stack, its bar, the rows and the alert. */
class Shell extends AppShellHarness {
  @child(NavigationStackHarness) declare stack: NavigationStackHarness
  @child(NavigationBarHarness) declare bar: NavigationBarHarness
  @child(AlertDialogHarness) declare alert: AlertDialogHarness

  get rows(): ItemHarness[] {
    return this.findAll(ItemHarness)
  }

  /** A row, by its title. */
  row(title: string): ItemHarness {
    return this.rows.find(row => row.title === title)!
  }

  /** The value that a row shows at its end. */
  valueOf(title: string): string {
    return this.row(title).actions.textContent!.trim()
  }

  /** The switch of a row. */
  toggle(title: string): SwitchHarness {
    return this.row(title).find(SwitchHarness)
  }

  /** The groups: each is a section with its header as its name. */
  get groups(): (string | null)[] {
    return [...this.main.querySelectorAll('section')].map(group => group.getAttribute('aria-label'))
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

module('Example | ios-settings', function (hooks) {
  setupRenderingTest(hooks)

  test('the wide layout: a centred column of groups, switches, and rows that push a screen', async function (assert) {
    await render(<template><IosSettings /></template>)
    const app = new Shell()
    assert.true(app.isFullscreen, 'only the content scrolls')
    const frame = getComputedStyle(app.element)
    assert.strictEqual(frame.maxWidth, '480px', 'a column of 30rem at most')
    assert.strictEqual(frame.marginLeft, frame.marginRight, 'in the centre')
    assert.strictEqual(frame.borderLeftWidth, '1px', 'with a border at each side')
    assert.strictEqual(app.mainLandmarks, 1)
    assert.strictEqual(app.topHeadings, 1)

    assert.strictEqual(app.bar.title, 'Settings')
    assert.strictEqual(app.bar.largeTitle, 'Settings')
    assert.deepEqual(app.groups, ['Account', 'General', 'Notifications', 'Privacy', 'Storage'])
    const group = app.row('Appearance').element.parentElement!
    assert.notStrictEqual(getComputedStyle(group).borderTopLeftRadius, '0px', 'a group is rounded')
    assert.strictEqual(
      getComputedStyle(app.row('Appearance').element).borderBottomWidth,
      '1px',
      'with a line between its rows',
    )

    const push = app.toggle('Push notifications')
    assert.strictEqual(push.label, 'Push notifications')
    assert.true(push.isChecked)
    await push.toggle()
    assert.false(push.isChecked)
    await app.row('Email summary').click()
    assert.true(app.toggle('Email summary').isChecked, 'a press on the row moves its switch')

    assert.strictEqual(app.valueOf('Language'), 'English')
    await app.row('Language').click()
    assert.strictEqual(app.stack.depth, 1)
    assert.strictEqual(app.bar.title, 'Language')
    assert.false(app.bar.hasLargeTitle)
    assert.strictEqual(app.stack.backLabel, 'Settings')
    assert.true(app.mainHasFocus, 'focus goes to the new screen')
    const choices = app.find(RadioGroupHarness)
    assert.strictEqual(choices.label, 'Language')
    assert.strictEqual(choices.value, 'English')
    await choices.choose('Svenska')

    await app.stack.back()
    assert.strictEqual(app.stack.depth, 0)
    assert.strictEqual(app.valueOf('Language'), 'Svenska', 'the row shows the new value')
    await a11yAudit()
  })

  test('the destructive action asks before it does anything', async function (assert) {
    await render(<template><IosSettings /></template>)
    const app = new Shell()
    assert.strictEqual(app.valueOf('Notes on this device'), '128')
    assert.dom(app.alert.trigger).hasText('Delete all notes')

    await app.alert.open()
    assert.strictEqual(app.alert.label, 'Delete all notes?')
    await a11yAudit()
    await app.alert.cancel()
    assert.strictEqual(app.valueOf('Notes on this device'), '128', 'Cancel changes nothing')

    await app.alert.open()
    await app.alert.confirm()
    assert.false(app.alert.isOpen)
    assert.strictEqual(app.valueOf('Notes on this device'), '0')
    assert.dom(app.alert.trigger).isDisabled()
    await a11yAudit()
  })

  test('on a phone: the groups fill the screen, a row pushes a screen and Back returns', async function (assert) {
    const page = await phoneFrame('ios-settings')
    const view = page.ownerDocument.defaultView!
    const app = new Shell({ within: page })
    assert.strictEqual(app.element.getBoundingClientRect().width, 375, 'the full width')
    assert.strictEqual(view.getComputedStyle(app.element).borderLeftWidth, '0px', 'no border')
    assert.ok(app.main.scrollHeight > app.main.clientHeight, 'the groups scroll')
    for (const row of app.rows) {
      assert.ok(row.element.getBoundingClientRect().height >= 44, `${row.title} is a 44px target`)
    }
    assert.ok(app.alert.trigger.getBoundingClientRect().height >= 44, 'and so is the last action')

    await app.row('Appearance').click()
    assert.strictEqual(app.stack.depth, 1)
    assert.strictEqual(app.bar.title, 'Appearance')
    assert.ok(app.stack.backButton!.getBoundingClientRect().height >= 44, 'Back is 44px')
    const appearance = app.find(RadioGroupHarness)
    await appearance.choose(appearance.options[2]!)

    await app.stack.back()
    assert.strictEqual(app.stack.depth, 0)
    assert.strictEqual(app.valueOf('Appearance'), 'Dark')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the title of a row is at the right of its value', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IosSettings /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const row = app.row('Language')
    const text = row.content.getBoundingClientRect()
    const value = row.actions.getBoundingClientRect()
    assert.ok(text.left >= value.right, 'the title is on the right of the value and the chevron')

    await row.click()
    const back = app.stack.backButton!.getBoundingClientRect()
    const title = app.bar.titleElement!.getBoundingClientRect()
    assert.ok(back.left >= title.right, 'Back is on the right of the title')
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><IosSettings /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().bar.element, '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the bar blurs what scrolls under it')
    await a11yAudit()

    await render(<template><IosSettings /></template>)
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    await a11yAudit()
  })
})
