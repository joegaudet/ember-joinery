import { Bubble, Message, MessageScrollerProvider } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

const messages = (count: number) =>
  Array.from({ length: count }, (_, index) => {
    const user = index % 2 === 0
    return {
      id: `message-${index + 1}`,
      user,
      align: user ? ('end' as const) : ('start' as const),
      variant: user ? ('default' as const) : ('muted' as const),
      text: user
        ? `Question ${index / 2 + 1}: how does the scroller keep my place?`
        : `Answer ${(index + 1) / 2}: it pins to the newest message only while you read at the bottom. Scroll up and it leaves you where you are.`,
    }
  })

export const story = {
  name: 'Joinery/Message Scroller',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    count: { type: 'number', label: 'Messages', defaultValue: 10, min: 0, max: 50 },
    autoScroll: { type: 'boolean', label: 'Auto scroll', defaultValue: true },
  }),
}

export const template = <template>
  <div
    style="width: 400px; height: 400px; display: flex; flex-direction: column; border: 1px solid #e5e5e5; border-radius: 12px; overflow: hidden"
  >
    <MessageScrollerProvider @autoScroll={{story.props.autoScroll}} as |s|>
      <s.Root
        style="position: relative; display: flex; flex-direction: column; flex: 1; min-height: 0"
      >
        <s.Viewport style="flex: 1; overflow-y: auto">
          <s.Content style="padding: 16px; gap: 16px">
            {{#each (messages story.props.count) key="id" as |message|}}
              <s.Item @messageId={{message.id}} @scrollAnchor={{message.user}}>
                <Message @align={{message.align}} as |m|>
                  <m.Content>
                    <Bubble @variant={{message.variant}} as |b|>
                      <b.Content>{{message.text}}</b.Content>
                    </Bubble>
                  </m.Content>
                </Message>
              </s.Item>
            {{/each}}
          </s.Content>
        </s.Viewport>
        <s.Button />
      </s.Root>
    </MessageScrollerProvider>
  </div>
</template>
