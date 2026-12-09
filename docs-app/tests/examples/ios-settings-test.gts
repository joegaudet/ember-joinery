import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AlertDialogHarness,
  AppShellHarness,
  DocumentHarness,
  ItemHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  RadioGroupHarness,
  SwitchHarness,
  child,
  the,
  setupSystemRail,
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

  /** The group around a row. */
  groupOf(title: string): HTMLElement {
    return this.row(title).element.parentElement!
  }

  /** Whether the groups scroll. */
  get mainScrolls(): boolean {
    return this.main.scrollHeight > this.main.clientHeight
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

/** The guide's example frame: its width switcher, and the page in its 375px frame. */
class GuideFrame extends DocumentHarness {
  get phone(): HTMLIFrameElement | null {
    return this.element.querySelector<HTMLIFrameElement>('iframe[width="375"]')
  }

  /** Shows the example at 375px, and gives the frame's body once `ready` renders in it. */
  async phoneBody(ready: string): Promise<HTMLElement> {
    await click(this.element.querySelector<HTMLElement>('[data-test-example-width="375"]')!)
    await waitUntil(() => this.phone?.contentDocument?.querySelector(ready))
    return this.phone!.contentDocument!.body
  }
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{760}} />
    </template>,
  )
  return new GuideFrame().phoneBody('[data-test-jn="item"]')
}

module('Example | ios-settings', function (hooks) {
  setupRenderingTest(hooks)

  test('the wide layout: a centred column of groups, switches, and rows that push a screen', async function () {
    await render(<template><IosSettings /></template>)
    const app = new Shell()
    // only the content scrolls
    await app.read('isFullscreen').should.be.true()
    // a column of 30rem at most
    await app.styleOf('element', 'max-width').should.equal('480px')
    // in the centre
    await app
      .styleOf('element', 'margin-left')
      .should.equal(await app.styleOf('element', 'margin-right'))
    // with a border at each side
    await app.styleOf('element', 'border-left-width').should.equal('1px')
    await app.read('mainLandmarks').should.equal(1)
    await app.read('topHeadings').should.equal(1)

    await app.bar.read('title').should.equal('Settings')
    await app.bar.read('largeTitle').should.equal('Settings')
    await app
      .read('groups')
      .should.eql(['Account', 'General', 'Notifications', 'Privacy', 'Storage'])
    // a group is rounded
    await app.styleOf(app.groupOf('Appearance'), 'border-top-left-radius').should.not.equal('0px')
    // with a line between its rows
    await app.row('Appearance').styleOf('element', 'border-bottom-width').should.equal('1px')

    const push = app.toggle('Push notifications')
    await push.read('label').should.equal('Push notifications')
    await push.read('isChecked').should.be.true()
    await push.toggle()
    await push.read('isChecked').should.be.false()
    await app.row('Email summary').click()
    // a press on the row moves its switch
    await app.toggle('Email summary').read('isChecked').should.be.true()

    await app.read('valueOf', 'Language').should.equal('English')
    await app.row('Language').click()
    await app.stack.read('depth').should.equal(1)
    await app.bar.read('title').should.equal('Language')
    await app.bar.read('hasLargeTitle').should.be.false()
    await app.stack.read('backLabel').should.equal('Settings')
    // focus goes to the new screen
    await app.read('mainHasFocus').should.be.true()
    const choices = app.find(RadioGroupHarness)
    await choices.read('label').should.equal('Language')
    await choices.read('value').should.equal('English')
    await choices.choose('Svenska')

    await app.stack.back()
    await app.stack.read('depth').should.equal(0)
    // the row shows the new value
    await app.read('valueOf', 'Language').should.equal('Svenska')
    await a11yAudit()
  })

  test('the destructive action asks before it does anything', async function () {
    await render(<template><IosSettings /></template>)
    const app = new Shell()
    await app.read('valueOf', 'Notes on this device').should.equal('128')
    await app.alert.textOf('trigger').should.equal('Delete all notes')

    await app.alert.open()
    await app.alert.read('label').should.equal('Delete all notes?')
    await a11yAudit()
    await app.alert.cancel()
    // Cancel changes nothing
    await app.read('valueOf', 'Notes on this device').should.equal('128')

    await app.alert.open()
    await app.alert.confirm()
    await app.alert.read('isOpen').should.be.false()
    await app.read('valueOf', 'Notes on this device').should.equal('0')
    await app.alert.attributeOf('trigger', 'disabled').should.not.be.null()
    await a11yAudit()
  })

  test('on a phone: the groups fill the screen, a row pushes a screen and Back returns', async function () {
    const page = await phoneFrame('ios-settings')
    const app = new Shell({ within: page })
    // the full width
    await the((await app.boxOf()).width).should.equal(375)
    // no border
    await app.styleOf('element', 'border-left-width').should.equal('0px')
    // the groups scroll
    await app.read('mainScrolls').should.be.true()
    for (const row of app.rows) {
      // `${row.title} is a 44px target`
      await the((await row.boxOf()).height >= 44).should.be.true()
    }
    // and so is the last action
    await the((await app.alert.boxOf('trigger')).height >= 44).should.be.true()

    await app.row('Appearance').click()
    await app.stack.read('depth').should.equal(1)
    await app.bar.read('title').should.equal('Appearance')
    // Back is 44px
    await the((await app.stack.boxOf('backButton')).height >= 44).should.be.true()
    const appearance = app.find(RadioGroupHarness)
    await appearance.choose(appearance.options[2]!)

    await app.stack.back()
    await app.stack.read('depth').should.equal(0)
    await app.read('valueOf', 'Appearance').should.equal('Dark')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the title of a row is at the right of its value', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IosSettings /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const row = app.row('Language')
    const text = await row.boxOf('content')
    const value = await row.boxOf('actions')
    // the title is on the right of the value and the chevron
    await the(text.left >= value.right).should.be.true()

    await row.click()
    const back = await app.stack.boxOf('backButton')
    const title = await app.bar.boxOf('titleElement')
    // Back is on the right of the title
    await the(back.left >= title.right).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><IosSettings /></div>
      </template>,
    )
    // the bar blurs what scrolls under it
    await new Shell().bar.styleOf('element', 'backdrop-filter', '::before').should.match(/blur/)
    await a11yAudit()

    await render(<template><IosSettings /></template>)
    // no glass without the attribute
    await new Shell().bar.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | ios-settings | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const rail = setupSystemRail(hooks)

  test('the rail shows, and it is empty: the screen has no actions', async function (assert) {
    await render(<template><IosSettings /></template>)
    const app = new Shell()
    assert.true(app.hasShellToolbar)
    assert.deepEqual(app.shellToolbar.controls, [])
    assert.deepEqual(app.shellToolbar.items, [])
    await a11yAudit()

    rail.set(false)
    await settled()
    assert.false(app.hasShellToolbar)
  })
})
