import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, getRootElement, render, settled, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  CollapsibleHarness,
  CommandDialogHarness,
  DocumentHarness,
  SelectHarness,
  SheetHarness,
  child,
  setupSystemRail,
  the,
} from '@ember-joinery/test-support'
import WebDocs from 'docs-app/examples/web-docs'
import { Example } from 'docs-app/components/example'

/** The `aria-label` of each element, or its text. */
const names = (elements: Element[]) =>
  elements.map(element => element.getAttribute('aria-label') ?? element.textContent!.trim())

/** The names of the buttons in an element. */
const buttons = (within: Element) => names([...within.querySelectorAll('button')])

const text = (element: Element | null) => (element?.textContent ?? '').replace(/\s+/g, ' ').trim()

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
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new ExampleFrame().phoneBody('[data-jn-app-shell-main] h1')
}

/** The documentation site, as a page object. */
class Docs extends AppShellHarness {
  @child(SelectHarness) declare version: SelectHarness
  @child(CommandDialogHarness) declare search: CommandDialogHarness
  @child(SheetHarness) declare drawer: SheetHarness

  /** The links in an element of the shell. */
  links(within: Element): HTMLAnchorElement[] {
    return [...within.querySelectorAll<HTMLAnchorElement>('a')]
  }

  /** The text of each link of the section tree. */
  get treeLinks(): string[] {
    return this.links(this.sidebar).map(text)
  }

  /** The section tree in the phone's sheet. */
  get drawerTree(): HTMLElement {
    return this.drawer.content!.querySelector<HTMLElement>('nav[aria-label="Documentation"]')!
  }

  /** The headings of the article. */
  get headings(): string[] {
    return [...this.main.querySelectorAll('article h2')].map(text)
  }

  /** The text of each link of the table of contents. */
  get contents(): string[] {
    return this.links(this.aside).map(text)
  }

  /** The links to the previous and the next page, under the article. */
  get pager(): HTMLAnchorElement[] {
    return this.links(this.main.querySelector('nav[aria-label="Pages"]')!)
  }

  /** The text of each link of the pager, in order. */
  get pagerTexts(): string[] {
    return this.pager.map(text)
  }

  /** Removes `data-jn-material` from the element around the shell that has it. */
  dropMaterial(): void {
    this.element.closest('[data-jn-material]')!.removeAttribute('data-jn-material')
  }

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
    await click(this.links(within).find(link => text(link) === label)!)
  }
}

module('Example | web-docs', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a header, the section tree, the article and its contents', async function () {
    await render(<template><WebDocs /></template>)
    const shell = new Docs()
    await shell.styleOf('header', 'position').should.equal('sticky')
    await shell.attributeOf('sidebar', 'aria-label').should.equal('Documentation')
    await shell.styleOf('sidebar', 'position').should.equal('sticky')
    await the(shell.groups.map(group => group.label)).should.eql([
      'Get started',
      'Guides',
      'Reference',
    ])
    await the(shell.treeLinks.slice(0, 3)).should.eql([
      'Introduction',
      'Installation',
      'Quick start',
    ])
    await shell.read('current').should.equal('Introduction')
    await shell.read('title').should.equal('Introduction')

    await shell.tagNameOf('aside').should.equal('nav')
    await shell.attributeOf('aside', 'aria-label').should.equal('On this page')
    const headings = shell.headings
    // a link for each heading
    await shell.read('contents').should.eql(headings)
    // the first heading is current
    await shell.read('currentHeading').should.equal(headings[0]!)
    await shell.pick(headings[2]!, shell.aside)
    await shell.read('currentHeading').should.equal(headings[2]!)

    await shell.groups[2]!.close()
    // the group collapses
    await the(shell.treeLinks.includes('Configuration')).should.be.false()

    await shell.pick('Installation')
    await shell.read('title').should.equal('Installation')
    await shell.read('current').should.equal('Installation')
    await shell.read('pagerTexts').should.eql(['Previous Introduction', 'Next Quick start'])
    await click(shell.pager[1]!)
    await shell.read('title').should.equal('Quick start')
    await a11yAudit()
  })

  test('the search opens a command menu, and the version is a select', async function () {
    await render(<template><WebDocs /></template>)
    const shell = new Docs()
    await shell.search.read('isOpen').should.be.false()
    await shell.button('search').click()
    await shell.search.read('isOpen').should.be.true()
    await shell.search.command.read('headings').should.eql(['Get started', 'Guides', 'Reference'])
    await a11yAudit()
    await shell.search.command.search('them')
    await shell.search.command.choose('Theming')
    await shell.search.read('isOpen').should.be.false()
    await shell.read('title').should.equal('Theming')

    await shell.version.read('label').should.equal('Version')
    await shell.version.read('valueText').should.equal('v3.2')
    await shell.version.open()
    await shell.version.select('v3.1')
    await shell.version.read('valueText').should.equal('v3.1')
    await a11yAudit()
  })

  test('on a phone: a menu button opens the section tree in a sheet', async function () {
    const shell = new Docs({ within: await phoneFrame('web-docs') })
    // no sidebar
    await shell.styleOf('sidebar', 'display').should.equal('none')
    // no table of contents
    await shell.styleOf('aside', 'display').should.equal('none')
    await shell.drawer.read('isOpen').should.be.false()
    // a touch target
    await the((await shell.drawer.boxOf('trigger')).height >= 44).should.be.true()

    await shell.drawer.open()
    await shell.drawer.read('isOpen').should.be.true()
    const tree = shell.drawerTree
    // the same tree
    await the(shell.links(tree).length >= 8).should.be.true()
    await shell.pick('Theming', tree)
    // a link closes the sheet
    await shell.drawer.read('isOpen').should.be.false()
    await shell.read('title').should.equal('Theming')

    await shell.drawer.open()
    await shell.drawer.close()
    await shell.drawer.read('isOpen').should.be.false()
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the section tree is on the right of the article', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebDocs /></DirectionProvider>
      </template>,
    )
    const shell = new Docs()
    const main = await shell.boxOf('main')
    await the((await shell.boxOf('sidebar')).left >= main.right - 1).should.be.true()
    await the((await shell.boxOf('aside')).right <= main.left + 1).should.be.true()
    await a11yAudit()
  })

  test('glass: the header and the sidebar are materials', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebDocs /></div>
      </template>,
    )
    const shell = new Docs()
    for (const bar of [shell.header, shell.sidebar]) {
      await shell.styleOf(bar, 'backdrop-filter', '::before').should.include('blur')
    }
    shell.dropMaterial()
    // opaque
    await shell.styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-docs | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const rail = setupSystemRail(hooks)

  test('the menu button goes to the rail, and comes back without it', async function (assert) {
    await render(<template><WebDocs /></template>)
    const app = new Docs()
    assert.true(app.hasShellToolbar)
    assert.deepEqual(names(app.shellToolbar.controls), ['Open the navigation'])
    assert.deepEqual(app.shellToolbar.items, [], 'the docs have no main actions')
    assert.notOk(buttons(app.header).includes('Open the navigation'), 'not in the header')
    await a11yAudit()

    rail.set(false)
    await settled()
    assert.false(app.hasShellToolbar)
    assert.ok(buttons(app.header).includes('Open the navigation'), 'back in the header')
  })
})
