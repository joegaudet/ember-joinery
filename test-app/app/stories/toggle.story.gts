import { Bookmark } from 'lucide'
import { Icon, Toggle } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  pressed: { type: 'boolean', label: 'Pressed', defaultValue: false },
  label: { type: 'string', label: 'Label', defaultValue: 'Bookmark' },
  variant: {
    type: 'select',
    label: 'Variant',
    defaultValue: 'outline',
    options: ['default', 'outline'],
  },
  size: {
    type: 'select',
    label: 'Size',
    defaultValue: 'default',
    options: ['default', 'sm', 'lg'],
  },
  disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
})

export const story = {
  name: 'Joinery/Toggle',
  props,
  actions: createStoryActions({
    onPressedChange: (pressed: boolean) => {
      props.pressed = pressed
      return `pressed: ${pressed}`
    },
  }),
}

export const template = <template>
  <Toggle
    @pressed={{story.props.pressed}}
    @onPressedChange={{story.actions.onPressedChange}}
    @variant={{story.props.variant}}
    @size={{story.props.size}}
    @disabled={{story.props.disabled}}
  >
    <Icon @icon={{Bookmark}} />
    {{story.props.label}}
  </Toggle>
</template>
