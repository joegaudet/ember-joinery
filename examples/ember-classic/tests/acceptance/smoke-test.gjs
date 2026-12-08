import { module, test } from 'qunit'
import { click, visit } from '@ember/test-helpers'
import { setupApplicationTest } from 'ember-qunit'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import * as ember from '@ember-joinery/ember'
import * as testSupport from '@ember-joinery/test-support'
import {
  ButtonHarness,
  CameraControlsHarness,
  Harness,
  IconHarness,
  KeyComboHarness,
  isInTopLayer,
  placementOf,
  pressEscape,
} from '@ember-joinery/test-support'
import { CarouselHarness } from '@ember-joinery/carousel/test-support'
import { SceneHarness } from '@ember-joinery/scene/test-support'
import { DataTableHarness } from '@ember-joinery/data-table/test-support'
import { CodeBlockHarness, setupClipboard } from '@ember-joinery/code-block/test-support'
import { FileUploadHarness } from '@ember-joinery/file-upload/test-support'
import { RichTextEditorHarness } from '@ember-joinery/tiptap/test-support'
import { DatePickerHarness } from '@ember-joinery/power-calendar/test-support'
import { MaskedInputHarness, PhoneInputHarness } from '@ember-joinery/maskito/test-support'

/** The app's disclosure, built on the primitives. */
class DisclosureHarness extends Harness {
  static component = 'disclosure'

  get trigger() {
    return this.part('trigger')
  }

  get content() {
    return this.queryPart('content')
  }

  async toggle() {
    await click(this.trigger)
  }
}

/** The app's popover, on the layering primitives. */
class TipHarness extends Harness {
  static component = 'tip'

  get trigger() {
    return this.part('trigger')
  }

  get content() {
    return this.queryPart('content')
  }

  async open() {
    await click(this.trigger)
  }
}

/** Every cascade layer the page's style sheets declare, in order. */
function declaredLayers() {
  const layers = []
  const walk = rules => {
    for (const rule of rules) {
      if (rule instanceof CSSLayerStatementRule) layers.push(...rule.nameList)
      else if (rule instanceof CSSLayerBlockRule) {
        layers.push(rule.name)
        walk(rule.cssRules)
      }
    }
  }
  for (const sheet of document.styleSheets) {
    // Cross-origin sheets (a font service, say) can't be read; Joinery's never are.
    let rules
    try {
      rules = sheet.cssRules
    } catch {
      continue
    }
    walk(rules)
  }
  return layers
}

module('Acceptance | smoke', function (hooks) {
  setupApplicationTest(hooks)

  test('the v2 addons work in a classic ember-cli build', async function (assert) {
    await visit('/')

    assert.dom('h1').hasText('Joinery in a classic app')
    assert.strictEqual(typeof ember, 'object', '@ember-joinery/ember imports')
    assert.strictEqual(typeof testSupport, 'object', '@ember-joinery/test-support imports')
    assert.true(declaredLayers().includes('joinery'), 'joinery.css is bundled and loaded')

    await a11yAudit()
  })

  test('the primitives work in a classic ember-cli build', async function (assert) {
    await visit('/')
    assert.deepEqual(new KeyComboHarness('search').keys, ['Ctrl', 'K'])

    const disclosure = new DisclosureHarness()
    assert.dom(disclosure.trigger).hasTagName('button').hasAria('expanded', 'false')
    assert.strictEqual(disclosure.content, null)

    await disclosure.toggle()
    assert.dom(disclosure.trigger).hasAria('expanded', 'true')
    assert.dom(disclosure.content).hasText('The primitives work here too.')
    assert.dom(disclosure.trigger).hasAria('controls', disclosure.content.id)

    await disclosure.toggle()
    assert.strictEqual(disclosure.content, null, 'Presence let it go')
    await a11yAudit()
  })

  test('the layering primitives work in a classic ember-cli build', async function (assert) {
    await visit('/')
    const tip = new TipHarness()
    await tip.open()
    assert.true(isInTopLayer(tip.content), 'in the top layer')
    assert.strictEqual(placementOf(tip.content).side, 'bottom', 'anchored below its button')

    await pressEscape()
    assert.strictEqual(tip.content, null, 'Escape closed it')
    await a11yAudit()
  })

  test('a Joinery Button renders and works in a classic build, styled by joinery.css', async function (assert) {
    await visit('/')
    const save = new ButtonHarness('save')
    assert.dom(save.element).hasTagName('button').hasClass('jn-button')
    assert.strictEqual(save.variant, 'outline')
    assert.strictEqual(getComputedStyle(save.element).height, '32px', "Nova's h-8")
    assert.strictEqual(
      getComputedStyle(save.element).borderTopLeftRadius,
      '10px',
      "tokens.css's --radius",
    )
    let clicked = false
    save.element.addEventListener('click', () => (clicked = true), { once: true })
    await save.click()
    assert.true(clicked)

    const up = new ButtonHarness('up')
    assert.strictEqual(up.label, 'Back to top')
    assert.true(up.find(IconHarness).isDecorative, 'its lucide icon')
    assert.strictEqual(up.find(IconHarness).element.namespaceURI, 'http://www.w3.org/2000/svg')
    await a11yAudit()
  })

  module('an add-on', function (hooks) {
    const clipboard = setupClipboard(hooks)

    test('a Code Block from @ember-joinery/code-block, with Shiki loaded on demand', async function (assert) {
      await visit('/')
      const block = new CodeBlockHarness('install')
      assert.strictEqual(block.code, 'pnpm add @ember-joinery/code-block')
      assert.true(block.isHighlighted, 'ember-auto-import split out Shiki and the bash grammar')
      assert.strictEqual(getComputedStyle(block.element).borderTopLeftRadius, '10px')
      await block.copy()
      assert.strictEqual(clipboard.text, 'pnpm add @ember-joinery/code-block')
      await a11yAudit()
    })
  })

  test('a Joinery Carousel, on Embla, moves between its slides here', async function (assert) {
    await visit('/')
    const carousel = new CarouselHarness('slides')
    assert.strictEqual(
      getComputedStyle(carousel.content).overflow,
      'hidden',
      'joinery.css styles it',
    )
    assert.deepEqual(carousel.slideTexts, ['One', 'Two', 'Three'])
    assert.deepEqual(carousel.slidesInView, [0])
    await carousel.scrollNext()
    assert.deepEqual(carousel.slidesInView, [1], 'Embla moved it')
    await carousel.press('ArrowRight')
    assert.deepEqual(carousel.slidesInView, [2])
    assert.false(carousel.canScrollNext)
    await a11yAudit()
  })

  test('a Joinery Scene, on Three.js, follows its CameraControls here', async function (assert) {
    await visit('/')
    const camera = new CameraControlsHarness('model')
    const scene = new SceneHarness('model')
    assert.true(scene.isAvailable || scene.hasFallback, 'it draws, or it says it cannot')
    await camera.press('ArrowRight')
    assert.strictEqual(camera.state.azimuth, 45)
    await camera.choosePreset('top')
    assert.strictEqual(camera.state.elevation, 90)
    await a11yAudit()
  })

  test('a Joinery FileUpload, on ember-file-upload, takes and lists files here', async function (assert) {
    await visit('/')
    const attachments = new FileUploadHarness('attachments')
    assert.strictEqual(
      getComputedStyle(attachments.dropzone).borderTopStyle,
      'dashed',
      'joinery.css styles it',
    )
    await attachments.select(new File(['%PDF'], 'cv.pdf', { type: 'application/pdf' }))
    await attachments.drop(new File(['…'], 'notes.txt', { type: 'text/plain' }))
    assert.deepEqual(
      attachments.files,
      ['cv.pdf', 'notes.txt'],
      "ember-file-upload's queue took them",
    )
    await attachments.remove('cv.pdf')
    assert.deepEqual(attachments.files, ['notes.txt'])
    await a11yAudit()
  })

  test('a Joinery data table, on TanStack Table, sorts its rows here', async function (assert) {
    await visit('/')
    const fruit = new DataTableHarness('fruit')
    assert.deepEqual(fruit.column('name'), ['Cherry', 'Apple', 'Banana'])
    assert.true(fruit.table.element.classList.contains('jn-table'), "it is Joinery's Table")
    await fruit.sort('name')
    assert.strictEqual(fruit.sortOf('name'), 'ascending', 'aria-sort says so')
    assert.deepEqual(fruit.column('name'), ['Apple', 'Banana', 'Cherry'], 'table-core sorted it')
    await fruit.sort('name')
    assert.deepEqual(fruit.column('name'), ['Cherry', 'Banana', 'Apple'])
    await a11yAudit()
  })

  test('a Joinery RichTextEditor, on Tiptap, formats its document here', async function (assert) {
    await visit('/')
    const notes = new RichTextEditorHarness('notes')
    assert.strictEqual(
      getComputedStyle(notes.toolbar).borderBottomWidth,
      '1px',
      'joinery.css styles it',
    )
    assert.strictEqual(notes.html, '<p>Shipping today</p>', "Tiptap's StarterKit read it")
    await notes.selectAll()
    await notes.press('bold')
    assert.true(notes.isActive('bold'))
    assert.strictEqual(notes.html, '<p><strong>Shipping today</strong></p>')
    await notes.setBlockType('Heading 2')
    assert.strictEqual(notes.blockType, 'Heading 2', 'its text style menu works')
    await a11yAudit()
  })

  test('a Joinery DatePicker, on ember-power-calendar, opens and chooses a day here', async function (assert) {
    await visit('/')
    const due = new DatePickerHarness('due')
    assert.strictEqual(due.text, 'March 4, 2026')
    assert.strictEqual(
      getComputedStyle(due.trigger).borderTopStyle,
      'solid',
      'joinery.css styles it',
    )
    await due.open()
    assert.strictEqual(due.calendar.month, 'March 2026', "ember-power-calendar's calendar")
    assert.strictEqual(due.calendar.focusedDay, '2026-03-04')
    await due.calendar.pressKey('ArrowRight')
    assert.strictEqual(due.calendar.focusedDay, '2026-03-05')
    await due.select('2026-04-10')
    assert.strictEqual(due.text, 'April 10, 2026')
    assert.false(due.isOpen)
    await a11yAudit()
  })

  test('a Joinery MaskedInput and PhoneInput, on Maskito, mask what is typed here', async function (assert) {
    await visit('/')
    const date = new MaskedInputHarness('date')
    assert.strictEqual(getComputedStyle(date.control).height, '32px', 'joinery.css styles it')
    await date.typeText('31122024')
    assert.strictEqual(date.value, '31/12/2024', "@maskito/kit's date mask shaped it")

    const phone = new PhoneInputHarness('phone')
    assert.strictEqual(phone.country, 'GB')
    await phone.typeText('7400123456')
    assert.strictEqual(phone.value, '+44 7400 123456', "@maskito/phone's mask shaped it")
    await phone.selectCountry('FR')
    assert.strictEqual(phone.country, 'FR', 'and its country picker, a Select, chose another')
    await a11yAudit()
  })
})
