import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  InputHarness,
  InspectorHarness,
  NavigationBarHarness,
  ToggleGroupHarness,
  child,
  the,
} from '@ember-joinery/test-support'
import IpadosInspector from 'docs-app/examples/ipados-inspector'
import { Example } from 'docs-app/components/example'

const text = (element: Element | null) => (element?.textContent ?? '').replace(/\s+/g, ' ').trim()

/** The storyboard, as a page object: the frames of the document and the inspector's fields. */
class Storyboard extends InspectorHarness {
  @child(NavigationBarHarness) declare bar: NavigationBarHarness

  get frames(): HTMLButtonElement[] {
    return [...this.content.querySelectorAll<HTMLButtonElement>('button[data-frame]')]
  }

  /** The title of each frame, in order. */
  get titles(): string[] {
    return this.frames.map(item => text(item.querySelector('[data-frame-title]')))
  }

  /** The number of the frame that is selected. */
  get selected(): string | null {
    const item = this.frames.find(candidate => candidate.getAttribute('aria-pressed') === 'true')
    return item?.getAttribute('data-frame') ?? null
  }

  async select(number: number): Promise<void> {
    await click(this.frames[number - 1]!)
  }

  /** The "Title" field of the inspector. The pane must be open. */
  get titleField(): InputHarness {
    return new InputHarness({ within: this.pane! })
  }

  /** The "Shot" control of the inspector. The pane must be open. */
  get shot(): ToggleGroupHarness {
    return new ToggleGroupHarness({ within: this.pane! })
  }

  /** The storyboard: the `main` landmark of the document. */
  get storyboard(): HTMLElement | null {
    return this.content.querySelector('main')
  }

  /** Takes away the request for glass of the element around the example. */
  dropGlass(): void {
    this.element.parentElement!.closest('[data-jn-material]')!.removeAttribute('data-jn-material')
  }
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  await click('[data-test-example-width="375"]')
  const frame = () => find('iframe[width="375"]') as HTMLIFrameElement | null
  await waitUntil(() => frame()?.contentDocument?.querySelector('[data-jn-inspector]'))
  return frame()!.contentDocument!.body
}

module('Example | ipados-inspector', function (hooks) {
  setupRenderingTest(hooks)

  test('the tablet layout: a document, and an inspector at the end', async function () {
    await render(<template><IpadosInspector /></template>)
    const inspector = new Storyboard('storyboard')
    await inspector.read('isCompact').should.be.false()
    await inspector.read('isOpen').should.be.true()
    await inspector.tagNameOf('pane').should.equal('aside')
    await inspector.read('label').should.equal('Frame')
    await inspector.attributeOf('storyboard', 'aria-label').should.equal('Storyboard')
    await inspector.bar.read('title').should.equal('Harbour lights')
    await inspector.bar.tagNameOf('titleElement').should.equal('h1')
    await inspector.bar.read('isSticky').should.be.true()
    // the trigger is in the bar
    await the(inspector.bar.trailing!.contains(inspector.trigger)).should.be.true()
    await inspector.read('titles').should.have.length(24)
    // the frames scroll below the bar
    await the(inspector.content.scrollHeight > inspector.content.clientHeight).should.be.true()
    await inspector.read('selected').should.equal('1')
    await inspector.read('title').should.equal('Frame 1')
    await inspector.titleField.read('label').should.equal('Title')
    await inspector.titleField.read('value').should.equal('Fog over the harbour')
    await a11yAudit()

    await inspector.select(2)
    await inspector.read('selected').should.equal('2')
    await inspector.read('title').should.equal('Frame 2')
    await inspector.titleField.read('value').should.equal('The lighthouse')
    await inspector.titleField.fillIn('The lamp room')
    // the document changes at once
    await the(inspector.titles[1]).should.equal('The lamp room')
    await inspector.shot.read('value').should.eql(['Wide'])
    await inspector.shot.toggle('Close')
    await the(text(inspector.frames[1]!).includes('Close')).should.be.true()
    await a11yAudit()

    await inspector.toggle()
    await inspector.read('isOpen').should.be.false()
    await inspector.read('pane').should.be.null()
    await inspector.attributeOf('trigger', 'aria-expanded').should.equal('false')
    await a11yAudit()
    await inspector.toggle()
    // the selection stays
    await inspector.read('title').should.equal('Frame 2')
  })

  test('on a phone: the inspector is a sheet', async function (assert) {
    const page = await phoneFrame('ipados-inspector')
    const inspector = new Storyboard({ within: page })
    await waitUntil(() => inspector.isCompact)
    // closed at the start
    await inspector.read('isOpen').should.be.false()
    const trigger = inspector.trigger!
    // A button's size is a transition (`transition-all`), so this waits for its end.
    await waitUntil(() => trigger.getBoundingClientRect().height >= 44)
    // a touch target
    await the(trigger.getBoundingClientRect().width >= 44).should.be.true()
    assert.dom(trigger).hasAttribute('aria-haspopup', 'dialog')

    await inspector.select(3)
    await inspector.open()
    await inspector.sheet.read('isOpen').should.be.true()
    await inspector.sheet.read('side').should.equal('bottom')
    await inspector.read('label').should.equal('Frame')
    await inspector.read('title').should.equal('Frame 3')
    await inspector.titleField.read('value').should.equal('Mira opens the shutters')
    await inspector.titleField.fillIn('Mira opens the window')
    await the(inspector.titles[2]).should.equal('Mira opens the window')

    await inspector.sheet.close()
    await inspector.read('isOpen').should.be.false()
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the inspector is on the left of the document', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IpadosInspector /></DirectionProvider>
      </template>,
    )
    const inspector = new Storyboard()
    const pane = inspector.pane!.getBoundingClientRect()
    const content = inspector.content.getBoundingClientRect()
    // the document starts where the inspector ends
    await the(pane.right <= content.left + 1).should.be.true()
    const trigger = inspector.trigger!.getBoundingClientRect()
    // the trigger is at the end
    await the(trigger.right < content.left + content.width / 2).should.be.true()
    await a11yAudit()
  })

  test('glass: the bar and the inspector are materials', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><IpadosInspector /></div>
      </template>,
    )
    const inspector = new Storyboard()
    for (const material of [inspector.bar.element, inspector.pane!]) {
      await the(
        getComputedStyle(material, '::before').backdropFilter.includes('blur'),
      ).should.be.true()
    }
    inspector.dropGlass()
    await inspector.bar.styleOf('element', 'content', '::before').should.equal('none')
    // opaque
    await inspector.styleOf('pane', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})
