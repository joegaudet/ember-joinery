import { Card } from '@ember-joinery/ember'
import { Carousel, type CarouselApi } from '@ember-joinery/carousel'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  slides: { type: 'number', label: 'Slides', defaultValue: 5, min: 1, max: 12 },
  orientation: {
    type: 'select',
    label: 'Orientation',
    defaultValue: 'horizontal',
    options: ['horizontal', 'vertical'],
  },
  align: {
    type: 'select',
    label: 'Align',
    defaultValue: 'start',
    options: ['start', 'center', 'end'],
  },
  loop: { type: 'boolean', label: 'Loop', defaultValue: false },
})

const numbers = (count: number) => Array.from({ length: count }, (_, index) => index + 1)
const heightFor = (orientation: string) => (orientation === 'vertical' ? 'height: 16rem;' : '')
const options = (align: 'start' | 'center' | 'end', loop: boolean) => ({ align, loop })

export const story = {
  name: 'Joinery Add-ons/Carousel/Carousel',
  parameters: { layout: 'centered' },
  props,
  actions: createStoryActions({
    setApi: (api: CarouselApi) => `api ready: ${api.scrollSnapList().length} snaps`,
  }),
}

export const template = <template>
  <div style="width: 16rem; padding: 3rem;">
    <Carousel
      aria-label="Numbers"
      @orientation={{story.props.orientation}}
      @opts={{options story.props.align story.props.loop}}
      @setApi={{story.actions.setApi}}
      as |c|
    >
      <c.Content style={{heightFor story.props.orientation}}>
        {{#each (numbers story.props.slides) as |number|}}
          <c.Item>
            <div style="padding: 0.25rem;">
              <Card as |card|>
                <card.Content
                  style="display: flex; aspect-ratio: 1; align-items: center; justify-content: center; padding: 1.5rem;"
                >
                  <span style="font-size: 2.25rem; font-weight: 600;">{{number}}</span>
                </card.Content>
              </Card>
            </div>
          </c.Item>
        {{/each}}
      </c.Content>
      <c.Previous />
      <c.Next />
    </Carousel>
  </div>
</template>
