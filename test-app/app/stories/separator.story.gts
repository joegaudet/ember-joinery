import { Separator } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Separator',
  props: createStoryProps({
    orientation: {
      type: 'select',
      label: 'Orientation',
      defaultValue: 'horizontal',
      options: ['horizontal', 'vertical'],
    },
    decorative: { type: 'boolean', label: 'Decorative', defaultValue: true },
  }),
}

const isVertical = (orientation: string) => orientation === 'vertical'

export const template = <template>
  {{#if (isVertical story.props.orientation)}}
    <div
      style="display: flex; height: 1.25rem; align-items: center; gap: 1rem; font-size: 0.875rem;"
    >
      <span>Blog</span>
      <Separator @orientation="vertical" @decorative={{story.props.decorative}} />
      <span>Docs</span>
      <Separator @orientation="vertical" @decorative={{story.props.decorative}} />
      <span>Source</span>
    </div>
  {{else}}
    <div
      style="display: flex; max-width: 24rem; flex-direction: column; gap: 1rem; font-size: 0.875rem;"
    >
      <div>
        <div style="font-weight: 500;">Joinery</div>
        <div style="color: var(--muted-foreground);">The foundation for your design system</div>
      </div>
      <Separator @decorative={{story.props.decorative}} />
      <div>A set of components that you can customize, extend and build on.</div>
    </div>
  {{/if}}
</template>
