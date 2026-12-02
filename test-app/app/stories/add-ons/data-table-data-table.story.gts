import Component from '@glimmer/component'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import { ArrowUpDown } from 'lucide'
import { Button, Icon, Input, Table } from '@ember-joinery/ember'
import {
  DataTable,
  columnFilteringFeature,
  createColumnHelper,
  createFilteredRowModel,
  createPaginatedRowModel,
  createSortedRowModel,
  createTable,
  filterFn_includesString,
  flexComponent,
  rowPaginationFeature,
  rowSortingFeature,
  sortFn_alphanumeric,
  sortFn_text,
  tableFeatures,
  tableState,
  type CellComponentSignature,
  type Column,
  type ColumnFiltersState,
  type HeaderComponentSignature,
  type PaginationState,
  type SortingState,
} from '@ember-joinery/data-table'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const features = tableFeatures({
  columnFilteringFeature,
  rowPaginationFeature,
  rowSortingFeature,
  filteredRowModel: createFilteredRowModel(),
  paginatedRowModel: createPaginatedRowModel(),
  sortedRowModel: createSortedRowModel(),
  filterFns: { includesString: filterFn_includesString },
  sortFns: { alphanumeric: sortFn_alphanumeric, text: sortFn_text },
})

type Features = typeof features

interface Payment {
  id: string
  amount: number
  status: 'pending' | 'processing' | 'success' | 'failed'
  email: string
}

const data: Payment[] = [
  { id: 'm5gr84i9', amount: 316, status: 'success', email: 'ken99@example.com' },
  { id: '3u1reuv4', amount: 242, status: 'success', email: 'abe45@example.com' },
  { id: 'derv1ws0', amount: 837, status: 'processing', email: 'monserrat44@example.com' },
  { id: '5kma53ae', amount: 874, status: 'success', email: 'silas22@example.com' },
  { id: 'bhqecj4p', amount: 721, status: 'failed', email: 'carmella@example.com' },
  { id: 'p2x9k1aa', amount: 129, status: 'pending', email: 'ada@example.com' },
  { id: 'q8w7e6rr', amount: 560, status: 'success', email: 'grace@example.com' },
  { id: 'z0y1x2ww', amount: 95, status: 'failed', email: 'linus@example.com' },
]

const columnHelper = createColumnHelper<Features, Payment>()

const toggleSorting = (column: Column<Features, Payment>) =>
  column.toggleSorting(column.getIsSorted() === 'asc')
const usd = (amount: unknown) =>
  new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' }).format(Number(amount))
const not = (value: boolean) => !value

const EmailHeader: TOC<HeaderComponentSignature<Features, Payment>> = <template>
  <Button @variant="ghost" {{on "click" (fn toggleSorting @column)}}>
    Email
    <Icon @icon={{ArrowUpDown}} />
  </Button>
</template>

const AmountCell: TOC<CellComponentSignature<Features, Payment>> = <template>
  <div style="text-align: right; font-weight: 500;">{{usd (@row.getValue "amount")}}</div>
</template>

const AmountHeader = <template>
  <div style="text-align: right;">Amount</div>
</template>

const columns = columnHelper.columns([
  columnHelper.accessor('status', { header: 'Status' }),
  columnHelper.accessor('email', { header: flexComponent(EmailHeader) }),
  columnHelper.accessor('amount', {
    header: flexComponent(AmountHeader),
    cell: flexComponent(AmountCell),
  }),
])

interface PaymentsTableSignature {
  Args: { pageSize: number; onSortingChange: (sorting: SortingState) => void }
}

class PaymentsTable extends Component<PaymentsTableSignature> {
  sorting = tableState<SortingState>([])
  columnFilters = tableState<ColumnFiltersState>([])
  pagination = tableState<PaginationState>({ pageIndex: 0, pageSize: 5 })

  setSorting = (updater: SortingState | ((old: SortingState) => SortingState)) => {
    this.sorting.set(updater)
    this.args.onSortingChange(this.sorting.value)
  }

  table = createTable(() => ({
    features,
    data,
    columns,
    onSortingChange: this.setSorting,
    onColumnFiltersChange: this.columnFilters.set,
    onPaginationChange: this.pagination.set,
    state: {
      sorting: this.sorting.value,
      columnFilters: this.columnFilters.value,
      pagination: { ...this.pagination.value, pageSize: this.args.pageSize },
    },
  }))

  get emailFilter(): string {
    return (this.table.getColumn('email')?.getFilterValue() as string) ?? ''
  }

  filterEmails = (value: string) => this.table.getColumn('email')?.setFilterValue(value)

  <template>
    <DataTable @table={{this.table}} as |dt|>
      <div style="padding: 1rem 0;">
        <Input
          aria-label="Filter emails"
          placeholder="Filter emails..."
          @value={{this.emailFilter}}
          @onValueChange={{this.filterEmails}}
          style="max-width: 24rem;"
          {{dt.filter "email"}}
        />
      </div>
      <div style="overflow: hidden; border: 1px solid var(--border); border-radius: 0.375rem;">
        <Table as |t|>
          <t.Header>
            {{#each (this.table.getHeaderGroups) key="id" as |headerGroup|}}
              <t.Row>
                {{#each headerGroup.headers key="id" as |header|}}
                  <t.Head {{dt.head header}}>
                    {{#unless header.isPlaceholder}}
                      <this.table.FlexRender @header={{header}} />
                    {{/unless}}
                  </t.Head>
                {{/each}}
              </t.Row>
            {{/each}}
          </t.Header>
          <t.Body>
            {{#let (this.table.getRowModel) as |rowModel|}}
              {{#each rowModel.rows key="id" as |row|}}
                <t.Row {{dt.row row}}>
                  {{#each (row.getAllCells) key="id" as |cell|}}
                    <t.Cell><this.table.FlexRender @cell={{cell}} /></t.Cell>
                  {{/each}}
                </t.Row>
              {{else}}
                <t.Row>
                  <t.Cell colspan={{columns.length}} style="height: 6rem; text-align: center;">
                    No results.
                  </t.Cell>
                </t.Row>
              {{/each}}
            {{/let}}
          </t.Body>
        </Table>
      </div>
      <div style="display: flex; justify-content: flex-end; gap: 0.5rem; padding: 1rem 0;">
        <Button
          @variant="outline"
          @size="sm"
          disabled={{not (this.table.getCanPreviousPage)}}
          {{on "click" this.table.previousPage}}
          {{dt.previousPage}}
        >Previous</Button>
        <Button
          @variant="outline"
          @size="sm"
          disabled={{not (this.table.getCanNextPage)}}
          {{on "click" this.table.nextPage}}
          {{dt.nextPage}}
        >Next</Button>
      </div>
    </DataTable>
  </template>
}

export const story = {
  name: 'Joinery Add-ons/Data Table/Data Table',
  props: createStoryProps({
    pageSize: { type: 'number', label: 'Page size', defaultValue: 5, min: 1, max: 8 },
  }),
  actions: createStoryActions({
    onSortingChange: (sorting: SortingState) =>
      `sorting: ${sorting.map(s => `${s.id} ${s.desc ? 'desc' : 'asc'}`).join(', ') || 'none'}`,
  }),
}

export const template = <template>
  <div style="max-width: 40rem;">
    <PaymentsTable
      @pageSize={{story.props.pageSize}}
      @onSortingChange={{story.actions.onSortingChange}}
    />
  </div>
</template>
