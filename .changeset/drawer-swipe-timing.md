---
'@ember-joinery/test-support': patch
---

`DrawerHarness.swipe()` sends its pointer events with no wait between them. The drawer measures a
flick with the wall clock, so on a slow machine the old waits could make a swipe too slow to close
it. `drag()` with `duration: 0` now also sends every event at once.
