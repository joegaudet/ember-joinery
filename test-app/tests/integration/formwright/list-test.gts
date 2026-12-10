import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Form, type ErrorMap } from '@ember-formwright/ember'
import { FormHarness, field, list, type ListHarness } from '@ember-formwright/test-support'
import { asButton } from '@ember-joinery/ember'
import { setupJoineryForms } from '@ember-joinery/formwright'
import { InputFieldHarness } from '@ember-joinery/formwright/test-support'

class Line {
  @tracked sku = ''
  @tracked quantity: number | null = 1
}

const line = (sku: string, quantity: number) => Object.assign(new Line(), { sku, quantity })

class Order {
  @tracked lines: Line[] = [line('OAK', 2), line('ASH', 1)]
}

const newLine = () => new Line()

const rules = (order: Order): ErrorMap<Order> => {
  const errors: Record<string, string[]> = {}
  order.lines.forEach((item, i) => {
    if (!item.sku) errors[`lines.${i}.sku`] = ['Enter a SKU.']
  })
  return errors as ErrorMap<Order>
}

class LineForm extends FormHarness {
  @field(InputFieldHarness) declare sku: InputFieldHarness
  @field(InputFieldHarness) declare quantity: InputFieldHarness
}

class OrderForm extends FormHarness {
  static override formName = 'order'
  @list(LineForm) declare lines: ListHarness<LineForm>
}

const box = (element: Element) => element.getBoundingClientRect()
const middle = (element: Element) => box(element).top + box(element).height / 2

/** The buttons of the item at `index`, in order. */
const buttons = (form: OrderForm, index: number) => [
  ...form.lines.item(index).element.querySelectorAll<HTMLElement>(':scope > .fw-list-button'),
]

module('Integration | formwright | list', function (hooks) {
  setupRenderingTest(hooks)

  hooks.before(function () {
    setupJoineryForms()
  })

  test("each item is a row of Fields, its buttons in line with the controls", async function (assert) {
    const model = new Order()
    await render(
      <template>
        <div style="width: 40rem">
          <Form @model={{model}} @name="order" @validator={{rules}} as |f|>
            <f.List @for="lines" @add={{newLine}} @legend="Line items" as |l|>
              <l.Item as |item|>
                <item.Field @for="sku" @label="SKU" />
                <item.Field @for="quantity" @control="number" @label="Quantity" />
                <item.MoveUp {{asButton variant="ghost" size="icon"}} />
                <item.MoveDown {{asButton variant="ghost" size="icon"}} />
                <item.Remove {{asButton variant="ghost" size="icon"}} />
              </l.Item>
              <l.Add {{asButton variant="outline" size="sm"}}>Add line item</l.Add>
            </f.List>
            <f.Submit {{asButton}}>Save</f.Submit>
          </Form>
        </div>
      </template>,
    )
    const form = new OrderForm()
    const fieldset = form.lines.element as HTMLElement
    const first = form.lines.item(0)

    for (const element of [fieldset, first.element]) {
      const style = getComputedStyle(element)
      assert.strictEqual(style.borderTopWidth, '0px', `${element.className}: no border`)
      assert.strictEqual(style.paddingTop, '0px', `${element.className}: no padding`)
      assert.strictEqual(style.minWidth, '0px', `${element.className}: can shrink`)
    }

    const aligned = (index: number, message: string) => {
      const control = form.lines.item(index).sku.control
      const row = buttons(form, index)
      assert.strictEqual(row.length, 3)
      for (const button of row) {
        assert.true(
          Math.abs(middle(button) - middle(control)) <= 1,
          `${message}: ${button.getAttribute('aria-label')} is in line with the control`,
        )
      }
      const last = box(row.at(-1)!)
      assert.true(last.right <= box(form.lines.item(index).element).right + 1, `${message}: no overflow`)
      assert.true(
        box(form.lines.item(index).quantity.control).right <= box(row[0]!).left,
        `${message}: the buttons come after the fields, on the same line`,
      )
      assert.true(
        box(control).width > box(row[0]!).width * 3,
        `${message}: the fields take the free width`,
      )
    }
    aligned(0, 'valid')

    await first.sku.fillIn('')
    await form.submit()
    assert.deepEqual(first.sku.errors, ['Enter a SKU.'])
    aligned(0, 'with an error under the field')
    aligned(1, 'the next item')

    await first.sku.fillIn('ELM')
    await form.lines.add()
    await form.lines.read('length').should.equal(3)
    await form.lines.item(2).sku.fillIn('PINE')
    await form.lines.move(2, 0)
    assert.deepEqual(
      model.lines.map(item => item.sku),
      ['PINE', 'ELM', 'ASH'],
    )
    await form.lines.remove(1)
    assert.deepEqual(
      model.lines.map(item => item.sku),
      ['PINE', 'ASH'],
    )
    await a11yAudit()
  })

  test('without asButton, the buttons still look like buttons and line up', async function (assert) {
    const model = new Order()
    await render(
      <template>
        <div style="width: 40rem">
          <Form @model={{model}} @name="order" as |f|>
            <f.List @for="lines" @add={{newLine}} as |l|>
              <l.Item as |item|>
                <item.Field @for="sku" @label="SKU" />
                <item.Remove />
              </l.Item>
              <l.Add />
            </f.List>
          </Form>
        </div>
      </template>,
    )
    const form = new OrderForm()
    const [remove] = buttons(form, 0)
    const add = form.lines.element.querySelector('.fw-list-add')!
    for (const button of [remove!, add]) {
      const style = getComputedStyle(button)
      assert.strictEqual(style.borderTopWidth, '1px', 'an outline')
      assert.notStrictEqual(style.borderTopLeftRadius, '0px', 'round corners')
    }
    assert.true(Math.abs(middle(remove!) - middle(form.lines.item(0).sku.control)) <= 1)
    assert.true(box(add).width < box(form.lines.element).width / 2, 'add is as wide as its text')
    await a11yAudit()
  })
})
