import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render, settled, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  CardHarness,
  DocumentHarness,
  DropdownMenuHarness,
  ToolbarHarness,
  child,
  setupSystemRail,
  the,
} from '@ember-joinery/test-support'
import WebCanvas from 'docs-app/examples/web-canvas'
import { Example } from 'docs-app/components/example'

/** The `aria-label` of each element, or its text. */
const names = (elements: Element[]) =>
  elements.map(element => element.getAttribute('aria-label') ?? element.textContent!.trim())

/** The names of the buttons in an element. */
const buttons = (within: Element) => names([...within.querySelectorAll('button')])

const text = (element: Element | null) => (element?.textContent ?? '').replace(/\s+/g, ' ').trim()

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
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new GuideFrame().phoneBody('[data-canvas-column]')
}

/** The workspace, as a page object: the board, its columns and the floating controls. */
class Canvas extends AppShellHarness {
  @child(ToolbarHarness) declare tools: ToolbarHarness

  /** The title of the board: the shell's one `<h1>`. */
  get heading(): HTMLElement {
    return this.header.querySelector('h1')!
  }

  /** The region that scrolls. */
  get board(): HTMLElement {
    return this.main.querySelector<HTMLElement>('[role="region"]')!
  }

  get columns(): HTMLElement[] {
    return [...this.board.querySelectorAll<HTMLElement>('[data-canvas-column]')]
  }

  get columnNames(): string[] {
    return this.columns.map(column => text(column.querySelector('h2 span')))
  }

  /** The titles of the cards in a column. */
  cards(column: string): string[] {
    const element = this.columns[this.columnNames.indexOf(column)]!
    return this.findAll(CardHarness)
      .filter(card => element.contains(card.element))
      .map(card => card.title)
  }

  /** The "Move to" menu of a card. */
  moveMenu(title: string): DropdownMenuHarness {
    return this.findAll(CardHarness)
      .find(card => card.title === title)!
      .find(DropdownMenuHarness)
  }

  /** Whether the cards overflow the board, down. */
  get boardScrollsDown(): boolean {
    return this.board.scrollHeight > this.board.clientHeight
  }

  /** Whether the columns overflow the board, sideways. */
  get boardScrollsSideways(): boolean {
    return this.board.scrollWidth > this.board.clientWidth
  }

  /** The height of the first tool. */
  get firstToolHeight(): number {
    return this.tools.controls[0]!.getBoundingClientRect().height
  }

  get zoom(): HTMLElement {
    return this.main.querySelector<HTMLElement>('[data-canvas-zoom]')!
  }

  button(name: string): ButtonHarness {
    return new ButtonHarness({ name, within: this })
  }

  /** Takes away the glass that the test's wrapper asks for. */
  removeGlass(): void {
    this.element.closest('[data-jn-material]')!.removeAttribute('data-jn-material')
  }
}

module('Example | web-canvas', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a board under a compact header, with floating controls', async function () {
    await render(<template><WebCanvas /></template>)
    const shell = new Canvas()
    await shell.read('isFullscreen').should.be.true()
    await shell.textOf('heading').should.equal('Q3 launch board')
    // a compact header
    await shell.styleOf('header', 'height').should.equal('48px')
    // it has no navigation
    await the(shell.has('sidebar')).should.be.false()

    await shell.attributeOf('board', 'aria-label').should.equal('Board')
    await shell.attributeOf('board', 'tabindex').should.equal('0')
    await shell.styleOf('board', 'overflow-x').should.equal('auto')
    await shell.read('columnNames').should.eql(['Backlog', 'In progress', 'In review', 'Done'])
    // the cards overflow the board
    await shell.read('boardScrollsDown').should.be.true()

    await shell.tools.read('orientation').should.equal('vertical')
    await shell.tools.read('label').should.equal('Tools')
    await shell.tools.read('labels').should.eql(['Select', 'Pan', 'Add card', 'Comment', 'Filter'])
    await shell.tools.classesOf().should.include('jn-material')
    await shell.tools.attributeOf('element', 'data-material').should.equal('popover')
    await shell.tools.focus()
    await shell.tools.press('ArrowDown')
    await shell.tools.read('focusedLabel').should.equal('Pan')
    await click(shell.tools.focused!)
    // the tool is picked
    await shell.tools.attributeOf('focused', 'aria-pressed').should.equal('true')

    await shell.textOf('zoom').should.include('100%')
    await shell.button('zoom-in').click()
    await shell.textOf('zoom').should.include('110%')

    await shell.button('share').click()
    await shell.button('share').read('text').should.equal('Link copied')
    await a11yAudit()
  })

  test('a card moves to another column from its "Move to" menu', async function () {
    await render(<template><WebCanvas /></template>)
    const shell = new Canvas()
    const title = shell.cards('Backlog')[0]!
    const menu = shell.moveMenu(title)
    await menu.open()
    // the other columns
    await menu.read('items').should.eql(['In progress', 'In review', 'Done'])
    await a11yAudit()
    await menu.select('In review')
    await the(shell.cards('Backlog').includes(title)).should.be.false()
    // at the end of its new column
    await the(shell.cards('In review').at(-1)).should.equal(title)
    await a11yAudit()
  })

  test('on a phone: the columns snap, and the toolbar is a bar at the bottom', async function () {
    const page = await phoneFrame('web-canvas')
    const shell = new Canvas({ within: page })
    await waitUntil(() => shell.tools.orientation === 'horizontal')
    const bar = await shell.tools.boxOf()
    // a horizontal bar
    await the(bar.width > bar.height).should.be.true()
    // above the bottom of the screen
    await the(bar.bottom > 700 && bar.bottom <= 800).should.be.true()
    // A button's size is a transition (`transition-all`), so this waits for its end.
    await waitUntil(() => shell.firstToolHeight >= 44)
    // a touch target
    await the((await shell.tools.boxOf(shell.tools.controls[0]!)).height >= 44).should.be.true()
    await shell.styleOf('board', 'scroll-snap-type').should.match(/^x/)
    await shell.styleOf(shell.columns[0]!, 'scroll-snap-align').should.equal('start')
    // the columns scroll sideways
    await shell.read('boardScrollsSideways').should.be.true()
    // The arrow keys are not tested here. In a frame, the roving focus of the primitives reads
    // the focus of the page's document, not of the frame's, so the keys do not move focus.
    // The desktop test covers the keys.
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the toolbar is on the right of the board', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebCanvas /></DirectionProvider>
      </template>,
    )
    const shell = new Canvas()
    const board = await shell.boxOf('board')
    const tools = await shell.tools.boxOf()
    await the(tools.left > board.left + board.width / 2).should.be.true()
    await the((await shell.boxOf('zoom')).right < board.left + board.width / 2).should.be.true()
    await a11yAudit()
  })

  test('glass: the header, the toolbar and the zoom control are materials', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebCanvas /></div>
      </template>,
    )
    const shell = new Canvas()
    for (const bar of [shell.header, shell.tools.element, shell.zoom]) {
      await shell.styleOf(bar, 'backdrop-filter', '::before').should.match(/blur/)
    }
    shell.removeGlass()
    // opaque
    await shell.tools.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-canvas | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const rail = setupSystemRail(hooks)

  test('the Share action goes to the rail, and comes back without it', async function (assert) {
    await render(<template><WebCanvas /></template>)
    const app = new Canvas()
    assert.true(app.hasShellToolbar)
    assert.deepEqual(app.shellToolbar.controls, [], 'the app has no controls for the rail')
    assert.deepEqual(names(app.shellToolbar.items), ['Share'], 'the main action is in the rail')
    assert.deepEqual(buttons(app.header), [], 'and not in the header')
    await a11yAudit()

    rail.set(false)
    await settled()
    assert.false(app.hasShellToolbar)
    assert.deepEqual(buttons(app.header), ['Share'], 'the main action is back in the header')
  })
})
