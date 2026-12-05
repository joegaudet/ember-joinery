---
'@ember-joinery/chart': minor
---

`ChartContainer` yields `Series`. Declare each key of the chart in the template:
`<chart.Series @key="desktop" @label="Desktop" @color="var(--chart-1)" />`. A declaration gives
the label, the colour (`@color`, or `@theme` with a light and a dark colour) and the icon of its
key, as one entry of `ChartConfig` does. `@config` is now optional. With `@config` and
declarations, a declaration replaces the entry of its key. The tooltip, the legend and the pie
read the merged config. `ChartContainer` now renders its colour style after its block. Declare
the series before the chart.
