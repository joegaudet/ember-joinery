import { Pagination } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

const pages = (count: number) => Array.from({ length: count }, (_, index) => index + 1)
const same = (a: number, b: number) => a === b

export const story = {
  name: 'Joinery/Pagination',
  parameters: { layout: 'centered' },
  props: createStoryProps({
    page: { type: 'number', label: 'Current page', defaultValue: 2, min: 1, max: 10 },
    pageCount: { type: 'number', label: 'Pages shown', defaultValue: 3, min: 1, max: 10 },
    ellipsis: { type: 'boolean', label: 'Show ellipsis', defaultValue: true },
  }),
}

export const template = <template>
  <Pagination as |p|>
    <p.Content>
      <p.Item>
        <p.Previous href="#" />
      </p.Item>
      {{#each (pages story.props.pageCount) as |page|}}
        <p.Item>
          <p.Link href="#" @isActive={{same page story.props.page}}>{{page}}</p.Link>
        </p.Item>
      {{/each}}
      {{#if story.props.ellipsis}}
        <p.Item>
          <p.Ellipsis />
        </p.Item>
      {{/if}}
      <p.Item>
        <p.Next href="#" />
      </p.Item>
    </p.Content>
  </Pagination>
</template>
