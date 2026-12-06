---
'@ember-joinery/ember': minor
'@ember-joinery/test-support': minor
---

Split View and Inspector get a second breakpoint, so an app can have three layouts: one column,
two panes and the full layout. Each takes `@expandedBreakpoint`, yields `layout` (`compact`,
`medium` or `expanded`) and sets `data-layout`. Each calls `@onLayoutChange` with its first
layout, then with each new layout. By default, `@expandedBreakpoint` is `@compactBreakpoint`, so
a component has no medium layout and does not change.

- Split View: a medium view is too narrow for its columns side by side, so the sidebar shows as
  `@mode` says. `@compactMode="overlay"` keeps the sidebar out of the stack of a compact view:
  the view shows the detail, and `SidebarToggle` shows the sidebar over it as a menu. Each new
  layout starts the columns at their default widths. The detail stays in the page, so it keeps
  its scroll position and its focus.
- Split View: a sidebar over the detail now gives its text `--foreground`, the colour of its
  `--background`. Before, its text had the colour of the page around it.
- Inspector: a medium inspector shows the pane in a sheet from the inline end. A compact one
  shows it from `@compactSide`, as before. The two sheets share one open state.

`SplitViewHarness` gets `layout` and `compactMode`. `InspectorHarness` gets `layout` and
`isSheet`.
