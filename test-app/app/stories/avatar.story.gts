import { Avatar } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

// An inline image, so the story needs no network.
const PHOTO =
  'data:image/svg+xml,' +
  encodeURIComponent(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect width="64" height="64" fill="#6366f1"/><circle cx="32" cy="26" r="12" fill="#e0e7ff"/><rect x="12" y="42" width="40" height="22" rx="11" fill="#e0e7ff"/></svg>',
  )

export const story = {
  name: 'Joinery/Avatar',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    size: {
      type: 'select',
      label: 'Size',
      defaultValue: 'default',
      options: ['default', 'sm', 'lg'],
    },
    showImage: {
      type: 'boolean',
      label: 'Image',
      defaultValue: true,
      description: 'Off shows the fallback.',
    },
    fallback: { type: 'string', label: 'Fallback', defaultValue: 'CN' },
    alt: { type: 'string', label: 'Alt text', defaultValue: 'Casey Nguyen' },
    badge: { type: 'boolean', label: 'Badge', defaultValue: false },
  }),
}

export const template = <template>
  <Avatar @size={{story.props.size}} as |a|>
    {{#if story.props.showImage}}
      <a.Image @src={{PHOTO}} alt={{story.props.alt}} />
    {{/if}}
    <a.Fallback>{{story.props.fallback}}</a.Fallback>
    {{#if story.props.badge}}
      <a.Badge style="background: #16a34a;" />
    {{/if}}
  </Avatar>
</template>
