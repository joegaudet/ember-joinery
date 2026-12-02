import { on } from '@ember/modifier'
import { Button, Card } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Card',
  props: createStoryProps({
    size: { type: 'select', label: 'Size', defaultValue: 'default', options: ['default', 'sm'] },
    title: { type: 'string', label: 'Title', defaultValue: 'Project update' },
    description: {
      type: 'string',
      label: 'Description',
      defaultValue: 'Deployed to production 2 hours ago.',
    },
    content: {
      type: 'string',
      label: 'Content',
      defaultValue: 'All checks passed. The new release is live for every user in every region.',
      multiline: true,
    },
    showAction: { type: 'boolean', label: 'Header action', defaultValue: true },
    showFooter: { type: 'boolean', label: 'Footer', defaultValue: true },
  }),
  actions: createStoryActions({
    onView: () => 'view',
    onShare: () => 'share',
  }),
}

export const template = <template>
  <Card @size={{story.props.size}} style="max-width: 24rem;" as |c|>
    <c.Header>
      <c.Title>{{story.props.title}}</c.Title>
      <c.Description>{{story.props.description}}</c.Description>
      {{#if story.props.showAction}}
        <c.Action>
          <Button @variant="link" {{on "click" story.actions.onShare}}>Share</Button>
        </c.Action>
      {{/if}}
    </c.Header>
    <c.Content>
      <p>{{story.props.content}}</p>
    </c.Content>
    {{#if story.props.showFooter}}
      <c.Footer>
        <Button {{on "click" story.actions.onView}}>View deployment</Button>
      </c.Footer>
    {{/if}}
  </Card>
</template>
