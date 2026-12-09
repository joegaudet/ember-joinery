import Component from '@glimmer/component'
import type { TOC } from '@ember/component/template-only'
import { provided } from '@ember-joinery/primitives/dom-context'
import { t } from '@ember-joinery/primitives/i18n'
import { isUndefined } from '@sindresorhus/is'
import { systemRail, type SystemRail } from '@ember-joinery/primitives/system-rail'
import { messages } from '../messages.ts'

/**
 * When a shell root renders its toolbar: `auto` on a screen with a system rail (the iPhone Duo
 * outer screen, in portrait), `on` always, `off` never.
 */
export type ShellToolbarMode = 'auto' | 'on' | 'off'

/** Whether there is a DOM: a server-side render has no `document`, and so no rail. */
const hasDocument = () => !isUndefined(globalThis.document)

function part(name: string): HTMLDivElement | undefined {
  if (!hasDocument()) return undefined
  const element = document.createElement('div')
  element.setAttribute(`data-jn-shell-toolbar-${name}`, '')
  return element
}

/**
 * The toolbar of one shell root (`AppShell`, `WindowFrame`, `SplitView`, `Inspector`). The root
 * makes one, renders `marker` before the `<Provide>` of it, and renders `<ShellToolbarRail>` as
 * its last child. The app has one rail at most: the outermost root that asks for one renders
 * it, and the `Toolbar` blocks and items of every root inside it go to that rail.
 */
export class ShellToolbarHost {
  /** Where the root is, to find a host above it. The root renders it first. */
  readonly marker = hasDocument() ? document.createTextNode('') : undefined
  /** What the app's `Toolbar` block renders into: the top of the rail. */
  readonly lead = part('lead')
  /** What `<ShellToolbarItems>` render into: under the app's controls. */
  readonly items = part('items')

  readonly #parent: object
  readonly #mode: () => ShellToolbarMode | 'never'
  #rail?: SystemRail

  /**
   * @param parent the root, which the system rail query lives as long as
   * @param mode the root's mode; `never` for a root that is not the app's frame
   */
  constructor(parent: object, mode: () => ShellToolbarMode | 'never') {
    this.#parent = parent
    this.#mode = mode
  }

  /** The host of a root around this one, if any. */
  get outer(): ShellToolbarHost | undefined {
    return this.marker && provided(this.marker, ShellToolbarHost)
  }

  /** Whether this root asks for a rail: `on`, or `auto` on a screen with a system rail. */
  get asks(): boolean {
    const mode = this.#mode()
    if (mode !== 'auto') return mode === 'on'
    // Only a root in `auto` reads the safe areas, from its first read on.
    this.#rail ??= systemRail(this.#parent)
    return this.#rail.matches
  }

  /** The host that renders the app's rail: the outermost one that asks for it, if any. */
  get owner(): ShellToolbarHost | undefined {
    return this.outer?.owner ?? (this.asks ? this : undefined)
  }

  /** Whether this root renders the rail. */
  get renders(): boolean {
    return this.owner === this
  }

  /** Whether the app has a rail: this root's, or one of a root around it. */
  get hasToolbar(): boolean {
    return this.owner !== undefined
  }

  /** Where items go: the rail's items, or `null` to render in place. */
  get target(): HTMLElement | null {
    return this.owner?.items ?? null
  }

  /** Where a `Toolbar` block goes: the top of the rail, or `null` when there is no rail. */
  get leadTarget(): HTMLElement | null {
    return this.owner?.lead ?? null
  }
}

/** The rail: the root renders it as its last child, while `@host.renders`. */
export const ShellToolbarRail: TOC<{ Args: { host: ShellToolbarHost } }> = <template>
  <aside
    class="jn-material"
    data-material="bar"
    aria-label={{t messages.shellToolbarLabel}}
    data-jn-shell-toolbar
    data-test-jn="shell-toolbar"
  >
    <div data-jn-shell-toolbar-inner>{{@host.lead}}{{@host.items}}</div>
  </aside>
</template>

export interface ShellToolbarRegionSignature {
  Args: {
    /** Set by the root. */
    host: ShellToolbarHost
  }
  Blocks: {
    /** The app's own controls at the top of the rail: a menu trigger, a sidebar toggle. */
    default: []
  }
}

/**
 * A root's `Toolbar` region: its block goes to the top of the app's rail, and renders nothing
 * when the app has no rail. Put a control here and hide it in its usual place with the root's
 * `hasToolbar`.
 */
export const ShellToolbarRegion: TOC<ShellToolbarRegionSignature> = <template>
  {{#if @host.leadTarget}}
    {{#in-element @host.leadTarget insertBefore=null}}{{yield}}{{/in-element}}
  {{/if}}
</template>

export interface ShellToolbarItemsSignature {
  Blocks: {
    /** The page's main actions: `Button`s, a `ButtonGroup`. */
    default: []
  }
}

/**
 * The page's main actions, for any route in any shell. When the app has a rail, they render in
 * it, under the app's own controls, each icon over its label. Else they render in place:
 *
 *   <ShellToolbarItems>
 *     <Button @icon={{Plus}}>New post</Button>
 *   </ShellToolbarItems>
 *
 * It finds the shell root around it through the DOM (`dom-context`). With no root, it renders
 * in place.
 */
export class ShellToolbarItems extends Component<ShellToolbarItemsSignature> {
  readonly marker = hasDocument() ? document.createTextNode('') : undefined

  get target(): HTMLElement | null {
    return (this.marker && provided(this.marker, ShellToolbarHost)?.target) ?? null
  }

  <template>
    {{this.marker}}
    {{#if this.target}}
      {{#in-element this.target insertBefore=null}}{{yield}}{{/in-element}}
    {{else}}
      {{yield}}
    {{/if}}
  </template>
}
