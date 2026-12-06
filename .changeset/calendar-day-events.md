---
'@ember-joinery/primitives': patch
'@ember-joinery/ember': patch
---

The days of a Calendar no longer read their day when an event comes. Other code can move focus
off a day while Ember records what that code reads. An example is the modifier of an inline
Formwright 4 field, which focuses its control after each change. Before, the blur listener of
the day read the day there. That code then ran again at each render of the calendar. On Ember
6.12, the next render asserted "You attempted to update `undefined`, but it had already been
used previously in the same computation".

`CalendarState` gets `dayEvents`, a modifier for the button of each day:
`{{this.state.dayEvents day}}`. It calls `clickDay`, `focusDay`, `blurDay` and `keyDay` with
the day that the modifier got. The styled and the headless Calendar use it in place of
`{{on "click" (fn this.state.clickDay day)}}` and the three other listeners. Markup of your own
that uses `CalendarState` can use it too.
