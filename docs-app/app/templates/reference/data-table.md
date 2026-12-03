# @ember-joinery/data-table

What shadcn/ui's Data Table guide builds with, in Ember: `createTable()` on the Lattice engine (`@ember-lattice/core`, a port of TanStack Table's framework-agnostic core), `FlexRender` and `DataTable`, which renders its table in Lattice's `LatticeGrid` when it has no block. An opt-in add-on; its harness is in `@ember-joinery/data-table/test-support`. Its `table-core` module re-exports the engine's API, which is TanStack Table's.

```bash
pnpm add @ember-joinery/data-table @ember-joinery/ember
```

The [Data Table](/components/data-table.md) page shows it in use.

Generated from the package's type declarations: each module below is a file of the package,
and everything it exports is imported from `@ember-joinery/data-table` (its harnesses from `@ember-joinery/data-table/test-support`).

<PackageReference @package="@ember-joinery/data-table" />
