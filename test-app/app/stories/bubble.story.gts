import { Bubble, BubbleGroup } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Bubble',
  props: createStoryProps({
    text: {
      type: 'string',
      label: 'Text',
      defaultValue: 'Hey! Want to see chat bubbles?',
      multiline: true,
    },
    variant: {
      type: 'select',
      label: 'Variant',
      defaultValue: 'muted',
      options: ['default', 'secondary', 'muted', 'tinted', 'outline', 'ghost', 'destructive'],
    },
    align: { type: 'select', label: 'Align', defaultValue: 'start', options: ['start', 'end'] },
    reactions: { type: 'boolean', label: 'Reactions', defaultValue: true },
  }),
}

export const template = <template>
  <div style="display: flex; flex-direction: column; gap: 2rem; width: 24rem;">
    <BubbleGroup>
      <Bubble @variant={{story.props.variant}} @align={{story.props.align}} as |b|>
        <b.Content>{{story.props.text}}</b.Content>
        {{#if story.props.reactions}}
          <b.Reactions role="img" aria-label="Reactions: thumbs up, fire">
            <span>👍</span>
            <span>🔥</span>
          </b.Reactions>
        {{/if}}
      </Bubble>
    </BubbleGroup>
    <Bubble @align="end" as |b|>
      <b.Content>Sure. Hit me with your best demo.</b.Content>
    </Bubble>
  </div>
</template>
