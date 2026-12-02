import { Button, Dialog, Input, Label } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  open: { type: 'boolean', label: 'Open', defaultValue: false },
  modal: { type: 'boolean', label: 'Modal', defaultValue: true },
  title: { type: 'string', label: 'Title', defaultValue: 'Edit profile' },
  description: {
    type: 'string',
    label: 'Description',
    defaultValue: "Make changes to your profile here. Click save when you're done.",
    multiline: true,
  },
  showCloseButton: { type: 'boolean', label: 'Close button', defaultValue: true },
})

export const story = {
  name: 'Joinery/Dialog',
  props,
  actions: createStoryActions({
    onOpenChange: (open: boolean) => {
      props.open = open
      return `open: ${open}`
    },
  }),
}

export const template = <template>
  <Dialog
    @open={{story.props.open}}
    @modal={{story.props.modal}}
    @onOpenChange={{story.actions.onOpenChange}}
    as |d|
  >
    <Button @variant="outline" {{d.trigger}}>Open Dialog</Button>
    <d.Content @showCloseButton={{story.props.showCloseButton}}>
      <d.Header>
        <d.Title>{{story.props.title}}</d.Title>
        <d.Description>{{story.props.description}}</d.Description>
      </d.Header>
      <div style="display: grid; gap: 0.5rem;">
        <Label for="story-dialog-name">Name</Label>
        <Input id="story-dialog-name" @defaultValue="Pedro Duarte" />
      </div>
      <d.Footer>
        <Button @variant="outline" {{d.close}}>Cancel</Button>
        <Button {{d.close}}>Save changes</Button>
      </d.Footer>
    </d.Content>
  </Dialog>
</template>
