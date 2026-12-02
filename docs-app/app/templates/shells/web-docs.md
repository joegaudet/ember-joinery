# Documentation

A documentation site: a section tree, an article and a table of contents.

<Example @name="web-docs" @title="web-docs" @block={{true}} @blockHeight={{800}} />

An [App Shell](/components/app-shell.md) in its default layout. The sticky header has the
product name, a search [Button](/components/button.md) that opens a
[Command](/components/command.md) dialog, and a version [Select](/components/select.md). The
sidebar has a tree of sections, each group a [Collapsible](/components/collapsible.md). The
article is in a readable column, with Previous and Next links at its end. The aside is an
"On this page" table of contents that marks the current heading. Pick 375 to see it on a phone.
Press Glass to see it as glass.

## Installation

Shells are not exported from a package. Copy the files from the Template tab into your app. The
shell uses these packages:

```bash
pnpm add @ember-joinery/ember @ember-joinery/primitives lucide
```

It uses Tailwind utilities for its layout. See [Installation](/getting-started/installation.md)
for a Tailwind app.

## Files

| File                             | What it is                                                             |
| -------------------------------- | ---------------------------------------------------------------------- |
| `web-docs.gts`                   | The page: the shell, the current page, the search and the scroll watch |
| `web-docs/docs-tree.gts`         | `DocsTree`: the groups and their links, for the sidebar and the sheet  |
| `web-docs/docs-search.gts`       | `DocsSearch`: the command dialog, with each page in its group          |
| `web-docs/article.gts`           | `Article`: the title, the sections, and the Previous and Next links    |
| `web-docs/table-of-contents.gts` | `TableOfContents`: a link for each heading of the article              |
| `web-docs/data.ts`               | The groups, the versions and the pages                                 |

The page scrolls, and the header, the sidebar and the table of contents stay in view. `mod+k`
opens the search. The table of contents hides below the `xl` breakpoint.

## Phone mode

This shell uses the **drawer** mode. Below the `lg` breakpoint, the sidebar hides, and a menu
button in the header opens the same section tree in a [Sheet](/components/sheet.md). A link in
the sheet shows its page and closes the sheet. The sheet comes from the start of the line: the
left, or the right in a right-to-left page.

## Glass

The header and the sidebar are materials (`@material={{true}}` on the shell's `Sidebar`). The
article scrolls below the sticky header. The article and the table of contents stay opaque. See
[Materials](/getting-started/materials.md).

## With the router

Make each page a route with a dynamic segment. Replace the links of the tree, and the Previous
and Next links, with `LinkTo`. It sets `aria-current="page"` on the current link.

```gts
<LinkTo @route="docs.page" @model={{page.id}} class="…">{{page.title}}</LinkTo>
```

Close the sheet in the route's `didTransition` hook, or in a click handler on the tree. Keep
the links of the table of contents as `<a href="#id">`.

## Accessibility

- The sidebar is a `<nav>` with the name `Documentation`, and the table of contents is a
  `<nav>` with the name `On this page`. The Previous and Next links are in a third, `Pages`.
- The current page has `aria-current="page"`. The current heading has
  `aria-current="location"`.
- Each group of the tree is a button with `aria-expanded`.
- The search button and the menu button have names. The version select has the name `Version`.
- The article's title is the page's one `<h1>`. Each section has an `<h2>`, with a scroll
  margin that keeps it clear of the sticky header.
- On a phone, each link of the tree and each button of the header is 44px tall.

## Testing

The shell's test uses `AppShellHarness` as the base of a page object, with `CollapsibleHarness`,
`CommandDialogHarness`, `SelectHarness`, `SheetHarness` and `ButtonHarness` (see its Test tab).
It covers the tree, the table of contents, the pager, the search, the version, the drawer on a
phone at 375px, the right-to-left layout and the materials.
