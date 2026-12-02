import { ChartTooltipContent } from '@ember-joinery/chart'
import { createStoryProps } from '@jig-ts/ember'
import { monthlyConfig, tooltipPayload } from './chart-data.ts'

// The tooltip's content as a chart draws it on hover, here drawn alone with January's entries.
export const story = {
  name: 'Joinery Add-ons/Chart/Chart Tooltip Content',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'January' },
    indicator: {
      type: 'select',
      label: 'Indicator',
      defaultValue: 'dot',
      options: ['dot', 'line', 'dashed'],
    },
    hideLabel: { type: 'boolean', label: 'Hide label', defaultValue: false },
    hideIndicator: { type: 'boolean', label: 'Hide indicator', defaultValue: false },
  }),
}

export const template = <template>
  <ChartTooltipContent
    @active={{true}}
    @payload={{tooltipPayload}}
    @label={{story.props.label}}
    @config={{monthlyConfig}}
    @indicator={{story.props.indicator}}
    @hideLabel={{story.props.hideLabel}}
    @hideIndicator={{story.props.hideIndicator}}
  />
</template>
