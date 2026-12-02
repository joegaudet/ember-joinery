import { ResizableHandle, ResizablePanel, ResizablePanelGroup } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Resizable',
  props: createStoryProps({
    orientation: {
      type: 'select',
      label: 'Orientation',
      defaultValue: 'horizontal',
      options: ['horizontal', 'vertical'],
    },
    withHandle: { type: 'boolean', label: 'With handle', defaultValue: true },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
  }),
  actions: createStoryActions({
    onLayoutChanged: (sizes: number[]) =>
      `layout: ${sizes.map(size => Math.round(size)).join(' / ')}`,
  }),
}

const panel =
  'display: flex; height: 100%; align-items: center; justify-content: center; padding: 1.5rem; font-weight: 600;'

export const template = <template>
  <ResizablePanelGroup
    @orientation={{story.props.orientation}}
    @disabled={{story.props.disabled}}
    @onLayoutChanged={{story.actions.onLayoutChanged}}
    style="width: 24rem; height: 200px; border: 1px solid var(--border); border-radius: var(--radius);"
  >
    <ResizablePanel @defaultSize="50%">
      <div style={{panel}}>One</div>
    </ResizablePanel>
    <ResizableHandle @withHandle={{story.props.withHandle}} />
    <ResizablePanel @defaultSize="50%">
      <div style={{panel}}>Two</div>
    </ResizablePanel>
  </ResizablePanelGroup>
</template>
