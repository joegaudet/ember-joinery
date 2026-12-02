import { Kbd, KbdGroup } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

const keys = (combo: string) => combo.split('+').map(key => key.trim())

export const story = {
  name: 'Joinery/Kbd',
  parameters: {
    layout: 'centered',
    a11y: {
      // The same exception as docs-app/tests/acceptance/upstream-contrast/kbd.ts.
      known: [
        {
          rule: 'color-contrast',
          selector: '[data-slot="kbd"]',
          reason:
            "Upstream draws a key's text --muted-foreground on --muted, about 4.3:1. Joinery keeps upstream's colours; an app can darken them.",
        },
      ],
    },
  },
  props: createStoryProps({
    combo: {
      type: 'string',
      label: 'Keys',
      defaultValue: '⌘ + Shift + K',
      description: 'Keys, split by "+".',
    },
  }),
}

export const template = <template>
  <KbdGroup>
    {{#each (keys story.props.combo) as |key|}}
      <Kbd>{{key}}</Kbd>
    {{/each}}
  </KbdGroup>
</template>
