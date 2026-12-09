import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, getRootElement, render, settled, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  ButtonHarness,
  Harness,
  InspectorHarness,
  StatusBarHarness,
  TabsHarness,
  TitleBarHarness,
  ToolbarHarness,
  WindowFrameHarness,
  child,
  the,
  setupSystemRail,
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

  /** A button of the status bar, by its name. */
  zoom(label: string): ButtonHarness {
    return this.status.findAll(ButtonHarness).find(button => button.label === label)!
  }

  /** The number of `main` landmarks in the shell. */
  get mainLandmarks(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `h1` headings in the shell. */
  get topHeadings(): number {
    return this.element.querySelectorAll('h1').length
  }

  /** Whether the window is inside the inspector's content. */
  get windowInContent(): boolean {
    return this.content.contains(this.frame.element)
  }

  /** Whether the toggle is at the end of the title bar. */
  get toggleInBar(): boolean {
    return Boolean(this.bar.trailing?.contains(this.trigger))
  }

  /** Whether the toolbar is in the title bar's toolbar row. */
  get toolbarInBar(): boolean {
    return Boolean(this.bar.toolbar?.contains(this.toolbar.element))
  }

  /** Whether the toggle is 44px high or more. */
  get isTriggerTall(): boolean {
    return this.trigger!.getBoundingClientRect().height >= 44
  }
}

/** The guide's example block: its width switcher, and the frame that it renders in. */
class ExampleBlock extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The body of the frame at `width` once it shows `ready`, or `null` until then. */
  frameBody(width: number, ready: string): HTMLElement | null {
    const frame = this.element.querySelector<HTMLIFrameElement>(`iframe[width="${width}"]`)
    const body = frame?.contentDocument?.body
    return body?.querySelector(ready) ? body : null
  }

  /** Shows the example at `width`, and gives the body of its frame once it shows `ready`. */
  async showAt(width: number, ready: string): Promise<HTMLElement> {
    await click(this.element.querySelector(`[data-test-example-width="${width}"]`)!)
    await waitUntil(() => this.frameBody(width, ready))
    return this.frameBody(width, ready)!
  }
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{760}} />
    </template>,
  )
  return new ExampleBlock().showAt(375, '[data-jn-inspector]')
}

module('Example | macos-inspector', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a document, an inspector with two tabs, and a status bar', async function () {
    await render(
      <template>
        <div style="width: 1100px"><MacosInspector /></div>
      </template>,
    )
    const app = new Shell()
    await app.frame.read('isFill').should.be.true()
    // the window is what it inspects
    await app.read('windowInContent').should.be.true()
    // the title row is over a toolbar row
    await app.bar.read('variant').should.equal('expanded')
    await app.bar.read('controls').should.equal('none')
    await app.bar.read('title').should.equal('Harbour guide')
    // the toggle is at the end of the bar
    await app.read('toggleInBar').should.be.true()
    // the toolbar has its own row
    await app.read('toolbarInBar').should.be.true()
    await app.toolbar
      .read('labels')
      .should.eql([
        'Bold',
        'Italic',
        'Underline',
        'Align start',
        'Align centre',
        'Align end',
        'Insert image',
        'Insert table',
      ])
    await app.read('mainLandmarks').should.equal(1)
    await app.read('topHeadings').should.equal(1)

    await app.read('isOpen').should.be.true()
    await app.tabs.read('tabValues').should.eql(['format', 'arrange'])
    await app.tabs.read('selected').should.equal('format')
    await app.tabs.textOf('panel').should.include('Font')
    await app.tabs.select('arrange')
    await app.tabs.textOf('panel').should.include('Width')

    await the(app.frame.has('status-bar')).should.be.true()
    // the word count
    await the(/^\d+ words$/.test(app.status.items[0]!)).should.be.true()
    await the(app.status.items[1]).should.equal('100%')
    await app.zoom('Zoom in').click()
    // the zoom control changes the zoom
    await the(app.status.items[1]).should.equal('110%')
    await app.zoom('Zoom out').click()
    await the(app.status.items[1]).should.equal('100%')

    await app.toggle()
    await app.read('isOpen').should.be.false()
    // the toggle closes the inspector
    await app.read('pane').should.be.null()
    await app.toggle()
    await app.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('on a phone: the inspector is a sheet, opened from the title bar', async function () {
    const page = await phoneFrame('macos-inspector')
    const app = new Shell({ within: page })
    await waitUntil(() => app.isCompact)
    // a sheet, closed
    await app.read('isOpen').should.be.false()
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.isTriggerTall)
    // a touch target of 44px
    await the((await app.boxOf('trigger')).height >= 44).should.be.true()

    await app.open()
    await app.sheet.read('isOpen').should.be.true()
    await app.sheet.read('label').should.equal('Inspector')
    await app.tabs.select('arrange')
    await app.tabs.textOf('panel').should.include('Width')
    await app.close()
    await app.read('isOpen').should.be.false()
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the inspector is on the left of the document', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 1100px"><MacosInspector /></div>
        </DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const pane = await app.boxOf('pane')
    const content = await app.boxOf('content')
    // the inspector ends where the document starts
    await the(pane.right <= content.left + 1).should.be.true()
    const title = await app.bar.boxOf('titleElement')
    const toggle = await app.boxOf('trigger')
    // the title is on the right of the toggle
    await the(title.left >= toggle.right - 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass" style="width: 1100px"><MacosInspector /></div>
      </template>,
    )
    // the title bar is glass
    await new Shell().bar.styleOf('element', 'backdrop-filter', '::before').should.include('blur')
    // the inspector is a material
    await new Shell().classesOf('pane').should.include('jn-material')
    await new Shell().attributeOf('pane', 'data-material').should.equal('sidebar')
    await a11yAudit()

    await render(
      <template>
        <div style="width: 1100px"><MacosInspector /></div>
      </template>,
    )
    // no glass without the attribute
    await new Shell().bar.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | macos-inspector | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const rail = setupSystemRail(hooks)

  test('the inspector trigger goes to the rail of the window, and back without it', async function (assert) {
    await render(
      <template>
        <div style="width: 1100px"><MacosInspector /></div>
      </template>,
    )
    const app = new Shell()
    assert.true(app.frame.hasShellToolbar, 'the window renders the rail')
    assert.false(app.hasShellToolbar, 'the inspector does not')
    assert.true(app.frame.shellToolbar.element.contains(app.trigger), 'the trigger is in the rail')
    assert.strictEqual(app.frame.shellToolbar.controls.length, 1)
    assert.false(app.toggleInBar, 'and not in the title bar')
    // the format tools are not main actions: they stay in the title bar
    assert.true(app.toolbarInBar)
    await a11yAudit()

    rail.set(false)
    await settled()
    assert.false(app.frame.hasShellToolbar)
    assert.true(app.toggleInBar, 'back in the title bar')
  })
})
