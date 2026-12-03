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
  the,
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

  test('the wide layout: the phone layout in a centred column, and a stack of three levels', async function () {
    await render(<template><IosStack /></template>)
    const app = new Shell()
    // only the content scrolls
    await app.read('isFullscreen').should.be.true()
    const frame = getComputedStyle(app.element)
    // a column of 30rem at most
    await the(frame.maxWidth).should.equal('480px')
    // in the centre
    await the(frame.marginLeft).should.equal(frame.marginRight)
    // with a border at each side
    await the(frame.borderLeftWidth).should.equal('1px')
    await the(frame.borderRightWidth).should.equal('1px')
    await app.read('mainLandmarks').should.equal(1)
    await app.read('topHeadings').should.equal(1)

    await app.stack.read('depth').should.equal(0)
    await app.bar.read('title').should.equal('Trails')
    await app.bar.read('hasLargeTitle').should.be.true()
    await app.bar.read('largeTitle').should.equal('Trails')
    await app.bar.read('isSticky').should.be.true()
    // no back button on the first screen
    await app.stack.read('backButton').should.be.null()
    await app.read('actions').should.eql(['Add a trail'])
    await app.read('rows').should.have.length(12)

    await app.row('Cedar Hollow Loop').click()
    await app.stack.read('depth').should.equal(1)
    await app.stack.read('direction').should.equal('push')
    // an inline title
    await app.bar.read('title').should.equal('Cedar Hollow Loop')
    await app.bar.read('hasLargeTitle').should.be.false()
    await app.stack.read('backLabel').should.equal('Trails')
    await app.read('actions').should.eql(['Trails', 'Share trail', 'Save trail'])
    // focus goes to the new screen
    await app.read('mainHasFocus').should.be.true()

    await app.row('Mill Bridge').click()
    await app.stack.read('depth').should.equal(2)
    await app.bar.read('title').should.equal('Mill Bridge')
    await app.read('topHeadings').should.equal(1)

    await app.stack.back()
    await app.stack.read('depth').should.equal(1)
    await app.stack.read('direction').should.equal('pop')
    await app.bar.read('title').should.equal('Cedar Hollow Loop')
    await app.stack.back()
    await app.stack.read('depth').should.equal(0)
    await app.bar.read('title').should.equal('Trails')
    await a11yAudit()
  })

  test('on a phone: the column fills the screen, a row pushes a screen and Back returns', async function () {
    const page = await phoneFrame('ios-stack')
    const view = page.ownerDocument.defaultView!
    const app = new Shell({ within: page })
    // the full width
    await the(app.element.getBoundingClientRect().width).should.equal(375)
    // no border
    await the(view.getComputedStyle(app.element).borderLeftWidth).should.equal('0px')
    const row = app.row('Cedar Hollow Loop')
    // a row is a 44px target
    await the(row.element.getBoundingClientRect().height >= 44).should.be.true()

    await row.click()
    await app.stack.read('depth').should.equal(1)
    await app.bar.read('title').should.equal('Cedar Hollow Loop')
    // and so is Back
    await the(app.stack.backButton!.getBoundingClientRect().height >= 44).should.be.true()
    for (const button of app.barButtons) {
      // `${button.label} is 44px`
      await the(button.element.getBoundingClientRect().width >= 44).should.be.true()
    }

    await app.stack.back()
    await app.stack.read('depth').should.equal(0)
    await app.bar.read('title').should.equal('Trails')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: Back is at the right of the title', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IosStack /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const row = app.row('Cedar Hollow Loop')
    const text = row.content.getBoundingClientRect()
    const chevron = row.actions.getBoundingClientRect()
    // the text of a row is on the right of its chevron
    await the(text.left >= chevron.right).should.be.true()

    await row.click()
    const back = app.stack.backButton!.getBoundingClientRect()
    const title = app.bar.titleElement!.getBoundingClientRect()
    const actions = app.bar.trailing!.getBoundingClientRect()
    // Back is on the right of the title
    await the(back.left >= title.right).should.be.true()
    // and the actions are on its left
    await the(actions.right <= title.left).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><IosStack /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().bar.element, '::before')
    // the bar blurs what scrolls under it
    await the(bar().backdropFilter.includes('blur')).should.be.true()
    await a11yAudit()

    await render(<template><IosStack /></template>)
    // no glass without the attribute
    await the(bar().content).should.equal('none')
    await a11yAudit()
  })
})
