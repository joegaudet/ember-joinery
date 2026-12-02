import { Field, FieldDescription, FieldLabel } from '@ember-joinery/ember'
import { PhoneInput, type CountryCode } from '@ember-joinery/maskito'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const countries: CountryCode[] = ['US', 'CA', 'GB', 'FR', 'DE', 'JP', 'AU']

export const story = {
  name: 'Joinery Add-ons/Maskito/Phone Input',
  props: createStoryProps({
    defaultValue: { type: 'string', label: 'Default value', defaultValue: '+12125550123' },
    defaultCountry: {
      type: 'select',
      label: 'Default country',
      defaultValue: 'US',
      options: countries,
    },
    national: { type: 'boolean', label: 'National format', defaultValue: false },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
    locale: {
      type: 'select',
      label: 'Locale',
      defaultValue: 'en-US',
      options: ['en-US', 'fr-FR', 'de-DE', 'ja-JP'],
    },
  }),
  actions: createStoryActions({
    onValueChange: (value: string | null) => `value: ${value ?? 'null'}`,
    onCountryChange: (country: CountryCode) => `country: ${country}`,
  }),
}

export const template = <template>
  <Field style="max-width: 22rem;">
    <FieldLabel for="story-phone-input">Phone</FieldLabel>
    <PhoneInput
      id="story-phone-input"
      @name="phone"
      @defaultValue={{story.props.defaultValue}}
      @defaultCountry={{story.props.defaultCountry}}
      @countries={{countries}}
      @national={{story.props.national}}
      @disabled={{story.props.disabled}}
      @locale={{story.props.locale}}
      @onValueChange={{story.actions.onValueChange}}
      @onCountryChange={{story.actions.onCountryChange}}
      aria-describedby="story-phone-input-hint"
    />
    <FieldDescription id="story-phone-input-hint">Pick the country, then type the number.</FieldDescription>
  </Field>
</template>
