import { ChartStyle, type ChartConfig } from '@ember-joinery/chart'
import { createStoryProps } from '@jig-ts/ember'

const colors = [
  'var(--chart-1)',
  'var(--chart-2)',
  'var(--chart-3)',
  'var(--chart-4)',
  'var(--chart-5)',
  '#0ea5e9',
  '#f97316',
]

const configFor = (desktop: string, mobile: string): ChartConfig => ({
  desktop: { label: 'Desktop', color: desktop },
  mobile: { label: 'Mobile', color: mobile },
})

export const story = {
  name: 'Joinery Add-ons/Chart/Chart Style',
  props: createStoryProps({
    desktopColor: {
      type: 'select',
      label: 'Desktop color',
      defaultValue: 'var(--chart-1)',
      options: colors,
    },
    mobileColor: {
      type: 'select',
      label: 'Mobile color',
      defaultValue: 'var(--chart-2)',
      options: colors,
    },
  }),
}

// ChartStyle alone: it sets --color-<key> on [data-chart=<id>], which the swatches read.
export const template = <template>
  <ChartStyle
    @id="story-chart-style"
    @config={{configFor story.props.desktopColor story.props.mobileColor}}
  />
  <ul
    data-chart="story-chart-style"
    style="display: flex; gap: 1.5rem; list-style: none; padding: 0;"
  >
    <li style="display: flex; align-items: center; gap: 0.5rem;">
      <span
        style="width: 2rem; height: 2rem; border-radius: 0.25rem; background: var(--color-desktop);"
      ></span>
      Desktop: var(--color-desktop)
    </li>
    <li style="display: flex; align-items: center; gap: 0.5rem;">
      <span
        style="width: 2rem; height: 2rem; border-radius: 0.25rem; background: var(--color-mobile);"
      ></span>
      Mobile: var(--color-mobile)
    </li>
  </ul>
</template>
