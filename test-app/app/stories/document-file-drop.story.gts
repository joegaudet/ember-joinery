import { Upload } from 'lucide'
import { DocumentFileDrop, Icon } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Document File Drop',
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'Drop the file anywhere on the page' },
    accept: {
      type: 'string',
      label: 'Accept',
      defaultValue: '',
      description: 'For example image/*,.pdf',
    },
    multiple: { type: 'boolean', label: 'Multiple', defaultValue: false },
  }),
  actions: createStoryActions({
    onFiles: (files: File[]) => `files: ${files.map(file => file.name).join(', ')}`,
  }),
}

export const template = <template>
  {{! The overlay renders only while a file is dragged over the page. }}
  <p style="margin: 0;">Drag a file from your computer anywhere over this page. The overlay shows
    while you drag.</p>
  <DocumentFileDrop
    @onFiles={{story.actions.onFiles}}
    @accept={{story.props.accept}}
    @multiple={{story.props.multiple}}
  >
    <Icon @icon={{Upload}} />
    {{story.props.label}}
  </DocumentFileDrop>
</template>
