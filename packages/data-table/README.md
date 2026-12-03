# @ember-joinery/data-table

shadcn/ui's [Data Table](https://ui.shadcn.com/docs/components/radix/data-table) for Ember, an
opt-in add-on to [Joinery](https://joegaudet.com/ember-joinery/): sorting, filtering,
pagination, row selection and column visibility, on [Lattice](https://joegaudet.com/ember-lattice/)'s
engine, `@ember-lattice/core`, a port of [TanStack Table](https://tanstack.com/table) v9's
framework-agnostic core.

```bash
npm install @ember-joinery/data-table @ember-joinery/ember
```

As upstream's page is a guide to building your own data table, this is what you build one with
in Ember:

- `createTable()`, upstream's `useTable`: a TanStack table whose state Ember tracks, so a
  template that reads it re-renders when what it read changes. Its rows', cells', columns' and
  headers' methods come bound, so templates can call them (`{{(row.getIsSelected)}}`).
- `tableState()`, upstream's `React.useState` for a slice of table state you own.
- `FlexRender` (and `table.FlexRender`), which renders a column's header or cell: a string, a
  function of its context, or a component (`flexComponent(StatusCell)`).
- `DataTable`, the element around a table, whose modifiers mark its parts for the harness and
  give its header cells `aria-sort`. With no block, it renders the table in Lattice's virtual
  grid, `LatticeGrid` (see below).
- Everything `@ember-lattice/core` exports (the API of `@tanstack/table-core`), so a table
  imports from one place.

It ships no CSS of its own: Joinery's Table, Input, Checkbox, Button and Dropdown Menu, which
`@ember-joinery/ember`'s `joinery.css` styles, make up the table.

```gts
import Component from '@glimmer/component'
import { Table } from '@ember-joinery/ember'
import {
  DataTable,
  createSortedRowModel,
  createTable,
  rowSortingFeature,
  tableFeatures,
} from '@ember-joinery/data-table'

const features = tableFeatures({ rowSortingFeature, sortedRowModel: createSortedRowModel() })

export default class Payments extends Component {
  table = createTable(() => ({ features, columns, data: this.args.payments }))

  <template>
    <DataTable @table={{this.table}} @name="payments" as |dt|>
      <Table as |t|>
        <t.Header>
          {{#each (this.table.getHeaderGroups) as |group|}}
            <t.Row>
              {{#each group.headers as |header|}}
                <t.Head {{dt.head header}}><dt.FlexRender @header={{header}} /></t.Head>
              {{/each}}
            </t.Row>
          {{/each}}
        </t.Header>
        <t.Body>
          {{#let (this.table.getRowModel) as |model|}}
            {{#each model.rows key="id" as |row|}}
              <t.Row {{dt.row row}}>
                {{#each (row.getAllCells) as |cell|}}
                  <t.Cell><dt.FlexRender @cell={{cell}} /></t.Cell>
                {{/each}}
              </t.Row>
            {{/each}}
          {{/let}}
        </t.Body>
      </Table>
    </DataTable>
  </template>
}
```

## In a grid

Give a `DataTable` no block and a `@label`, and it renders its table in `LatticeGrid` from
`@ember-lattice/ember`: a virtual `role="grid"` with the APG grid keyboard. Load the grid's
styles from `@ember-lattice/theme`, and give the grid a parent with a height:

```bash
npm install @ember-lattice/theme
```

```css
@import '@ember-lattice/theme/lattice.css';
```

```gts
<div class="h-64">
  <DataTable @table={{this.table}} @label="Payments" />
</div>
```

The grid shows a column's value with `meta.lattice.format` (or a `meta.lattice.cell`
component), not its `cell`. Test it with `GridHarness` from `@ember-lattice/test-support`.

## Testing

Its harness, `DataTableHarness`, is in `@ember-joinery/data-table/test-support`: it reads the
rows, the columns and their sort, the selection, the filter and the pages, and works them as a
user does.

Full documentation: the Data Table page of the guide at
**https://joegaudet.com/ember-joinery/guide/**. Design and examples ported from
[shadcn/ui](https://ui.shadcn.com/) (MIT), on Lattice (MIT), a port of
[TanStack Table](https://tanstack.com/table) (MIT).
