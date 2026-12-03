import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  DrawerHarness,
  ItemHarness,
  NavigationBarHarness,
  SheetHarness,
  child,
  the,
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

const top = (element: Element) => element.getBoundingClientRect().top

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{760}} />
    </template>,
  )
  await click('[data-test-example-width="375"]')
  const frame = () => find('iframe[width="375"]') as HTMLIFrameElement | null
  await waitUntil(() => frame()?.contentDocument?.querySelector('[aria-label="Map"]'))
  return frame()!.contentDocument!.body
}

module('Example | ios-sheet', function (hooks) {
  setupRenderingTest(hooks)

  test('the wide layout: a centred column, and a sheet that leaves the map usable', async function () {
    await render(<template><IosSheet /></template>)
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
    await the(Boolean(app.sheet.handle)).should.be.true()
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
    await the(app.selected.startsWith('Cinder Coffee')).should.be.true()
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
    await the(app.cover.trigger.getAttribute('aria-label')).should.equal('Add a place')
    await app.cover.open()
    await app.cover.read('isOpen').should.be.true()
    await app.cover.read('isModal').should.be.true()
    await app.cover.read('side').should.equal('bottom')
    await app.cover.read('label').should.equal('New place')
    const content = app.cover.content!
    // as high as the window
    await the(getComputedStyle(content).height).should.equal(`${window.innerHeight}px`)
    await a11yAudit()

    await button(content, 'Cancel').click()
    await waitUntil(() => !app.cover.isOpen)
    await app.cover.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('on a phone: the sheet rests near half of the screen, then at all of it', async function () {
    const page = await phoneFrame('ios-sheet')
    const view = page.ownerDocument.defaultView!
    const app = new Shell({ within: page })
    // the full width
    await the(app.element.getBoundingClientRect().width).should.equal(375)
    // no border
    await the(view.getComputedStyle(app.element).borderLeftWidth).should.equal('0px')
    // a 44px target
    await the(app.sheet.trigger.getBoundingClientRect().height >= 44).should.be.true()
    // a 44px target
    await the(app.cover.trigger.getBoundingClientRect().height >= 44).should.be.true()
    // a pin too
    await the(
      app.pin('Cinder Coffee').element.getBoundingClientRect().height >= 44,
    ).should.be.true()

    await app.sheet.open()
    await app.sheet.afterOpening()
    const content = app.sheet.content!
    // the sheet has the full width
    await the(content.getBoundingClientRect().width).should.equal(375)
    await app.sheet.read('activeSnapPoint').should.equal('0.5')
    const height = view.innerHeight
    const medium = () => top(content) > height * 0.4 && top(content) < height * 0.6
    await waitUntil(medium, { timeout: 3000 }).catch(() => {})
    // `the medium detent: the sheet starts near half of ${height}px, at ${top(content)}px`
    await the(medium()).should.be.true()

    await app.pin('Cinder Coffee').click()
    // the map stays in use
    await app.sheet.read('isOpen').should.be.true()
    await app.pin('Cinder Coffee').read('isPressed').should.be.true()

    await app.inSheet('Make the sheet larger').click()
    await waitUntil(() => top(content) < view.innerHeight * 0.1, { timeout: 3000 })
    // the large detent
    await app.sheet.read('activeSnapPoint').should.equal('1')
    await app.inSheet('Close').click()
    await waitUntil(() => !app.sheet.isOpen)

    await app.cover.open()
    const cover = app.cover.content!.getBoundingClientRect()
    await the(cover.width).should.equal(375)
    // the cover fills the screen
    await the(cover.height).should.equal(view.innerHeight)
    await button(app.cover.content!, 'Cancel').click()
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
    const title = app.bar.titleElement!.getBoundingClientRect()
    const add = app.cover.trigger.getBoundingClientRect()
    // the action of the bar is on the left of the title
    await the(add.right <= title.left).should.be.true()
    const map = app.map.getBoundingClientRect()
    const pin = app.pin('Cinder Coffee').element.getBoundingClientRect()
    // a pin near the start is in the right half
    await the(pin.left > map.left + map.width / 2).should.be.true()

    await app.sheet.open()
    await app.sheet.afterOpening()
    const heading = app.sheet.title!.getBoundingClientRect()
    const close = app.inSheet('Close').element.getBoundingClientRect()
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
    const bar = () => getComputedStyle(new Shell().bar.element, '::before')
    // the bar blurs what scrolls under it
    await the(bar().backdropFilter.includes('blur')).should.be.true()
    await app.sheet.open()
    await app.sheet.afterOpening()
    const sheet = () => getComputedStyle(new Shell().sheet.content!, '::before')
    // and the sheet blurs the map
    await the(sheet().backdropFilter.includes('blur')).should.be.true()
    await a11yAudit()

    await render(<template><IosSheet /></template>)
    // no glass without the attribute
    await the(bar().content).should.equal('none')
    await new Shell().sheet.open()
    await new Shell().sheet.afterOpening()
    // and the sheet is opaque
    await the(sheet().content).should.equal('none')
    await a11yAudit()
  })
})
