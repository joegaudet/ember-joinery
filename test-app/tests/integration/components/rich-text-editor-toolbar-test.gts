import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { click, focus, render, rerender } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { array } from '@ember/helper'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import type { Editor } from '@tiptap/core'
import { tab } from '@ember-joinery/test-support'
import { RichTextEditor } from '@ember-joinery/tiptap'
import { RichTextEditorHarness } from '@ember-joinery/tiptap/test-support'

const MOD = /Mac|iP(hone|[oa]d)/.test(navigator.platform) ? 'Meta' : 'Control'

/** The toolbar's DOM, without the ids that each render gives out. */
function markup(harness: RichTextEditorHarness): string {
  return harness
    .toolbar!.outerHTML.replace(
      /\s(id|aria-controls|aria-describedby|aria-labelledby|tabindex)="[^"]*"/g,
      '',
    )
    .replace(/<!---->/g, '')
    .replace(/\s+/g, ' ')
    .replace(/> </g, '><')
}

module('Integration | components | rich-text-editor | toolbar parts', function (hooks) {
  setupRenderingTest(hooks)

  test('e.Toolbar takes its tools as parts, in template order, with app buttons between them', async function (assert) {
    const inserted: string[] = []
    const mention = (editor: Editor) => () => {
      inserted.push('mention')
      editor.chain().insertContent('@ada').run()
    }
    await render(
      <template>
        <button type="button">Before</button>
        <RichTextEditor @name="body" @label="Body" @defaultValue="<p>Hello</p>" as |e|>
          <e.Toolbar as |tb|>
            <tb.Group><tb.Bold /><tb.Italic /></tb.Group>
            <tb.Separator />
            <button type="button" aria-label="Mention" {{on "click" (mention e.editor)}}>@</button>
            <button type="button">Link</button>
          </e.Toolbar>
        </RichTextEditor>
      </template>,
    )
    const body = new RichTextEditorHarness('body')
    assert
      .dom(body.toolbar)
      .hasAttribute('role', 'toolbar')
      .hasAttribute('aria-label', 'Formatting')
    assert.deepEqual(body.tools, ['bold', 'italic', 'Mention', 'Link'], 'the template order')
    assert.strictEqual(body.separators, 1)
    assert.strictEqual(body.toolLabel('bold'), 'Bold')
    assert.strictEqual(body.toolShortcut('italic'), `${MOD}+I`)
    assert.dom(body.tool('Mention')).hasAttribute('tabindex', '-1', 'one tab stop for the toolbar')

    await click('button')
    await tab()
    assert.strictEqual(body.focusedTool, 'bold', 'Tab enters on the first control')
    await body.pressKey('ArrowRight')
    assert.strictEqual(body.focusedTool, 'italic')
    await body.pressKey('ArrowRight')
    assert.strictEqual(body.focusedTool, 'Mention', 'the arrows reach an app button')
    assert.strictEqual(body.tabStop, 'Mention', 'and the tab stop follows focus to it')
    await body.pressKey('ArrowRight')
    assert.strictEqual(body.focusedTool, 'Link')
    await body.pressKey('ArrowRight')
    assert.strictEqual(body.focusedTool, 'bold', 'and wrap round')
    await body.pressKey('End')
    assert.strictEqual(body.focusedTool, 'Link')
    await body.pressKey('Home')
    assert.strictEqual(body.focusedTool, 'bold')

    await body.focusTool('Mention')
    await tab()
    assert.true(body.isFocused, 'Tab leaves the toolbar for the document')
    await tab({ shift: true })
    assert.strictEqual(body.focusedTool, 'Mention', 'and Shift+Tab comes back to the app button')

    await body.selectAll()
    await body.press('bold')
    assert.true(body.isActive('bold'))
    assert.strictEqual(body.html, '<p><strong>Hello</strong></p>')
    await body.press('Mention')
    assert.deepEqual(inserted, ['mention'], 'an app button does its own work')
    await a11yAudit()
  })

  test('the default toolbar renders the same parts as the block', async function (assert) {
    const tools = ['block-type', 'bold', 'italic', 'undo', 'redo'] as const
    await render(
      <template>
        <RichTextEditor @name="given" @label="Given" @toolbar={{tools}} />
        <RichTextEditor @name="declared" @label="Declared" as |e|>
          <e.Toolbar as |tb|>
            <tb.BlockType />
            <tb.Separator />
            <tb.Group><tb.Bold /><tb.Italic /></tb.Group>
            <tb.Separator />
            <tb.Group><tb.Undo /><tb.Redo /></tb.Group>
          </e.Toolbar>
        </RichTextEditor>
      </template>,
    )
    const given = new RichTextEditorHarness('given')
    const declared = new RichTextEditorHarness('declared')
    assert.deepEqual(declared.tools, ['block-type', 'bold', 'italic', 'undo', 'redo'])
    assert.strictEqual(markup(declared), markup(given))
    await a11yAudit()
  })

  test('every tool has a part', async function (assert) {
    await render(
      <template>
        <RichTextEditor @name="body" @label="Body" @defaultValue="<p>Hello</p>" as |e|>
          <e.Toolbar as |tb|>
            <tb.BlockType />
            <tb.Bold />
            <tb.Italic />
            <tb.Underline />
            <tb.Strike />
            <tb.Code />
            <tb.BulletList />
            <tb.OrderedList />
            <tb.Blockquote />
            <tb.CodeBlock />
            <tb.Undo />
            <tb.Redo />
          </e.Toolbar>
        </RichTextEditor>
      </template>,
    )
    const body = new RichTextEditorHarness('body')
    assert.deepEqual(body.tools, [
      'block-type',
      'bold',
      'italic',
      'underline',
      'strike',
      'code',
      'bullet-list',
      'ordered-list',
      'blockquote',
      'code-block',
      'undo',
      'redo',
    ])
    await body.moveCursor('end')
    await body.press('bullet-list')
    assert.true(body.isActive('bullet-list'))
    assert.false(body.isToolDisabled('undo'), 'undo has work now')
    await a11yAudit()
  })

  test('<e.Toolbar /> without a block shows the tools of @toolbar', async function (assert) {
    await render(
      <template>
        <RichTextEditor @name="body" @label="Body" @toolbar={{array "bold" "undo"}} as |e|>
          <e.Toolbar />
        </RichTextEditor>
      </template>,
    )
    const body = new RichTextEditorHarness('body')
    assert.deepEqual(body.tools, ['bold', 'undo'])
    assert.strictEqual(body.separators, 1)
    await a11yAudit()
  })

  test('an app button that the block adds later joins the arrow keys', async function (assert) {
    class State {
      @tracked extra = false
    }
    const state = new State()
    await render(
      <template>
        <RichTextEditor @name="body" @label="Body" as |e|>
          <e.Toolbar as |tb|>
            <tb.Bold />
            {{#if state.extra}}
              <button type="button">Extra</button>
            {{/if}}
            <tb.Italic />
          </e.Toolbar>
        </RichTextEditor>
      </template>,
    )
    const body = new RichTextEditorHarness('body')
    state.extra = true
    await rerender()
    assert.deepEqual(body.tools, ['bold', 'Extra', 'italic'])
    await focus(body.tool('bold'))
    await body.pressKey('ArrowRight')
    assert.strictEqual(body.focusedTool, 'Extra')
    await body.pressKey('ArrowRight')
    assert.strictEqual(body.focusedTool, 'italic')
    await a11yAudit()
  })

  test('the parts follow the editor: disabled, and no toolbar when read-only', async function (assert) {
    class State {
      @tracked disabled = true
      @tracked readonly = false
    }
    const state = new State()
    await render(
      <template>
        <RichTextEditor
          @name="body"
          @label="Body"
          @disabled={{state.disabled}}
          @readonly={{state.readonly}}
          as |e|
        >
          <e.Toolbar as |tb|>
            <tb.Group><tb.Bold /><tb.Undo /></tb.Group>
          </e.Toolbar>
        </RichTextEditor>
      </template>,
    )
    const body = new RichTextEditorHarness('body')
    assert.true(body.isToolDisabled('bold'))
    assert.dom(body.tool('bold')).isDisabled()
    assert.dom(body.toolbar).hasAttribute('tabindex', '-1', 'Tab skips the toolbar')

    state.disabled = false
    state.readonly = true
    await rerender()
    assert.strictEqual(body.toolbar, null, 'a read-only editor shows no toolbar')
    await a11yAudit()
  })
})
