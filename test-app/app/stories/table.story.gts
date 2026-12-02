import { Table } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

const invoices = [
  { invoice: 'INV001', status: 'Paid', method: 'Credit Card', amount: '$250.00' },
  { invoice: 'INV002', status: 'Pending', method: 'PayPal', amount: '$150.00' },
  { invoice: 'INV003', status: 'Unpaid', method: 'Bank Transfer', amount: '$350.00' },
  { invoice: 'INV004', status: 'Paid', method: 'Credit Card', amount: '$450.00' },
  { invoice: 'INV005', status: 'Paid', method: 'PayPal', amount: '$550.00' },
]

export const story = {
  name: 'Joinery/Table',
  props: createStoryProps({
    caption: { type: 'string', label: 'Caption', defaultValue: 'A list of your recent invoices.' },
    rows: { type: 'number', label: 'Rows', defaultValue: 5, min: 0, max: 5 },
    footer: { type: 'boolean', label: 'Footer', defaultValue: true },
  }),
}

const first = (count: number) => invoices.slice(0, count)

export const template = <template>
  <div style="width: 36rem;">
    <Table as |t|>
      <t.Caption>{{story.props.caption}}</t.Caption>
      <t.Header>
        <t.Row>
          <t.Head>Invoice</t.Head>
          <t.Head>Status</t.Head>
          <t.Head>Method</t.Head>
          <t.Head style="text-align: right;">Amount</t.Head>
        </t.Row>
      </t.Header>
      <t.Body>
        {{#each (first story.props.rows) as |invoice|}}
          <t.Row>
            <t.Cell style="font-weight: 500;">{{invoice.invoice}}</t.Cell>
            <t.Cell>{{invoice.status}}</t.Cell>
            <t.Cell>{{invoice.method}}</t.Cell>
            <t.Cell style="text-align: right;">{{invoice.amount}}</t.Cell>
          </t.Row>
        {{/each}}
      </t.Body>
      {{#if story.props.footer}}
        <t.Footer>
          <t.Row>
            <t.Cell colspan="3">Total</t.Cell>
            <t.Cell style="text-align: right;">$1,750.00</t.Cell>
          </t.Row>
        </t.Footer>
      {{/if}}
    </Table>
  </div>
</template>
