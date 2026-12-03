import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  ButtonHarness,
  InputHarness,
  SplitViewHarness,
  TitleBarHarness,
  WindowFrameHarness,
  child,
  the,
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

  /** The number of `main` landmarks in the window. */
  get mainLandmarks(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `h1` headings in the window. */
  get topHeadings(): number {
    return this.element.querySelectorAll('h1').length
  }

  /** The titles of the notes that the content area shows. */
  get notes(): string[] {
    return [...this.view.detail.querySelectorAll('article h2')].map(text)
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
  await waitUntil(() => frame()?.contentDocument?.querySelector('[data-jn-split-view]'))
  return frame()!.contentDocument!.body
}

module('Example | macos-sidebar', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a full-height source list, a title bar and the notes of a folder', async function (assert) {
    await render(
      <template>
        <div style="width: 1100px"><MacosSidebar /></div>
      </template>,
    )
    const app = new Shell()
    // the window is the viewport
    await app.read('isFill').should.be.true()
    await app.view.read('columnNames').should.eql(['sidebar', 'detail'])
    await the(app.view.sidebar.tagName).should.equal('NAV')
    await app.read('mainLandmarks').should.equal(1)
    await app.read('topHeadings').should.equal(1)
    await app.bar.read('controls').should.equal('none')

    await app.read('groupLabels').should.eql(['Library', 'Folders'])
    await the(app.links.map(text)).should.eql([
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
    assert.dom(app.link('All notes')).hasAttribute('aria-current', 'page')
    await app.bar.read('title').should.equal('All notes')
    await app.read('notes').should.have.length(14)

    await app.openFolder('Meetings')
    await app.bar.read('title').should.equal('Meetings')
    assert.dom(app.link('Meetings')).hasAttribute('aria-current', 'page')
    assert.dom(app.link('All notes')).doesNotHaveAttribute('aria-current')
    await app.read('notes').should.eql(['Weekly planning', 'Design review', 'Budget call'])

    await app.action('New note').click()
    // the action adds a note to the folder
    await the(app.notes[0]).should.equal('Untitled note')

    await app.filter.fillIn('tra')
    // the field filters the list
    await the(app.links.map(text)).should.eql(['Personal', 'Travel'])
    await app.filter.fillIn('')

    // the toggle is in the title bar
    await the(app.bar.leading!.contains(app.view.sidebarToggle)).should.be.true()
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
    await the(app.link('Meetings').getBoundingClientRect().height >= 44).should.be.true()

    await app.openFolder('Meetings')
    // a link shows its folder
    await app.view.read('columnNames').should.eql(['detail'])
    await app.bar.read('title').should.equal('Meetings')
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.view.backButton!.getBoundingClientRect().height >= 44)
    // a touch target of 44px
    await the(app.view.backButton!.getBoundingClientRect().height >= 44).should.be.true()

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
    const nav = app.view.sidebar.getBoundingClientRect()
    const content = app.view.detail.getBoundingClientRect()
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
    const bar = () => getComputedStyle(new Shell().bar.element, '::before')
    // the title bar blurs what scrolls under it
    await the(bar().backdropFilter.includes('blur')).should.be.true()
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
    await the(bar().content).should.equal('none')
    await a11yAudit()
  })
})
