import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { getRootElement, render } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Form } from '@ember-formwright/ember'
import { setupJoineryForms } from '@ember-joinery/formwright'
import { messages } from '@ember-joinery/formwright/messages'
import {
  ComboboxHarness,
  Harness,
  pseudoTranslator,
  setupTranslator,
  the,
} from '@ember-joinery/test-support'

// What a test passes in itself is written pseudo-localized, so only Joinery's own strings can
// show up unwrapped.
/** All that the test renders, and the form's controls in it. */
class PageHarness extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The date picker's trigger. */
  get pickerTrigger(): HTMLElement | null {
    return this.element.querySelector('[data-slot="popover-trigger"], button[aria-haspopup]')
  }

  /** The first text input. */
  get input(): HTMLInputElement | null {
    return this.element.querySelector('input[data-slot="input"]')
  }

  /** The value of the first text input. */
  get inputValue(): string | undefined {
    return this.input?.value
  }

  /** The calendar's month grid, wherever its popover is. */
  get grid(): HTMLElement | null {
    return document.querySelector('[role="grid"]')
  }
}

const page = () => new PageHarness()
const OPTIONS = [{ value: 'a', label: '⟦a⟧' }]

class Model {
  @tracked framework: string | null = null
  @tracked dob: Date | null = null
  @tracked price: number[] = [20, 80]
  @tracked stars: number | null = null
  @tracked budget: number | null = 1200
}

module('Integration | i18n | formwright', function (hooks) {
  setupRenderingTest(hooks)

  hooks.before(function () {
    setupJoineryForms()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('every built-in string goes through the translator', async function () {
      const model = new Model()
      await render(
        <template>
          <Form @model={{model}} as |f|>
            <f.Field
              @for="framework"
              @control="combobox"
              @label="⟦framework⟧"
              @options={{OPTIONS}}
              @storeKey={{true}}
            />
            <f.Field @for="dob" @control="date-picker" @label="⟦dob⟧" />
            <f.Field @for="price" @control="range" @label="⟦price⟧" @min={{0}} @max={{100}} />
            <f.Field @for="stars" @control="rating" @label="⟦stars⟧" />
          </Form>
        </template>,
      )
      await the(unlocalized()).should.eql([])
      await new ComboboxHarness().type('⟦zzz⟧')
      // nothing found
      await page().textOf().should.include(pseudoTranslator.t(messages.comboboxEmpty))
      // with nothing found
      await the(unlocalized()).should.eql([])
      await a11yAudit()
    })

    test('an explicit argument beats the translator', async function () {
      const model = new Model()
      await render(
        <template>
          <Form @model={{model}} as |f|>
            <f.Field @for="dob" @control="date-picker" @label="⟦dob⟧" @placeholder="When" />
          </Form>
        </template>,
      )
      await page().textOf('pickerTrigger').should.include('When')
      await a11yAudit()
    })
  })

  module('with a translator in German', function (hooks) {
    setupTranslator(hooks, { locale: 'de', t: pseudoTranslator.t })

    test('the date picker and the currency take its locale', async function () {
      const model = new Model()
      model.dob = new Date(2026, 2, 12)
      await render(
        <template>
          <Form @model={{model}} as |f|>
            <f.Field @for="dob" @control="date-picker" @label="⟦dob⟧" />
            <f.Field @for="budget" @control="currency" @label="⟦budget⟧" @currency="EUR" />
          </Form>
        </template>,
      )
      await page().textOf().should.include('12. März 2026')
      await page()
        .read('inputValue')
        .should.match(/^1\.200,00\s€$/)
      await page().locate('pickerTrigger').click()
      await page().attributeOf('grid', 'aria-label').should.equal('März 2026')
      await a11yAudit()
    })
  })

  test('with no translator, English', async function () {
    const model = new Model()
    await render(
      <template>
        <Form @model={{model}} as |f|>
          <f.Field @for="dob" @control="date-picker" @label="Date of birth" />
        </Form>
      </template>,
    )
    await page().textOf().should.include('Pick a date')
    await a11yAudit()
  })
})
