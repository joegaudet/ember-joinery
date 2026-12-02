import { ChevronsUpDown } from 'lucide'
import { Button, Collapsible, Icon } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  open: { type: 'boolean', label: 'Open', defaultValue: false },
  disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
})

export const story = {
  name: 'Joinery/Collapsible',
  props,
  actions: createStoryActions({
    onOpenChange: (open: boolean) => {
      props.open = open
      return `open: ${open}`
    },
  }),
}

const row =
  'border: 1px solid #e4e4e7; border-radius: 0.375rem; padding: 0.5rem 1rem; font-size: 0.875rem;'

export const template = <template>
  <Collapsible
    @open={{story.props.open}}
    @onOpenChange={{story.actions.onOpenChange}}
    @disabled={{story.props.disabled}}
    style="display: flex; flex-direction: column; gap: 0.5rem; width: 350px;"
    as |c|
  >
    <div
      style="display: flex; align-items: center; justify-content: space-between; gap: 1rem; padding: 0 1rem;"
    >
      <h4 style="margin: 0; font-size: 0.875rem; font-weight: 600;">Order #4189</h4>
      <Button @variant="ghost" @size="icon" aria-label="Toggle details" {{c.trigger}}>
        <Icon @icon={{ChevronsUpDown}} />
      </Button>
    </div>
    <div style={{row}}>Status: Shipped</div>
    <c.Content style="display: flex; flex-direction: column; gap: 0.5rem;">
      <div style={{row}}>Shipping address: 100 Market St, San Francisco</div>
      <div style={{row}}>Items: 2x Studio Headphones</div>
    </c.Content>
  </Collapsible>
</template>
