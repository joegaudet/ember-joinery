---
'@ember-joinery/data-table': minor
'@ember-joinery/ember': minor
---

Add the template form of the data table. Give the rows as `@data`, and declare the columns in
the block with `<t.Column>` and `<t.SelectionColumn>`. The data table makes its TanStack table
from the declarations, and renders it with Joinery's Table. A `<:cell>` or `<:header>` block
gives the content of a column, and a `@sortable` column keeps its sort button and `aria-sort`.
`@format`, `@align`, `@size`, `@filter`, `@hideable`, `@initialState`, `@state`,
`@onStateChange`, `@getRowId` and `@features` configure the table, and `defaultFeatures` is the
feature set of upstream's demo. The `<:toolbar>`, `<:footer>`, `<:empty>` and `<:bodyEnd>`
blocks hold the parts around the table. `@table` with `createTable()` stays the upstream shape.
`@ember-joinery/ember` adds the styles of the parts that the data table renders.

`DataTableHarness` gets `scrollToEnd()`. It scrolls the last row into view, and again while more
rows come in, so a test can drive a sentinel in `<:bodyEnd>` that loads the next page.
