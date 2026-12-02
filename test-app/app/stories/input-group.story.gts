import { on } from '@ember/modifier'
import { Search } from 'lucide'
import { Icon, InputGroup } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Input Group',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    placeholder: { type: 'string', label: 'Placeholder', defaultValue: 'Search...' },
    addonText: { type: 'string', label: 'Addon text', defaultValue: '12 results' },
    addonAlign: {
      type: 'select',
      label: 'Text addon align',
      defaultValue: 'inline-end',
      options: ['inline-start', 'inline-end', 'block-start', 'block-end'],
    },
    showButton: { type: 'boolean', label: 'Show button', defaultValue: false },
  }),
  actions: createStoryActions({
    onValueChange: (value: string) => `value: ${value}`,
    onSearch: () => 'search',
  }),
}

export const template = <template>
  <InputGroup style="width: 360px" as |g|>
    <g.Input
      aria-label="Search"
      placeholder={{story.props.placeholder}}
      @onValueChange={{story.actions.onValueChange}}
    />
    <g.Addon>
      <Icon @icon={{Search}} />
    </g.Addon>
    <g.Addon @align={{story.props.addonAlign}}>
      {{story.props.addonText}}
      {{#if story.props.showButton}}
        <g.Button
          @variant="secondary"
          @size="xs"
          {{on "click" story.actions.onSearch}}
        >Search</g.Button>
      {{/if}}
    </g.Addon>
  </InputGroup>
</template>
