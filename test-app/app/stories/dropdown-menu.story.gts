import { Button, DropdownMenu } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  open: { type: 'boolean', label: 'Open', defaultValue: false },
  modal: { type: 'boolean', label: 'Modal', defaultValue: true },
  align: {
    type: 'select',
    label: 'Align',
    defaultValue: 'start',
    options: ['start', 'center', 'end'],
  },
  side: {
    type: 'select',
    label: 'Side',
    defaultValue: 'bottom',
    options: ['top', 'right', 'bottom', 'left'],
  },
})

export const story = {
  name: 'Joinery/Dropdown Menu',
  props,
  actions: createStoryActions({
    onOpenChange: (open: boolean) => {
      props.open = open
      return `open: ${open}`
    },
    onProfile: () => 'profile',
    onBilling: () => 'billing',
    onLogOut: () => 'log out',
  }),
}

export const template = <template>
  <DropdownMenu
    @open={{story.props.open}}
    @modal={{story.props.modal}}
    @onOpenChange={{story.actions.onOpenChange}}
    as |m|
  >
    <Button @variant="outline" {{m.trigger}}>Open</Button>
    <m.Content @align={{story.props.align}} @side={{story.props.side}}>
      <m.Group>
        <m.Label>My Account</m.Label>
        <m.Item @onSelect={{story.actions.onProfile}}>
          Profile
          <m.Shortcut>⇧⌘P</m.Shortcut>
        </m.Item>
        <m.Item @onSelect={{story.actions.onBilling}}>
          Billing
          <m.Shortcut>⌘B</m.Shortcut>
        </m.Item>
      </m.Group>
      <m.Separator />
      <m.Group>
        <m.Item>Team</m.Item>
        <m.Sub as |s|>
          <s.Trigger>Invite users</s.Trigger>
          <s.Content>
            <m.Item>Email</m.Item>
            <m.Item>Message</m.Item>
          </s.Content>
        </m.Sub>
        <m.Item @disabled={{true}}>API</m.Item>
      </m.Group>
      <m.Separator />
      <m.Item @onSelect={{story.actions.onLogOut}}>
        Log out
        <m.Shortcut>⇧⌘Q</m.Shortcut>
      </m.Item>
    </m.Content>
  </DropdownMenu>
</template>
