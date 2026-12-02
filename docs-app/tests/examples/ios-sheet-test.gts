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

  test('the wide layout: a centred column, and a sheet that leaves the map usable', async function (assert) {
    await render(<template><IosSheet /></template>)
    const app = new Shell()
    assert.true(app.isFullscreen, 'only the content scrolls')
    const frame = getComputedStyle(app.element)
    assert.strictEqual(frame.maxWidth, '480px', 'a column of 30rem at most')
    assert.strictEqual(frame.marginLeft, frame.marginRight, 'in the centre')
    assert.strictEqual(frame.borderLeftWidth, '1px', 'with a border at each side')
    assert.strictEqual(app.mainLandmarks, 1)
    assert.strictEqual(app.topHeadings, 1)
    assert.strictEqual(app.bar.title, 'Nearby')
    assert.strictEqual(app.pins.length, 10, 'ten pins')
    assert.dom(app.sheet.trigger).hasText('Show places')
    assert.false(app.sheet.isOpen)
    await a11yAudit()

    await app.sheet.open()
    await app.sheet.afterOpening()
    assert.true(app.sheet.isOpen)
    assert.false(app.sheet.isModal, 'the page behind it stays in use')
    assert.strictEqual(app.sheet.overlay, null, 'with no overlay')
    assert.strictEqual(app.sheet.side, 'bottom')
    assert.strictEqual(app.sheet.label, 'Places nearby')
    assert.ok(app.sheet.handle, 'a handle to drag')
    assert.strictEqual(app.sheet.activeSnapPoint, '0.5', 'it opens at the medium detent')
    assert.dom(app.sheet.content).hasClass('jn-material')
    assert.dom(app.sheet.content).hasAttribute('data-material', 'sheet')
    assert.strictEqual(
      getComputedStyle(app.sheet.content!).maxWidth,
      '480px',
      'as wide as the column',
    )
    assert.strictEqual(app.rows.length, 10)

    await app.pin('Cinder Coffee').click()
    assert.true(app.sheet.isOpen, 'a press on the map leaves the sheet open')
    assert.true(app.pin('Cinder Coffee').isPressed)
    assert.true(app.selected.startsWith('Cinder Coffee'))
    const row = app.rows.find(candidate => candidate.title === 'Cinder Coffee')!
    assert.dom(row.element).hasAttribute('aria-pressed', 'true', 'the sheet shows the same place')

    await app.rows.find(candidate => candidate.title === 'Lantern Books')!.click()
    assert.true(app.pin('Lantern Books').isPressed, 'and a row selects its pin')
    await a11yAudit()

    await app.inSheet('Make the sheet larger').click()
    await waitUntil(() => app.sheet.activeSnapPoint === '1')
    assert.ok(app.inSheet('Make the sheet smaller'), 'the large detent')
    await app.inSheet('Close').click()
    await waitUntil(() => !app.sheet.isOpen)
    assert.false(app.sheet.isOpen)
    await a11yAudit()
  })

  test('the second button opens a cover of the full screen', async function (assert) {
    await render(<template><IosSheet /></template>)
    const app = new Shell()
    assert.strictEqual(app.cover.trigger.getAttribute('aria-label'), 'Add a place')
    await app.cover.open()
    assert.true(app.cover.isOpen)
    assert.true(app.cover.isModal)
    assert.strictEqual(app.cover.side, 'bottom')
    assert.strictEqual(app.cover.label, 'New place')
    const content = app.cover.content!
    assert.strictEqual(
      getComputedStyle(content).height,
      `${window.innerHeight}px`,
      'as high as the window',
    )
    await a11yAudit()

    await button(content, 'Cancel').click()
    await waitUntil(() => !app.cover.isOpen)
    assert.false(app.cover.isOpen)
    await a11yAudit()
  })

  test('on a phone: the sheet rests near half of the screen, then at all of it', async function (assert) {
    const page = await phoneFrame('ios-sheet')
    const view = page.ownerDocument.defaultView!
    const app = new Shell({ within: page })
    assert.strictEqual(app.element.getBoundingClientRect().width, 375, 'the full width')
    assert.strictEqual(view.getComputedStyle(app.element).borderLeftWidth, '0px', 'no border')
    assert.ok(app.sheet.trigger.getBoundingClientRect().height >= 44, 'a 44px target')
    assert.ok(app.cover.trigger.getBoundingClientRect().height >= 44, 'a 44px target')
    assert.ok(app.pin('Cinder Coffee').element.getBoundingClientRect().height >= 44, 'a pin too')

    await app.sheet.open()
    await app.sheet.afterOpening()
    const content = app.sheet.content!
    assert.strictEqual(content.getBoundingClientRect().width, 375, 'the sheet has the full width')
    assert.strictEqual(app.sheet.activeSnapPoint, '0.5')
    const height = view.innerHeight
    const medium = () => top(content) > height * 0.4 && top(content) < height * 0.6
    await waitUntil(medium, { timeout: 3000 }).catch(() => {})
    assert.true(
      medium(),
      `the medium detent: the sheet starts near half of ${height}px, at ${top(content)}px`,
    )

    await app.pin('Cinder Coffee').click()
    assert.true(app.sheet.isOpen, 'the map stays in use')
    assert.true(app.pin('Cinder Coffee').isPressed)

    await app.inSheet('Make the sheet larger').click()
    await waitUntil(() => top(content) < view.innerHeight * 0.1, { timeout: 3000 })
    assert.strictEqual(app.sheet.activeSnapPoint, '1', 'the large detent')
    await app.inSheet('Close').click()
    await waitUntil(() => !app.sheet.isOpen)

    await app.cover.open()
    const cover = app.cover.content!.getBoundingClientRect()
    assert.strictEqual(cover.width, 375)
    assert.strictEqual(cover.height, view.innerHeight, 'the cover fills the screen')
    await button(app.cover.content!, 'Cancel').click()
    await waitUntil(() => !app.cover.isOpen)
    assert.false(app.cover.isOpen)
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the map and the bars change sides', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IosSheet /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const title = app.bar.titleElement!.getBoundingClientRect()
    const add = app.cover.trigger.getBoundingClientRect()
    assert.ok(add.right <= title.left, 'the action of the bar is on the left of the title')
    const map = app.map.getBoundingClientRect()
    const pin = app.pin('Cinder Coffee').element.getBoundingClientRect()
    assert.ok(pin.left > map.left + map.width / 2, 'a pin near the start is in the right half')

    await app.sheet.open()
    await app.sheet.afterOpening()
    const heading = app.sheet.title!.getBoundingClientRect()
    const close = app.inSheet('Close').element.getBoundingClientRect()
    assert.ok(close.right <= heading.left, 'the buttons of the sheet are on the left of its title')
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><IosSheet /></div>
      </template>,
    )
    const app = new Shell()
    const bar = () => getComputedStyle(new Shell().bar.element, '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the bar blurs what scrolls under it')
    await app.sheet.open()
    await app.sheet.afterOpening()
    const sheet = () => getComputedStyle(new Shell().sheet.content!, '::before')
    assert.true(sheet().backdropFilter.includes('blur'), 'and the sheet blurs the map')
    await a11yAudit()

    await render(<template><IosSheet /></template>)
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    await new Shell().sheet.open()
    await new Shell().sheet.afterOpening()
    assert.strictEqual(sheet().content, 'none', 'and the sheet is opaque')
    await a11yAudit()
  })
})
