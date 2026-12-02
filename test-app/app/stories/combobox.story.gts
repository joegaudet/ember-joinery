import { Combobox } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const frameworks = ['Next.js', 'SvelteKit', 'Nuxt.js', 'Remix', 'Astro']

const props = createStoryProps({
  open: { type: 'boolean', label: 'Open', defaultValue: false },
  placeholder: { type: 'string', label: 'Placeholder', defaultValue: 'Select a framework' },
  disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
  autoHighlight: { type: 'boolean', label: 'Auto highlight', defaultValue: false },
  showClear: { type: 'boolean', label: 'Clear button', defaultValue: false },
})

export const story = {
  name: 'Joinery/Combobox',
  props,
  actions: createStoryActions({
    onOpenChange: (open: boolean) => {
      props.open = open
      return `open: ${open}`
    },
    onValueChange: (value: unknown) => `value: ${String(value)}`,
  }),
}

export const template = <template>
  <div style="width: 18rem;">
    <Combobox
      @items={{frameworks}}
      @open={{story.props.open}}
      @onOpenChange={{story.actions.onOpenChange}}
      @onValueChange={{story.actions.onValueChange}}
      @disabled={{story.props.disabled}}
      @autoHighlight={{story.props.autoHighlight}}
      as |c|
    >
      <c.Input
        @showClear={{story.props.showClear}}
        placeholder={{story.props.placeholder}}
        aria-label="Framework"
      />
      <c.Content>
        <c.Empty>No items found.</c.Empty>
        <c.List as |item|>
          <c.Item @value={{item}}>{{item}}</c.Item>
        </c.List>
      </c.Content>
    </Combobox>
  </div>
</template>
