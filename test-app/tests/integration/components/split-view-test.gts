import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { click, render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { array, fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  SplitView,
  splitViewStateFromCookie,
  type SplitViewColumn,
  type SplitViewLayout,
  type SplitViewVisibility,
} from '@ember-joinery/ember'
import {
  SplitViewHarness,
  pressKey,
  pseudoTranslator,
  setupTranslator,
} from '@ember-joinery/test-support'

const box = (element: Element) => element.getBoundingClientRect()
const style = (element: Element) => getComputedStyle(element)
const near = (actual: number, expected: number) => Math.abs(actual - expected) <= 2

/** Waits for the browser to tell the view its new width. */
const nextFrame = async () => {
  await new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)))
  await settled()
}

const clearCookie = (name: string) => (document.cookie = `${name}=; path=/; max-age=0`)

/** The width an app gives the sidebar in each layout: a rail in the medium one. */
const railWidth = (layout: SplitViewLayout) => (layout === 'medium' ? 192 : 256)

/** Audits the page in the light theme, then in the dark theme: `.dark` on `<html>`, as apps set it. */
const auditLightAndDark = async () => {
  await a11yAudit()
  const html = document.documentElement
  html.classList.add('dark')
  try {
    await a11yAudit()
  } finally {
    html.classList.remove('dark')
  }
}

/** A split view: a page object, with the test's own buttons and the box around the view. */
class View extends SplitViewHarness {
  /** The test's button with the attribute `data-test-<name>`. */
  button(name: string): HTMLElement {
    const button = this.element.querySelector<HTMLElement>(`[data-test-${name}]`)
    if (!button) throw new Error(`no button "${name}" in ${this}`)
    return button
  }

  /** The first button in the sidebar. */
  get sidebarButton(): HTMLElement {
    return this.sidebar.querySelector('button')!
  }

  /** The test's box around the view, whose width the test changes. */
  get box(): HTMLElement {
    return this.element.closest<HTMLElement>('[data-test-box]')!
  }
}

module('Integration | components | split-view', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders two columns side by side, each a labelled region', async function (assert) {
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <SplitView @name="notes" @cookieName={{false}} as |view|>
            <view.Sidebar><a href="#inbox">Inbox</a></view.Sidebar>
            <view.Detail><view.SidebarToggle /><h1>Note</h1></view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View('notes')
    assert
      .dom(view.element)
      .hasTagName('div')
      .hasAttribute('data-jn-split-view')
      .hasAttribute('data-test-jn-wrapper')
      .hasAttribute('data-visibility', 'all')
      .hasAttribute('data-mode', 'tile')
      .hasAttribute('data-sidebar', 'tiled')
      .doesNotHaveAttribute('data-compact')
    assert.strictEqual(view.visibility, 'all')
    assert.strictEqual(view.mode, 'tile')
    assert.strictEqual(view.sidebarLayout, 'tiled')
    assert.false(view.isCompact)
    assert.deepEqual(view.columnNames, ['sidebar', 'detail'])
    assert.true(view.has('sidebar'))
    assert.false(view.has('content'))

    assert.dom(view.sidebar).hasTagName('section').hasAttribute('aria-label', 'Sidebar')
    assert.dom(view.detail).hasTagName('section').hasAttribute('aria-label', 'Detail')
    assert.strictEqual(view.widthOf('sidebar'), 256, 'the default width')
    assert.ok(box(view.sidebar).right <= box(view.detail).left, 'the sidebar is before the detail')
    assert.ok(near(view.widthOf('sidebar') + view.widthOf('detail') + 1, 1000), 'they fill it')
    assert.strictEqual(style(view.element).position, 'relative')
    assert.strictEqual(style(view.detail.firstElementChild!).overflowY, 'auto')

    const [separator] = view.separators
    assert
      .dom(separator)
      .hasAttribute('role', 'separator')
      .hasAttribute('aria-orientation', 'vertical')
      .hasAttribute('aria-label', 'Resize the sidebar')
      .hasAttribute('aria-controls', view.sidebar.id)
      .hasAttribute('tabindex', '0')
    assert.strictEqual(style(separator!).width, '1px')

    assert
      .dom(view.sidebarToggle)
      .hasTagName('button')
      .hasAttribute('aria-expanded', 'true')
      .hasAttribute('aria-controls', view.sidebar.id)
      .hasText('Toggle Sidebar')
    assert.strictEqual(view.backButton, null)
    await a11yAudit()
  })

  test('a column of text only scrolls with the keyboard', async function (assert) {
    await render(
      <template>
        <div style="width: 800px; height: 200px">
          <SplitView @name="text" @cookieName={{false}} as |view|>
            <view.Sidebar @label="Plants"><p>Ferns</p></view.Sidebar>
            <view.Detail @label="Plant">
              {{#each (array 1 2 3 4 5 6 7 8 9 10 11 12) as |n|}}<p>Row {{n}}</p>{{/each}}
            </view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    for (const scroller of document.querySelectorAll('[data-jn-split-view-scroller]')) {
      assert.dom(scroller).hasAttribute('tabindex', '0', 'each column is in the tab order')
    }
    await a11yAudit()
  })

  test('three columns, with widths, labels, tags and materials', async function (assert) {
    await render(
      <template>
        <div style="width: 1200px; height: 300px">
          <SplitView @cookieName={{false}} as |view|>
            <view.Sidebar @label="Mailboxes" @as="nav" @material={{true}} @defaultWidth={{200}}>
              <a href="#inbox">Inbox</a>
            </view.Sidebar>
            <view.Content @label="Messages" @defaultWidth={{300}} @material={{true}}>
              List
            </view.Content>
            <view.Detail @label="Message" @as="main">Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View()
    assert.deepEqual(view.columnNames, ['sidebar', 'content', 'detail'])
    assert
      .dom(view.sidebar)
      .hasTagName('nav')
      .hasAttribute('aria-label', 'Mailboxes')
      .hasClass('jn-material')
      .hasAttribute('data-material', 'sidebar')
      .hasAttribute('data-material-blending', 'behind-window')
    assert
      .dom(view.content)
      .hasAttribute('aria-label', 'Messages')
      .hasClass('jn-material')
      .doesNotHaveAttribute('data-material-blending')
    assert.dom(view.detail).hasTagName('main').doesNotHaveClass('jn-material')
    assert.strictEqual(view.widthOf('sidebar'), 200)
    assert.strictEqual(view.widthOf('content'), 300)
    assert.ok(near(view.widthOf('detail'), 1200 - 200 - 300 - 2), 'the detail takes the rest')
    assert.strictEqual(view.separators.length, 2)
    assert.dom(view.separators[1]).hasAttribute('aria-label', 'Resize the content')
    await a11yAudit()
  })

  test('the separators resize the columns with the keyboard, in their limits', async function (assert) {
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <SplitView @cookieName={{false}} as |view|>
            <view.Sidebar @minWidth={{200}} @defaultWidth={{250}} @maxWidth={{300}}>
              Links
            </view.Sidebar>
            <view.Detail>Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View()
    await view.pressSeparator(0, 'ArrowRight')
    assert.ok(view.widthOf('sidebar') > 250, 'the right arrow makes the sidebar wider')
    await view.pressSeparator(0, 'End')
    assert.ok(near(view.widthOf('sidebar'), 300), 'End goes to its maximum')
    await view.pressSeparator(0, 'Home')
    assert.ok(near(view.widthOf('sidebar'), 200), 'Home goes to its minimum')
    await a11yAudit()
  })

  test('@resizable={{false}} gives fixed widths and a 1px divider', async function (assert) {
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <SplitView @resizable={{false}} @cookieName={{false}} as |view|>
            <view.Sidebar>Links</view.Sidebar>
            <view.Detail>Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View()
    const [separator] = view.separators
    assert.dom(separator).hasAttribute('aria-disabled', 'true').doesNotHaveAttribute('tabindex')
    assert.strictEqual(style(separator!).width, '1px')
    assert.notStrictEqual(style(separator!).cursor, 'not-allowed')
    separator!.focus()
    await pressKey('ArrowRight')
    assert.strictEqual(view.widthOf('sidebar'), 256)
    await a11yAudit()
  })

  test('uncontrolled visibility: the toggle hides and shows the sidebar', async function (assert) {
    const changes: string[] = []
    const changed = (visibility: SplitViewVisibility) => changes.push(visibility)
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <SplitView @cookieName={{false}} @onVisibilityChange={{changed}} as |view|>
            <view.Sidebar><button type="button">In the sidebar</button></view.Sidebar>
            <view.Detail>
              <view.SidebarToggle @label="Navigation" />
              <button type="button" data-test-all {{on "click" (fn view.setVisibility "all")}}>
                {{view.visibility}}
              </button>
            </view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View()
    assert.dom(view.sidebarToggle).hasText('Navigation')
    view.sidebarButton.focus()
    await view.toggleSidebar()
    assert.strictEqual(view.visibility, 'detail-only', 'two columns: the toggle leaves the detail')
    assert.strictEqual(view.sidebarLayout, 'hidden')
    assert.deepEqual(view.columnNames, ['detail'])
    assert.strictEqual(view.separators.length, 0)
    assert.ok(near(view.widthOf('detail'), 1000), 'the detail takes the width')
    assert.dom(view.sidebarToggle).hasAttribute('aria-expanded', 'false').isFocused()

    await click(view.button('all'))
    assert.dom(view.button('all')).hasText('all')
    assert.deepEqual(view.columnNames, ['sidebar', 'detail'])
    assert.ok(near(view.widthOf('sidebar'), 256), 'the sidebar comes back at its width')
    assert.deepEqual(changes, ['detail-only', 'all'])
    await a11yAudit()
  })

  test('@defaultVisibility, and the toggle of three columns keeps the content', async function (assert) {
    await render(
      <template>
        <div style="width: 1200px; height: 300px">
          <SplitView @defaultVisibility="detail-only" @cookieName={{false}} as |view|>
            <view.Sidebar>Links</view.Sidebar>
            <view.Content>List</view.Content>
            <view.Detail>
              <view.SidebarToggle />
              <button
                type="button"
                data-test-double
                {{on "click" (fn view.setVisibility "double-column")}}
              >Two</button>
            </view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View()
    assert.deepEqual(view.columnNames, ['detail'])
    await click(view.button('double'))
    assert.deepEqual(view.columnNames, ['content', 'detail'])
    assert.ok(near(view.widthOf('content'), 320), 'the content has its default width')
    await view.toggleSidebar()
    assert.strictEqual(view.visibility, 'all')
    assert.deepEqual(view.columnNames, ['sidebar', 'content', 'detail'])
    await view.toggleSidebar()
    assert.strictEqual(view.visibility, 'double-column')
    await a11yAudit()
  })

  test('controlled visibility stays as the caller passes it', async function (assert) {
    class State {
      @tracked visibility: SplitViewVisibility = 'all'
      asked: string[] = []
      ask = (visibility: SplitViewVisibility) => this.asked.push(visibility)
    }
    const state = new State()
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <SplitView
            @visibility={{state.visibility}}
            @onVisibilityChange={{state.ask}}
            @cookieName={{false}}
            as |view|
          >
            <view.Sidebar>Links</view.Sidebar>
            <view.Detail><view.SidebarToggle /></view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View()
    await view.toggleSidebar()
    assert.deepEqual(state.asked, ['detail-only'])
    assert.strictEqual(view.visibility, 'all', 'it does not change itself')
    state.visibility = 'detail-only'
    await settled()
    assert.deepEqual(view.columnNames, ['detail'])
  })

  test('@mode="overlay": a sidebar shown in a tight view slides over the detail', async function (assert) {
    await render(
      <template>
        <div style="width: 500px; height: 300px">
          <SplitView
            @name="tight"
            @mode="overlay"
            @compactBreakpoint={{0}}
            @defaultVisibility="detail-only"
            @cookieName={{false}}
            as |view|
          >
            <view.Sidebar><a href="#inbox">Inbox</a></view.Sidebar>
            <view.Detail><view.SidebarToggle /><p>Body</p></view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View('tight')
    assert.strictEqual(view.mode, 'overlay')
    assert.strictEqual(view.sidebarLayout, 'hidden')
    assert.strictEqual(view.backdrop, null)

    await view.toggleSidebar()
    assert.strictEqual(view.sidebarLayout, 'overlaid', '500px is less than 256px + 320px')
    assert.strictEqual(style(view.sidebar).position, 'absolute')
    assert.ok(near(view.widthOf('sidebar'), 256))
    assert.ok(near(view.widthOf('detail'), 500), 'the detail keeps the width')
    assert.strictEqual(view.sidebar.offsetLeft, view.detail.offsetLeft, 'the sidebar is over it')
    assert.strictEqual(view.separators.length, 0)
    assert.ok(view.backdrop, 'a backdrop is behind the sidebar')
    assert.dom(view.sidebar).isFocused('focus moves into the sidebar')
    await a11yAudit()

    await pressKey('Escape')
    assert.strictEqual(view.sidebarLayout, 'hidden', 'Escape closes it')
    assert.dom(view.sidebarToggle).isFocused('focus returns')

    await view.toggleSidebar()
    await view.pressBackdrop()
    assert.strictEqual(view.visibility, 'detail-only', 'a click on the backdrop closes it')
  })

  test('@mode="displace": a sidebar shown in a tight view pushes the detail off the edge', async function (assert) {
    await render(
      <template>
        <div style="width: 500px; height: 300px">
          <SplitView @mode="displace" @compactBreakpoint={{0}} @cookieName={{false}} as |view|>
            <view.Sidebar>Links</view.Sidebar>
            <view.Detail @minWidth={{400}}><view.SidebarToggle />Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View()
    assert.strictEqual(view.sidebarLayout, 'displaced')
    assert.ok(near(view.widthOf('sidebar'), 256))
    assert.ok(near(view.widthOf('detail'), 499), 'the detail keeps the width of the view')
    assert.ok(box(view.detail).right > box(view.element).right + 100, 'part of it is off the edge')
    assert.notStrictEqual(style(view.element).overflowX, 'visible', 'the view cuts it')
    assert.strictEqual(view.backdrop, null)
    await view.toggleSidebar()
    assert.ok(near(box(view.detail).right, box(view.element).right), 'the detail comes back')
    await a11yAudit()
  })

  test('a view with room tiles the sidebar in each mode', async function (assert) {
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <SplitView @mode="overlay" @cookieName={{false}} as |view|>
            <view.Sidebar>Links</view.Sidebar>
            <view.Detail>Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    assert.strictEqual(new View().sidebarLayout, 'tiled')
  })

  test('compact: a narrow view shows one column at a time', async function (assert) {
    const shown: string[] = []
    const changed = (column: SplitViewColumn) => shown.push(column)
    await render(
      <template>
        <div style="width: 400px; height: 300px">
          <SplitView @cookieName={{false}} @onCompactColumnChange={{changed}} as |view|>
            <view.Sidebar>
              <view.SidebarToggle />
              <button type="button" data-test-list {{on "click" (fn view.showColumn "content")}}>
                Inbox
              </button>
            </view.Sidebar>
            <view.Content>
              <view.BackButton data-test-content-back />
              <button type="button" data-test-open {{on "click" (fn view.showColumn "detail")}}>
                Message
              </button>
            </view.Content>
            <view.Detail>
              <view.BackButton />
              {{if view.isCompact "narrow" "wide"}}
              <button type="button" data-test-back {{on "click" view.back}}>Up</button>
            </view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View()
    assert.true(view.isCompact, '400px is less than 768px')
    assert.dom(view.element).hasAttribute('data-compact').doesNotHaveAttribute('data-sidebar')
    assert.strictEqual(view.compactColumn, 'sidebar')
    assert.deepEqual(view.columnNames, ['sidebar'])
    assert.ok(near(view.widthOf('sidebar'), 400), 'the column fills the view')
    assert.strictEqual(view.separators.length, 0)
    assert.strictEqual(view.sidebarToggle, null, 'a narrow view has no sidebar toggle')
    assert.strictEqual(view.backButton, null, 'the first column has no back button')

    await click(view.button('list'))
    assert.deepEqual(view.columnNames, ['content'])
    assert.dom(view.backButton).hasTagName('button').hasText('Back')
    await click(view.button('open'))
    assert.strictEqual(view.compactColumn, 'detail')
    assert.dom(view.detail).includesText('narrow')
    await view.back()
    assert.strictEqual(view.compactColumn, 'content', 'back goes to the column before')
    await view.showColumn('detail')
    await click(view.button('back'))
    assert.strictEqual(view.compactColumn, 'content')
    await view.back()
    assert.strictEqual(view.compactColumn, 'sidebar')
    assert.deepEqual(shown, ['content', 'detail', 'content', 'detail', 'content', 'sidebar'])
    await a11yAudit()
  })

  test('compact: @defaultCompactColumn, and back skips a column the view does not have', async function (assert) {
    await render(
      <template>
        <div style="width: 400px; height: 300px">
          <SplitView @defaultCompactColumn="detail" @cookieName={{false}} as |view|>
            <view.Sidebar>Links</view.Sidebar>
            <view.Detail><view.BackButton @label="Mailboxes" />Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View()
    assert.deepEqual(view.columnNames, ['detail'])
    assert.dom(view.backButton).hasText('Mailboxes')
    await view.back()
    assert.strictEqual(view.compactColumn, 'sidebar')
  })

  test('compact: focus goes to the column that shows when its own column hides', async function (assert) {
    await render(
      <template>
        <div style="width: 400px; height: 300px">
          <SplitView @cookieName={{false}} as |view|>
            <view.Sidebar>
              <button type="button" data-test-list {{on "click" (fn view.showColumn "content")}}>
                Inbox
              </button>
            </view.Sidebar>
            <view.Content>
              <button type="button" data-test-open {{on "click" (fn view.showColumn "detail")}}>
                Message
              </button>
            </view.Content>
            <view.Detail><view.BackButton />Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View()
    await click(view.button('list'))
    assert.strictEqual(document.activeElement, view.content, 'not the body')
    assert.dom(view.content).hasAttribute('tabindex', '-1', 'it is not a tab stop')
    assert.strictEqual(style(view.content).outlineStyle, 'none', 'no focus ring')
    await click(view.button('open'))
    assert.strictEqual(document.activeElement, view.detail)
    await view.back()
    assert.strictEqual(document.activeElement, view.content, 'the back button went')
    await a11yAudit()
  })

  test('a leading column that the app stops rendering is not a column any more', async function (assert) {
    class State {
      @tracked list = true
    }
    const state = new State()
    await render(
      <template>
        <div data-test-box style="width: 400px; height: 300px">
          <SplitView @defaultCompactColumn="detail" @cookieName={{false}} as |view|>
            <view.Sidebar>Links</view.Sidebar>
            {{#if state.list}}
              <view.Content>List</view.Content>
            {{/if}}
            <view.Detail><view.BackButton /><view.SidebarToggle />Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View()
    state.list = false
    await settled()
    await view.back()
    assert.strictEqual(view.compactColumn, 'sidebar', 'back skips the content that went')
    assert.deepEqual(view.columnNames, ['sidebar'])

    view.box.style.width = '1000px'
    await nextFrame()
    await view.toggleSidebar()
    assert.strictEqual(view.visibility, 'detail-only', 'no content column to keep')
  })

  test('the harness has no back button when the only one is in a hidden column', async function (assert) {
    await render(
      <template>
        <div style="width: 400px; height: 300px">
          <SplitView @defaultCompactColumn="content" @cookieName={{false}} as |view|>
            <view.Sidebar>Links</view.Sidebar>
            <view.Content>List</view.Content>
            <view.Detail><view.BackButton />Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View()
    assert.strictEqual(view.backButton, null)
    await assert.rejects(view.back(), /no back button/)
  })

  test('compact: a controlled @compactColumn, and @compactBreakpoint', async function (assert) {
    class State {
      @tracked column: SplitViewColumn = 'detail'
      show = (column: SplitViewColumn) => (this.column = column)
    }
    const state = new State()
    await render(
      <template>
        <div data-test-box style="width: 400px; height: 300px">
          <SplitView
            @compactColumn={{state.column}}
            @onCompactColumnChange={{state.show}}
            @compactBreakpoint={{500}}
            @cookieName={{false}}
            as |view|
          >
            <view.Sidebar>Links</view.Sidebar>
            <view.Detail><view.BackButton />Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View()
    assert.true(view.isCompact)
    assert.strictEqual(view.compactColumn, 'detail')
    await view.back()
    assert.strictEqual(state.column, 'sidebar')
    assert.deepEqual(view.columnNames, ['sidebar'])

    view.box.style.width = '600px'
    await nextFrame()
    assert.false(view.isCompact, '600px is not less than 500px')
    assert.deepEqual(view.columnNames, ['sidebar', 'detail'])
  })

  test('it keeps the visibility and the widths in a cookie', async function (assert) {
    clearCookie('split_view_state')
    clearCookie('mail_split')
    assert.deepEqual(splitViewStateFromCookie(), {})
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <SplitView as |view|>
            <view.Sidebar>Links</view.Sidebar>
            <view.Detail><view.SidebarToggle /></view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View()
    assert.deepEqual(splitViewStateFromCookie(), {}, 'nothing is kept before a change')
    await view.pressSeparator(0, 'End')
    assert.ok(near(splitViewStateFromCookie().sidebar!, 400))
    await view.toggleSidebar()
    assert.strictEqual(splitViewStateFromCookie().visibility, 'detail-only')
    assert.ok(near(splitViewStateFromCookie().sidebar!, 400), 'the width stays')
    await view.toggleSidebar()
    assert.ok(near(view.widthOf('sidebar'), 400), 'the sidebar comes back at the width it had')

    const saved = splitViewStateFromCookie()
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <SplitView @defaultVisibility={{saved.visibility}} @cookieName="mail_split" as |view|>
            <view.Sidebar @defaultWidth={{saved.sidebar}}>Links</view.Sidebar>
            <view.Detail><view.SidebarToggle /></view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    assert.ok(near(view.widthOf('sidebar'), 400), 'a new view starts from what the cookie has')
    await view.toggleSidebar()
    assert.strictEqual(splitViewStateFromCookie('mail_split').visibility, 'detail-only')
    assert.strictEqual(splitViewStateFromCookie().visibility, 'all', 'each name is its own cookie')

    document.cookie = 'mail_split=not%20json; path=/'
    assert.deepEqual(splitViewStateFromCookie('mail_split'), {}, 'a bad cookie reads as nothing')
    clearCookie('split_view_state')
    clearCookie('mail_split')
  })

  test('right to left, the sidebar is on the right', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 1000px; height: 300px">
            <SplitView @cookieName={{false}} as |view|>
              <view.Sidebar>روابط</view.Sidebar>
              <view.Detail><view.SidebarToggle />المحتوى</view.Detail>
            </SplitView>
          </div>
        </DirectionProvider>
      </template>,
    )
    const view = new View()
    assert.ok(box(view.sidebar).left >= box(view.detail).right, 'the sidebar is on the right')
    await view.pressSeparator(0, 'ArrowLeft')
    assert.ok(view.widthOf('sidebar') > 256, 'the left arrow makes the sidebar wider')
    await a11yAudit()
  })

  test('two breakpoints: the compact, the medium and the expanded layout', async function (assert) {
    const layouts: SplitViewLayout[] = []
    const changed = (layout: SplitViewLayout) => layouts.push(layout)
    await render(
      <template>
        <div data-test-box style="width: 400px; height: 300px">
          <SplitView
            @compactBreakpoint={{600}}
            @expandedBreakpoint={{1024}}
            @defaultCompactColumn="detail"
            @onLayoutChange={{changed}}
            @resizable={{false}}
            @cookieName={{false}}
            as |view|
          >
            <view.Sidebar @label="Stack" @defaultWidth={{railWidth view.layout}}>
              <a href="#229">#229</a>
            </view.Sidebar>
            <view.Detail @label="Pull request">
              {{! A scroll region needs an element that takes focus. }}
              <div style="height: 1000px"><a href="#diff">{{view.layout}}</a></div>
            </view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View()
    assert.strictEqual(view.layout, 'compact', '400px is less than 600px')
    assert.dom(view.element).hasAttribute('data-layout', 'compact').hasAttribute('data-compact')
    assert.true(view.isCompact)
    assert.deepEqual(view.columnNames, ['detail'])
    assert.dom(view.detail).includesText('compact', 'the view yields its layout')
    const detail = view.detail
    const scroller = detail.firstElementChild as HTMLElement
    const link = detail.querySelector('a')!
    link.focus()
    scroller.scrollTop = 200

    view.box.style.width = '800px'
    await nextFrame()
    assert.strictEqual(view.layout, 'medium', '800px is from 600px and less than 1024px')
    assert
      .dom(view.element)
      .hasAttribute('data-layout', 'medium')
      .doesNotHaveAttribute('data-compact')
    assert.false(view.isCompact)
    assert.deepEqual(view.columnNames, ['sidebar', 'detail'], 'two panes')
    assert.strictEqual(view.sidebarLayout, 'tiled', '@mode="tile" tiles the sidebar')
    assert.strictEqual(view.widthOf('sidebar'), 192, 'the width the app gives the medium layout')
    assert.strictEqual(view.detail, detail, 'the detail stays in the page')
    assert.strictEqual(scroller.scrollTop, 200, 'and keeps its place')
    assert.dom(link).isFocused('and its focus')
    await a11yAudit()

    view.box.style.width = '1200px'
    await nextFrame()
    assert.strictEqual(view.layout, 'expanded', '1200px is from 1024px')
    assert.dom(view.element).hasAttribute('data-layout', 'expanded')
    assert.strictEqual(view.widthOf('sidebar'), 256, 'the width the app gives the expanded layout')
    assert.strictEqual(view.detail, detail)
    assert.strictEqual(scroller.scrollTop, 200)

    view.box.style.width = '400px'
    await nextFrame()
    assert.strictEqual(view.detail, detail, 'a fold back keeps the detail too')
    assert.strictEqual(scroller.scrollTop, 200)
    assert.dom(link).isFocused()
    assert.deepEqual(layouts, ['compact', 'medium', 'expanded', 'compact'])
    await auditLightAndDark()
  })

  test('without @expandedBreakpoint, a view has no medium layout', async function (assert) {
    await render(
      <template>
        <div data-test-box style="width: 700px; height: 300px">
          <SplitView @compactBreakpoint={{600}} @cookieName={{false}} as |view|>
            <view.Sidebar>Links</view.Sidebar>
            <view.Detail>Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View()
    assert.strictEqual(view.layout, 'expanded', 'from 600px, as one breakpoint gives')
    assert.strictEqual(view.compactMode, 'stack', 'the default compact mode')
    view.box.style.width = '500px'
    await nextFrame()
    assert.strictEqual(view.layout, 'compact')
    assert.strictEqual(view.compactColumn, 'sidebar', 'the stack starts at the sidebar')
    await a11yAudit()
  })

  test('medium: @mode="overlay" shows the sidebar over the detail, though the columns fit', async function (assert) {
    await render(
      <template>
        <div data-test-box style="width: 900px; height: 300px">
          <SplitView
            @mode="overlay"
            @compactBreakpoint={{600}}
            @expandedBreakpoint={{1024}}
            @defaultVisibility="detail-only"
            @cookieName={{false}}
            as |view|
          >
            <view.Sidebar @label="Stack">
              {{! An app styles its links: the browser's blue is too dark on the dark sidebar. }}
              <a href="#229" style="color: inherit">#229</a>
            </view.Sidebar>
            <view.Detail @label="Files"><view.SidebarToggle /><p>Diff</p></view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View()
    assert.strictEqual(view.layout, 'medium')
    assert.strictEqual(view.sidebarLayout, 'hidden')

    await view.toggleSidebar()
    assert.strictEqual(view.sidebarLayout, 'overlaid', '900px is more than 256px + 320px')
    assert.dom(view.sidebar).hasAttribute('data-floating').isFocused('focus moves into it')
    assert.ok(view.backdrop, 'a backdrop is behind the sidebar')
    assert.ok(near(view.widthOf('detail'), 900), 'the detail keeps the width')
    await auditLightAndDark()

    await pressKey('Escape')
    assert.strictEqual(view.sidebarLayout, 'hidden', 'Escape closes it')
    assert.dom(view.sidebarToggle).isFocused('focus returns')

    view.box.style.width = '1200px'
    await nextFrame()
    await view.toggleSidebar()
    assert.strictEqual(view.layout, 'expanded')
    assert.strictEqual(view.sidebarLayout, 'tiled', 'the expanded layout has room for it')
    assert.strictEqual(view.backdrop, null)
  })

  test('@compactMode="overlay": a compact view shows the detail, and the sidebar over it', async function (assert) {
    await render(
      <template>
        <div data-test-box style="width: 400px; height: 300px">
          <SplitView @compactMode="overlay" @cookieName={{false}} as |view|>
            <view.Sidebar @label="Stack">
              <button type="button" data-test-pick {{on "click" (fn view.showColumn "detail")}}>
                #229
              </button>
            </view.Sidebar>
            <view.Detail @label="Pull request">
              <view.BackButton />
              <view.SidebarToggle @label="Stack #12, 2 of 4" />
              <p>#226</p>
            </view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View()
    assert.true(view.isCompact)
    assert.strictEqual(view.compactMode, 'overlay')
    assert.dom(view.element).hasAttribute('data-compact-mode', 'overlay')
    assert.strictEqual(view.compactColumn, 'detail', 'the sidebar is not a column of the stack')
    assert.deepEqual(view.columnNames, ['detail'])
    assert.strictEqual(view.sidebarLayout, 'hidden')
    assert.strictEqual(view.backButton, null, 'the detail is the first column')
    assert
      .dom(view.sidebarToggle)
      .hasTagName('button')
      .hasAttribute('aria-expanded', 'false')
      .hasText('Stack #12, 2 of 4')

    await view.toggleSidebar()
    assert.strictEqual(view.sidebarLayout, 'overlaid')
    assert.deepEqual(view.columnNames, ['sidebar', 'detail'], 'the sidebar is over the detail')
    assert.dom(view.sidebar).hasAttribute('data-floating').isFocused('focus moves into it')
    assert.strictEqual(style(view.sidebar).position, 'absolute')
    assert.ok(near(view.widthOf('detail'), 400), 'the detail keeps the width')
    assert
      .dom(view.sidebarToggle)
      .hasAttribute('aria-expanded', 'true')
      .hasAttribute('aria-controls', view.sidebar.id)
    assert.ok(view.backdrop, 'a backdrop is behind the sidebar')
    await auditLightAndDark()

    await pressKey('Escape')
    assert.strictEqual(view.sidebarLayout, 'hidden', 'Escape closes it')
    assert.dom(view.sidebarToggle).isFocused('focus returns to the toggle')

    await view.toggleSidebar()
    await click(view.button('pick'))
    assert.strictEqual(view.sidebarLayout, 'hidden', 'showColumn() closes it')
    assert.strictEqual(view.compactColumn, 'detail')
    assert.dom(view.sidebarToggle).isFocused('focus does not go to the body')

    await view.toggleSidebar()
    await view.pressBackdrop()
    assert.strictEqual(view.sidebarLayout, 'hidden', 'a click on the backdrop closes it')

    view.box.style.width = '1000px'
    await nextFrame()
    assert.false(view.isCompact)
    assert.strictEqual(view.sidebarLayout, 'tiled', 'a wide view keeps its own visibility')
    assert.dom(view.sidebarToggle).hasAttribute('aria-expanded', 'true')
  })

  test('@compactMode="overlay" with three columns: the stack is the content and the detail', async function (assert) {
    await render(
      <template>
        <div style="width: 400px; height: 300px">
          <SplitView
            @compactMode="overlay"
            @defaultCompactColumn="content"
            @cookieName={{false}}
            as |view|
          >
            <view.Sidebar @label="Mailboxes">Inbox</view.Sidebar>
            <view.Content @label="Messages">
              <view.BackButton />
              <view.SidebarToggle />
              <button type="button" data-test-open {{on "click" (fn view.showColumn "detail")}}>
                Message
              </button>
            </view.Content>
            <view.Detail @label="Message"><view.BackButton />Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new View()
    assert.deepEqual(view.columnNames, ['content'])
    assert.strictEqual(view.backButton, null, 'the content is the first column')
    await click(view.button('open'))
    assert.deepEqual(view.columnNames, ['detail'])
    await view.back()
    assert.strictEqual(view.compactColumn, 'content', 'back goes to the content')
    await view.toggleSidebar()
    assert.deepEqual(view.columnNames, ['sidebar', 'content'])
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('every built-in string goes through the translator', async function (assert) {
      await render(
        <template>
          <div style="width: 1200px; height: 300px">
            <SplitView @cookieName={{false}} as |view|>
              <view.Sidebar>⟦nav⟧</view.Sidebar>
              <view.Content>⟦list⟧</view.Content>
              <view.Detail><view.SidebarToggle />⟦detail⟧</view.Detail>
            </SplitView>
          </div>
          <div style="width: 400px; height: 300px">
            <SplitView @defaultCompactColumn="detail" @cookieName={{false}} as |view|>
              <view.Sidebar>⟦nav⟧</view.Sidebar>
              <view.Detail><view.BackButton />⟦detail⟧</view.Detail>
            </SplitView>
          </div>
        </template>,
      )
      assert.deepEqual(unlocalized(), [])
    })
  })
})
