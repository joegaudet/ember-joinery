import { on } from '@ember/modifier'
import { Button } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Button',
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'Save changes' },
    variant: {
      type: 'select',
      label: 'Variant',
      defaultValue: 'default',
      options: ['default', 'secondary', 'destructive', 'outline', 'ghost', 'link'],
    },
    size: {
      type: 'select',
      label: 'Size',
      defaultValue: 'default',
      options: ['default', 'xs', 'sm', 'lg'],
    },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
  }),
  actions: createStoryActions({
    onClick: () => 'clicked',
  }),
}

export const template = <template>
  <Button
    @variant={{story.props.variant}}
    @size={{story.props.size}}
    disabled={{story.props.disabled}}
    {{on "click" story.actions.onClick}}
  >{{story.props.label}}</Button>
</template>
