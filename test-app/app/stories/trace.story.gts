import { CircleAlert, CircleCheck, LoaderCircle, Search } from 'lucide'
import { Icon, Trace, TraceCollapsible, TraceLine } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  open: { type: 'boolean', label: 'Open', defaultValue: true },
  status: {
    type: 'select',
    label: 'Last step status',
    defaultValue: 'running',
    options: ['none', 'running', 'error', 'pending'],
  },
  title: { type: 'string', label: 'Title', defaultValue: 'Looking into the slow deploy' },
  step: { type: 'string', label: 'Last step', defaultValue: 'Searching for the cache key' },
  disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
})

export const story = {
  name: 'Joinery/Trace',
  props,
  actions: createStoryActions({
    onOpenChange: (open: boolean) => {
      props.open = open
      return `open: ${open}`
    },
  }),
}

const statusOf = (status: string) =>
  status === 'running' || status === 'error' || status === 'pending' ? status : undefined
const iconOf = (status: string) =>
  status === 'running' ? LoaderCircle : status === 'error' ? CircleAlert : CircleCheck

export const template = <template>
  <div style="width: 24rem; font-size: 0.875rem;">
    <TraceCollapsible
      @open={{story.props.open}}
      @onOpenChange={{story.actions.onOpenChange}}
      @disabled={{story.props.disabled}}
      as |c|
    >
      <c.Trigger>
        <TraceLine as |l|>
          <l.Title>{{story.props.title}}</l.Title>
        </TraceLine>
      </c.Trigger>
      <c.Content>
        <Trace>
          <TraceLine as |l|>
            <l.Icon><Icon @icon={{Search}} /></l.Icon>
            <l.Title>Searched for the checkout build log</l.Title>
          </TraceLine>
          <TraceLine as |l|>
            <l.Icon><Icon @icon={{CircleCheck}} /></l.Icon>
            <l.Title>Read the last twelve deploys</l.Title>
            <l.Description>Two of them skipped the cache.</l.Description>
          </TraceLine>
          <TraceLine @status={{statusOf story.props.status}} as |l|>
            <l.Icon><Icon @icon={{iconOf story.props.status}} /></l.Icon>
            <l.Title>{{story.props.step}}</l.Title>
          </TraceLine>
        </Trace>
      </c.Content>
    </TraceCollapsible>
  </div>
</template>
