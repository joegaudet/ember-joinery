import { Upload } from 'lucide'
import { FileDrop, Icon } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/File Drop',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    accept: { type: 'string', label: 'Accept', defaultValue: 'image/*' },
    multiple: { type: 'boolean', label: 'Multiple', defaultValue: true },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
  }),
  actions: createStoryActions({
    onFiles: (files: File[]) => `files: ${files.map(file => file.name).join(', ')}`,
  }),
}

export const template = <template>
  <FileDrop
    @accept={{story.props.accept}}
    @multiple={{story.props.multiple}}
    @disabled={{story.props.disabled}}
    @onFiles={{story.actions.onFiles}}
    style="width: 360px"
    as |zone|
  >
    <Icon @icon={{Upload}} />
    {{if zone.isDragging "Drop to upload" "Drag images here, or click to choose"}}
  </FileDrop>
</template>
