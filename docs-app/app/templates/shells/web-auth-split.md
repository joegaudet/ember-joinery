# Split sign-in

A sign-in page in two halves: a brand panel and a form.

<Example @name="web-auth-split" @title="web-auth-split" @block={{true}} @blockHeight={{800}} />

An [App Shell](/components/app-shell.md) with two regions. The brand panel is the shell's start
region, as an `<aside>` on the muted colour, with the product name and a quote. The form is the
`<main>`: a heading, two [Fields](/components/field.md) with an [Input](/components/input.md)
each, a submit [Button](/components/button.md), a separator and one single-sign-on button. The
form has no card around it. Pick 375 to see it on a phone. Press Glass to see it as glass.

## Installation

Shells are not exported from a package. Copy the files from the Template tab into your app. The
shell uses these packages:

```bash
pnpm add @ember-joinery/ember lucide
```

It uses Tailwind utilities for its layout. See [Installation](/getting-started/installation.md)
for a Tailwind app.

## Files

| File                              | What it is                                                        |
| --------------------------------- | ----------------------------------------------------------------- |
| `web-auth-split.gts`              | The page: the shell with its two halves                           |
| `web-auth-split/brand-panel.gts`  | The brand panel: the product name and a quote                     |
| `web-auth-split/sign-in-form.gts` | `SignInForm`: the heading, the fields, the buttons and the status |
| `web-auth-split/data.ts`          | The product name and the quote                                    |

`SignInForm` keeps the email address and shows a status line after the form submits. Call your
session service in its `submit` action.

## Phone mode

This shell has no navigation, so it has no drawer and no tab bar. Below the `lg` breakpoint, the
brand panel hides and the form has the full width of the screen. The inputs and the buttons are
44px tall.

## Glass

This shell has no bar and no pane of navigation, so it has no material. It looks the same with
glass on. The brand panel is content, and content stays opaque. See
[Materials](/getting-started/materials.md).

## With the router

This page has no navigation, so only its links change. Replace each with a `LinkTo`:

```gts
<LinkTo @route="sign-up">Sign up</LinkTo>
```

## Accessibility

- The page has one `<main>`, the form half, and one `<h1>`, the form's heading.
- The brand panel is an `<aside>` with a name. The page has no `<nav>` and no skip link,
  because there is nothing to skip.
- Each input has a label, and both are `required`. The browser asks for them before the form
  submits.
- The line that shows after the form submits is a `role="status"`, so a screen reader says it.

## Testing

The shell's test uses `AppShellHarness` as the base of a page object, with `InputHarness` and
`ButtonHarness` (see its Test tab). It covers the two halves, the form on a phone at 375px, the
right-to-left layout, and that the shell has no material.
