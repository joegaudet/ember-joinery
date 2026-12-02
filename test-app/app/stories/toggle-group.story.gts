import { Bold, Italic, Underline } from 'lucide'
import { Icon, ToggleGroup } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Toggle Group',
  props: createStoryProps({
    type: {
      type: 'select',
      label: 'Type',
      defaultValue: 'multiple',
      options: ['single', 'multiple'],
    },
    variant: {
      type: 'select',
      label: 'Variant',
      defaultValue: 'outline',
      options: ['default', 'outline'],
    },
    size: {
      type: 'select',
      label: 'Size',
      defaultValue: 'default',
      options: ['default', 'sm', 'lg'],
    },
    spacing: { type: 'number', label: 'Spacing', defaultValue: 0, min: 0, max: 8 },
    orientation: {
      type: 'select',
      label: 'Orientation',
      defaultValue: 'horizontal',
      options: ['horizontal', 'vertical'],
    },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
  }),
  actions: createStoryActions({
    onValueChange: (value: string | string[]) => `value: ${String(value)}`,
  }),
}

export const template = <template>
  <ToggleGroup
    @type={{story.props.type}}
    @variant={{story.props.variant}}
    @size={{story.props.size}}
    @spacing={{story.props.spacing}}
    @orientation={{story.props.orientation}}
    @disabled={{story.props.disabled}}
    @onValueChange={{story.actions.onValueChange}}
    aria-label="Text formatting"
    as |g|
  >
    <g.Item @value="bold" aria-label="Toggle bold"><Icon @icon={{Bold}} /></g.Item>
    <g.Item @value="italic" aria-label="Toggle italic"><Icon @icon={{Italic}} /></g.Item>
    <g.Item @value="underline" aria-label="Toggle underline"><Icon @icon={{Underline}} /></g.Item>
  </ToggleGroup>
</template>
