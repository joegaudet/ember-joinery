import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  ButtonHarness,
  InspectorHarness,
  StatusBarHarness,
  TabsHarness,
  TitleBarHarness,
  ToolbarHarness,
  WindowFrameHarness,
  child,
  the,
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
  await waitUntil(() => frame()?.contentDocument?.querySelector('[data-jn-inspector]'))
  return frame()!.contentDocument!.body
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
    await the(app.content.contains(app.frame.element)).should.be.true()
    // the title row is over a toolbar row
    await app.bar.read('variant').should.equal('expanded')
    await app.bar.read('controls').should.equal('none')
    await app.bar.read('title').should.equal('Harbour guide')
    // the toggle is at the end of the bar
    await the(app.bar.trailing!.contains(app.trigger)).should.be.true()
    // the toolbar has its own row
    await the(app.bar.toolbar!.contains(app.toolbar.element)).should.be.true()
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
    await waitUntil(() => app.trigger!.getBoundingClientRect().height >= 44)
    // a touch target of 44px
    await the(app.trigger!.getBoundingClientRect().height >= 44).should.be.true()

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
    const pane = app.pane!.getBoundingClientRect()
    const content = app.content.getBoundingClientRect()
    // the inspector ends where the document starts
    await the(pane.right <= content.left + 1).should.be.true()
    const title = app.bar.titleElement.getBoundingClientRect()
    const toggle = app.trigger!.getBoundingClientRect()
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
    const bar = () => getComputedStyle(new Shell().bar.element, '::before')
    // the title bar is glass
    await the(bar().backdropFilter.includes('blur')).should.be.true()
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
    await the(bar().content).should.equal('none')
    await a11yAudit()
  })
})
