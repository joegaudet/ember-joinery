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
  the,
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

  test('the desktop layout: a compact title bar, an editor, and a status bar with live messages', async function () {
    await render(<template><MacosDocument /></template>)
    const app = new Shell()
    await app.read('isFill').should.be.true()
    await app.bar.read('variant').should.equal('unified-compact')
    await app.bar.read('controls').should.equal('none')
    await app.bar.read('title').should.equal('release-notes.md')
    // the subtitle shows that it has changes
    await app.bar.read('subtitle').should.equal('Edited')
    // the editor is the body
    await the(app.body.contains(app.editor.element)).should.be.true()
    await app.editor.read('label').should.equal('Text of the document')
    // the editor has the full width
    await the(app.editor.element.offsetWidth >= app.body.clientWidth - 1).should.be.true()
    await app.read('mainLandmarks').should.equal(1)
    await app.read('topHeadings').should.equal(1)

    await the(app.statusBar.contains(app.status.element)).should.be.true()
    await app.status.read('liveText').should.equal('Not saved')
    await app.save.attributeOf('element', 'aria-label').should.equal('Save')
    await app.save.click()
    // a live region says that it is saved
    await app.status.read('liveText').should.equal('Saved')
    await app.bar.read('subtitle').should.equal('')

    await app.editor.fillIn('Version 2.4\nFaster search')
    await app.bar.read('subtitle').should.equal('Edited')
    await app.status.read('liveText').should.equal('Not saved')
    // the place of the caret
    await the(app.status.items.includes('Line 2, Column 14')).should.be.true()

    await app.encoding.read('label').should.equal('Encoding')
    await app.encoding.read('valueText').should.equal('UTF-8')
    await app.encoding.select('utf-16')
    await app.encoding.read('valueText').should.equal('UTF-16')
    await a11yAudit()
  })

  test('on a phone: the window fills the screen, with controls that a finger can use', async function () {
    const page = await phoneFrame('macos-document')
    const app = new Shell({ within: page })
    // The button's size has a transition, so the frame's new width takes a moment to show.
    const save = () => app.save.element.getBoundingClientRect()
    await waitUntil(() => save().height >= 44)
    // a touch target of 44px
    await the(save().height >= 44).should.be.true()
    await waitUntil(() => app.encoding.trigger.getBoundingClientRect().height >= 44)
    // a touch target of 44px
    await the(app.encoding.trigger.getBoundingClientRect().height >= 44).should.be.true()
    // as wide as the screen
    await the(app.element.getBoundingClientRect().width).should.equal(375)

    await app.save.click()
    await app.status.read('liveText').should.equal('Saved')
    await app.editor.fillIn('Version 2.5')
    await app.bar.read('subtitle').should.equal('Edited')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the state of the document is on the right of the status bar', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><MacosDocument /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const leading = app.status.leading!.getBoundingClientRect()
    const trailing = app.status.trailing!.getBoundingClientRect()
    // the leading part starts where the trailing ends
    await the(leading.left >= trailing.right - 1).should.be.true()
    const title = app.bar.titleElement.getBoundingClientRect()
    const save = app.save.element.getBoundingClientRect()
    // the title is on the right of the action
    await the(title.left >= save.right - 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><MacosDocument /></div>
      </template>,
    )
    const bar = () => getComputedStyle(new Shell().bar.element, '::before')
    const status = () => getComputedStyle(new Shell().status.element, '::before')
    // the title bar is glass
    await the(bar().backdropFilter.includes('blur')).should.be.true()
    // the status bar is glass
    await the(status().backdropFilter.includes('blur')).should.be.true()
    await a11yAudit()

    await render(<template><MacosDocument /></template>)
    // no glass without the attribute
    await the(bar().content).should.equal('none')
    await the(status().content).should.equal('none')
    await a11yAudit()
  })
})
