# macOS document

A document window with a compact title bar, an editor that fills the window, and a status bar.

<Example @name="macos-document" @title="macos-document" @block={{true}} @blockHeight={{760}} />

A [Window Frame](/components/window-frame.md) fills the viewport, as the window of an Electron
or Tauri app does. It has a `unified-compact` [Title Bar](/components/title-bar.md): the name
of the document, the subtitle `Edited` while the document has changes, and a Save
[Button](/components/button.md). The body is one [Textarea](/components/textarea.md). The
[Status Bar](/components/status-bar.md) has a live message (`Saved` or `Not saved`), the line
and the column of the caret, and a [Select](/components/select.md) for the encoding. Pick 375
to see it on a phone. Press Glass to see it as glass.

## Installation

Shells are not exported from a package. Copy the files of the shell into your app: the Template
tab shows each file, and Copy takes them all. The shell uses `@ember-joinery/ember` and the
icons of lucide:

```bash
pnpm add @ember-joinery/ember lucide
```

It uses Tailwind utilities for its layout. See
[Installation](/getting-started/installation.md) for a Tailwind app.

## Files

| File                                 | What it is                                                        |
| ------------------------------------ | ----------------------------------------------------------------- |
| `macos-document.gts`                 | The page: the frame, the title bar, and the state of the document |
| `macos-document/editor.gts`          | `Editor`: the text area in the `<main>`                           |
| `macos-document/document-status.gts` | `DocumentStatus`: the status bar and the encoding control         |
| `macos-document/data.ts`             | The sample data: the name, the text and the encodings             |

The page keeps the text, the place of the caret, the encoding and `edited` in tracked
properties. `save` sets `edited` to `false`: write the file there.

The `controls` constant at the top of the page sets the `@controls` argument of the title bar.
Keep `none` in a browser tab. Use `start` in a macOS Electron or Tauri window with a hidden
title bar: the bar then keeps room at its start for the window's own controls. Use `overlay` in
an installed desktop PWA with the Window Controls Overlay.

## Phone mode

This shell has no sidebar, so it has no drawer: the window fills the screen. Below 768px the
title bar and the status bar are 44px high, and so are the Save button and the encoding
control. The status bar keeps clear of the home indicator (`--jn-safe-bottom`).

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your
app (see [Materials](/getting-started/materials.md)). The title bar and the status bar are then
glass. The body of a Window Frame does not go below its bars, so the bars show the background
of the window. The editor is content: it stays opaque. The scroll edge of the bars is `hard`,
the desktop style.

## With the router

This shell has no navigation: a document window is one route. Give the page the model of the
route, and put its text in the place of `TEXT`. If each document has a route, a link to a
document is a `LinkTo`:

```gts
<LinkTo @route="document" @model={{document.id}}>{{document.name}}</LinkTo>
```

## Accessibility

- The shell has one `<main>` (the editor) and one `<h1>` (the name of the document).
- The frame has no name. A `<section>` with a name is a region landmark, and a `<main>` must
  not be in a landmark. The title of the document names the window.
- The message in the status bar is a polite live region (`role="status"`). It is in the page
  from the start, and only its text changes, so assistive technology announces `Saved`.
- The text area has the name `Text of the document`. The Save button and the encoding control
  have an `aria-label`.
- The encoding control uses the main text colour, not the muted colour of the status bar, so
  that it is clear that it is a control.
- `Tab` moves from the Save button to the editor and to the encoding control. A text area
  keeps `Tab` for focus, so the keyboard cannot be caught in it.

## Testing

The test of the shell uses `WindowFrameHarness` as a page object, with `TitleBarHarness`,
`StatusBarHarness`, `TextareaHarness` and `SelectHarness` as its children. See the Test tab.
