import { GitBranch } from 'lucide'
import { Icon, Marker } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Marker',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    text: { type: 'string', label: 'Text', defaultValue: 'Switched to a new branch' },
    variant: {
      type: 'select',
      label: 'Variant',
      defaultValue: 'default',
      options: ['default', 'separator', 'border'],
    },
    showIcon: { type: 'boolean', label: 'Show icon', defaultValue: true },
  }),
}

export const template = <template>
  <Marker @variant={{story.props.variant}} style="width: 400px" as |m|>
    {{#if story.props.showIcon}}
      <m.Icon>
        <Icon @icon={{GitBranch}} />
      </m.Icon>
    {{/if}}
    <m.Content>{{story.props.text}}</m.Content>
  </Marker>
</template>
