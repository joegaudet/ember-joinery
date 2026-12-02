import { Button, HoverCard } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  open: { type: 'boolean', label: 'Open', defaultValue: true },
  side: {
    type: 'select',
    label: 'Side',
    defaultValue: 'bottom',
    options: ['top', 'right', 'bottom', 'left'],
  },
  align: {
    type: 'select',
    label: 'Align',
    defaultValue: 'center',
    options: ['start', 'center', 'end'],
  },
  openDelay: { type: 'number', label: 'Open delay (ms)', defaultValue: 700, min: 0 },
  closeDelay: { type: 'number', label: 'Close delay (ms)', defaultValue: 300, min: 0 },
})

export const story = {
  name: 'Joinery/Hover Card',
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
  <HoverCard
    @open={{story.props.open}}
    @onOpenChange={{story.actions.onOpenChange}}
    @openDelay={{story.props.openDelay}}
    @closeDelay={{story.props.closeDelay}}
    as |h|
  >
    <Button @variant="link" {{h.trigger}}>Hover Here</Button>
    <h.Content @side={{story.props.side}} @align={{story.props.align}} style="width: 256px">
      <div style="display: flex; flex-direction: column; gap: 2px">
        <strong>@nextjs</strong>
        <div>The React Framework – created and maintained by @vercel.</div>
        <small>Joined December 2021</small>
      </div>
    </h.Content>
  </HoverCard>
</template>
