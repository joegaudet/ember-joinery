import { Button, Tooltip } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  open: { type: 'boolean', label: 'Open', defaultValue: true },
  content: { type: 'string', label: 'Content', defaultValue: 'Add to library' },
  side: {
    type: 'select',
    label: 'Side',
    defaultValue: 'top',
    options: ['top', 'right', 'bottom', 'left'],
  },
  align: {
    type: 'select',
    label: 'Align',
    defaultValue: 'center',
    options: ['start', 'center', 'end'],
  },
  sideOffset: { type: 'number', label: 'Side offset', defaultValue: 0, min: 0, max: 32 },
})

export const story = {
  name: 'Joinery/Tooltip',
  parameters: { layout: 'centered' },
  props,
  actions: createStoryActions({
    onOpenChange: (open: boolean) => {
      props.open = open
      return `open: ${open}`
    },
  }),
}

export const template = <template>
  <Tooltip @open={{story.props.open}} @onOpenChange={{story.actions.onOpenChange}} as |t|>
    <Button @variant="outline" {{t.trigger}}>Hover</Button>
    <t.Content
      @side={{story.props.side}}
      @align={{story.props.align}}
      @sideOffset={{story.props.sideOffset}}
    >
      <p style="margin: 0;">{{story.props.content}}</p>
    </t.Content>
  </Tooltip>
</template>
