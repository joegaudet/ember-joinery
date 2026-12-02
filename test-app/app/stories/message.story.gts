import { Avatar, Bubble, Message } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Message',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    text: { type: 'string', label: 'Text', defaultValue: "It's a one-line change." },
    align: { type: 'select', label: 'Align', defaultValue: 'start', options: ['start', 'end'] },
    variant: {
      type: 'select',
      label: 'Bubble variant',
      defaultValue: 'muted',
      options: ['default', 'secondary', 'muted', 'tinted', 'outline', 'ghost', 'destructive'],
    },
    header: { type: 'string', label: 'Header', defaultValue: 'Rabbit' },
    footer: { type: 'string', label: 'Footer', defaultValue: 'Delivered' },
  }),
}

export const template = <template>
  <div style="width: 400px">
    <Message @align={{story.props.align}} as |m|>
      <m.Avatar>
        <Avatar as |a|>
          <a.Fallback>R</a.Fallback>
        </Avatar>
      </m.Avatar>
      <m.Content>
        {{#if story.props.header}}
          <m.Header>{{story.props.header}}</m.Header>
        {{/if}}
        <Bubble @variant={{story.props.variant}} as |b|>
          <b.Content>{{story.props.text}}</b.Content>
        </Bubble>
        {{#if story.props.footer}}
          <m.Footer>{{story.props.footer}}</m.Footer>
        {{/if}}
      </m.Content>
    </Message>
  </div>
</template>
