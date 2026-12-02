import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  CollapsibleHarness,
  CommandDialogHarness,
  SelectHarness,
  SheetHarness,
  child,
} from '@ember-joinery/test-support'
import WebDocs from 'docs-app/examples/web-docs'
import { Example } from 'docs-app/components/example'

const text = (element: Element | null) => (element?.textContent ?? '').replace(/\s+/g, ' ').trim()
const shown = (element: Element) =>
  element.ownerDocument.defaultView!.getComputedStyle(element).display !== 'none'

const links = (within: Element) => [...within.querySelectorAll<HTMLAnchorElement>('a')]

/** The documentation site, as a page object. */
class Docs extends AppShellHarness {
  @child(SelectHarness) declare version: SelectHarness
  @child(CommandDialogHarness) declare search: CommandDialogHarness
  @child(SheetHarness) declare drawer: SheetHarness

  get title(): string {
    return text(this.main.querySelector('h1'))
  }

  /** The groups of the section tree. */
  get groups(): CollapsibleHarness[] {
    return new Array(3)
      .fill(0)
      .map((_, index) => new CollapsibleHarness({ within: this.sidebar, index }))
  }

  get current(): string {
    return text(this.sidebar.querySelector('[aria-current="page"]'))
  }

  /** The heading that the table of contents marks. */
  get currentHeading(): string {
    return text(this.aside.querySelector('[aria-current="location"]'))
  }

  button(name: string): ButtonHarness {
    return new ButtonHarness({ name, within: this })
  }

  async pick(label: string, within: Element = this.sidebar): Promise<void> {
    await click(links(within).find(link => text(link) === label)!)
  }
}

module('Example | web-docs', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a header, the section tree, the article and its contents', async function (assert) {
    await render(<template><WebDocs /></template>)
    const shell = new Docs()
    assert.strictEqual(getComputedStyle(shell.header).position, 'sticky')
    assert.dom(shell.sidebar).hasAttribute('aria-label', 'Documentation')
    assert.strictEqual(getComputedStyle(shell.sidebar).position, 'sticky')
    assert.deepEqual(
      shell.groups.map(group => group.label),
      ['Get started', 'Guides', 'Reference'],
    )
    assert.deepEqual(links(shell.sidebar).map(text).slice(0, 3), [
      'Introduction',
      'Installation',
      'Quick start',
    ])
    assert.strictEqual(shell.current, 'Introduction')
    assert.strictEqual(shell.title, 'Introduction')

    assert.strictEqual(shell.aside.tagName, 'NAV')
    assert.dom(shell.aside).hasAttribute('aria-label', 'On this page')
    const headings = [...shell.main.querySelectorAll('article h2')].map(text)
    assert.deepEqual(links(shell.aside).map(text), headings, 'a link for each heading')
    assert.strictEqual(shell.currentHeading, headings[0], 'the first heading is current')
    await shell.pick(headings[2]!, shell.aside)
    assert.strictEqual(shell.currentHeading, headings[2])

    await shell.groups[2]!.close()
    assert.false(links(shell.sidebar).map(text).includes('Configuration'), 'the group collapses')

    await shell.pick('Installation')
    assert.strictEqual(shell.title, 'Installation')
    assert.strictEqual(shell.current, 'Installation')
    const pager = shell.main.querySelector('nav[aria-label="Pages"]')!
    assert.deepEqual(links(pager).map(text), ['Previous Introduction', 'Next Quick start'])
    await click(links(pager)[1]!)
    assert.strictEqual(shell.title, 'Quick start')
    await a11yAudit()
  })

  test('the search opens a command menu, and the version is a select', async function (assert) {
    await render(<template><WebDocs /></template>)
    const shell = new Docs()
    assert.false(shell.search.isOpen)
    await shell.button('search').click()
    assert.true(shell.search.isOpen)
    assert.deepEqual(shell.search.command.headings, ['Get started', 'Guides', 'Reference'])
    await a11yAudit()
    await shell.search.command.search('them')
    await shell.search.command.choose('Theming')
    assert.false(shell.search.isOpen)
    assert.strictEqual(shell.title, 'Theming')

    assert.strictEqual(shell.version.label, 'Version')
    assert.strictEqual(shell.version.valueText, 'v3.2')
    await shell.version.open()
    await shell.version.select('v3.1')
    assert.strictEqual(shell.version.valueText, 'v3.1')
    await a11yAudit()
  })

  test('on a phone: a menu button opens the section tree in a sheet', async function (assert) {
    await render(
      <template>
        <Example @name="web-docs" @title="web-docs" @block={{true}} @blockHeight={{800}} />
      </template>,
    )
    await click('[data-test-example-width="375"]')
    const frame = () => find('iframe[width="375"]') as HTMLIFrameElement | null
    await waitUntil(() => frame()?.contentDocument?.querySelector('[data-jn-app-shell-main] h1'))
    const shell = new Docs({ within: frame()!.contentDocument!.body })
    assert.false(shown(shell.sidebar), 'no sidebar')
    assert.false(shown(shell.aside), 'no table of contents')
    assert.false(shell.drawer.isOpen)
    assert.true(shell.drawer.trigger.getBoundingClientRect().height >= 44, 'a touch target')

    await shell.drawer.open()
    assert.true(shell.drawer.isOpen)
    const tree = shell.drawer.content!.querySelector('nav[aria-label="Documentation"]')!
    assert.true(links(tree).length >= 8, 'the same tree')
    await shell.pick('Theming', tree)
    assert.false(shell.drawer.isOpen, 'a link closes the sheet')
    assert.strictEqual(shell.title, 'Theming')

    await shell.drawer.open()
    await shell.drawer.close()
    assert.false(shell.drawer.isOpen)
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the section tree is on the right of the article', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebDocs /></DirectionProvider>
      </template>,
    )
    const shell = new Docs()
    const main = shell.main.getBoundingClientRect()
    assert.true(shell.sidebar.getBoundingClientRect().left >= main.right - 1)
    assert.true(shell.aside.getBoundingClientRect().right <= main.left + 1)
    await a11yAudit()
  })

  test('glass: the header and the sidebar are materials', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><WebDocs /></div>
      </template>,
    )
    const shell = new Docs()
    for (const bar of [shell.header, shell.sidebar]) {
      assert.true(getComputedStyle(bar, '::before').backdropFilter.includes('blur'))
    }
    find('[data-jn-material]')!.removeAttribute('data-jn-material')
    assert.strictEqual(getComputedStyle(shell.header, '::before').content, 'none', 'opaque')
    await a11yAudit()
  })
})
