import { on } from '@ember/modifier'
import { BadgeCheck } from 'lucide'
import { Button, Icon, Item } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Item',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    title: { type: 'string', label: 'Title', defaultValue: 'Your profile has been verified.' },
    description: {
      type: 'string',
      label: 'Description',
      defaultValue: 'A simple item with title and description.',
    },
    variant: {
      type: 'select',
      label: 'Variant',
      defaultValue: 'outline',
      options: ['default', 'outline', 'muted'],
    },
    size: {
      type: 'select',
      label: 'Size',
      defaultValue: 'default',
      options: ['default', 'sm', 'xs'],
    },
    showMedia: { type: 'boolean', label: 'Show media', defaultValue: true },
    showAction: { type: 'boolean', label: 'Show action', defaultValue: true },
  }),
  actions: createStoryActions({
    onAction: () => 'action',
  }),
}

export const template = <template>
  <Item @variant={{story.props.variant}} @size={{story.props.size}} style="width: 420px" as |i|>
    {{#if story.props.showMedia}}
      <i.Media @variant="icon">
        <Icon @icon={{BadgeCheck}} />
      </i.Media>
    {{/if}}
    <i.Content>
      <i.Title>{{story.props.title}}</i.Title>
      <i.Description>{{story.props.description}}</i.Description>
    </i.Content>
    {{#if story.props.showAction}}
      <i.Actions>
        <Button @variant="outline" @size="sm" {{on "click" story.actions.onAction}}>Action</Button>
      </i.Actions>
    {{/if}}
  </Item>
</template>
