import { Frame, LifeBuoy, Map, PieChart, Send } from 'lucide'
import { Icon, SidebarProvider } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const projects = [
  { name: 'Design Engineering', icon: Frame },
  { name: 'Sales & Marketing', icon: PieChart },
  { name: 'Travel', icon: Map },
  { name: 'Support', icon: LifeBuoy },
  { name: 'Feedback', icon: Send },
]

const props = createStoryProps({
  open: { type: 'boolean', label: 'Open', defaultValue: true },
  side: { type: 'select', label: 'Side', defaultValue: 'left', options: ['left', 'right'] },
  variant: {
    type: 'select',
    label: 'Variant',
    defaultValue: 'sidebar',
    options: ['sidebar', 'floating', 'inset'],
  },
  collapsible: {
    type: 'select',
    label: 'Collapsible',
    defaultValue: 'icon',
    options: ['offcanvas', 'icon', 'none'],
  },
})

export const story = {
  name: 'Joinery/Sidebar',
  parameters: { layout: 'fullscreen' },
  props,
  actions: createStoryActions({
    onOpenChange: (open: boolean) => {
      props.open = open
      return `open: ${open}`
    },
  }),
}

export const template = <template>
  <SidebarProvider
    @open={{story.props.open}}
    @onOpenChange={{story.actions.onOpenChange}}
    @cookieName={{false}}
    as |sidebar|
  >
    <sidebar.Sidebar
      @side={{story.props.side}}
      @variant={{story.props.variant}}
      @collapsible={{story.props.collapsible}}
    >
      <sidebar.Content>
        <sidebar.Group>
          <sidebar.GroupLabel>Projects</sidebar.GroupLabel>
          <sidebar.GroupContent>
            <sidebar.Menu>
              {{#each projects as |project|}}
                <sidebar.MenuItem>
                  <sidebar.MenuButton @tooltip={{project.name}}>
                    <Icon @icon={{project.icon}} />
                    <span>{{project.name}}</span>
                  </sidebar.MenuButton>
                </sidebar.MenuItem>
              {{/each}}
            </sidebar.Menu>
          </sidebar.GroupContent>
        </sidebar.Group>
      </sidebar.Content>
      <sidebar.Rail />
    </sidebar.Sidebar>
    <sidebar.Inset>
      <header
        style="display: flex; height: 3rem; align-items: center; gap: 0.5rem; padding: 0 1rem;"
      >
        <sidebar.Trigger />
        <span>Dashboard</span>
      </header>
    </sidebar.Inset>
  </SidebarProvider>
</template>
