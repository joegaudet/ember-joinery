import { Menubar } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const menus = ['closed', 'file', 'edit', 'view'] as const
type OpenMenu = (typeof menus)[number]
const isOpenMenu = (value: string): value is OpenMenu =>
  (menus as readonly string[]).includes(value)
// The menubar's value is '' while every menu is closed; the control shows that as 'closed'.
const menubarValue = (open: OpenMenu) => (open === 'closed' ? '' : open)

const props = createStoryProps({
  open: { type: 'select', label: 'Open menu', defaultValue: 'file', options: menus },
  loop: { type: 'boolean', label: 'Loop', defaultValue: true },
  bookmarks: { type: 'boolean', label: 'Bookmarks Bar', defaultValue: false },
})

export const story = {
  name: 'Joinery/Menubar',
  props,
  actions: createStoryActions({
    onValueChange: (value: string) => {
      const open = value || 'closed'
      if (isOpenMenu(open)) props.open = open
      return `value: ${value || '(closed)'}`
    },
    onSelect: () => 'select',
    onBookmarksChange: (checked: boolean) => {
      props.bookmarks = checked
      return `bookmarks: ${checked}`
    },
  }),
}

export const template = <template>
  <div style="padding-bottom: 280px">
    <Menubar
      @value={{menubarValue story.props.open}}
      @onValueChange={{story.actions.onValueChange}}
      @loop={{story.props.loop}}
      style="width: 288px"
      as |bar|
    >
      <bar.Menu @value="file" as |m|>
        <m.Trigger>File</m.Trigger>
        <m.Content>
          <m.Group>
            <m.Item @onSelect={{story.actions.onSelect}}>
              New Tab
              <m.Shortcut>⌘T</m.Shortcut>
            </m.Item>
            <m.Item @onSelect={{story.actions.onSelect}}>
              New Window
              <m.Shortcut>⌘N</m.Shortcut>
            </m.Item>
            <m.Item @disabled={{true}}>New Incognito Window</m.Item>
          </m.Group>
          <m.Separator />
          <m.Group>
            <m.Item @onSelect={{story.actions.onSelect}}>
              Print...
              <m.Shortcut>⌘P</m.Shortcut>
            </m.Item>
          </m.Group>
        </m.Content>
      </bar.Menu>
      <bar.Menu @value="edit" as |m|>
        <m.Trigger>Edit</m.Trigger>
        <m.Content>
          <m.Group>
            <m.Item @onSelect={{story.actions.onSelect}}>
              Undo
              <m.Shortcut>⌘Z</m.Shortcut>
            </m.Item>
            <m.Item @onSelect={{story.actions.onSelect}}>
              Redo
              <m.Shortcut>⇧⌘Z</m.Shortcut>
            </m.Item>
          </m.Group>
          <m.Separator />
          <m.Group>
            <m.Item @onSelect={{story.actions.onSelect}}>Cut</m.Item>
            <m.Item @onSelect={{story.actions.onSelect}}>Copy</m.Item>
            <m.Item @onSelect={{story.actions.onSelect}}>Paste</m.Item>
          </m.Group>
        </m.Content>
      </bar.Menu>
      <bar.Menu @value="view" as |m|>
        <m.Trigger>View</m.Trigger>
        <m.Content>
          <m.Group>
            <m.CheckboxItem
              @checked={{story.props.bookmarks}}
              @onCheckedChange={{story.actions.onBookmarksChange}}
            >Bookmarks Bar</m.CheckboxItem>
          </m.Group>
          <m.Separator />
          <m.Group>
            <m.Item @inset={{true}} @onSelect={{story.actions.onSelect}}>
              Reload
              <m.Shortcut>⌘R</m.Shortcut>
            </m.Item>
          </m.Group>
        </m.Content>
      </bar.Menu>
    </Menubar>
  </div>
</template>
