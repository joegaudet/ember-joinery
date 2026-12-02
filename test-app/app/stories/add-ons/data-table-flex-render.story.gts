import type { TOC } from '@ember/component/template-only'
import { Badge, Table } from '@ember-joinery/ember'
import {
  FlexRender,
  createColumnHelper,
  createTable,
  flexComponent,
  tableFeatures,
  type CellComponentSignature,
} from '@ember-joinery/data-table'
import { createStoryProps } from '@jig-ts/ember'

const features = tableFeatures({})

type Features = typeof features

interface Book {
  title: string
  author: string
  pages: number
}

const data: Book[] = [
  { title: 'Middlemarch', author: 'George Eliot', pages: 880 },
  { title: 'Moby-Dick', author: 'Herman Melville', pages: 635 },
  { title: 'Persuasion', author: 'Jane Austen', pages: 249 },
]

const columnHelper = createColumnHelper<Features, Book>()

// A column template may be a string, a function of the context, or a component.
const PagesCell: TOC<CellComponentSignature<Features, Book>> = <template>
  <Badge @variant="secondary">{{@row.original.pages}} pages</Badge>
</template>

const columns = columnHelper.columns([
  columnHelper.accessor('title', { header: 'Title', footer: 'Three books' }),
  columnHelper.accessor('author', {
    header: () => 'Author',
    cell: context => String(context.getValue()).toUpperCase(),
  }),
  columnHelper.accessor('pages', {
    header: 'Length',
    cell: flexComponent(PagesCell),
    footer: () => `${data.reduce((sum, book) => sum + book.pages, 0)} pages in all`,
  }),
])

const table = createTable({ features, data, columns })

export const story = {
  name: 'Joinery Add-ons/Data Table/Flex Render',
  props: createStoryProps({
    showFooter: { type: 'boolean', label: 'Show footer', defaultValue: true },
  }),
}

export const template = <template>
  <div style="max-width: 32rem;">
    <Table as |t|>
      <t.Caption>Books, each cell drawn by FlexRender</t.Caption>
      <t.Header>
        {{#each (table.getHeaderGroups) key="id" as |headerGroup|}}
          <t.Row>
            {{#each headerGroup.headers key="id" as |header|}}
              <t.Head><FlexRender @header={{header}} /></t.Head>
            {{/each}}
          </t.Row>
        {{/each}}
      </t.Header>
      <t.Body>
        {{#let (table.getRowModel) as |rowModel|}}
          {{#each rowModel.rows key="id" as |row|}}
            <t.Row>
              {{#each (row.getAllCells) key="id" as |cell|}}
                <t.Cell><FlexRender @cell={{cell}} /></t.Cell>
              {{/each}}
            </t.Row>
          {{/each}}
        {{/let}}
      </t.Body>
      {{#if story.props.showFooter}}
        <t.Footer>
          {{#each (table.getFooterGroups) key="id" as |footerGroup|}}
            <t.Row>
              {{#each footerGroup.headers key="id" as |header|}}
                <t.Cell><FlexRender @footer={{header}} /></t.Cell>
              {{/each}}
            </t.Row>
          {{/each}}
        </t.Footer>
      {{/if}}
    </Table>
  </div>
</template>
