import { Bell, Heart, Search, Trash2 } from 'lucide'
import { Icon } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

const icons = { Search, Bell, Heart, Trash2 }
const iconOf = (name: keyof typeof icons) => icons[name]

export const story = {
  name: 'Joinery/Icon',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    icon: {
      type: 'select',
      label: 'Icon',
      defaultValue: 'Heart',
      options: ['Search', 'Bell', 'Heart', 'Trash2'],
    },
    size: { type: 'number', label: 'Size', defaultValue: 48, min: 8, max: 128 },
    color: { type: 'string', label: 'Color', defaultValue: 'currentColor' },
    strokeWidth: {
      type: 'number',
      label: 'Stroke width',
      defaultValue: 2,
      min: 0.5,
      max: 4,
      step: 0.5,
    },
    absoluteStrokeWidth: { type: 'boolean', label: 'Absolute stroke width', defaultValue: false },
    label: {
      type: 'string',
      label: 'Label',
      defaultValue: 'Favourite',
      description: 'Names the icon for assistive technology. Empty hides it.',
    },
  }),
}

export const template = <template>
  <Icon
    @icon={{iconOf story.props.icon}}
    @size={{story.props.size}}
    @color={{story.props.color}}
    @strokeWidth={{story.props.strokeWidth}}
    @absoluteStrokeWidth={{story.props.absoluteStrokeWidth}}
    @label={{story.props.label}}
  />
</template>
