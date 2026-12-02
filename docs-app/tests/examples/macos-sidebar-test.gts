import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  InputHarness,
  SplitViewHarness,
  TitleBarHarness,
  WindowFrameHarness,
  child,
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

  /** The titles of the notes that the content area shows. */
  get notes(): string[] {
    return [...this.view.detail.querySelectorAll('article h2')].map(text)
  }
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
    assert.true(app.isFill, 'the window is the viewport')
    assert.deepEqual(app.view.columnNames, ['sidebar', 'detail'])
    assert.strictEqual(app.view.sidebar.tagName, 'NAV')
    assert.strictEqual(app.element.querySelectorAll('main').length, 1)
    assert.strictEqual(app.element.querySelectorAll('h1').length, 1)
    assert.strictEqual(app.bar.controls, 'none')

    assert.deepEqual([...app.view.sidebar.querySelectorAll('[data-group-label]')].map(text), [
      'Library',
      'Folders',
    ])
    assert.deepEqual(app.links.map(text), [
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
    assert.strictEqual(app.bar.title, 'All notes')
    assert.strictEqual(app.notes.length, 14)

    await click(app.link('Meetings'))
    assert.strictEqual(app.bar.title, 'Meetings')
    assert.dom(app.link('Meetings')).hasAttribute('aria-current', 'page')
    assert.dom(app.link('All notes')).doesNotHaveAttribute('aria-current')
    assert.deepEqual(app.notes, ['Weekly planning', 'Design review', 'Budget call'])

    await click(app.bar.trailing!.querySelector('[aria-label="New note"]')!)
    assert.strictEqual(app.notes[0], 'Untitled note', 'the action adds a note to the folder')

    await app.filter.fillIn('tra')
    assert.deepEqual(app.links.map(text), ['Personal', 'Travel'], 'the field filters the list')
    await app.filter.fillIn('')

    assert.true(app.bar.leading!.contains(app.view.sidebarToggle), 'the toggle is in the title bar')
    await app.view.toggleSidebar()
    assert.deepEqual(app.view.columnNames, ['detail'])
    await app.view.toggleSidebar()
    assert.deepEqual(app.view.columnNames, ['sidebar', 'detail'])
    await a11yAudit()
  })

  test('on a phone: the source list is the first screen, and Back returns to it', async function (assert) {
    await render(
      <template>
        <Example
          @name="macos-sidebar"
          @title="macos-sidebar"
          @block={{true}}
          @blockHeight={{760}}
        />
      </template>,
    )
    await click('[data-test-example-width="375"]')
    const frame = () => find('iframe[width="375"]') as HTMLIFrameElement | null
    await waitUntil(() => frame()?.contentDocument?.querySelector('[data-jn-split-view]'))
    const app = new Shell({ within: frame()!.contentDocument!.body })
    await waitUntil(() => app.view.isCompact)
    assert.deepEqual(app.view.columnNames, ['sidebar'], 'one column at a time')
    assert.ok(app.link('Meetings').getBoundingClientRect().height >= 44, 'a touch target of 44px')

    await click(app.link('Meetings'))
    assert.deepEqual(app.view.columnNames, ['detail'], 'a link shows its folder')
    assert.strictEqual(app.bar.title, 'Meetings')
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.view.backButton!.getBoundingClientRect().height >= 44)
    assert.ok(app.view.backButton!.getBoundingClientRect().height >= 44, 'a touch target of 44px')

    await app.view.back()
    assert.deepEqual(app.view.columnNames, ['sidebar'])
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the source list is on the right of the content', async function (assert) {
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
    assert.ok(nav.left >= content.right - 1, 'the sidebar starts where the content ends')
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass" style="width: 1100px"><MacosSidebar /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().bar.element, '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the title bar blurs what scrolls under it')
    assert.dom(new Shell().view.sidebar).hasClass('jn-material', 'the sidebar is a material')
    assert
      .dom(new Shell().view.sidebar)
      .hasAttribute('data-material-blending', 'behind-window', 'for native vibrancy')
    await a11yAudit()

    await render(
      <template>
        <div style="width: 1100px"><MacosSidebar /></div>
      </template>,
    )
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    await a11yAudit()
  })
})
