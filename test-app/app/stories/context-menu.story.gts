import { ContextMenu } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Context Menu',
  props: createStoryProps({
    modal: { type: 'boolean', label: 'Modal', defaultValue: true },
    triggerText: { type: 'string', label: 'Trigger text', defaultValue: 'Right click here' },
  }),
  actions: createStoryActions({
    onOpenChange: (open: boolean) => `open: ${open}`,
    onBack: () => 'back',
    onReload: () => 'reload',
  }),
}

export const template = <template>
  <ContextMenu @modal={{story.props.modal}} @onOpenChange={{story.actions.onOpenChange}} as |c|>
    <c.Trigger
      style="display: flex; align-items: center; justify-content: center; width: 20rem; aspect-ratio: 16 / 9; border: 1px dashed #a1a1aa; border-radius: 0.75rem; font-size: 0.875rem;"
    >
      {{story.props.triggerText}}
    </c.Trigger>
    <c.Content>
      <c.Group>
        <c.Item @onSelect={{story.actions.onBack}}>
          Back
          <c.Shortcut>⌘[</c.Shortcut>
        </c.Item>
        <c.Item @disabled={{true}}>
          Forward
          <c.Shortcut>⌘]</c.Shortcut>
        </c.Item>
        <c.Item @onSelect={{story.actions.onReload}}>
          Reload
          <c.Shortcut>⌘R</c.Shortcut>
        </c.Item>
        <c.Sub as |s|>
          <s.Trigger>More Tools</s.Trigger>
          <s.Content>
            <c.Item>Save Page...</c.Item>
            <c.Item>Developer Tools</c.Item>
            <c.Separator />
            <c.Item @variant="destructive">Delete</c.Item>
          </s.Content>
        </c.Sub>
      </c.Group>
      <c.Separator />
      <c.Group>
        <c.CheckboxItem @checked={{true}}>Show Bookmarks</c.CheckboxItem>
        <c.CheckboxItem>Show Full URLs</c.CheckboxItem>
      </c.Group>
    </c.Content>
  </ContextMenu>
</template>
