# Window Frame

A frame that looks and behaves as a desktop window: a title bar, a sidebar, a body and a status
bar.

shadcn/ui has no Window Frame: this is Joinery's own. Use it for a mock window in a page, or
as the root of an Electron or Tauri app or of an installed PWA. Its regions only place their
content: you put a [Title Bar](/components/title-bar.md), a
[Status Bar](/components/status-bar.md) and your own content in them.

<Example @name="window-frame-demo" @title="Window Frame" />

## Installation

```bash
pnpm add @ember-joinery/ember
```

Or copy the source into your app, to change it as your own
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add window-frame
```

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)), then the
component where you use it:

```gts
import { StatusBar, TitleBar, WindowFrame } from '@ember-joinery/ember'
```

## Usage

```gts
<WindowFrame @titleId="mail-title" as |frame|>
  <frame.TitleBar>
    <TitleBar as |bar|>
      <bar.Title id="mail-title">Mail</bar.Title>
    </TitleBar>
  </frame.TitleBar>
  <frame.Sidebar>…</frame.Sidebar>
  <frame.Body>…</frame.Body>
  <frame.StatusBar>
    <StatusBar as |bar|>…</StatusBar>
  </frame.StatusBar>
</WindowFrame>
```

Render only the regions that the window has. A window in the page takes the width and the
height of its container, so give it or its container a height. The body scrolls, and the bars
stay.

## Full-height sidebar

`@fullHeightSidebar={{true}}` runs the sidebar beside the title bar and the status bar, as a
macOS full-height sidebar does. The window's controls are then over the sidebar: put a small
`<TitleBar>` at the top of the sidebar, with `@controls="start"` in a real app or with
`TrafficLights` in a mock window. The first example above does this. The sidebar is a material
(`sidebar`), and its content sets its width.

## Fill the viewport

`@fill={{true}}` makes the frame the root of an app: it fills the viewport (`100dvh`) and has
no radius, no border and no shadow.

```gts
<WindowFrame @fill={{true}} as |frame|>
  <frame.TitleBar>
    <TitleBar @controls="start" as |bar|>…</TitleBar>
  </frame.TitleBar>
  <frame.Body><main>{{outlet}}</main></frame.Body>
</WindowFrame>
```

Do not name a frame that holds the page's `<main>`. A `<section>` with a name is a region
landmark, and a `<main>` must not be inside another landmark. The app's root frame thus has no
`@titleId` and no `aria-label`.

## Settings window

`@variant="settings"` has a fixed width (`--window-frame-width`, 40rem) and the height of its
content. For toolbar tabs, put [Tabs](/components/tabs.md) around the frame. Its list then goes
in the Title Bar's `Center` part, and its panels go in the body.

<Example @name="window-frame-settings" @title="Settings window" />

## Panel and HUD

`@variant="panel"` is a utility panel: a small title bar, a stronger shadow, and the height of
its content. `@variant="hud"` is the same panel on the `hud` material: dark in both colour
schemes, and translucent where the app asks for glass. The HUD has the `dark` class, so the
components in it use the dark tokens.

<Example @name="window-frame-panel" @title="Panel and HUD" />

## Inactive

`@inactive={{true}}` gives the frame a lighter shadow and `data-inactive`. A Title Bar in the
frame gets the inactive look too.

## Concentric radius

The frame clips its content to its radius. For content with its own corners inside the frame,
use `--window-frame-inner-radius`: the frame's radius (`--window-frame-radius`) less its inset
(`--window-frame-inset`, the frame's padding) and its border.

## RTL

It lays itself out right to left inside any element with `dir="rtl"` (see
[Direction](/primitives/direction.md)): the sidebar is on the right.

## API Reference

| Argument             | Type                                         | Default  | What it does                                             |
| -------------------- | -------------------------------------------- | -------- | -------------------------------------------------------- |
| `@variant`           | `"window" \| "settings" \| "panel" \| "hud"` | `window` | The kind of window                                       |
| `@fill`              | `boolean`                                    | `false`  | Whether it fills the viewport with no window look        |
| `@fullHeightSidebar` | `boolean`                                    | `false`  | Whether the sidebar runs beside the title bar            |
| `@inactive`          | `boolean`                                    | `false`  | Whether it has the inactive look                         |
| `@titleId`           | `string`                                     |          | The id of the title, which names it (`aria-labelledby`)  |
| `@name`              | `string`                                     |          | Its name, for `WindowFrameHarness` (`data-test-jn-name`) |

It takes attributes on its `<section>`, such as `aria-label`. It yields these regions, each a
`<div>` that takes attributes:

| Region      | What it is                                        |
| ----------- | ------------------------------------------------- |
| `TitleBar`  | The top row, for a `<TitleBar>`                   |
| `Sidebar`   | The pane beside the body; a material that scrolls |
| `Body`      | The content; it scrolls                           |
| `StatusBar` | The bottom row, for a `<StatusBar>`               |

### Data attributes

| Part       | Attribute                         | Value                                   |
| ---------- | --------------------------------- | --------------------------------------- |
| root       | `data-jn-window-frame`            | present                                 |
| root       | `data-variant`                    | its `@variant`                          |
| root       | `data-fill`                       | present while `@fill`                   |
| root       | `data-full-height-sidebar`        | present while `@fullHeightSidebar`      |
| root       | `data-inactive`                   | present while `@inactive`               |
| root       | `class`, `data-material`          | `dark jn-material` and `hud`, for a HUD |
| root       | `data-test-jn`                    | `window-frame`                          |
| root       | `data-test-jn-wrapper`            | present: it wraps your content          |
| title bar  | `data-jn-window-frame-title-bar`  | present                                 |
| sidebar    | `data-jn-window-frame-sidebar`    | present                                 |
| body       | `data-jn-window-frame-body`       | present                                 |
| status bar | `data-jn-window-frame-status-bar` | present                                 |

### CSS variables

| Variable                      | Default                                              | What it sets                    |
| ----------------------------- | ---------------------------------------------------- | ------------------------------- |
| `--window-frame-width`        | `100%`; `40rem` settings; `17.5rem` panel and HUD    | The width                       |
| `--window-frame-radius`       | `var(--radius-xl)`; `var(--radius-lg)` panel and HUD | The radius                      |
| `--window-frame-inset`        | `0px`                                                | The padding of the frame        |
| `--window-frame-inner-radius` | the radius less the inset and the border             | Read it, for concentric content |
| `--window-frame-shadow`       | a window shadow                                      | The shadow                      |

## Keyboard interactions

The frame itself takes no focus and has no keys, and it does not trap focus. `Tab` moves
through the controls that you put in it.

## Accessibility

- The frame is a `<section>`. Name a window that is in the page (a mock window, a panel, a HUD)
  by its title (`@titleId`) or by `aria-label`. Do not name the frame that is the root of the
  app and holds its `<main>`: the name makes it a region landmark around the main one. It is
  not a dialog: it is not modal.
- A `<header>` and a `<footer>` in a `<section>` are not page landmarks, so two windows in one
  page do not make two banners.
- A body that scrolls and has no control in it cannot get focus from the keyboard. Give such a
  body `tabindex="0"`.

## Testing

`WindowFrameHarness` from `@ember-joinery/test-support` reads a window frame:

```ts
import { TitleBarHarness, WindowFrameHarness } from '@ember-joinery/test-support'

const frame = new WindowFrameHarness('mail') // <WindowFrame @name="mail">
await frame.read('label').should.equal('Mail')
await frame.find(TitleBarHarness).read('title').should.equal('Mail')
```

| Member                 | What it is                                                    |
| ---------------------- | ------------------------------------------------------------- |
| `label`                | Its accessible name                                           |
| `variant`              | `window`, `settings`, `panel` or `hud`                        |
| `isFill`               | Whether it fills the viewport                                 |
| `isInactive`           | Whether it has the inactive look                              |
| `hasFullHeightSidebar` | Whether the sidebar runs beside the title bar                 |
| `titleBar`             | The title bar region; throws when there is none               |
| `sidebar`              | The sidebar region; throws when there is none                 |
| `body`                 | The body; throws when there is none                           |
| `statusBar`            | The status bar region; throws when there is none              |
| `has(region)`          | Whether it has `title-bar`, `sidebar`, `body` or `status-bar` |
