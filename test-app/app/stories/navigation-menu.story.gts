import { NavigationMenu, navigationMenuTriggerStyle } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const items = ['closed', 'getting-started', 'components'] as const
type OpenItem = (typeof items)[number]
const isOpenItem = (value: string): value is OpenItem =>
  (items as readonly string[]).includes(value)
// The menu's value is '' while every item is closed; the control shows that as 'closed'.
const menuValue = (open: OpenItem) => (open === 'closed' ? '' : open)

const props = createStoryProps({
  open: { type: 'select', label: 'Open item', defaultValue: 'getting-started', options: items },
  orientation: {
    type: 'select',
    label: 'Orientation',
    defaultValue: 'horizontal',
    options: ['horizontal', 'vertical'],
  },
  delayDuration: { type: 'number', label: 'Delay (ms)', defaultValue: 200, min: 0 },
})

export const story = {
  name: 'Joinery/Navigation Menu',
  props,
  actions: createStoryActions({
    onValueChange: (value: string) => {
      const open = value || 'closed'
      if (isOpenItem(open)) props.open = open
      return `value: ${value || '(closed)'}`
    },
  }),
}

const linkStyle = 'display: flex; flex-direction: column; gap: 4px'

export const template = <template>
  <div style="padding-bottom: 260px">
    <NavigationMenu
      @value={{menuValue story.props.open}}
      @onValueChange={{story.actions.onValueChange}}
      @orientation={{story.props.orientation}}
      @delayDuration={{story.props.delayDuration}}
      as |n|
    >
      <n.List>
        <n.Item @value="getting-started" as |item|>
          <item.Trigger>Getting started</item.Trigger>
          <item.Content>
            <ul style="width: 360px; list-style: none; margin: 0; padding: 0">
              <li>
                <n.Link href="#">
                  <div style={{linkStyle}}>
                    <strong>Introduction</strong>
                    <span>Re-usable components built with Tailwind CSS.</span>
                  </div>
                </n.Link>
              </li>
              <li>
                <n.Link href="#">
                  <div style={{linkStyle}}>
                    <strong>Installation</strong>
                    <span>How to install dependencies and structure your app.</span>
                  </div>
                </n.Link>
              </li>
            </ul>
          </item.Content>
        </n.Item>
        <n.Item @value="components" as |item|>
          <item.Trigger>Components</item.Trigger>
          <item.Content>
            <ul style="width: 360px; list-style: none; margin: 0; padding: 0">
              <li>
                <n.Link href="#">
                  <div style={{linkStyle}}>
                    <strong>Hover Card</strong>
                    <span>For sighted users to preview content behind a link.</span>
                  </div>
                </n.Link>
              </li>
              <li>
                <n.Link href="#">
                  <div style={{linkStyle}}>
                    <strong>Progress</strong>
                    <span>Shows how far a task has got.</span>
                  </div>
                </n.Link>
              </li>
            </ul>
          </item.Content>
        </n.Item>
        <n.Item>
          <n.Link href="#" class={{(navigationMenuTriggerStyle)}}>Docs</n.Link>
        </n.Item>
      </n.List>
    </NavigationMenu>
  </div>
</template>
