import { FolderCode } from 'lucide'
import { Button, Empty, Icon } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'
import { on } from '@ember/modifier'

export const story = {
  name: 'Joinery/Empty',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    title: { type: 'string', label: 'Title', defaultValue: 'No Projects Yet' },
    description: {
      type: 'string',
      label: 'Description',
      defaultValue:
        "You haven't created any projects yet. Get started by creating your first project.",
      multiline: true,
    },
    mediaVariant: {
      type: 'select',
      label: 'Media variant',
      defaultValue: 'icon',
      options: ['default', 'icon'],
    },
    showActions: { type: 'boolean', label: 'Show actions', defaultValue: true },
  }),
  actions: createStoryActions({
    onCreate: () => 'create project',
    onImport: () => 'import project',
  }),
}

export const template = <template>
  <Empty style="max-width: 480px" as |e|>
    <e.Header>
      <e.Media @variant={{story.props.mediaVariant}}>
        <Icon @icon={{FolderCode}} />
      </e.Media>
      <e.Title>{{story.props.title}}</e.Title>
      <e.Description>{{story.props.description}}</e.Description>
    </e.Header>
    {{#if story.props.showActions}}
      <e.Content style="flex-direction: row; justify-content: center; gap: 8px">
        <Button {{on "click" story.actions.onCreate}}>Create Project</Button>
        <Button @variant="outline" {{on "click" story.actions.onImport}}>Import Project</Button>
      </e.Content>
    {{/if}}
  </Empty>
</template>
