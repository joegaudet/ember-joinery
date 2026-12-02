import { Button, Input, Label, Popover } from '@ember-joinery/ember'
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
  modal: { type: 'boolean', label: 'Modal', defaultValue: false },
})

export const story = {
  name: 'Joinery/Popover',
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
  <Popover
    @open={{story.props.open}}
    @onOpenChange={{story.actions.onOpenChange}}
    @modal={{story.props.modal}}
    as |popover|
  >
    <Button @variant="outline" {{popover.trigger}}>Open popover</Button>
    <popover.Content @side={{story.props.side}} @align={{story.props.align}} style="width: 280px">
      <div style="display: grid; gap: 12px">
        <strong>Dimensions</strong>
        <div style="display: grid; grid-template-columns: 1fr 2fr; align-items: center; gap: 8px">
          <Label for="popover-story-width">Width</Label>
          <Input id="popover-story-width" @defaultValue="100%" />
          <Label for="popover-story-height">Height</Label>
          <Input id="popover-story-height" @defaultValue="25px" />
        </div>
      </div>
    </popover.Content>
  </Popover>
</template>
