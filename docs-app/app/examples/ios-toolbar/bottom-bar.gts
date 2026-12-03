import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import { Archive, Folder, Forward, ListFilter, Reply, SquarePen, Trash2 } from 'lucide'
import { Button, Icon, Input, Toolbar } from '@ember-joinery/ember'

export interface BottomBarSignature {
  Args: {
    /** Whether a message shows: the toolbar then has the actions of the message. */
    reading: boolean
    query: string
    unreadOnly: boolean
    onQuery: (query: string) => void
    onToggleUnread: () => void
    /** Takes the message that shows out of the inbox: Archive and Delete call it. */
    onRemove: () => void
  }
}

/**
 * The content of the shell's footer: a toolbar. With the list, it has a filter, a button for a
 * new message, and the search field. With a message, it has the actions of that message. The
 * footer is the material, so the toolbar itself has no surface.
 */
const BottomBar: TOC<BottomBarSignature> = <template>
  {{#if @reading}}
    <Toolbar aria-label="Message" class="w-full px-2" as |tools|>
      <Button
        @variant="ghost"
        @size="icon"
        class="size-11"
        aria-label="Archive"
        {{tools.item}}
        {{on "click" @onRemove}}
      >
        <Icon @icon={{Archive}} />
      </Button>
      <Button
        @variant="ghost"
        @size="icon"
        class="size-11"
        aria-label="Delete"
        {{tools.item}}
        {{on "click" @onRemove}}
      >
        <Icon @icon={{Trash2}} />
      </Button>
      <Button
        @variant="ghost"
        @size="icon"
        class="size-11"
        aria-label="Move to a folder"
        {{tools.item}}
      >
        <Icon @icon={{Folder}} />
      </Button>
      <tools.Spacer />
      <Button @variant="ghost" @size="icon" class="size-11" aria-label="Reply" {{tools.item}}>
        <Icon @icon={{Reply}} class="jn-rtl-flip" />
      </Button>
      <Button @variant="ghost" @size="icon" class="size-11" aria-label="Forward" {{tools.item}}>
        <Icon @icon={{Forward}} class="jn-rtl-flip" />
      </Button>
    </Toolbar>
  {{else}}
    {{! The field is the last control: it uses the arrow keys itself. }}
    <Toolbar aria-label="Mailbox" class="w-full px-2" as |tools|>
      <Button
        @variant="ghost"
        @size="icon"
        class="size-11"
        aria-label="Unread only"
        aria-pressed={{if @unreadOnly "true" "false"}}
        {{tools.item}}
        {{on "click" @onToggleUnread}}
      >
        <Icon @icon={{ListFilter}} />
      </Button>
      <Button @variant="ghost" @size="icon" class="size-11" aria-label="New message" {{tools.item}}>
        <Icon @icon={{SquarePen}} />
      </Button>
      <Input
        type="search"
        class="h-11 min-w-0 flex-1"
        aria-label="Search mail"
        placeholder="Search"
        @value={{@query}}
        @onValueChange={{@onQuery}}
        {{tools.item}}
      />
    </Toolbar>
  {{/if}}
</template>

export default BottomBar
