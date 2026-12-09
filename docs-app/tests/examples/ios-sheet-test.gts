import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  DocumentHarness,
  DrawerHarness,
  ItemHarness,
  NavigationBarHarness,
  SheetHarness,
  child,
  the,
  setupSystemRail,
} from '@ember-joinery/test-support'
import IosSheet from 'docs-app/examples/ios-sheet'
import { Example } from 'docs-app/components/example'

/** The shell, as a page object: the frame, its bar, the map, the sheet and the cover. */
class Shell extends AppShellHarness {
  @child(NavigationBarHarness) declare bar: NavigationBarHarness
  @child(DrawerHarness) declare sheet: DrawerHarness
  @child(SheetHarness) declare cover: SheetHarness

  /** The map behind the sheet. */
  get map(): HTMLElement {
    return this.main.querySelector<HTMLElement>('[aria-label="Map"]')!
  }

  /** The pins of the map. */
  get pins(): ButtonHarness[] {
    return all(ButtonHarness, this.map).filter(pin => pin.isPressed !== undefined)
  }

  /** A pin of the map, by the name of its place. */
  pin(name: string): ButtonHarness {
    return button(this.map, name)
  }

  /** The place that the map shows as selected. */
  get selected(): string {
    return this.map.querySelector('[role="status"]')!.textContent!.replace(/\s+/g, ' ').trim()
  }

  /** A button of the sheet, by its name. */
  inSheet(label: string): ButtonHarness {
    return button(this.sheet.content!, label)
  }

  /** The rows of the sheet: one for each place. */
  get rows(): ItemHarness[] {
    return all(ItemHarness, this.sheet.content!)
  }

  /** A button of the cover, by its name. */
  inCover(label: string): ButtonHarness {
    return button(this.cover.content!, label)
  }

  /** Where the top of the sheet is, on the page. */
  get sheetTop(): number {
    return this.sheet.content!.getBoundingClientRect().top
  }

  /** The height of the window the shell is in: the frame's, in the phone test. */
  get viewHeight(): number {
    return this.element.ownerDocument.defaultView!.innerHeight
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

/** Each instance of a component inside an element, also in the frame of the phone test. */
function all<T extends { exists: boolean }>(
  Type: new (options: { within: Element; index: number }) => T,
  within: Element,
): T[] {
  const found: T[] = []
  for (let index = 0; ; index++) {
    const harness = new Type({ within, index })
    if (!harness.exists) return found
    found.push(harness)
  }
}

function button(within: Element, label: string): ButtonHarness {
  return all(ButtonHarness, within).find(candidate => candidate.label === label)!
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
  return new GuideFrame().phoneBody('[aria-label="Map"]')
}

module('Example | ios-sheet', function (hooks) {
  setupRenderingTest(hooks)

  test('the wide layout: a centred column, and a sheet that leaves the map usable', async function () {
    await render(<template><IosSheet /></template>)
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
    await app.bar.read('title').should.equal('Nearby')
    // ten pins
    await app.read('pins').should.have.length(10)
    await app.sheet.textOf('trigger').should.equal('Show places')
    await app.sheet.read('isOpen').should.be.false()
    await a11yAudit()

    await app.sheet.open()
    await app.sheet.afterOpening()
    await app.sheet.read('isOpen').should.be.true()
    // the page behind it stays in use
    await app.sheet.read('isModal').should.be.false()
    // with no overlay
    await app.sheet.read('overlay').should.be.null()
    await app.sheet.read('side').should.equal('bottom')
    await app.sheet.read('label').should.equal('Places nearby')
    // a handle to drag
    await app.sheet.locate('handle').should.not.be.absent()
    // it opens at the medium detent
    await app.sheet.read('activeSnapPoint').should.equal('0.5')
    await app.sheet.classesOf('content').should.include('jn-material')
    await app.sheet.attributeOf('content', 'data-material').should.equal('sheet')
    // as wide as the column
    await app.sheet.styleOf('content', 'max-width').should.equal('480px')
    await app.read('rows').should.have.length(10)

    await app.pin('Cinder Coffee').click()
    // a press on the map leaves the sheet open
    await app.sheet.read('isOpen').should.be.true()
    await app.pin('Cinder Coffee').read('isPressed').should.be.true()
    await app.read('selected').should.match(/^Cinder Coffee/)
    const row = app.rows.find(candidate => candidate.title === 'Cinder Coffee')!
    // the sheet shows the same place
    await row.attributeOf('element', 'aria-pressed').should.equal('true')

    await app.rows.find(candidate => candidate.title === 'Lantern Books')!.click()
    // and a row selects its pin
    await app.pin('Lantern Books').read('isPressed').should.be.true()
    await a11yAudit()

    await app.inSheet('Make the sheet larger').click()
    await waitUntil(() => app.sheet.activeSnapPoint === '1')
    // the large detent
    await the(Boolean(app.inSheet('Make the sheet smaller'))).should.be.true()
    await app.inSheet('Close').click()
    await waitUntil(() => !app.sheet.isOpen)
    await app.sheet.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('the second button opens a cover of the full screen', async function () {
    await render(<template><IosSheet /></template>)
    const app = new Shell()
    await app.cover.attributeOf('trigger', 'aria-label').should.equal('Add a place')
    await app.cover.open()
    await app.cover.read('isOpen').should.be.true()
    await app.cover.read('isModal').should.be.true()
    await app.cover.read('side').should.equal('bottom')
    await app.cover.read('label').should.equal('New place')
    // as high as the window
    await app.cover.styleOf('content', 'height').should.equal(`${app.viewHeight}px`)
    await a11yAudit()

    await app.inCover('Cancel').click()
    await waitUntil(() => !app.cover.isOpen)
    await app.cover.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('on a phone: the sheet rests near half of the screen, then at all of it', async function () {
    const page = await phoneFrame('ios-sheet')
    const app = new Shell({ within: page })
    // the full width
    await the((await app.boxOf()).width).should.equal(375)
    // no border
    await app.styleOf('element', 'border-left-width').should.equal('0px')
    // a 44px target
    await the((await app.sheet.boxOf('trigger')).height >= 44).should.be.true()
    // a 44px target
    await the((await app.cover.boxOf('trigger')).height >= 44).should.be.true()
    // a pin too
    await the((await app.pin('Cinder Coffee').boxOf()).height >= 44).should.be.true()

    await app.sheet.open()
    await app.sheet.afterOpening()
    // the sheet has the full width
    await the((await app.sheet.boxOf('content')).width).should.equal(375)
    await app.sheet.read('activeSnapPoint').should.equal('0.5')
    const height = app.viewHeight
    const medium = () => app.sheetTop > height * 0.4 && app.sheetTop < height * 0.6
    await waitUntil(medium, { timeout: 3000 }).catch(() => {})
    // `the medium detent: the sheet starts near half of ${height}px, at ${app.sheetTop}px`
    await the(medium()).should.be.true()

    await app.pin('Cinder Coffee').click()
    // the map stays in use
    await app.sheet.read('isOpen').should.be.true()
    await app.pin('Cinder Coffee').read('isPressed').should.be.true()

    await app.inSheet('Make the sheet larger').click()
    await waitUntil(() => app.sheetTop < app.viewHeight * 0.1, { timeout: 3000 })
    // the large detent
    await app.sheet.read('activeSnapPoint').should.equal('1')
    await app.inSheet('Close').click()
    await waitUntil(() => !app.sheet.isOpen)

    await app.cover.open()
    const cover = await app.cover.boxOf('content')
    await the(cover.width).should.equal(375)
    // the cover fills the screen
    await the(cover.height).should.equal(app.viewHeight)
    await app.inCover('Cancel').click()
    await waitUntil(() => !app.cover.isOpen)
    await app.cover.read('isOpen').should.be.false()
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the map and the bars change sides', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IosSheet /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const title = await app.bar.boxOf('titleElement')
    const add = await app.cover.boxOf('trigger')
    // the action of the bar is on the left of the title
    await the(add.right <= title.left).should.be.true()
    const map = await app.boxOf('map')
    const pin = await app.pin('Cinder Coffee').boxOf()
    // a pin near the start is in the right half
    await the(pin.left > map.left + map.width / 2).should.be.true()

    await app.sheet.open()
    await app.sheet.afterOpening()
    const heading = await app.sheet.boxOf('title')
    const close = await app.inSheet('Close').boxOf()
    // the buttons of the sheet are on the left of its title
    await the(close.right <= heading.left).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><IosSheet /></div>
      </template>,
    )
    const app = new Shell()
    // the bar blurs what scrolls under it
    await app.bar.styleOf('element', 'backdrop-filter', '::before').should.include('blur')
    await app.sheet.open()
    await app.sheet.afterOpening()
    // and the sheet blurs the map
    await app.sheet.styleOf('content', 'backdrop-filter', '::before').should.include('blur')
    await a11yAudit()

    await render(<template><IosSheet /></template>)
    const opaque = new Shell()
    // no glass without the attribute
    await opaque.bar.styleOf('element', 'content', '::before').should.equal('none')
    await opaque.sheet.open()
    await opaque.sheet.afterOpening()
    // and the sheet is opaque
    await opaque.sheet.styleOf('content', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | ios-sheet | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const rail = setupSystemRail(hooks)

  test('Add a place goes to the rail, and back to the bar with no rail', async function (assert) {
    await render(<template><IosSheet /></template>)
    const app = new Shell()
    assert.true(app.hasShellToolbar)
    assert.dom('[aria-label="Add a place"]', app.shellToolbar.element).exists('in the rail')
    assert.dom('[aria-label="Add a place"]', app.bar.element).doesNotExist()
    // the button in the rail still opens the cover
    await app.cover.open()
    assert.true(app.cover.isOpen, 'the cover opens')
    await app.cover.close()
    await a11yAudit()

    rail.set(false)
    await settled()
    assert.false(app.hasShellToolbar)
    assert.dom('[aria-label="Add a place"]', app.bar.element).exists()
  })
})
