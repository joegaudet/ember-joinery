---
'@ember-joinery/ember': minor
---

The items of a `Questionnaire` register themselves. Without `@items`, the questionnaire reads
each `q.Item` (its name, `@required` and `@disabled`) and each `i.Choice` (its value and
`@disabled`) from its block, in template order. Progress, the actions and the shortcuts are
right from the first render, as with `@items`. `@items` stays, and it is the source when you give
it. In a server render, give `@items`: the items cannot declare themselves without a `document`.
