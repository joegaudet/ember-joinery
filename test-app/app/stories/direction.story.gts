import { Badge, Button, DirectionProvider } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Direction',
  props: createStoryProps({
    dir: { type: 'select', label: 'Direction', defaultValue: 'rtl', options: ['ltr', 'rtl'] },
  }),
}

export const template = <template>
  <DirectionProvider @dir={{story.props.dir}} as |dir|>
    <div dir={{dir}} style="display: flex; flex-direction: column; gap: 1rem; max-width: 24rem;">
      <p style="margin: 0;">مرحبا بالعالم · Hello, world</p>
      <p style="margin: 0;">The provider says <code>{{dir}}</code>.</p>
      <div style="display: flex; gap: 0.5rem; align-items: center;">
        <Badge>First</Badge>
        <Badge @variant="secondary">Second</Badge>
        <Button @size="sm">Third</Button>
      </div>
    </div>
  </DirectionProvider>
</template>
