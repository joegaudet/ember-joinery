# Web sidebar

A web app frame with a sidebar that runs the full height of the window, and a header beside it.

<Example @name="web-sidebar" @title="web-sidebar" @block={{true}} @blockHeight={{800}} />

A `SidebarProvider` goes round an [App Shell](/components/app-shell.md) in its `alt` layout.
The shell's sidebar region holds a [Sidebar](/components/sidebar.md) that collapses to its
icons: a workspace switcher (a [Dropdown Menu](/components/dropdown-menu.md)), two groups of
links, one [Collapsible](/components/collapsible.md) sub-menu, a user menu with an
[Avatar](/components/avatar.md), and a rail. The header holds the sidebar's trigger, a
[Breadcrumb](/components/breadcrumb.md), a search button that opens a
[Command](/components/command.md) dialog, and a notifications button. The content is a
[Page](/components/page.md) that changes with the navigation: [Cards](/components/card.md), a
[Table](/components/table.md), or an [Empty](/components/empty.md) state. Pick 375 to see it
on a phone. Press Glass to see it as glass.

## Installation

Shells are not exported from a package. Copy the files of the shell into your app: the Template
tab shows each file, and Copy takes them all. The shell uses `@ember-joinery/ember`,
`@ember-joinery/primitives` and the icons of lucide:

```bash
pnpm add @ember-joinery/ember @ember-joinery/primitives lucide
```

It uses Tailwind utilities for its layout. See
[Installation](/getting-started/installation.md) for a Tailwind app.

## Files

| File                               | What it is                                                                     |
| ---------------------------------- | ------------------------------------------------------------------------------ |
| `web-sidebar.gts`                  | The page: the provider, the shell, the `Page`, and the current screen          |
| `web-sidebar/app-sidebar.gts`      | `AppSidebar`: the workspace switcher, the navigation, the user menu, the rail  |
| `web-sidebar/site-header.gts`      | `SiteHeader`: the trigger, the breadcrumb, the search and the notifications    |
| `web-sidebar/overview-screen.gts`  | The Overview screen: four stat cards and a schedule                            |
| `web-sidebar/shipments-screen.gts` | The Shipments screen: a table                                                  |
| `web-sidebar/empty-screen.gts`     | `EmptyScreen`: the empty state of a screen that has no content                 |
| `web-sidebar/data.ts`              | The sample data: the workspaces, the navigation, the screens and the shipments |

The page keeps the current screen in a tracked property, `screen`. Each link calls `navigate`
with the id of its screen.

## Phone mode

This shell uses the **drawer** mode. Below 768px the Sidebar is a sheet, and the trigger in the
header opens it. A link in the sheet shows its screen and closes the sheet. The breadcrumb
shows the current screen only, and the search button shows its icon only. The controls in the
header and the links in the sheet are 44px high.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your
app (see [Materials](/getting-started/materials.md)). The header is then glass, and the content
scrolls below it, because the shell is fullscreen. The sidebar region is a material too
(`@material={{true}}`), so the Sidebar inside it draws no background of its own.

## With the router

In an app with a router, each screen is a route. Remove `screen` and `navigate`, put
`{{outlet}}` in the `Page`, and make each link a `LinkTo`:

```gts
isActive = (route: string) => this.router.isActive(route)

<@sidebar.MenuItem>
  <LinkTo
    @route="shipments"
    {{@sidebar.menuButton isActive=(this.isActive "shipments")}}
    {{on "click" (fn @sidebar.setOpenMobile false)}}
  >
    <Icon @icon={{Truck}} />
    <span>Shipments</span>
  </LinkTo>
</@sidebar.MenuItem>
```

`router` is the router service. `LinkTo` sets `aria-current="page"` on the link of the
current route.

## Accessibility

- The shell has one `<main>` and one `<h1>` (the title of the `Page`). The sidebar region is a
  navigation landmark with the name `Main`, and the breadcrumb is a second one with its own
  name.
- The first element is the link `Skip to main content`.
- The link of the current screen has `aria-current="page"`.
- The search button and the notifications button have an `aria-label`. `⌘K` (`Ctrl+K`) opens
  the search from each place in the app.
- The content is the region that scrolls, so it is in the tab order and the arrow keys scroll
  it.
- The Sidebar's `@side` is a physical side. The page reads the text direction
  ([Direction](/primitives/direction.md)) and puts the sidebar on the right where the text runs
  right to left.
- The initials in the avatar use `bg-primary` and `text-primary-foreground`. They then have
  the contrast that WCAG AA requires, which the default colours of the Avatar fallback do not
  have.

## Testing

The test of the shell uses `SidebarHarness` as a page object, with `AppShellHarness`,
`PageHarness`, `BreadcrumbHarness` and `CommandDialogHarness` as its children. It also uses
`DropdownMenuHarness`, `CardHarness`, `TableHarness` and `EmptyHarness`. See the Test tab.
