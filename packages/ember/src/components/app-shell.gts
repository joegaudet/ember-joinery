import Component from '@glimmer/component'
import { hash } from '@ember/helper'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import type { WithBoundArgs } from '@glint/template'
import { As, type TagName } from '@ember-joinery/primitives/as'
import { idFor } from '@ember-joinery/primitives/id'
import { t } from '@ember-joinery/primitives/i18n'
import { Provide } from '@ember-joinery/primitives/dom-context'
import { messages } from '../messages.ts'
import {
  ShellToolbarHost,
  ShellToolbarRail,
  ShellToolbarRegion,
  type ShellToolbarMode,
} from './shell-toolbar.gts'

/**
 * Where the sidebar and the aside start: `default` puts the header across the top, over both;
 * `alt` runs them the full height, with the header beside them.
 */
export type AppShellLayout = 'default' | 'alt'

/** What a bar draws where content scrolls under it: a line, a fade, or nothing. */
export type AppShellScrollEdge = 'hard' | 'soft' | 'none'

export interface AppShellBarSignature {
  Args: {
    /**
     * Whether it is a material (`jn-material`), so it turns to glass where the app asks for it
     * (`data-jn-material="glass"`). Default `true`.
     */
    material?: boolean
    /** What it draws where content scrolls under it. Default `hard`, a line. */
    scrollEdge?: AppShellScrollEdge
    /** The tag to render instead of the region's own. */
    as?: TagName
  }
  Blocks: { default: [] }
  Element: HTMLElement
}

export interface AppShellPaneSignature {
  Args: {
    /** Its name for assistive technology. Default `Main` for the sidebar, `Details` for the aside. */
    label?: string
    /** Whether it is a material (`jn-material`, the `sidebar` surface). Default `false`. */
    material?: boolean
    /** The tag to render instead of the region's own (`nav` for the sidebar, `aside`). */
    as?: TagName
  }
  Blocks: { default: [] }
  Element: HTMLElement
}

export interface AppShellMainSignature {
  Args: {
    /** Set by the shell: the id its skip link goes to. */
    mainId: string
    /**
     * Set by the shell: whether the content is what scrolls. A scrolling region needs keyboard
     * access, so it is then in the tab order (`tabindex="0"`), and the arrow keys scroll it.
     */
    scrolls?: boolean
  }
  Blocks: { default: [] }
  Element: HTMLElement
}

const edge = (value: AppShellScrollEdge | undefined): string | undefined =>
  value === 'none' ? undefined : (value ?? 'hard')

const materialClass = (material: boolean | undefined, fallback: boolean): string | undefined =>
  (material ?? fallback) ? 'jn-material' : undefined

const Header: TOC<AppShellBarSignature> = <template>
  <As
    @as={{if @as @as "header"}}
    class={{materialClass @material true}}
    data-material="bar"
    data-scroll-edge={{edge @scrollEdge}}
    data-jn-app-shell-header
    ...attributes
  >{{yield}}</As>
</template>

const Footer: TOC<AppShellBarSignature> = <template>
  <As
    @as={{if @as @as "footer"}}
    class={{materialClass @material true}}
    data-material="bar"
    data-scroll-edge={{edge @scrollEdge}}
    data-scroll-edge-side="top"
    data-jn-app-shell-footer
    ...attributes
  >{{yield}}</As>
</template>

const Sidebar: TOC<AppShellPaneSignature> = <template>
  <As
    @as={{if @as @as "nav"}}
    class={{materialClass @material false}}
    data-material="sidebar"
    data-material-blending="behind-window"
    aria-label={{if @label @label (t messages.appShellSidebarLabel)}}
    data-jn-app-shell-sidebar
    ...attributes
  >{{yield}}</As>
</template>

const Aside: TOC<AppShellPaneSignature> = <template>
  <As
    @as={{if @as @as "aside"}}
    class={{materialClass @material false}}
    data-material="sidebar"
    aria-label={{if @label @label (t messages.appShellAsideLabel)}}
    data-jn-app-shell-aside
    ...attributes
  >{{yield}}</As>
</template>

const Main: TOC<AppShellMainSignature> = <template>
  <main id={{@mainId}} tabindex={{if @scrolls "0" "-1"}} data-jn-app-shell-main ...attributes>
    {{yield}}
  </main>
</template>

/** What an app shell yields: its regions. */
export interface AppShellParts {
  /** The bar across the top: a `<header>`, sticky, and a material. */
  Header: typeof Header
  /** The navigation beside the content: a `<nav>` named `Main`. */
  Sidebar: typeof Sidebar
  /** The content: the page's `<main>`, which the skip link goes to. */
  Main: WithBoundArgs<typeof Main, 'mainId' | 'scrolls'>
  /** A pane after the content: an `<aside>` named `Details`. */
  Aside: typeof Aside
  /** The bar across the bottom: a `<footer>`, sticky, and a material. A phone's tab bar goes here. */
  Footer: typeof Footer
  /**
   * The rail at the right, on a screen with a system rail (see `@toolbar`): its block goes at
   * the top of the rail, over the page's `<ShellToolbarItems>`. It renders nothing elsewhere.
   */
  Toolbar: WithBoundArgs<typeof ShellToolbarRegion, 'host'>
  /** Whether the app has a rail, so a control in `Toolbar` can hide in its usual place. */
  hasToolbar: boolean
  /** The id of `Main`, for a link of your own to it. */
  mainId: string
}

export interface AppShellSignature {
  Args: {
    /** Default `default`: the header over the sidebar. `alt` runs the sidebar the full height. */
    layout?: AppShellLayout
    /**
     * Whether it fills the window and only its content scrolls, under its bars, as an installed
     * app's does. Default `false`: the page scrolls, and the bars stick.
     */
    fullscreen?: boolean
    /** Whether it starts with a link that skips to the content. Default `true`. */
    skipLink?: boolean
    /** The skip link's text. Default `Skip to main content`. */
    skipLinkLabel?: string
    /** Its name, for `AppShellHarness` (`data-test-jn-name`). */
    name?: string
    /**
     * When it renders the rail at the right: `auto` (default) on a screen with a system rail
     * (the iPhone Duo outer screen, in portrait), `on` always, `off` never.
     */
    toolbar?: ShellToolbarMode
  }
  Blocks: { default: [AppShellParts] }
  Element: HTMLDivElement
}

/**
 * The frame of an app: a header, a sidebar, the content, an aside and a footer, each a landmark,
 * in a grid. Joinery's own (shadcn/ui has no shell): Saas UI's and Mantine's `AppShell`, in
 * Joinery's terms. Render only the regions the app has.
 *
 *   <AppShell as |shell|>
 *     <shell.Header>Acme</shell.Header>
 *     <shell.Sidebar>…</shell.Sidebar>
 *     <shell.Main>{{outlet}}</shell.Main>
 *   </AppShell>
 *
 * Its first element is a link that skips to `Main`, shown when it has focus. Its bars keep clear
 * of the device's safe areas (`--jn-safe-top` and the rest), and are materials. It wraps the
 * app, so it is a wrapper for the harnesses (`data-test-jn-wrapper`), and its elements are
 * styled by `data-jn-app-shell-*` attributes. `--app-shell-header-height` and
 * `--app-shell-footer-height` (3.5rem each) set the bars' heights.
 */
export default class AppShell extends Component<AppShellSignature> {
  toolbar = new ShellToolbarHost(this, () => this.args.toolbar ?? 'auto')

  get mainId(): string {
    return idFor(this, 'main')
  }

  /** Moves focus to the content, as the link's fragment would in a page with no router. */
  skip = (event: Event): void => {
    const main = (event.currentTarget as HTMLElement).ownerDocument.getElementById(this.mainId)
    if (!main) return
    event.preventDefault()
    main.focus()
    main.scrollIntoView({ block: 'start' })
  }

  <template>
    <div
      data-jn-app-shell
      data-layout={{if @layout @layout "default"}}
      data-fullscreen={{if @fullscreen ""}}
      data-test-jn="app-shell"
      data-test-jn-wrapper
      data-test-jn-name={{@name}}
      ...attributes
    >
      {{#unless (isFalse @skipLink)}}
        <a href="#{{this.mainId}}" data-jn-app-shell-skip-link {{on "click" this.skip}}>{{if
            @skipLinkLabel
            @skipLinkLabel
            (t messages.appShellSkipToMain)
          }}</a>
      {{/unless}}
      {{this.toolbar.marker}}
      <Provide @data={{this.toolbar}} @key={{ShellToolbarHost}} @element={{false}}>
        {{yield
          (hash
            Header=Header
            Sidebar=Sidebar
            Main=(component Main mainId=this.mainId scrolls=@fullscreen)
            Aside=Aside
            Footer=Footer
            Toolbar=(component ShellToolbarRegion host=this.toolbar)
            hasToolbar=this.toolbar.hasToolbar
            mainId=this.mainId
          )
        }}
      </Provide>
      {{#if this.toolbar.renders}}<ShellToolbarRail @host={{this.toolbar}} />{{/if}}
    </div>
  </template>
}

function isFalse(value: unknown): boolean {
  return value === false
}
