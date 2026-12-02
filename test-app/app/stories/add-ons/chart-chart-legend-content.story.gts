import { ChartLegendContent } from '@ember-joinery/chart'
import { createStoryProps } from '@jig-ts/ember'
import { legendPayload, monthlyConfig } from './chart-data.ts'

// The legend's content as a chart draws it, here drawn alone with two series.
export const story = {
  name: 'Joinery Add-ons/Chart/Chart Legend Content',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    verticalAlign: {
      type: 'select',
      label: 'Vertical align',
      defaultValue: 'bottom',
      options: ['top', 'middle', 'bottom'],
    },
    hideIcon: { type: 'boolean', label: 'Hide icon', defaultValue: false },
  }),
}

export const template = <template>
  <ChartLegendContent
    @payload={{legendPayload}}
    @config={{monthlyConfig}}
    @verticalAlign={{story.props.verticalAlign}}
    @hideIcon={{story.props.hideIcon}}
  />
</template>
