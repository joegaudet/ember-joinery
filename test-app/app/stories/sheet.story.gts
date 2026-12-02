import { Button, Input, Label, Sheet } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  open: { type: 'boolean', label: 'Open', defaultValue: false },
  side: {
    type: 'select',
    label: 'Side',
    defaultValue: 'right',
    options: ['top', 'right', 'bottom', 'left'],
  },
  showCloseButton: { type: 'boolean', label: 'Show close button', defaultValue: true },
  modal: { type: 'boolean', label: 'Modal', defaultValue: true },
  title: { type: 'string', label: 'Title', defaultValue: 'Edit profile' },
  description: {
    type: 'string',
    label: 'Description',
    defaultValue: "Make changes to your profile here. Click save when you're done.",
  },
})

export const story = {
  name: 'Joinery/Sheet',
  props,
  actions: createStoryActions({
    onOpenChange: (open: boolean) => {
      props.open = open
      return `open: ${open}`
    },
  }),
}

export const template = <template>
  <Sheet
    @open={{story.props.open}}
    @onOpenChange={{story.actions.onOpenChange}}
    @modal={{story.props.modal}}
    as |s|
  >
    <Button @variant="outline" {{s.trigger}}>Open</Button>
    <s.Content @side={{story.props.side}} @showCloseButton={{story.props.showCloseButton}}>
      <s.Header>
        <s.Title>{{story.props.title}}</s.Title>
        <s.Description>{{story.props.description}}</s.Description>
      </s.Header>
      <div style="display: grid; gap: 0.75rem; padding: 0 1rem;">
        <Label for="sheet-story-name">Name</Label>
        <Input id="sheet-story-name" @defaultValue="Pedro Duarte" />
      </div>
      <s.Footer>
        <Button type="submit">Save changes</Button>
        <Button @variant="outline" {{s.close}}>Close</Button>
      </s.Footer>
    </s.Content>
  </Sheet>
</template>
