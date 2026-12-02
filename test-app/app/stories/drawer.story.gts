import { Button, Drawer } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  open: { type: 'boolean', label: 'Open', defaultValue: false },
  direction: {
    type: 'select',
    label: 'Direction',
    defaultValue: 'bottom',
    options: ['top', 'right', 'bottom', 'left'],
  },
  dismissible: { type: 'boolean', label: 'Dismissible', defaultValue: true },
  title: { type: 'string', label: 'Title', defaultValue: 'Move Goal' },
  description: {
    type: 'string',
    label: 'Description',
    defaultValue: 'Set your daily activity goal.',
  },
})

export const story = {
  name: 'Joinery/Drawer',
  props,
  actions: createStoryActions({
    onOpenChange: (open: boolean) => {
      props.open = open
      return `open: ${open}`
    },
  }),
}

export const template = <template>
  <Drawer
    @open={{story.props.open}}
    @onOpenChange={{story.actions.onOpenChange}}
    @direction={{story.props.direction}}
    @dismissible={{story.props.dismissible}}
    as |d|
  >
    <Button @variant="outline" {{d.trigger}}>Open Drawer</Button>
    <d.Content>
      <div style="margin: 0 auto; width: 100%; max-width: 24rem;">
        <d.Header>
          <d.Title>{{story.props.title}}</d.Title>
          <d.Description>{{story.props.description}}</d.Description>
        </d.Header>
        <p style="text-align: center; font-size: 3rem; font-weight: 700; margin: 1rem 0;">350</p>
        <d.Footer>
          <Button {{d.close}}>Submit</Button>
          <Button @variant="outline" {{d.close}}>Cancel</Button>
        </d.Footer>
      </div>
    </d.Content>
  </Drawer>
</template>
