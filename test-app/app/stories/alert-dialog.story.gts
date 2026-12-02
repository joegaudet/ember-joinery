import { AlertDialog, Button } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  open: { type: 'boolean', label: 'Open', defaultValue: false },
  size: { type: 'select', label: 'Size', defaultValue: 'default', options: ['default', 'sm'] },
  title: { type: 'string', label: 'Title', defaultValue: 'Are you absolutely sure?' },
  description: {
    type: 'string',
    label: 'Description',
    defaultValue: 'This action cannot be undone. This will permanently delete your account.',
    multiline: true,
  },
  actionVariant: {
    type: 'select',
    label: 'Action variant',
    defaultValue: 'default',
    options: ['default', 'destructive'],
  },
})

export const story = {
  name: 'Joinery/Alert Dialog',
  props,
  actions: createStoryActions({
    onOpenChange: (open: boolean) => {
      props.open = open
      return `open: ${open}`
    },
  }),
}

export const template = <template>
  <AlertDialog @open={{story.props.open}} @onOpenChange={{story.actions.onOpenChange}} as |d|>
    <Button @variant="outline" {{d.trigger}}>Show Dialog</Button>
    <d.Content @size={{story.props.size}}>
      <d.Header>
        <d.Title>{{story.props.title}}</d.Title>
        <d.Description>{{story.props.description}}</d.Description>
      </d.Header>
      <d.Footer>
        <d.Cancel>Cancel</d.Cancel>
        <d.Action @variant={{story.props.actionVariant}}>Continue</d.Action>
      </d.Footer>
    </d.Content>
  </AlertDialog>
</template>
