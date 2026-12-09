import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render, settled, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  ButtonHarness,
  DocumentHarness,
  SelectHarness,
  StatusBarHarness,
  TextareaHarness,
  TitleBarHarness,
  WindowFrameHarness,
  child,
  the,
  setupSystemRail,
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

  /** The editor's width, and the body's width inside its borders, as layout gives them. */
  get editorWidth(): number {
    return this.editor.element.offsetWidth
  }

  get bodyWidth(): number {
    return this.body.clientWidth
  }

  /** The heights of the save button and of the encoding trigger, on the page. */
  get saveHeight(): number {
    return this.save.element.getBoundingClientRect().height
  }

  get encodingHeight(): number {
    return this.encoding.trigger.getBoundingClientRect().height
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
  return new GuideFrame().phoneBody('[data-jn-window-frame]')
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
    await the(app.editorWidth >= app.bodyWidth - 1).should.be.true()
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
    await waitUntil(() => app.saveHeight >= 44)
    // a touch target of 44px
    await the((await app.save.boxOf()).height >= 44).should.be.true()
    await waitUntil(() => app.encodingHeight >= 44)
    // a touch target of 44px
    await the((await app.encoding.boxOf('trigger')).height >= 44).should.be.true()
    // as wide as the screen
    await the((await app.boxOf()).width).should.equal(375)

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
    const leading = await app.status.boxOf('leading')
    const trailing = await app.status.boxOf('trailing')
    // the leading part starts where the trailing ends
    await the(leading.left >= trailing.right - 1).should.be.true()
    const title = await app.bar.boxOf('titleElement')
    const save = await app.save.boxOf()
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
    // the title bar is glass
    await new Shell().bar.styleOf('element', 'backdrop-filter', '::before').should.include('blur')
    // the status bar is glass
    await new Shell().status
      .styleOf('element', 'backdrop-filter', '::before')
      .should.include('blur')
    await a11yAudit()

    await render(<template><MacosDocument /></template>)
    // no glass without the attribute
    await new Shell().bar.styleOf('element', 'content', '::before').should.equal('none')
    await new Shell().status.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

/** The names of a rail's elements: their `aria-label`, or their text. */
const names = (elements: Element[]) =>
  elements.map(element => element.getAttribute('aria-label') ?? element.textContent!.trim())

module('Example | macos-document | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const rail = setupSystemRail(hooks)

  test('Save goes to the rail, and back to the title bar without it', async function (assert) {
    await render(<template><MacosDocument /></template>)
    const app = new Shell()
    assert.true(app.hasShellToolbar, 'the window renders the rail')
    assert.deepEqual(names(app.shellToolbar.items), ['Save'])
    assert.dom(app.bar.trailing).doesNotContainText('Save')
    assert.dom('[aria-label="Save"]', app.bar.element).doesNotExist()
    await a11yAudit()

    rail.set(false)
    await settled()
    assert.false(app.hasShellToolbar)
    assert.dom('[aria-label="Save"]', app.bar.trailing!).exists('back in the title bar')
  })
})
