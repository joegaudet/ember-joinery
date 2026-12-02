import { on } from '@ember/modifier'
import { FileText, X } from 'lucide'
import { Attachment, Icon } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Attachment',
  props: createStoryProps({
    state: {
      type: 'select',
      label: 'State',
      defaultValue: 'idle',
      options: ['idle', 'uploading', 'processing', 'error', 'done'],
    },
    size: {
      type: 'select',
      label: 'Size',
      defaultValue: 'default',
      options: ['default', 'sm', 'xs'],
    },
    orientation: {
      type: 'select',
      label: 'Orientation',
      defaultValue: 'horizontal',
      options: ['horizontal', 'vertical'],
    },
    fileName: { type: 'string', label: 'File name', defaultValue: 'market-research.pdf' },
    meta: { type: 'string', label: 'Description', defaultValue: 'PDF · 1.8 MB' },
  }),
  actions: createStoryActions({
    onRemove: () => 'remove',
  }),
}

export const template = <template>
  <div style="width: 24rem;">
    <Attachment
      @state={{story.props.state}}
      @size={{story.props.size}}
      @orientation={{story.props.orientation}}
      style="width: 100%;"
      as |at|
    >
      <at.Media>
        <Icon @icon={{FileText}} />
      </at.Media>
      <at.Content>
        <at.Title>{{story.props.fileName}}</at.Title>
        <at.Description>{{story.props.meta}}</at.Description>
      </at.Content>
      <at.Actions>
        <at.Action
          aria-label="Remove {{story.props.fileName}}"
          {{on "click" story.actions.onRemove}}
        >
          <Icon @icon={{X}} />
        </at.Action>
      </at.Actions>
    </Attachment>
  </div>
</template>
