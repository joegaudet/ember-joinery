import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  ButtonHarness,
  SelectHarness,
  StatusBarHarness,
  TextareaHarness,
  TitleBarHarness,
  WindowFrameHarness,
  child,
} from '@ember-joinery/test-support'
import MacosDocument from 'docs-app/examples/macos-document'
import { Example } from 'docs-app/components/example'

/** The shell, as a page object: the window is its root. */
class Shell extends WindowFrameHarness {
  @child(TitleBarHarness) declare bar: TitleBarHarness
  @child(StatusBarHarness) declare status: StatusBarHarness
  @child(TextareaHarness) declare editor: TextareaHarness
  @child(SelectHarness) declare encoding: SelectHarness

  /** The action at the end of the title bar. */
  get save(): ButtonHarness {
    return new ButtonHarness({ within: this.bar.trailing! })
  }

  /** The number of `main` landmarks in the window. */
  get mainLandmarks(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `h1` headings in the window. */
  get topHeadings(): number {
    return this.element.querySelectorAll('h1').length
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
  await waitUntil(() => frame()?.contentDocument?.querySelector('[data-jn-window-frame]'))
  return frame()!.contentDocument!.body
}

module('Example | macos-document', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a compact title bar, an editor, and a status bar with live messages', async function (assert) {
    await render(<template><MacosDocument /></template>)
    const app = new Shell()
    assert.true(app.isFill)
    assert.strictEqual(app.bar.variant, 'unified-compact')
    assert.strictEqual(app.bar.controls, 'none')
    assert.strictEqual(app.bar.title, 'release-notes.md')
    assert.strictEqual(app.bar.subtitle, 'Edited', 'the subtitle shows that it has changes')
    assert.true(app.body.contains(app.editor.element), 'the editor is the body')
    assert.strictEqual(app.editor.label, 'Text of the document')
    assert.ok(
      app.editor.element.offsetWidth >= app.body.clientWidth - 1,
      'the editor has the full width',
    )
    assert.strictEqual(app.mainLandmarks, 1)
    assert.strictEqual(app.topHeadings, 1)

    assert.true(app.statusBar.contains(app.status.element))
    assert.strictEqual(app.status.liveText, 'Not saved')
    assert.dom(app.save.element).hasAttribute('aria-label', 'Save')
    await app.save.click()
    assert.strictEqual(app.status.liveText, 'Saved', 'a live region says that it is saved')
    assert.strictEqual(app.bar.subtitle, '')

    await app.editor.fillIn('Version 2.4\nFaster search')
    assert.strictEqual(app.bar.subtitle, 'Edited')
    assert.strictEqual(app.status.liveText, 'Not saved')
    assert.true(app.status.items.includes('Line 2, Column 14'), 'the place of the caret')

    assert.strictEqual(app.encoding.label, 'Encoding')
    assert.strictEqual(app.encoding.valueText, 'UTF-8')
    await app.encoding.select('utf-16')
    assert.strictEqual(app.encoding.valueText, 'UTF-16')
    await a11yAudit()
  })

  test('on a phone: the window fills the screen, with controls that a finger can use', async function (assert) {
    const page = await phoneFrame('macos-document')
    const app = new Shell({ within: page })
    // The button's size has a transition, so the frame's new width takes a moment to show.
    const save = () => app.save.element.getBoundingClientRect()
    await waitUntil(() => save().height >= 44)
    assert.ok(save().height >= 44, 'a touch target of 44px')
    await waitUntil(() => app.encoding.trigger.getBoundingClientRect().height >= 44)
    assert.ok(app.encoding.trigger.getBoundingClientRect().height >= 44, 'a touch target of 44px')
    assert.strictEqual(app.element.getBoundingClientRect().width, 375, 'as wide as the screen')

    await app.save.click()
    assert.strictEqual(app.status.liveText, 'Saved')
    await app.editor.fillIn('Version 2.5')
    assert.strictEqual(app.bar.subtitle, 'Edited')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the state of the document is on the right of the status bar', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><MacosDocument /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const leading = app.status.leading!.getBoundingClientRect()
    const trailing = app.status.trailing!.getBoundingClientRect()
    assert.ok(leading.left >= trailing.right - 1, 'the leading part starts where the trailing ends')
    const title = app.bar.titleElement.getBoundingClientRect()
    const save = app.save.element.getBoundingClientRect()
    assert.ok(title.left >= save.right - 1, 'the title is on the right of the action')
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><MacosDocument /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().bar.element, '::before')
    const status = () => getComputedStyle(new Shell().status.element, '::before')
    assert.true(bar().backdropFilter.includes('blur'), 'the title bar is glass')
    assert.true(status().backdropFilter.includes('blur'), 'the status bar is glass')
    await a11yAudit()

    await render(<template><MacosDocument /></template>)
    assert.strictEqual(bar().content, 'none', 'no glass without the attribute')
    assert.strictEqual(status().content, 'none')
    await a11yAudit()
  })
})
