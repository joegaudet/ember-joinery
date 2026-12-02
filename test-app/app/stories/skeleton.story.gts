import { Skeleton } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Skeleton',
  props: createStoryProps({
    lines: { type: 'number', label: 'Lines', defaultValue: 2, min: 1, max: 6 },
    avatar: { type: 'boolean', label: 'Avatar', defaultValue: true },
  }),
}

const range = (count: number) => Array.from({ length: count }, (_, i) => i)
const lineStyle = (i: number) => `height: 1rem; width: ${250 - i * 30}px;`

export const template = <template>
  <div style="display: flex; align-items: center; gap: 1rem;">
    {{#if story.props.avatar}}
      <Skeleton style="height: 3rem; width: 3rem; border-radius: 9999px;" />
    {{/if}}
    <div style="display: flex; flex-direction: column; gap: 0.5rem;">
      {{#each (range story.props.lines) as |i|}}
        <Skeleton style={{lineStyle i}} />
      {{/each}}
    </div>
  </div>
</template>
