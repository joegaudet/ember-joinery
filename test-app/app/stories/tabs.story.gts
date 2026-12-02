import { Tabs } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  value: {
    type: 'select',
    label: 'Value',
    defaultValue: 'overview',
    options: ['overview', 'analytics', 'reports'],
  },
  variant: {
    type: 'select',
    label: 'List variant',
    defaultValue: 'default',
    options: ['default', 'line'],
  },
  orientation: {
    type: 'select',
    label: 'Orientation',
    defaultValue: 'horizontal',
    options: ['horizontal', 'vertical'],
  },
  activationMode: {
    type: 'select',
    label: 'Activation mode',
    defaultValue: 'automatic',
    options: ['automatic', 'manual'],
  },
  disableReports: { type: 'boolean', label: 'Disable Reports', defaultValue: false },
})

export const story = {
  name: 'Joinery/Tabs',
  props,
  actions: createStoryActions({
    onValueChange: (value: string, previous: string) => {
      props.value = value as typeof props.value
      return `value: ${value} (was ${previous})`
    },
  }),
}

export const template = <template>
  <Tabs
    @value={{story.props.value}}
    @onValueChange={{story.actions.onValueChange}}
    @orientation={{story.props.orientation}}
    @activationMode={{story.props.activationMode}}
    style="width: 400px;"
    as |t|
  >
    <t.List @variant={{story.props.variant}}>
      <t.Trigger @value="overview">Overview</t.Trigger>
      <t.Trigger @value="analytics">Analytics</t.Trigger>
      <t.Trigger @value="reports" @disabled={{story.props.disableReports}}>Reports</t.Trigger>
    </t.List>
    <t.Content @value="overview">You have 12 active projects and 3 pending tasks.</t.Content>
    <t.Content @value="analytics">Page views are up 25% compared to last month.</t.Content>
    <t.Content @value="reports">You have 5 reports ready and available to export.</t.Content>
  </Tabs>
</template>
