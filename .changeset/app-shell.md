---
'@ember-joinery/ember': minor
'@ember-joinery/test-support': minor
---

`AppShell`: the frame of an app. It yields a header, a sidebar, the content, an aside and a
footer, each a landmark, and starts with a link that skips to the content. `@layout="alt"` runs
the sidebar the full height, and `@fullscreen` makes only the content scroll, below bars that
are materials. `AppShellHarness` drives it.
