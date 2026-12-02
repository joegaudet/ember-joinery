import { Breadcrumb } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Breadcrumb',
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'Breadcrumb' },
    collapsed: {
      type: 'boolean',
      label: 'Collapsed',
      defaultValue: false,
      description: 'Shows an ellipsis.',
    },
    page: { type: 'string', label: 'Current page', defaultValue: 'Breadcrumb' },
  }),
}

export const template = <template>
  <Breadcrumb @label={{story.props.label}} as |b|>
    <b.List>
      <b.Item>
        <b.Link href="#">Home</b.Link>
      </b.Item>
      <b.Separator />
      {{#if story.props.collapsed}}
        <b.Item>
          <b.Ellipsis />
        </b.Item>
      {{else}}
        <b.Item>
          <b.Link href="#">Docs</b.Link>
        </b.Item>
      {{/if}}
      <b.Separator />
      <b.Item>
        <b.Link href="#">Components</b.Link>
      </b.Item>
      <b.Separator />
      <b.Item>
        <b.Page>{{story.props.page}}</b.Page>
      </b.Item>
    </b.List>
  </Breadcrumb>
</template>
