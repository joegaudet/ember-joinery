import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { click, render, settled, triggerKeyEvent } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Inspector, inspectorStateFromCookie, type InspectorLayout } from '@ember-joinery/ember'
import { InspectorHarness, pseudoTranslator, setupTranslator } from '@ember-joinery/test-support'

const box = (element: Element) => element.getBoundingClientRect()
const style = (element: Element) => getComputedStyle(element)
const near = (actual: number, expected: number) => Math.abs(actual - expected) <= 2

const clearCookie = (name: string) => (document.cookie = `${name}=; path=/; max-age=0`)

/** Waits for the browser to tell the inspector its new width. */
const nextFrame = async () => {
  await new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)))
  await settled()
}

/** The pane is a sheet in the compact and the medium layout. */
const isSheetLayout = (layout: InspectorLayout) => layout !== 'expanded'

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

/** An inspector: a page object, with its title element and the test's own buttons. */
class TestInspector extends InspectorHarness {
  /** The pane's title element. */
  get titleElement(): HTMLElement | null {
    return this.pane?.querySelector('[data-jn-inspector-title]') ?? null
  }

  /** Clicks the test's Hide button in the pane, which calls `setOpen(false)`. */
  async hide(): Promise<void> {
    await click(this.pane!.querySelector('[data-test-hide]')!)
  }

  /** Clicks the test's Toggle button in the content, which calls `toggle`. */
  async pressToggle(): Promise<void> {
    await click(this.content.querySelector('[data-test-toggle]')!)
  }

  /** The test's box around the inspector, whose width the test changes. */
  get box(): HTMLElement {
    return this.element.closest<HTMLElement>('[data-test-box]')!
  }
}

module('Integration | components | inspector', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders the content with an open pane after it', async function (assert) {
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <Inspector @name="document" @cookieName={{false}} as |inspector|>
            <inspector.Content><inspector.Trigger /><h1>Report</h1></inspector.Content>
            <inspector.Pane as |pane|>
              <pane.Header><pane.Title>Format</pane.Title></pane.Header>
              <pane.Body>Options</pane.Body>
            </inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const inspector = new TestInspector('document')
    assert
      .dom(inspector.element)
      .hasTagName('div')
      .hasAttribute('data-jn-inspector')
      .hasAttribute('data-test-jn-wrapper')
      .hasAttribute('data-state', 'open')
      .doesNotHaveAttribute('data-compact')
    assert.true(inspector.isOpen)
    assert.false(inspector.isCompact)
    assert.strictEqual(inspector.label, 'Inspector')
    assert.strictEqual(inspector.title, 'Format')
    assert.dom(inspector.pane).hasTagName('aside').hasAttribute('aria-label', 'Inspector')
    assert.dom(inspector.titleElement).hasTagName('h2')
    assert.strictEqual(inspector.width, 288, '18rem')
    assert.ok(near(inspector.content.offsetWidth, 1000 - 288), 'the content takes the rest')
    assert.ok(box(inspector.pane!).left >= box(inspector.content).right - 1, 'the pane is after it')
    assert.strictEqual(style(inspector.element).display, 'flex')
    assert.strictEqual(style(inspector.pane!).borderInlineStartWidth, '1px')
    assert.strictEqual(inspector.separator, null, 'no resize handle by default')
    assert
      .dom(inspector.trigger)
      .hasTagName('button')
      .hasAttribute('aria-expanded', 'true')
      .hasAttribute('aria-controls', inspector.pane!.id)
      .hasText('Toggle Inspector')
    await a11yAudit()
  })

  test('uncontrolled: the trigger closes and opens it, and focus leaves a closed pane', async function (assert) {
    const changes: boolean[] = []
    const changed = (open: boolean) => changes.push(open)
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <Inspector @cookieName={{false}} @onOpenChange={{changed}} as |inspector|>
            <inspector.Content>
              <inspector.Trigger @label="Details" />
              {{if inspector.open "is open" "is closed"}}
              <button type="button" data-test-toggle {{on "click" inspector.toggle}}>Toggle</button>
            </inspector.Content>
            <inspector.Pane @label="Details" class="mine">
              <button type="button" data-test-hide {{on "click" (fn inspector.setOpen false)}}>
                Hide
              </button>
            </inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const inspector = new TestInspector()
    assert.dom(inspector.pane).hasAttribute('aria-label', 'Details').hasClass('mine')
    assert.dom(inspector.trigger).hasText('Details')
    await inspector.hide()
    assert.false(inspector.isOpen)
    assert.strictEqual(inspector.pane, null)
    assert.dom(inspector.content).includesText('is closed')
    assert.ok(near(inspector.content.offsetWidth, 1000), 'the content takes the width')
    assert.dom(inspector.trigger).hasAttribute('aria-expanded', 'false').isFocused()
    await inspector.open()
    assert.true(inspector.isOpen)
    await inspector.pressToggle()
    assert.false(inspector.isOpen)
    await inspector.close()
    assert.deepEqual(changes, [false, true, false], 'close() does nothing to a closed pane')
    await a11yAudit()
  })

  test('@defaultOpen={{false}}, and a controlled @open', async function (assert) {
    class State {
      @tracked open = false
      asked: boolean[] = []
      ask = (open: boolean) => this.asked.push(open)
    }
    const state = new State()
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <Inspector @name="own" @defaultOpen={{false}} @cookieName={{false}} as |inspector|>
            <inspector.Content><inspector.Trigger /></inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
          <Inspector
            @name="held"
            @open={{state.open}}
            @onOpenChange={{state.ask}}
            @cookieName={{false}}
            as |inspector|
          >
            <inspector.Content><inspector.Trigger /></inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    assert.false(new InspectorHarness('own').isOpen)
    const held = new InspectorHarness('held')
    await held.toggle()
    assert.deepEqual(state.asked, [true])
    assert.false(held.isOpen, 'it does not change itself')
    state.open = true
    await settled()
    assert.true(held.isOpen)
  })

  test('the width: --inspector-width, @defaultWidth, @minWidth and @maxWidth', async function (assert) {
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <Inspector @name="variable" @cookieName={{false}} style="--inspector-width: 20rem" as |i|>
            <i.Content>Report</i.Content>
            <i.Pane>Options</i.Pane>
          </Inspector>
          <Inspector
            @name="wide"
            @defaultWidth={{600}}
            @maxWidth={{400}}
            @cookieName={{false}}
            as |i|
          >
            <i.Content>Report</i.Content>
            <i.Pane>Options</i.Pane>
          </Inspector>
          <Inspector
            @name="narrow"
            @defaultWidth={{100}}
            @minWidth={{200}}
            @cookieName={{false}}
            as |i|
          >
            <i.Content>Report</i.Content>
            <i.Pane>Options</i.Pane>
          </Inspector>
        </div>
      </template>,
    )
    assert.strictEqual(new InspectorHarness('variable').width, 320)
    assert.strictEqual(new InspectorHarness('wide').width, 400)
    assert.strictEqual(new InspectorHarness('narrow').width, 200)
  })

  test('@resizable adds a separator that the keyboard moves', async function (assert) {
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <Inspector
            @resizable={{true}}
            @minWidth={{200}}
            @maxWidth={{400}}
            @cookieName={{false}}
            as |inspector|
          >
            <inspector.Content>Report</inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const inspector = new InspectorHarness()
    assert
      .dom(inspector.separator)
      .hasAttribute('role', 'separator')
      .hasAttribute('aria-orientation', 'vertical')
      .hasAttribute('aria-label', 'Resize the inspector')
      .hasAttribute('aria-controls', inspector.pane!.id)
      .hasAttribute('aria-valuenow', '288')
      .hasAttribute('aria-valuemin', '200')
      .hasAttribute('aria-valuemax', '400')
      .hasAttribute('tabindex', '0')
    assert.strictEqual(style(inspector.separator!).cursor, 'col-resize')
    assert.ok(box(inspector.separator!).right <= box(inspector.pane!).left + 1, 'it is before it')

    await inspector.pressSeparator('ArrowLeft')
    assert.strictEqual(inspector.width, 304, 'the left arrow makes the pane wider')
    assert.dom(inspector.separator).hasAttribute('aria-valuenow', '304')
    await inspector.pressSeparator('ArrowRight')
    assert.strictEqual(inspector.width, 288)
    await inspector.pressSeparator('End')
    assert.strictEqual(inspector.width, 400, 'End goes to its maximum')
    await inspector.pressSeparator('Home')
    assert.strictEqual(inspector.width, 200, 'Home goes to its minimum')
    await a11yAudit()
  })

  test('compact: a narrow inspector shows the pane in a sheet, closed at the start', async function (assert) {
    await render(
      <template>
        <div style="width: 400px; height: 300px">
          <Inspector @cookieName={{false}} as |inspector|>
            <inspector.Content>
              <inspector.Trigger />
              {{if inspector.isCompact "narrow" "wide"}}
            </inspector.Content>
            <inspector.Pane @label="Format" as |pane|>
              <pane.Header><pane.Title>Text</pane.Title></pane.Header>
              <pane.Body>Options</pane.Body>
            </inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const inspector = new InspectorHarness()
    assert.true(inspector.isCompact, '400px is less than 768px')
    assert.dom(inspector.element).hasAttribute('data-compact').hasAttribute('data-state', 'closed')
    assert.false(inspector.isOpen)
    assert.strictEqual(inspector.pane, null)
    assert.dom(inspector.content).includesText('narrow')
    assert.ok(near(inspector.content.offsetWidth, 400))
    assert
      .dom(inspector.trigger)
      .hasAttribute('aria-expanded', 'false')
      .hasAttribute('aria-haspopup', 'dialog')

    await inspector.open()
    assert.true(inspector.isOpen)
    assert.true(inspector.sheet.isOpen)
    assert.strictEqual(inspector.sheet.side, 'bottom')
    assert.strictEqual(inspector.sheet.label, 'Format', 'the sheet has the name of the pane')
    assert.strictEqual(inspector.label, 'Format')
    assert.strictEqual(inspector.title, 'Text')
    assert.dom(inspector.pane).includesText('Options')
    await a11yAudit()
    await inspector.close()
    assert.false(inspector.isOpen)
    assert.dom(inspector.trigger).isFocused('focus returns to the trigger')
  })

  test('compact: @compactSide and @compactBreakpoint', async function (assert) {
    await render(
      <template>
        <div style="width: 400px; height: 300px">
          <Inspector @name="side" @compactSide="right" @cookieName={{false}} as |inspector|>
            <inspector.Content><inspector.Trigger /></inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
          <Inspector @name="small" @compactBreakpoint={{300}} @cookieName={{false}} as |inspector|>
            <inspector.Content>Report</inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const side = new InspectorHarness('side')
    await side.open()
    assert.strictEqual(side.sheet.side, 'right')
    await side.close()
    assert.false(new InspectorHarness('small').isCompact, '400px is not less than 300px')
  })

  test('@keyboardShortcut toggles it with Ctrl+Alt and the key', async function (assert) {
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <Inspector @name="keyed" @keyboardShortcut="i" @cookieName={{false}} as |inspector|>
            <inspector.Content>Report</inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
          <Inspector @name="plain" @cookieName={{false}} as |inspector|>
            <inspector.Content>Report</inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const keyed = new InspectorHarness('keyed')
    await triggerKeyEvent(document.body, 'keydown', 'I', { ctrlKey: true })
    assert.true(keyed.isOpen, 'not without Alt')
    await triggerKeyEvent(document.body, 'keydown', 'I', { ctrlKey: true, altKey: true })
    assert.false(keyed.isOpen)
    await triggerKeyEvent(document.body, 'keydown', 'I', { metaKey: true, altKey: true })
    assert.true(keyed.isOpen)
    assert.true(new InspectorHarness('plain').isOpen, 'no shortcut by default')
  })

  test('it keeps the open state and the width in a cookie', async function (assert) {
    clearCookie('inspector_state')
    clearCookie('format_pane')
    assert.deepEqual(inspectorStateFromCookie(), {})
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <Inspector @resizable={{true}} as |inspector|>
            <inspector.Content><inspector.Trigger /></inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const inspector = new InspectorHarness()
    assert.deepEqual(inspectorStateFromCookie(), {}, 'nothing is kept before a change')
    await inspector.pressSeparator('End')
    assert.deepEqual(inspectorStateFromCookie(), { open: true, width: 480 })
    await inspector.close()
    assert.deepEqual(inspectorStateFromCookie(), { open: false, width: 480 })

    const saved = inspectorStateFromCookie()
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <Inspector
            @defaultOpen={{saved.open}}
            @defaultWidth={{saved.width}}
            @cookieName="format_pane"
            as |inspector|
          >
            <inspector.Content><inspector.Trigger /></inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    assert.false(inspector.isOpen, 'a new inspector starts from what the cookie has')
    await inspector.open()
    assert.strictEqual(inspector.width, 480)
    assert.true(inspectorStateFromCookie('format_pane').open)
    assert.false(inspectorStateFromCookie().open, 'each name is its own cookie')

    document.cookie = 'format_pane=not%20json; path=/'
    assert.deepEqual(inspectorStateFromCookie('format_pane'), {}, 'a bad cookie reads as nothing')
    clearCookie('inspector_state')
    clearCookie('format_pane')
  })

  test('@material makes the pane a material', async function (assert) {
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <Inspector @cookieName={{false}} as |inspector|>
            <inspector.Content>Report</inspector.Content>
            <inspector.Pane @material={{true}}>Options</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    assert
      .dom(new InspectorHarness().pane)
      .hasClass('jn-material')
      .hasAttribute('data-material', 'sidebar')
  })

  test('right to left, the pane is on the left, and the arrows swap', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 1000px; height: 300px">
            <Inspector @resizable={{true}} @cookieName={{false}} as |inspector|>
              <inspector.Content><inspector.Trigger />المحتوى</inspector.Content>
              <inspector.Pane>خيارات</inspector.Pane>
            </Inspector>
          </div>
        </DirectionProvider>
      </template>,
    )
    const inspector = new InspectorHarness()
    assert.ok(box(inspector.pane!).right <= box(inspector.content).left + 1, 'it is on the left')
    await inspector.pressSeparator('ArrowRight')
    assert.strictEqual(inspector.width, 304, 'the right arrow makes the pane wider')
    await a11yAudit()
  })

  test('two breakpoints: a sheet from the bottom, a sheet from the side, and a pane', async function (assert) {
    const layouts: InspectorLayout[] = []
    const changed = (layout: InspectorLayout) => layouts.push(layout)
    await render(
      <template>
        <div data-test-box style="width: 400px; height: 300px">
          <Inspector
            @compactBreakpoint={{600}}
            @expandedBreakpoint={{1024}}
            @onLayoutChange={{changed}}
            @cookieName={{false}}
            as |inspector|
          >
            <inspector.Content>
              <inspector.Trigger @label="Plan" />
              <span>{{inspector.layout}}</span>
            </inspector.Content>
            <inspector.Pane @label="Plan">Links</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const inspector = new TestInspector()
    const content = inspector.content
    assert.strictEqual(inspector.layout, 'compact', '400px is less than 600px')
    assert
      .dom(inspector.element)
      .hasAttribute('data-layout', 'compact')
      .hasAttribute('data-compact')
    assert.true(inspector.isCompact)
    assert.true(inspector.isSheet)
    assert.dom(content).includesText('compact', 'the inspector yields its layout')
    await inspector.open()
    assert.strictEqual(inspector.sheet.side, 'bottom')
    await inspector.close()

    inspector.box.style.width = '800px'
    await nextFrame()
    assert.strictEqual(inspector.layout, 'medium', '800px is from 600px and less than 1024px')
    assert.dom(inspector.element).hasAttribute('data-layout', 'medium')
    assert.dom(inspector.element).doesNotHaveAttribute('data-compact')
    assert.false(inspector.isCompact)
    assert.true(inspector.isSheet, 'the pane is still a sheet')
    assert.false(inspector.isOpen, 'closed at the start, as a compact sheet')
    assert.strictEqual(inspector.pane, null)
    assert
      .dom(inspector.trigger)
      .hasAttribute('aria-expanded', 'false')
      .hasAttribute('aria-haspopup', 'dialog')
    await inspector.open()
    assert.strictEqual(inspector.sheet.side, 'right', 'it comes from the inline end')
    assert.strictEqual(inspector.label, 'Plan')
    assert.dom(inspector.pane).includesText('Links')
    await auditLightAndDark()
    await inspector.close()
    assert.dom(inspector.trigger).isFocused('focus returns to the trigger')

    inspector.box.style.width = '1200px'
    await nextFrame()
    assert.strictEqual(inspector.layout, 'expanded', '1200px is from 1024px')
    assert.false(inspector.isSheet)
    assert.true(inspector.isOpen, 'the pane beside the content is open at the start')
    assert.dom(inspector.pane).hasTagName('aside').hasAttribute('data-jn-inspector-pane', 'inline')
    assert
      .dom(inspector.trigger)
      .hasAttribute('aria-controls', inspector.pane!.id)
      .doesNotHaveAttribute('aria-haspopup')
    assert.strictEqual(inspector.content, content, 'the content stays in the page')
    assert.deepEqual(layouts, ['compact', 'medium', 'expanded'])
    await auditLightAndDark()
  })

  test('without @expandedBreakpoint, an inspector has no medium layout', async function (assert) {
    await render(
      <template>
        <div style="width: 700px; height: 300px">
          <Inspector @compactBreakpoint={{600}} @cookieName={{false}} as |inspector|>
            <inspector.Content><inspector.Trigger /></inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const inspector = new TestInspector()
    assert.strictEqual(inspector.layout, 'expanded', 'from 600px, as one breakpoint gives')
    assert.false(inspector.isSheet)
    assert.dom(inspector.pane).hasTagName('aside')
    await a11yAudit()
  })

  test('the app shows chips in place of a closed sheet, and a chip opens it', async function (assert) {
    await render(
      <template>
        <div style="width: 800px; height: 300px">
          <Inspector
            @compactBreakpoint={{600}}
            @expandedBreakpoint={{1024}}
            @cookieName={{false}}
            as |inspector|
          >
            <inspector.Content>
              {{#if (isSheetLayout inspector.layout)}}
                <button type="button" data-test-chip {{on "click" (fn inspector.setOpen true)}}>
                  #142
                </button>
              {{/if}}
            </inspector.Content>
            <inspector.Pane @label="Plan">Issue #142</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const inspector = new TestInspector()
    await click(inspector.content.querySelector('[data-test-chip]')!)
    assert.true(inspector.isOpen)
    assert.strictEqual(inspector.sheet.side, 'right')
    assert.dom(inspector.pane).includesText('Issue #142')
    await a11yAudit()
    await inspector.close()
    assert.dom('[data-test-chip]').isFocused('focus returns to the chip')
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('every built-in string goes through the translator', async function (assert) {
      await render(
        <template>
          <div style="width: 1000px; height: 300px">
            <Inspector @resizable={{true}} @cookieName={{false}} as |inspector|>
              <inspector.Content><inspector.Trigger />⟦content⟧</inspector.Content>
              <inspector.Pane>⟦pane⟧</inspector.Pane>
            </Inspector>
          </div>
          <div style="width: 400px; height: 300px">
            <Inspector @name="narrow" @cookieName={{false}} as |inspector|>
              <inspector.Content><inspector.Trigger />⟦content⟧</inspector.Content>
              <inspector.Pane>⟦pane⟧</inspector.Pane>
            </Inspector>
          </div>
        </template>,
      )
      await new InspectorHarness('narrow').open()
      assert.deepEqual(unlocalized(), [])
    })
  })
})
