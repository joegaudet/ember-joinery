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

  test('the tablet layout: a document, and an inspector at the end', async function (assert) {
    await render(<template><IpadosInspector /></template>)
    const inspector = new Storyboard('storyboard')
    assert.false(inspector.isCompact)
    assert.true(inspector.isOpen)
    assert.dom(inspector.pane).hasTagName('aside')
    assert.strictEqual(inspector.label, 'Frame')
    assert.dom(inspector.storyboard).hasAttribute('aria-label', 'Storyboard')
    assert.strictEqual(inspector.bar.title, 'Harbour lights')
    assert.dom(inspector.bar.titleElement).hasTagName('h1')
    assert.true(inspector.bar.isSticky)
    assert.true(inspector.bar.trailing!.contains(inspector.trigger), 'the trigger is in the bar')
    assert.strictEqual(inspector.titles.length, 24)
    assert.true(
      inspector.content.scrollHeight > inspector.content.clientHeight,
      'the frames scroll below the bar',
    )
    assert.strictEqual(inspector.selected, '1')
    assert.strictEqual(inspector.title, 'Frame 1')
    assert.strictEqual(inspector.titleField.label, 'Title')
    assert.strictEqual(inspector.titleField.value, 'Fog over the harbour')
    await a11yAudit()

    await inspector.select(2)
    assert.strictEqual(inspector.selected, '2')
    assert.strictEqual(inspector.title, 'Frame 2')
    assert.strictEqual(inspector.titleField.value, 'The lighthouse')
    await inspector.titleField.fillIn('The lamp room')
    assert.strictEqual(inspector.titles[1], 'The lamp room', 'the document changes at once')
    assert.deepEqual(inspector.shot.value, ['Wide'])
    await inspector.shot.toggle('Close')
    assert.true(text(inspector.frames[1]!).includes('Close'))
    await a11yAudit()

    await inspector.toggle()
    assert.false(inspector.isOpen)
    assert.strictEqual(inspector.pane, null)
    assert.dom(inspector.trigger).hasAttribute('aria-expanded', 'false')
    await a11yAudit()
    await inspector.toggle()
    assert.strictEqual(inspector.title, 'Frame 2', 'the selection stays')
  })

  test('on a phone: the inspector is a sheet', async function (assert) {
    const page = await phoneFrame('ipados-inspector')
    const inspector = new Storyboard({ within: page })
    await waitUntil(() => inspector.isCompact)
    assert.false(inspector.isOpen, 'closed at the start')
    const trigger = inspector.trigger!
    // A button's size is a transition (`transition-all`), so this waits for its end.
    await waitUntil(() => trigger.getBoundingClientRect().height >= 44)
    assert.true(trigger.getBoundingClientRect().width >= 44, 'a touch target')
    assert.dom(trigger).hasAttribute('aria-haspopup', 'dialog')

    await inspector.select(3)
    await inspector.open()
    assert.true(inspector.sheet.isOpen)
    assert.strictEqual(inspector.sheet.side, 'bottom')
    assert.strictEqual(inspector.label, 'Frame')
    assert.strictEqual(inspector.title, 'Frame 3')
    assert.strictEqual(inspector.titleField.value, 'Mira opens the shutters')
    await inspector.titleField.fillIn('Mira opens the window')
    assert.strictEqual(inspector.titles[2], 'Mira opens the window')

    await inspector.sheet.close()
    assert.false(inspector.isOpen)
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the inspector is on the left of the document', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IpadosInspector /></DirectionProvider>
      </template>,
    )
    const inspector = new Storyboard()
    const pane = inspector.pane!.getBoundingClientRect()
    const content = inspector.content.getBoundingClientRect()
    assert.true(pane.right <= content.left + 1, 'the document starts where the inspector ends')
    const trigger = inspector.trigger!.getBoundingClientRect()
    assert.true(trigger.right < content.left + content.width / 2, 'the trigger is at the end')
    await a11yAudit()
  })

  test('glass: the bar and the inspector are materials', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><IpadosInspector /></div>
      </template>,
    )
    const inspector = new Storyboard()
    for (const material of [inspector.bar.element, inspector.pane!]) {
      assert.true(getComputedStyle(material, '::before').backdropFilter.includes('blur'))
    }
    inspector.dropGlass()
    assert.strictEqual(getComputedStyle(inspector.bar.element, '::before').content, 'none')
    assert.strictEqual(getComputedStyle(inspector.pane!, '::before').content, 'none', 'opaque')
    await a11yAudit()
  })
})
