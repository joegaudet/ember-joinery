# Web dashboard

A dashboard screen in the full-height sidebar frame: metrics, a bar chart and a table.

<Example @name="web-dashboard" @title="web-dashboard" @block={{true}} @blockHeight={{800}} />

A `SidebarProvider` goes round an [App Shell](/components/app-shell.md) in its `alt` layout,
with a [Sidebar](/components/sidebar.md) that collapses to its icons. The content is a
[Page](/components/page.md) inside [Tabs](/components/tabs.md). The header of the page has a
date range [Select](/components/select.md) and an Export button in its actions, and the list
of tabs in its footer. The Overview tab has four metric [Cards](/components/card.md), a bar
chart made of plain elements, and a [Table](/components/table.md) of recent activity. It is the
App Shell version of the [Dashboard](/blocks/dashboard.md) block, without the chart and data
table add-ons. Pick 375 to see it on a phone. Press Glass to see it as glass.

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

| File                                 | What it is                                                              |
| ------------------------------------ | ----------------------------------------------------------------------- |
| `web-dashboard.gts`                  | The page: the provider, the shell, the tabs, the `Page`, the date range |
| `web-dashboard/app-sidebar.gts`      | `AppSidebar`: the product, the navigation, the user menu and the rail   |
| `web-dashboard/site-header.gts`      | `SiteHeader`: the trigger, the breadcrumb and the notifications         |
| `web-dashboard/metric-cards.gts`     | `MetricCards`: the four metrics of the date range                       |
| `web-dashboard/bar-chart.gts`        | The bar chart: one element for each week, and a text alternative        |
| `web-dashboard/recent-activity.gts`  | The table of recent activity, in a region that scrolls sideways         |
| `web-dashboard/traffic-channels.gts` | The Analytics tab: the share of each traffic source                     |
| `web-dashboard/data.ts`              | The sample data: the navigation, the metrics, the weeks, the activity   |

The page keeps the date range in a tracked property, `range`. The metric cards follow it. The
shell has one screen, so the links of the sidebar go nowhere: the first link is the current
page.

## Phone mode

This shell uses the **drawer** mode. Below 768px the Sidebar is a sheet, and the trigger in the
header opens it. The actions of the page go below its title. The metric cards go into one
column. The table keeps its width and scrolls sideways in its region. The controls in the
header, the actions and the links in the sheet are 44px high.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your
app (see [Materials](/getting-started/materials.md)). The header is then glass, and the content
scrolls below it, because the shell is fullscreen. The sidebar region is a material too
(`@material={{true}}`), so the Sidebar inside it draws no background of its own.

## With the router

In an app with a router, make each link of the sidebar a `LinkTo`, and put `{{outlet}}` in the
shell's `Main`. The dashboard, with its `Tabs` and its `Page`, is then the template of one
route:

```gts
isActive = (route: string) => this.router.isActive(route)

<@sidebar.MenuItem>
  <LinkTo
    @route="dashboard"
    {{@sidebar.menuButton isActive=(this.isActive "dashboard")}}
    {{on "click" (fn @sidebar.setOpenMobile false)}}
  >
    <Icon @icon={{Gauge}} />
    <span>Dashboard</span>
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
- The link of the current page has `aria-current="page"`.
- The bar chart is one image to assistive technology (`role="img"`). Its `aria-label` is the
  text alternative: it gives the range of weeks and the first and last values. Write that text
  from your own data.
- The bars of the Analytics tab are decoration. Each row has its number as text.
- The table is in a region with the name `Recent activity`. The region is in the tab order, so
  the arrow keys scroll it sideways, and it shows a focus ring.
- The date range has the name `Date range`.
- The Sidebar's `@side` is a physical side. The page reads the text direction
  ([Direction](/primitives/direction.md)) and puts the sidebar on the right where the text runs
  right to left.
- The initials in the avatar use `bg-primary` and `text-primary-foreground`. They then have
  the contrast that WCAG AA requires, which the default colours of the Avatar fallback do not
  have.

## Testing

The test of the shell uses `SidebarHarness` as a page object, with `AppShellHarness`,
`PageHarness`, `TabsHarness`, `SelectHarness`, `TableHarness` and `DropdownMenuHarness` as its
children. It also uses `CardHarness` and `EmptyHarness`. See the Test tab.
