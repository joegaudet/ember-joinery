import { on } from '@ember/modifier'
import { Button, ButtonGroup } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Button Group',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    orientation: {
      type: 'select',
      label: 'Orientation',
      defaultValue: 'horizontal',
      options: ['horizontal', 'vertical'],
    },
    size: {
      type: 'select',
      label: 'Button size',
      defaultValue: 'default',
      options: ['default', 'xs', 'sm', 'lg'],
    },
    separator: { type: 'boolean', label: 'Separator', defaultValue: false },
    text: { type: 'boolean', label: 'Text addon', defaultValue: false },
  }),
  actions: createStoryActions({
    onArchive: () => 'archive',
    onReport: () => 'report',
    onSnooze: () => 'snooze',
  }),
}

export const template = <template>
  <ButtonGroup @orientation={{story.props.orientation}} aria-label="Message actions" as |g|>
    {{#if story.props.text}}
      <g.Text>Inbox</g.Text>
    {{/if}}
    <Button
      @variant="outline"
      @size={{story.props.size}}
      {{on "click" story.actions.onArchive}}
    >Archive</Button>
    {{#if story.props.separator}}
      <g.Separator />
    {{/if}}
    <Button
      @variant="outline"
      @size={{story.props.size}}
      {{on "click" story.actions.onReport}}
    >Report</Button>
    {{#if story.props.separator}}
      <g.Separator />
    {{/if}}
    <Button
      @variant="outline"
      @size={{story.props.size}}
      {{on "click" story.actions.onSnooze}}
    >Snooze</Button>
  </ButtonGroup>
</template>
