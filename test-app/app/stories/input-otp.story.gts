import { InputOTP } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const range = (length: number) => Array.from({ length }, (_, index) => index)

const props = createStoryProps({
  maxLength: { type: 'number', label: 'Max length', defaultValue: 6, min: 1, max: 10 },
  value: { type: 'string', label: 'Value', defaultValue: '123' },
  placeholder: { type: 'string', label: 'Placeholder', defaultValue: '' },
  disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
})

export const story = {
  name: 'Joinery/Input OTP',
  parameters: { layout: 'centered' },
  props,
  actions: createStoryActions({
    onValueChange: (value: string) => {
      props.value = value
      return `value: ${value}`
    },
    onComplete: (value: string) => `complete: ${value}`,
  }),
}

export const template = <template>
  <InputOTP
    @maxLength={{story.props.maxLength}}
    @value={{story.props.value}}
    @placeholder={{story.props.placeholder}}
    @onValueChange={{story.actions.onValueChange}}
    @onComplete={{story.actions.onComplete}}
    disabled={{story.props.disabled}}
    as |otp|
  >
    <otp.Group>
      {{#each (range story.props.maxLength) as |index|}}
        <otp.Slot @index={{index}} />
      {{/each}}
    </otp.Group>
  </InputOTP>
</template>
