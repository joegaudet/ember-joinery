import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  InspectorHarness,
  StatusBarHarness,
  TabsHarness,
  TitleBarHarness,
  ToolbarHarness,
  WindowFrameHarness,
  child,
} from '@ember-joinery/test-support'
import MacosInspector from 'docs-app/examples/macos-inspector'
import { Example } from 'docs-app/components/example'

/** The shell, as a page object: the inspector is its root, and the window is its content. */
class Shell extends InspectorHarness {
  @child(WindowFrameHarness) declare frame: WindowFrameHarness
  @child(TitleBarHarness) declare bar: TitleBarHarness
  @child(ToolbarHarness) declare toolbar: ToolbarHarness
  @child(StatusBarHarness) declare status: StatusBarHarness

  /** The tabs of the pane: in the `<aside>`, or in the sheet of a phone. */
  get tabs(): TabsHarness {
    return new TabsHarness({ within: this.pane! })
  }

  zoom(label: string): HTMLElement {
    return this.status.element.querySelector<HTMLElement>(`[aria-label="${label}"]`)!
  }
}

module('Example | macos-inspector', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a document, an inspector with two tabs, and a status bar', async function (assert) {
    await render(
      <template>
        <div style="width: 1100px"><MacosInspector /></div>
      </template>,
    )
    const app = new Shell()
    assert.true(app.frame.isFill)
    assert.true(app.content.contains(app.frame.element), 'the window is what it inspects')
    assert.strictEqual(app.bar.variant, 'expanded', 'the title row is over a toolbar row')
    assert.strictEqual(app.bar.controls, 'none')
    assert.strictEqual(app.bar.title, 'Harbour guide')
    assert.true(app.bar.trailing!.contains(app.trigger), 'the toggle is at the end of the bar')
    assert.true(app.bar.toolbar!.contains(app.toolbar.element), 'the toolbar has its own row')
    assert.deepEqual(app.toolbar.labels, [
      'Bold',
      'Italic',
      'Underline',
      'Align start',
      'Align centre',
      'Align end',
      'Insert image',
      'Insert table',
    ])
    assert.strictEqual(app.element.querySelectorAll('main').length, 1)
    assert.strictEqual(app.element.querySelectorAll('h1').length, 1)

    assert.true(app.isOpen)
    assert.deepEqual(app.tabs.tabValues, ['format', 'arrange'])
    assert.strictEqual(app.tabs.selected, 'format')
    assert.dom(app.tabs.panel).includesText('Font')
    await app.tabs.select('arrange')
    assert.dom(app.tabs.panel).includesText('Width')

    assert.true(app.frame.has('status-bar'))
    assert.ok(/^\d+ words$/.test(app.status.items[0]!), 'the word count')
    assert.strictEqual(app.status.items[1], '100%')
    await click(app.zoom('Zoom in'))
    assert.strictEqual(app.status.items[1], '110%', 'the zoom control changes the zoom')
    await click(app.zoom('Zoom out'))
    assert.strictEqual(app.status.items[1], '100%')

    await app.toggle()
    assert.false(app.isOpen)
    assert.strictEqual(app.pane, null, 'the toggle closes the inspector')
    await app.toggle()
    assert.true(app.isOpen)
    await a11yAudit()
  })

  test('on a phone: the inspector is a sheet, opened from the title bar', async function (assert) {
    await render(
      <template>
        <Example
          @name="macos-inspector"
          @title="macos-inspector"
          @block={{true}}
          @blockHeight={{760}}
        />
      </template>,
    )
    await click('[data-test-example-width="375"]')
    const frame = () => find('iframe[width="375"]') as HTMLIFrameElement | null
    await waitUntil(() => frame()?.contentDocument?.querySelector('[data-jn-inspector]'))
    const app = new Shell({ within: frame()!.contentDocument!.body })
    await waitUntil(() => app.isCompact)
    assert.false(app.isOpen, 'a sheet, closed')
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.trigger!.getBoundingClientRect().height >= 44)
    assert.ok(app.trigger!.getBoundingClientRect().height >= 44, 'a touch target of 44px')

    await app.open()
    assert.true(app.sheet.isOpen)
    assert.strictEqual(app.sheet.label, 'Inspector')
    await app.tabs.select('arrange')
    assert.dom(app.tabs.panel).includesText('Width')
    await app.close()
    assert.false(app.isOpen)
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the inspector is on the left of the document', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 1100px"><MacosInspector /></div>
        </DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const pane = app.pane!.getBoundingClientRect()
    const content = app.content.getBoundingClientRect()
    assert.ok(pane.right <= content.left + 1, 'the inspector ends where the document starts')
    const title = app.bar.titleElement.getBoundingClientRect()
    const toggle = app.trigger!.getBoundingClientRect()
    assert.ok(title.left >= toggle.right - 1, 'the title is on the right of the toggle')
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass" style="width: 1100px"><MacosInspector /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().bar.element, '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the title bar is glass')
    assert.dom(new Shell().pane).hasClass('jn-material', 'the inspector is a material')
    assert.dom(new Shell().pane).hasAttribute('data-material', 'sidebar')
    await a11yAudit()

    await render(
      <template>
        <div style="width: 1100px"><MacosInspector /></div>
      </template>,
    )
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    await a11yAudit()
  })
})
