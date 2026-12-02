import { CheckCircle2 } from 'lucide'
import { Alert, Icon } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Alert',
  props: createStoryProps({
    variant: {
      type: 'select',
      label: 'Variant',
      defaultValue: 'default',
      options: ['default', 'destructive'],
    },
    title: { type: 'string', label: 'Title', defaultValue: 'Payment successful' },
    description: {
      type: 'string',
      label: 'Description',
      defaultValue:
        'Your payment of $29.99 has been processed. A receipt has been sent to your email address.',
      multiline: true,
    },
    showIcon: { type: 'boolean', label: 'Icon', defaultValue: true },
  }),
}

export const template = <template>
  <div style="max-width: 28rem;">
    <Alert @variant={{story.props.variant}} as |a|>
      {{#if story.props.showIcon}}
        <Icon @icon={{CheckCircle2}} />
      {{/if}}
      <a.Title>{{story.props.title}}</a.Title>
      <a.Description>{{story.props.description}}</a.Description>
    </Alert>
  </div>
</template>
