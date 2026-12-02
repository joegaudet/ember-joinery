import { Calculator, Calendar, CreditCard, Settings, Smile, User } from 'lucide'
import { Command, Icon } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Command',
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'Command menu' },
    placeholder: {
      type: 'string',
      label: 'Placeholder',
      defaultValue: 'Type a command or search...',
    },
    loop: { type: 'boolean', label: 'Loop', defaultValue: false },
    shouldFilter: { type: 'boolean', label: 'Filter', defaultValue: true },
  }),
  actions: createStoryActions({
    onSelect: (value: string) => `select: ${value}`,
  }),
}

export const template = <template>
  <Command
    @label={{story.props.label}}
    @loop={{story.props.loop}}
    @shouldFilter={{story.props.shouldFilter}}
    @onSelect={{story.actions.onSelect}}
    style="max-width: 24rem; border: 1px solid #e4e4e7; border-radius: 0.5rem;"
    as |c|
  >
    <c.Input placeholder={{story.props.placeholder}} aria-label={{story.props.placeholder}} />
    <c.List>
      <c.Empty>No results found.</c.Empty>
      <c.Group @heading="Suggestions">
        <c.Item>
          <Icon @icon={{Calendar}} />
          <span>Calendar</span>
        </c.Item>
        <c.Item>
          <Icon @icon={{Smile}} />
          <span>Search Emoji</span>
        </c.Item>
        <c.Item @disabled={{true}}>
          <Icon @icon={{Calculator}} />
          <span>Calculator</span>
        </c.Item>
      </c.Group>
      <c.Separator />
      <c.Group @heading="Settings">
        <c.Item>
          <Icon @icon={{User}} />
          <span>Profile</span>
          <c.Shortcut>⌘P</c.Shortcut>
        </c.Item>
        <c.Item>
          <Icon @icon={{CreditCard}} />
          <span>Billing</span>
          <c.Shortcut>⌘B</c.Shortcut>
        </c.Item>
        <c.Item>
          <Icon @icon={{Settings}} />
          <span>Settings</span>
          <c.Shortcut>⌘S</c.Shortcut>
        </c.Item>
      </c.Group>
    </c.List>
  </Command>
</template>
