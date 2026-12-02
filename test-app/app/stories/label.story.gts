import { Checkbox, Label } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Label',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    text: { type: 'string', label: 'Text', defaultValue: 'Accept terms and conditions' },
    disabled: {
      type: 'boolean',
      label: 'Disabled control',
      defaultValue: false,
      description: 'Disables the checkbox that the label names.',
    },
  }),
}

export const template = <template>
  <div style="display: flex; align-items: center; gap: 8px">
    <Checkbox id="label-story-terms" @disabled={{story.props.disabled}} />
    <Label for="label-story-terms">{{story.props.text}}</Label>
  </div>
</template>
