import { Badge } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Badge',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'Badge' },
    variant: {
      type: 'select',
      label: 'Variant',
      defaultValue: 'default',
      options: ['default', 'secondary', 'destructive', 'outline', 'ghost', 'link'],
    },
  }),
}

export const template = <template>
  <Badge @variant={{story.props.variant}}>{{story.props.label}}</Badge>
</template>
