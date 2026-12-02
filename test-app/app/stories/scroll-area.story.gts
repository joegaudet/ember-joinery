import { ScrollArea, Separator } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

const tags = Array.from({ length: 50 }).map((_, i, a) => `v1.2.0-beta.${a.length - i}`)

export const story = {
  name: 'Joinery/Scroll Area',
  props: createStoryProps({
    type: {
      type: 'select',
      label: 'Type',
      defaultValue: 'hover',
      options: ['hover', 'scroll', 'auto', 'always'],
    },
    scrollHideDelay: {
      type: 'number',
      label: 'Scroll hide delay (ms)',
      defaultValue: 600,
      min: 0,
      max: 5000,
    },
  }),
}

export const template = <template>
  <ScrollArea
    @type={{story.props.type}}
    @scrollHideDelay={{story.props.scrollHideDelay}}
    style="height: 18rem; width: 12rem; border: 1px solid var(--border); border-radius: calc(var(--radius) - 2px);"
  >
    <div style="padding: 1rem; font-size: 0.875rem;">
      <h4 style="margin: 0 0 1rem; font-weight: 500;">Tags</h4>
      {{#each tags as |tag|}}
        <div>{{tag}}</div>
        <Separator style="margin: 0.5rem 0;" />
      {{/each}}
    </div>
  </ScrollArea>
</template>
