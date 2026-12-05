import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Form } from '@ember-formwright/ember'
import { FormHarness, field } from '@ember-formwright/test-support'
import { Badge } from '@ember-joinery/ember'
import { setupJoineryForms } from '@ember-joinery/formwright'
import {
  CheckboxGroupFieldHarness,
  ComboboxFieldHarness,
  NativeSelectFieldHarness,
  RadioGroupFieldHarness,
} from '@ember-joinery/formwright/test-support'

const plans = [
  { id: 'starter', title: 'Starter', description: 'For everyday use.' },
  { id: 'pro', title: 'Pro', description: 'For advanced use.', popular: true },
]

const tasks = [
  { id: 'push', label: 'Push notifications', description: 'On your phone.' },
  { id: 'email', label: 'Email notifications', description: 'In your inbox.' },
]

const languages = [
  { value: 'en', label: 'English' },
  { value: 'fr', label: 'French' },
  { value: 'de', label: 'German' },
]

class Model {
  @tracked plan: string | null = null
  @tracked given: string | null = null
  @tracked tasks: string[] = []
  @tracked language: string | null = null
  @tracked given_language: string | null = null
}

class OptionsForm extends FormHarness {
  static override formName = 'options'
  @field(RadioGroupFieldHarness) declare plan: RadioGroupFieldHarness
  @field(RadioGroupFieldHarness) declare given: RadioGroupFieldHarness
  @field(CheckboxGroupFieldHarness) declare tasks: CheckboxGroupFieldHarness
  @field(ComboboxFieldHarness) declare language: ComboboxFieldHarness
  @field(NativeSelectFieldHarness) declare given_language: NativeSelectFieldHarness
}

/** The DOM of a field's control, without the ids and names that differ from field to field. */
function markup(harness: { element: Element }, selector: string): string {
  return harness.element
    .querySelector(selector)!
    .outerHTML.replace(
      /\s(id|for|name|aria-labelledby|aria-describedby|data-test-fw-control|data-test-jn-owner)="[^"]*"/g,
      '',
    )
    .replace(/<!---->/g, '')
    .replace(/\s+/g, ' ')
    .replace(/> </g, '><')
}

module('Integration | formwright | option blocks', function (hooks) {
  setupRenderingTest(hooks)

  hooks.before(function () {
    setupJoineryForms()
  })

  test('a radio group writes each card from its block: a title, a description and a badge', async function (assert) {
    const model = new Model()
    await render(
      <template>
        <Form @model={{model}} @name="options" as |f|>
          <f.Field
            @for="plan"
            @control="radio"
            @label="Plan"
            @options={{plans}}
            @storeKey={{true}}
            as |field|
          >
            <field.Control @variant="card" as |option plan|>
              <option.Title>{{plan.title}}</option.Title>
              <option.Description>{{plan.description}}</option.Description>
              {{#if plan.popular}}
                <Badge @variant="secondary">Popular</Badge>
              {{/if}}
            </field.Control>
          </f.Field>
        </Form>
      </template>,
    )
    const form = new OptionsForm()
    assert.deepEqual(form.plan.options, ['starter', 'pro'])
    assert.strictEqual(form.plan.optionLabel('pro'), 'Pro', 'the title names the radio')
    assert.strictEqual(form.plan.optionDescription('pro'), 'For advanced use.')
    assert.dom('[data-slot="badge"]').hasText('Popular')

    await form.plan.select('pro')
    assert.strictEqual(model.plan, 'pro', 'the field stores the second option')
    assert.strictEqual(form.plan.value, 'pro')
    await form.plan.radioGroup.press('ArrowUp')
    assert.strictEqual(model.plan, 'starter', 'the arrow keys choose, as in a radio group')
    await form.plan.radioGroup.press('ArrowDown')
    assert.strictEqual(model.plan, 'pro')
    // A chosen card's description is upstream's muted text on the card's tint (see the radio
    // card test in controls-test): every rule but colour contrast.
    await a11yAudit({ rules: { 'color-contrast': { enabled: false } } })
  })

  test('a block that writes what the accessors show renders the same radio group', async function (assert) {
    const model = new Model()
    await render(
      <template>
        <Form @model={{model}} @name="options" as |f|>
          <f.Field
            @for="plan"
            @control="radio"
            @label="Plan"
            @options={{plans}}
            @storeKey={{true}}
            as |field|
          >
            <field.Control @variant="card" as |option plan|>
              <option.Title>{{plan.title}}</option.Title>
              <option.Description>{{plan.description}}</option.Description>
            </field.Control>
          </f.Field>
          <f.Field
            @for="given"
            @control="radio"
            @label="Plan"
            @options={{plans}}
            @optionLabel="title"
            @storeKey={{true}}
            as |field|
          >
            <field.Control @variant="card" />
          </f.Field>
        </Form>
      </template>,
    )
    const form = new OptionsForm()
    assert.strictEqual(
      markup(form.plan, '[role="radiogroup"]'),
      markup(form.given, '[role="radiogroup"]'),
    )
    assert.strictEqual(form.given.optionLabel('pro'), 'Pro', 'the harness reads both forms')
    assert.strictEqual(form.given.optionDescription('pro'), 'For advanced use.')
    await a11yAudit({ rules: { 'color-contrast': { enabled: false } } })
  })

  test('a radio list writes each label from its block', async function (assert) {
    const model = new Model()
    await render(
      <template>
        <Form @model={{model}} @name="options" as |f|>
          <f.Field
            @for="plan"
            @control="radio"
            @label="Plan"
            @options={{plans}}
            @storeKey={{true}}
            as |field|
          >
            <field.Control as |option plan|>
              <option.Title>{{plan.title}}</option.Title>
            </field.Control>
          </f.Field>
        </Form>
      </template>,
    )
    const form = new OptionsForm()
    assert.strictEqual(form.plan.optionLabel('starter'), 'Starter')
    assert.strictEqual(form.plan.optionDescription('starter'), null)
    const label = form.plan.element.querySelector<HTMLElement>('[role="radiogroup"] label')!
    assert.strictEqual(getComputedStyle(label).fontWeight, '400', 'a label alone is font-normal')
    await form.plan.select('starter')
    assert.strictEqual(model.plan, 'starter')
    await a11yAudit()
  })

  test('a checkbox group writes each choice from its block', async function (assert) {
    const model = new Model()
    await render(
      <template>
        <Form @model={{model}} @name="options" as |f|>
          <f.Field
            @for="tasks"
            @control="checkbox-group"
            @label="Tasks"
            @options={{tasks}}
            @storeKey={{true}}
            as |field|
          >
            <field.Control as |option task|>
              <option.Title>{{task.label}}</option.Title>
              <option.Description>{{task.description}}</option.Description>
            </field.Control>
          </f.Field>
        </Form>
      </template>,
    )
    const form = new OptionsForm()
    assert.deepEqual(form.tasks.options, ['push', 'email'])
    assert.strictEqual(form.tasks.optionLabel('email'), 'Email notifications')
    assert.strictEqual(form.tasks.optionDescription('email'), 'In your inbox.')
    const label = form.tasks.element.querySelector<HTMLElement>(
      '[data-slot="checkbox-group"] label',
    )!
    assert.strictEqual(
      getComputedStyle(label).fontWeight,
      '500',
      'a label with a description is font-medium, as upstream writes it',
    )
    await form.tasks.toggle('email')
    assert.deepEqual(model.tasks, ['email'])
    assert.deepEqual(form.tasks.value, ['email'])
    await a11yAudit()
  })

  test('a combobox writes each item from its block; the label still filters and names it', async function (assert) {
    const model = new Model()
    await render(
      <template>
        <Form @model={{model}} @name="options" as |f|>
          <f.Field
            @for="language"
            @control="combobox"
            @label="Language"
            @options={{languages}}
            @storeKey={{true}}
            as |field|
          >
            <field.Control as |language|>
              {{language.label}}
              <span class="text-muted-foreground ms-auto">{{language.value}}</span>
            </field.Control>
          </f.Field>
        </Form>
      </template>,
    )
    const form = new OptionsForm()
    await form.language.typeIn('fr')
    assert.deepEqual(form.language.items, ['French'], 'the label still filters the list')
    assert.deepEqual(form.language.itemTexts, ['French fr'], 'the block writes each item')
    await form.language.select('French')
    assert.strictEqual(model.language, 'fr')
    assert.strictEqual(form.language.value, 'French', 'the input shows the label')
    await a11yAudit()
  })

  test('a native select writes the text of each option from its block', async function (assert) {
    const model = new Model()
    await render(
      <template>
        <Form @model={{model}} @name="options" as |f|>
          <f.Field
            @for="given_language"
            @control="native-select"
            @label="Language"
            @placeholder="Choose one"
            @options={{languages}}
            @storeKey={{true}}
            as |field|
          >
            <field.Control as |language|>{{language.label}} ({{language.value}})</field.Control>
          </f.Field>
        </Form>
      </template>,
    )
    const form = new OptionsForm()
    assert.deepEqual(form.given_language.options, ['en', 'fr', 'de'])
    assert.strictEqual(form.given_language.optionText('de'), 'German (de)')
    await form.given_language.select('de')
    assert.strictEqual(form.given_language.value, 'de')
    assert.strictEqual(form.given_language.text, 'German (de)', 'the chosen option, as it shows')
    await a11yAudit()
  })
})
