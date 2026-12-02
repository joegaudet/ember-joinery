import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  CardHarness,
  DropdownMenuHarness,
  ToolbarHarness,
  child,
} from '@ember-joinery/test-support'
import WebCanvas from 'docs-app/examples/web-canvas'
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
  await waitUntil(() => body()?.querySelector('[data-canvas-column]'))
  return body()!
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

  test('the desktop layout: a board under a compact header, with floating controls', async function (assert) {
    await render(<template><WebCanvas /></template>)
    const shell = new Canvas()
    assert.true(shell.isFullscreen)
    assert.dom(shell.heading).hasText('Q3 launch board')
    assert.strictEqual(style(shell.header).height, '48px', 'a compact header')
    assert.false(shell.has('sidebar'), 'it has no navigation')

    assert.dom(shell.board).hasAttribute('aria-label', 'Board').hasAttribute('tabindex', '0')
    assert.strictEqual(style(shell.board).overflowX, 'auto')
    assert.deepEqual(shell.columnNames, ['Backlog', 'In progress', 'In review', 'Done'])
    assert.true(shell.board.scrollHeight > shell.board.clientHeight, 'the cards overflow the board')

    assert.strictEqual(shell.tools.orientation, 'vertical')
    assert.strictEqual(shell.tools.label, 'Tools')
    assert.deepEqual(shell.tools.labels, ['Select', 'Pan', 'Add card', 'Comment', 'Filter'])
    assert.dom(shell.tools.element).hasClass('jn-material').hasAttribute('data-material', 'popover')
    await shell.tools.focus()
    await shell.tools.press('ArrowDown')
    assert.strictEqual(shell.tools.focusedLabel, 'Pan')
    await click(shell.tools.focused!)
    assert.dom(shell.tools.focused).hasAttribute('aria-pressed', 'true', 'the tool is picked')

    assert.true(text(shell.zoom).includes('100%'))
    await shell.button('zoom-in').click()
    assert.true(text(shell.zoom).includes('110%'))

    await shell.button('share').click()
    assert.strictEqual(shell.button('share').text, 'Link copied')
    await a11yAudit()
  })

  test('a card moves to another column from its "Move to" menu', async function (assert) {
    await render(<template><WebCanvas /></template>)
    const shell = new Canvas()
    const title = shell.cards('Backlog')[0]!
    const menu = shell.moveMenu(title)
    await menu.open()
    assert.deepEqual(menu.items, ['In progress', 'In review', 'Done'], 'the other columns')
    await a11yAudit()
    await menu.select('In review')
    assert.false(shell.cards('Backlog').includes(title))
    assert.strictEqual(shell.cards('In review').at(-1), title, 'at the end of its new column')
    await a11yAudit()
  })

  test('on a phone: the columns snap, and the toolbar is a bar at the bottom', async function (assert) {
    const page = await phoneFrame('web-canvas')
    const shell = new Canvas({ within: page })
    await waitUntil(() => shell.tools.orientation === 'horizontal')
    const bar = shell.tools.element.getBoundingClientRect()
    assert.true(bar.width > bar.height, 'a horizontal bar')
    assert.true(bar.bottom > 700 && bar.bottom <= 800, 'above the bottom of the screen')
    // A button's size is a transition (`transition-all`), so this waits for its end.
    const tool = shell.tools.controls[0]!
    await waitUntil(() => tool.getBoundingClientRect().height >= 44)
    assert.true(tool.getBoundingClientRect().height >= 44, 'a touch target')
    assert.true(style(shell.board).scrollSnapType.startsWith('x'))
    assert.strictEqual(style(shell.columns[0]!).scrollSnapAlign, 'start')
    assert.true(shell.board.scrollWidth > shell.board.clientWidth, 'the columns scroll sideways')
    // The arrow keys are not tested here. In a frame, the roving focus of the primitives reads
    // the focus of the page's document, not of the frame's, so the keys do not move focus.
    // The desktop test covers the keys.
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the toolbar is on the right of the board', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebCanvas /></DirectionProvider>
      </template>,
    )
    const shell = new Canvas()
    const board = shell.board.getBoundingClientRect()
    const tools = shell.tools.element.getBoundingClientRect()
    assert.true(tools.left > board.left + board.width / 2)
    assert.true(shell.zoom.getBoundingClientRect().right < board.left + board.width / 2)
    await a11yAudit()
  })

  test('glass: the header, the toolbar and the zoom control are materials', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><WebCanvas /></div>
      </template>,
    )
    const shell = new Canvas()
    for (const bar of [shell.header, shell.tools.element, shell.zoom]) {
      assert.true(getComputedStyle(bar, '::before').backdropFilter.includes('blur'))
    }
    shell.removeGlass()
    assert.strictEqual(getComputedStyle(shell.tools.element, '::before').content, 'none', 'opaque')
    await a11yAudit()
  })
})
