---
'@ember-joinery/ember': minor
'@ember-joinery/primitives': minor
'@ember-joinery/test-support': minor
---

Shells get a toolbar rail for the iPhone Duo outer screen. `AppShell`, `WindowFrame` (with `@fill`), `SplitView` and `Inspector` take `@toolbar` (`auto`, `on` or `off`) and yield `Toolbar` and `hasToolbar`. On a screen with a system rail, the outermost shell that asks for a rail renders it at the right. `<ShellToolbarItems>` puts a page's main actions in the rail, or in place when there is no rail. The guide's shells use it.

- `@ember-joinery/primitives/system-rail`: `systemRail()` and `isRailInset()`. The rail is the safe area at the right that Safari gives on the Duo, in portrait and in landscape.
- `@ember-joinery/primitives/dom-context`: `provided(node, key)` reads a provider's data from code.
- `@ember-joinery/test-support`: `ShellToolbarHarness`, `setupSystemRail(hooks)`, and `hasShellToolbar` and `shellToolbar` on the four shell harnesses.
- A fullscreen `AppShell` gives `<html>` its background and no overscroll bounce.
