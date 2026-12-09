import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, getRootElement, render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  DocumentHarness,
  ItemHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  child,
  the,
  setupSystemRail,
} from '@ember-joinery/test-support'
import IosStack from 'docs-app/examples/ios-stack'
import { Example } from 'docs-app/components/example'

/** The name of each element: its `aria-label`, else its text. */
const names = (elements: HTMLElement[]) =>
  elements.map(element => element.getAttribute('aria-label') ?? element.textContent!.trim())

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

/** The guide's example: its width switcher, and the frame that shows the example at 375px. */
class ExampleFrame extends DocumentHarness {
  get phoneWidth(): HTMLElement | null {
    return getRootElement().querySelector('[data-test-example-width="375"]')
  }

  get phone(): HTMLIFrameElement | null {
    return getRootElement().querySelector('iframe[width="375"]')
  }

  /** Switches to 375px, and gives the frame's body once `selector` is in it. */
  async phoneBody(selector: string): Promise<HTMLElement> {
    await click(this.phoneWidth!)
    await waitUntil(() => this.phone?.contentDocument?.querySelector(selector))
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
  return new ExampleFrame().phoneBody('[data-test-jn="item"]')
}

module('Example | ios-stack', function (hooks) {
  setupRenderingTest(hooks)

  test('the wide layout: the phone layout in a centred column, and a stack of three levels', async function () {
    await render(<template><IosStack /></template>)
    const app = new Shell()
    // only the content scrolls
    await app.read('isFullscreen').should.be.true()
    // a column of 30rem at most
    await app.styleOf('element', 'max-width').should.equal('480px')
    // in the centre
    const marginRight = await app.styleOf('element', 'margin-right')
    await app.styleOf('element', 'margin-left').should.equal(marginRight)
    // with a border at each side
    await app.styleOf('element', 'border-left-width').should.equal('1px')
    await app.styleOf('element', 'border-right-width').should.equal('1px')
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
    const app = new Shell({ within: page })
    // the full width
    await the((await app.boxOf()).width).should.equal(375)
    // no border
    await app.styleOf('element', 'border-left-width').should.equal('0px')
    const row = app.row('Cedar Hollow Loop')
    // a row is a 44px target
    await the((await row.boxOf()).height >= 44).should.be.true()

    await row.click()
    await app.stack.read('depth').should.equal(1)
    await app.bar.read('title').should.equal('Cedar Hollow Loop')
    // and so is Back
    await the((await app.stack.boxOf('backButton')).height >= 44).should.be.true()
    for (const button of app.barButtons) {
      // `${button.label} is 44px`
      await the((await button.boxOf()).width >= 44).should.be.true()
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
    const text = await row.boxOf('content')
    const chevron = await row.boxOf('actions')
    // the text of a row is on the right of its chevron
    await the(text.left >= chevron.right).should.be.true()

    await row.click()
    const back = await app.stack.boxOf('backButton')
    const title = await app.bar.boxOf('titleElement')
    const actions = await app.bar.boxOf('trailing')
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
    // the bar blurs what scrolls under it
    await new Shell().bar.styleOf('element', 'backdrop-filter', '::before').should.include('blur')
    await a11yAudit()

    await render(<template><IosStack /></template>)
    // no glass without the attribute
    await new Shell().bar.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | ios-stack | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const rail = setupSystemRail(hooks)

  test('the actions of each screen go to the rail, and back to the bar with no rail', async function (assert) {
    await render(<template><IosStack /></template>)
    const app = new Shell()
    assert.true(app.hasShellToolbar)
    assert.deepEqual(names(app.shellToolbar.items), ['Add a trail'])
    assert.dom('[aria-label="Add a trail"]', app.bar.element).doesNotExist()

    await app.row('Cedar Hollow Loop').click()
    assert.deepEqual(names(app.shellToolbar.items), ['Share trail', 'Save trail'])
    assert.dom('[aria-label="Share trail"]', app.bar.element).doesNotExist()
    assert.dom('[aria-label="Save trail"]', app.bar.element).doesNotExist()
    await a11yAudit()

    rail.set(false)
    await settled()
    assert.false(app.hasShellToolbar)
    assert.dom('[aria-label="Save trail"]', app.bar.element).exists()
    assert.dom('[aria-label="Share trail"]', app.bar.element).exists()
  })
})
