import { on } from '@ember/modifier'
import { Button, Toaster, toast } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  title: { type: 'string', label: 'Title', defaultValue: 'Event has been created' },
  description: {
    type: 'string',
    label: 'Description',
    defaultValue: 'Sunday, December 03, 2023 at 9:00 AM',
  },
  type: {
    type: 'select',
    label: 'Type',
    defaultValue: 'default',
    options: ['default', 'success', 'info', 'warning', 'error', 'loading'],
  },
  position: {
    type: 'select',
    label: 'Position',
    defaultValue: 'bottom-right',
    options: [
      'top-left',
      'top-center',
      'top-right',
      'bottom-left',
      'bottom-center',
      'bottom-right',
    ],
  },
  richColors: { type: 'boolean', label: 'Rich colors', defaultValue: false },
  closeButton: { type: 'boolean', label: 'Close button', defaultValue: false },
  expand: { type: 'boolean', label: 'Expand', defaultValue: false },
  duration: { type: 'number', label: 'Duration (ms)', defaultValue: 4000, min: 500, max: 60000 },
})

const actions = createStoryActions({
  onUndo: () => 'undo',
})

export const story = {
  name: 'Joinery/Toaster',
  props,
  actions,
}

const showToast = () => {
  const options = {
    description: props.description,
    action: { label: 'Undo', onClick: actions.onUndo },
  }
  if (props.type === 'default') toast(props.title, options)
  else toast[props.type](props.title, options)
}

export const template = <template>
  <Button @variant="outline" {{on "click" showToast}}>Show Toast</Button>
  <Toaster
    @position={{story.props.position}}
    @richColors={{story.props.richColors}}
    @closeButton={{story.props.closeButton}}
    @expand={{story.props.expand}}
    @duration={{story.props.duration}}
  />
</template>
