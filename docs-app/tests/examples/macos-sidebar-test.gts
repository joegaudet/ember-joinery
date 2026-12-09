import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render, settled, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  ButtonHarness,
  DocumentHarness,
  InputHarness,
  SplitViewHarness,
  TitleBarHarness,
  WindowFrameHarness,
  child,
  the,
  setupSystemRail,
} from '@ember-joinery/test-support'
import MacosSidebar from 'docs-app/examples/macos-sidebar'
import { Example } from 'docs-app/components/example'

const text = (element: Element) => (element.textContent ?? '').replace(/\s+/g, ' ').trim()

/** The shell, as a page object: the window is its root, and the split view is in its body. */
class Shell extends WindowFrameHarness {
  @child(SplitViewHarness) declare view: SplitViewHarness
  @child(TitleBarHarness, 'main') declare bar: TitleBarHarness
  @child(InputHarness) declare filter: InputHarness

  /** The links of the source list, in order. */
  get links(): HTMLElement[] {
    return [...this.view.sidebar.querySelectorAll<HTMLElement>('a')]
  }

  link(name: string): HTMLElement {
    return this.links.find(link => text(link) === name)!
  }

  /** Opens a folder with its link. */
  async openFolder(name: string): Promise<void> {
    await click(this.link(name))
  }

  /** The labels of the groups of the source list, in order. */
  get groupLabels(): string[] {
    return [...this.view.sidebar.querySelectorAll('[data-group-label]')].map(text)
  }

  /** A button of the title bar, by its name. */
  action(label: string): ButtonHarness {
    return this.bar.findAll(ButtonHarness).find(button => button.label === label)!
  }

  /** The names of the links, in order. */
  get linkNames(): string[] {
    return this.links.map(text)
  }

  /** The height of the Back button of the split view. */
  get backButtonHeight(): number {
    return this.view.backButton!.getBoundingClientRect().height
  }

  /** The number of `main` landmarks in the window. */
  get mainLandmarks(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `h1` headings in the window. */
  get topHeadings(): number {
    return this.element.querySelectorAll('h1').length
  }

  /** Whether the sidebar toggle is in the title bar. */
  get toggleIsInBar(): boolean {
    return this.bar.leading!.contains(this.view.sidebarToggle)
  }

  /** The titles of the notes that the content area shows. */
  get notes(): string[] {
    return [...this.view.detail.querySelectorAll('article h2')].map(text)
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
  return new GuideFrame().phoneBody('[data-jn-split-view]')
}

module('Example | macos-sidebar', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a full-height source list, a title bar and the notes of a folder', async function () {
    await render(
      <template>
        <div style="width: 1100px"><MacosSidebar /></div>
      </template>,
    )
    const app = new Shell()
    // the window is the viewport
    await app.read('isFill').should.be.true()
    await app.view.read('columnNames').should.eql(['sidebar', 'detail'])
    await app.view.tagNameOf('sidebar').should.equal('nav')
    await app.read('mainLandmarks').should.equal(1)
    await app.read('topHeadings').should.equal(1)
    await app.bar.read('controls').should.equal('none')

    await app.read('groupLabels').should.eql(['Library', 'Folders'])
    await app
      .read('linkNames')
      .should.eql([
        'All notes',
        'Favourites',
        'Recently deleted',
        'Work',
        'Meetings',
        'Projects',
        'Personal',
        'Recipes',
        'Travel',
      ])
    await app.attributeOf(app.link('All notes'), 'aria-current').should.equal('page')
    await app.bar.read('title').should.equal('All notes')
    await app.read('notes').should.have.length(14)

    await app.openFolder('Meetings')
    await app.bar.read('title').should.equal('Meetings')
    await app.attributeOf(app.link('Meetings'), 'aria-current').should.equal('page')
    await app.attributeOf(app.link('All notes'), 'aria-current').should.be.null()
    await app.read('notes').should.eql(['Weekly planning', 'Design review', 'Budget call'])

    await app.action('New note').click()
    // the action adds a note to the folder
    await the(app.notes[0]).should.equal('Untitled note')

    await app.filter.fillIn('tra')
    // the field filters the list
    await app.read('linkNames').should.eql(['Personal', 'Travel'])
    await app.filter.fillIn('')

    // the toggle is in the title bar
    await app.read('toggleIsInBar').should.be.true()
    await app.view.toggleSidebar()
    await app.view.read('columnNames').should.eql(['detail'])
    await app.view.toggleSidebar()
    await app.view.read('columnNames').should.eql(['sidebar', 'detail'])
    await a11yAudit()
  })

  test('on a phone: the source list is the first screen, and Back returns to it', async function () {
    const page = await phoneFrame('macos-sidebar')
    const app = new Shell({ within: page })
    await waitUntil(() => app.view.isCompact)
    // one column at a time
    await app.view.read('columnNames').should.eql(['sidebar'])
    // a touch target of 44px
    await the((await app.boxOf(app.link('Meetings'))).height >= 44).should.be.true()

    await app.openFolder('Meetings')
    // a link shows its folder
    await app.view.read('columnNames').should.eql(['detail'])
    await app.bar.read('title').should.equal('Meetings')
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.backButtonHeight >= 44)
    // a touch target of 44px
    await the((await app.view.boxOf('backButton')).height >= 44).should.be.true()

    await app.view.back()
    await app.view.read('columnNames').should.eql(['sidebar'])
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the source list is on the right of the content', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 1100px"><MacosSidebar /></div>
        </DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const nav = await app.view.boxOf('sidebar')
    const content = await app.view.boxOf('detail')
    // the sidebar starts where the content ends
    await the(nav.left >= content.right - 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass" style="width: 1100px"><MacosSidebar /></div>
      </template>,
    )
    // the title bar blurs what scrolls under it
    await new Shell().bar.styleOf('element', 'backdrop-filter', '::before').should.match(/blur/)
    // the sidebar is a material
    await new Shell().view.classesOf('sidebar').should.include('jn-material')
    // for native vibrancy
    await new Shell().view
      .attributeOf('sidebar', 'data-material-blending')
      .should.equal('behind-window')
    await a11yAudit()

    await render(
      <template>
        <div style="width: 1100px"><MacosSidebar /></div>
      </template>,
    )
    // no glass without the attribute
    await new Shell().bar.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

/** The names of a rail's elements: their `aria-label`, or their text. */
const names = (elements: Element[]) =>
  elements.map(element => element.getAttribute('aria-label') ?? element.textContent!.trim())

module('Example | macos-sidebar | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const rail = setupSystemRail(hooks)

  test('the sidebar toggle and the note actions go to the rail, and back without it', async function (assert) {
    await render(<template><MacosSidebar /></template>)
    const app = new Shell()
    assert.true(app.hasShellToolbar, 'the window renders the rail')
    assert.strictEqual(app.shellToolbar.controls.length, 1, 'the sidebar toggle')
    assert.dom('[data-jn-split-view-toggle]', app.shellToolbar.element).exists()
    assert.deepEqual(names(app.shellToolbar.items), ['New note', 'Share'])
    assert.dom('[aria-label="New note"]', app.bar.element).doesNotExist()
    assert.dom('[aria-label="Share"]', app.bar.element).doesNotExist()
    assert.strictEqual(app.view.sidebarToggle, null, 'the toggle is not in the split view')
    await a11yAudit()

    rail.set(false)
    await settled()
    assert.false(app.hasShellToolbar)
    assert.true(app.toggleIsInBar, 'the toggle is back in the title bar')
    assert.dom('[aria-label="New note"]', app.bar.trailing!).exists()
    assert.dom('[aria-label="Share"]', app.bar.trailing!).exists()
  })
})
