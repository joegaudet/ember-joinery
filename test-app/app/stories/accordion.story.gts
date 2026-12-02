import { Accordion } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Accordion',
  props: createStoryProps({
    collapsible: { type: 'boolean', label: 'Collapsible', defaultValue: true },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
    orientation: {
      type: 'select',
      label: 'Orientation',
      defaultValue: 'vertical',
      options: ['vertical', 'horizontal'],
    },
  }),
  actions: createStoryActions({
    onValueChange: (value: string) => `value: ${value}`,
  }),
}

export const template = <template>
  <div style="max-width: 32rem;">
    <Accordion
      @type="single"
      @defaultValue="shipping"
      @collapsible={{story.props.collapsible}}
      @disabled={{story.props.disabled}}
      @orientation={{story.props.orientation}}
      @onValueChange={{story.actions.onValueChange}}
      as |accordion|
    >
      <accordion.Item @value="shipping" as |item|>
        <item.Trigger>What are your shipping options?</item.Trigger>
        <item.Content>We offer standard (5-7 days), express (2-3 days), and overnight shipping.</item.Content>
      </accordion.Item>
      <accordion.Item @value="returns" as |item|>
        <item.Trigger>What is your return policy?</item.Trigger>
        <item.Content>Returns accepted within 30 days. Items must be unused and in original
          packaging.</item.Content>
      </accordion.Item>
      <accordion.Item @value="support" as |item|>
        <item.Trigger>How can I contact customer support?</item.Trigger>
        <item.Content>Reach us via email, live chat, or phone. We respond within 24 hours.</item.Content>
      </accordion.Item>
    </Accordion>
  </div>
</template>
