# iOS stack

A phone app with a navigation stack: a list with a large title, and two levels below it.

<Example @name="ios-stack" @title="ios-stack" @block={{true}} @blockHeight={{760}} />

An [App Shell](/components/app-shell.md) in its fullscreen mode, with a
[Navigation Stack](/components/navigation-stack.md) in its content. Each screen has the same
[Navigation Bar](/components/navigation-bar.md). The first screen has a large title, which goes
into the bar as the list scrolls. A row is an [Item](/components/item.md) that pushes the screen
of a trail, and a row of that screen pushes the screen of a waypoint. The bar then has a back
button, an inline title and the actions of the screen. Pick 375 to see it on a phone. Press Glass to see it as glass.

## Installation

Shells are not exported from a package. Copy the files of the shell into your app: the Template
tab shows each file, and Copy takes them all. The shell uses `@ember-joinery/ember`,
`@ember-joinery/primitives` and the icons of lucide:

```bash
pnpm add @ember-joinery/ember @ember-joinery/primitives lucide
```

It uses Tailwind utilities for its layout. See
[Installation](/getting-started/installation.md) for a Tailwind app.

The shell keeps clear of the safe areas of the device (`--jn-safe-top` and the others). Those
are 0 until the page covers the full screen: add `viewport-fit=cover` to the viewport `<meta>`
of your app. That is the work of the app, not of the shell.

## Files

| File                            | What it is                                                         |
| ------------------------------- | ------------------------------------------------------------------ |
| `ios-stack.gts`                 | The page: the shell, the stack, the bar, and the screen that shows |
| `ios-stack/trail-list.gts`      | The first screen: a row for each trail                             |
| `ios-stack/trail-detail.gts`    | The second screen: one trail and its waypoints                     |
| `ios-stack/waypoint-detail.gts` | The third screen: one waypoint                                     |
| `ios-stack/data.ts`             | The sample data: the trails and their waypoints                    |

The page keeps the trail and the waypoint that show in two tracked properties. The depth of
the stack comes from them (`@depth`), and `@onBack` clears the deeper one. The stack has
`@edgeSwipe={{false}}`: without it, a swipe from the edge goes back in an installed app (see
[Navigation Stack](/components/navigation-stack.md)).

The bar is in the content, not in the shell's header: it sticks to the top of what scrolls, and
its large title needs the scroll position of the content.

## Phone mode

The shell is the phone mode: it has one layout, the layout of a phone. On a window wider than
30rem, the same layout is a centred column 30rem wide with a border at each side. A row is 44px high or more, and each button of the bar is 44px. Back returns to the screen
before. The first level names that screen (`Trails`); the second level says `Back`, because the
name of a trail can be too long for the bar.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your
app (see [Materials](/getting-started/materials.md)). The bar is a material, and the content scrolls under it (the shell is fullscreen). On the
first screen the bar is clear while the large title shows, where the browser has scroll-driven
animations. The bar has a soft scroll edge. The rows are content: they stay opaque.

## With the router

In an app with a router, the nested routes are the stack. Remove the tracked properties, give
the stack `@root` in place of `@depth` and `@onBack`, and render each screen in a leaf route:

```ts
// app/router.ts
Router.map(function () {
  this.route('trails', function () {
    this.route('trail', { path: '/:trail_id' }, function () {
      this.route('waypoint', { path: '/:waypoint_id' })
    })
  })
})
```

```gts
// app/templates/trails.gts
<NavigationStack @root="trails" as |stack|>
  <NavigationBar as |bar|>
    <bar.Leading><stack.BackButton class="h-11" /></bar.Leading>
    <bar.Title>{{this.title}}</bar.Title>
  </NavigationBar>
  {{outlet}}
</NavigationStack>
```

A row is then a `LinkTo` with the `asItem` modifier (see [Item](/components/item.md)), and it
needs no `click` listener:

```gts
<LinkTo @route="trails.trail" @model={{trail.id}} {{asItem}}>
  <ItemContent>
    <ItemTitle>{{trail.name}}</ItemTitle>
  </ItemContent>
</LinkTo>
```

## Accessibility

- The shell has one `<main>` and one `<h1>`: the `Title` of the navigation bar. The large title
  is a copy for the eye, with `aria-hidden`.
- The first element is the link `Skip to main content`.
- The `<main>` scrolls, so it is in the tab order and the arrow keys scroll it.
- After a push or a pop, the content starts at its top and focus goes to the `<main>`. The
  control that had focus is not there after the change.
- The buttons of the bar that have only an icon have names: `Add a trail`, `Share trail`,
  `Save trail`. `Save trail` is a toggle with `aria-pressed`.
- The chevron of a row and the chevron of the back button point the other way where the text
  runs right to left (`jn-rtl-flip`).

## Testing

The test of the shell uses `AppShellHarness` as a page object, with `NavigationStackHarness`
and `NavigationBarHarness` as its children. It also uses `ItemHarness` for the rows and
`ButtonHarness` for the actions of the bar. See the Test tab.
