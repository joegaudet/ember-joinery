import { isNumber, isUndefined } from '@sindresorhus/is'
import Component from '@glimmer/component'
import { cached, tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import type { WithBoundArgs } from '@glint/template'
import { ChevronLeft, PanelLeft } from 'lucide'
import { As, type TagName } from '@ember-joinery/primitives/as'
import { controllable } from '@ember-joinery/primitives/controllable-state'
import { idFor } from '@ember-joinery/primitives/id'
import { t } from '@ember-joinery/primitives/i18n'
import { part, type PartModifier, type PartSpec } from '@ember-joinery/primitives/part'
import {
  ResizableGroup,
  type ResizableLayoutMap,
  type ResizableLayoutMeta,
} from '@ember-joinery/primitives/resizable'
import { visuallyHidden } from '@ember-joinery/primitives/visually-hidden'
import Button from './button.gts'
import Icon, { type IconNode } from './icon.gts'
import { messages } from '../messages.ts'

/** The cookie the split view keeps its visibility and its column widths in. */
export const SPLIT_VIEW_COOKIE_NAME = 'split_view_state'
/** How long the cookie lasts, in seconds: a week, as the sidebar's. */
export const SPLIT_VIEW_COOKIE_MAX_AGE = 60 * 60 * 24 * 7
/** The width in pixels below which a split view shows one column at a time. */
export const SPLIT_VIEW_COMPACT_BREAKPOINT = 768

/** Which columns a wide view shows, as SwiftUI's `NavigationSplitViewVisibility`. */
export type SplitViewVisibility = 'all' | 'double-column' | 'detail-only'

/** A column of a split view. */
export type SplitViewColumn = 'sidebar' | 'content' | 'detail'

/** How the sidebar shows in a view that is too narrow for its columns side by side. */
export type SplitViewMode = 'tile' | 'overlay' | 'displace'

/** What the cookie holds: the visibility, and the widths of the leading columns in pixels. */
export interface SplitViewState {
  visibility?: SplitViewVisibility
  sidebar?: number
  content?: number
}

const VISIBILITIES: readonly unknown[] = ['all', 'double-column', 'detail-only']

/** The widths of the leading columns in pixels, and the width the detail needs. */
const WIDTHS = {
  sidebar: { min: 180, default: 256, max: 400 },
  content: { min: 240, default: 320, max: 480 },
  detail: { min: 320 },
} as const

const isWidth = (value: unknown): value is number =>
  isNumber(value) && Number.isFinite(value) && value > 0

/**
 * The state that the split view keeps in its cookie each time the user changes it. An empty
 * object when there is no cookie. Give its values back to the view:
 *
 *   const saved = splitViewStateFromCookie()
 *
 *   <SplitView @defaultVisibility={{saved.visibility}} as |view|>
 *     <view.Sidebar @defaultWidth={{saved.sidebar}}>…</view.Sidebar>
 */
export function splitViewStateFromCookie(
  cookieName: string = SPLIT_VIEW_COOKIE_NAME,
  doc: Document | undefined = isUndefined(globalThis.document) ? undefined : document,
): SplitViewState {
  const prefix = `${cookieName}=`
  const entry = doc?.cookie
    .split(';')
    .map(cookie => cookie.trim())
    .find(cookie => cookie.startsWith(prefix))
  if (entry === undefined) return {}
  let saved: Record<string, unknown>
  try {
    saved = JSON.parse(decodeURIComponent(entry.slice(prefix.length))) as Record<string, unknown>
  } catch {
    return {}
  }
  const state: SplitViewState = {}
  if (VISIBILITIES.includes(saved?.['visibility'])) {
    state.visibility = saved['visibility'] as SplitViewVisibility
  }
  if (isWidth(saved?.['sidebar'])) state.sidebar = saved['sidebar']
  if (isWidth(saved?.['content'])) state.content = saved['content']
  return state
}

const materialClass = (material: boolean | undefined): string | undefined =>
  material ? 'jn-material' : undefined

const isSidebar = (column: SplitViewColumn): boolean => column === 'sidebar'

const or = (value: number | undefined, fallback: number): number => value ?? fallback

interface NeedSignature {
  Args: { view: SplitView; column: 'sidebar' | 'content'; width: number }
}

/**
 * Tells the view the width that a leading column needs. When the app stops rendering the
 * column, it tells the view that the column needs no width, so the view has no such column.
 */
class Need extends Component<NeedSignature> {
  willDestroy(): void {
    super.willDestroy()
    this.args.view.note(this.args.column, 0)
  }

  <template>{{@view.note @column @width}}</template>
}

export interface SplitViewLeadingSignature {
  Args: {
    /** Its name for assistive technology. Default `Sidebar`, or `Content` for the middle column. */
    label?: string
    /** Its smallest width in pixels. Default 180 for the sidebar, 240 for the content. */
    minWidth?: number
    /** Its first width in pixels. Default 256 for the sidebar, 320 for the content. */
    defaultWidth?: number
    /** Its largest width in pixels. Default 400 for the sidebar, 480 for the content. */
    maxWidth?: number
    /** Whether it is a material (`jn-material`, the `sidebar` surface). Default `false`. */
    material?: boolean
    /** The tag to render. Default `section`. */
    as?: TagName
    /** @internal Bound by the view. */
    view: SplitView
    /** @internal Bound by the view. */
    column: 'sidebar' | 'content'
  }
  Blocks: {
    /** What the column holds. It scrolls when it does not fit. */
    default: []
  }
  Element: HTMLElement
}

/**
 * A leading column: the sidebar or the content. A tiled column is a panel of the view's
 * resizable group, followed by its separator. An overlaid sidebar is not a panel, so the other
 * columns keep their shares.
 */
const Leading: TOC<SplitViewLeadingSignature> = <template>
  {{#let (widthsOf @column) as |widths|}}
    <Need @view={{@view}} @column={{@column}} @width={{or @defaultWidth widths.default}} />
    {{#if (@view.shows @column)}}
      {{#if (@view.floats @column)}}
        <As
          @as={{if @as @as "section"}}
          id={{@view.columnId @column}}
          class={{materialClass @material}}
          data-material="sidebar"
          data-material-blending={{if (isSidebar @column) "behind-window"}}
          aria-label={{if @label @label (t (columnLabel @column))}}
          tabindex="-1"
          data-jn-split-view-column={{@column}}
          data-floating
          ...attributes
          {{@view.floating}}
        ><div data-jn-split-view-scroller>{{yield}}</div></As>
      {{else}}
        <As
          @as={{if @as @as "section"}}
          class={{materialClass @material}}
          data-material="sidebar"
          data-material-blending={{if (isSidebar @column) "behind-window"}}
          aria-label={{if @label @label (t (columnLabel @column))}}
          data-jn-split-view-column={{@column}}
          ...attributes
          {{@view.group.panel
            id=(@view.columnId @column)
            defaultSize=(@view.widthOf @column (or @defaultWidth widths.default))
            minSize=(or @minWidth widths.min)
            maxSize=(or @maxWidth widths.max)
            groupResizeBehavior="preserve-pixel-size"
          }}
        ><div data-jn-split-view-scroller>{{yield}}</div></As>
        <div
          aria-label={{t (resizeLabel @column)}}
          data-jn-split-view-separator
          {{@view.group.handle}}
        ></div>
      {{/if}}
    {{/if}}
  {{/let}}
</template>

export interface SplitViewDetailSignature {
  Args: {
    /** Its name for assistive technology. Default `Detail`. */
    label?: string
    /**
     * The width in pixels that it needs. A view narrower than this plus the default widths of
     * the leading columns shows its sidebar as `@mode` says. Default 320.
     */
    minWidth?: number
    /** Whether it is a material (`jn-material`, the `sidebar` surface). Default `false`. */
    material?: boolean
    /** The tag to render. Default `section`. */
    as?: TagName
    /** @internal Bound by the view. */
    view: SplitView
  }
  Blocks: {
    /** The main content. It scrolls when it does not fit. */
    default: []
  }
  Element: HTMLElement
}

const Detail: TOC<SplitViewDetailSignature> = <template>
  {{@view.note "detail" (or @minWidth WIDTHS.detail.min)}}
  <As
    @as={{if @as @as "section"}}
    class={{materialClass @material}}
    data-material="sidebar"
    aria-label={{if @label @label (t messages.splitViewDetailLabel)}}
    data-jn-split-view-column="detail"
    ...attributes
    {{@view.group.panel id=(@view.columnId "detail")}}
  ><div data-jn-split-view-scroller>{{yield}}</div></As>
</template>

export interface SplitViewButtonSignature {
  Args: {
    /** Its name for assistive technology. Default `Toggle Sidebar`, or `Back`. */
    label?: string
    /** Its icon: one from `lucide`. Default `PanelLeft`, or `ChevronLeft`. */
    icon?: IconNode
    /** @internal Bound by the view. */
    view: SplitView
  }
  /** A ghost, small icon Button. */
  Element: HTMLButtonElement | HTMLAnchorElement
}

/** A button that hides and shows the sidebar. A compact view does not render it. */
const SidebarToggle: TOC<SplitViewButtonSignature> = <template>
  {{#unless @view.isCompact}}
    <Button
      @variant="ghost"
      @size="icon-sm"
      type="button"
      aria-expanded={{if @view.isSidebarShown "true" "false"}}
      aria-controls={{@view.columnId "sidebar"}}
      data-jn-split-view-toggle
      ...attributes
      {{on "click" @view.toggleSidebar}}
    >
      <Icon @icon={{if @icon @icon PanelLeft}} class="jn-rtl-flip" />
      <span {{visuallyHidden}}>{{if @label @label (t messages.splitViewToggleSidebar)}}</span>
    </Button>
  {{/unless}}
</template>

/** A button that goes to the column before. Only a compact view past its first column renders it. */
const BackButton: TOC<SplitViewButtonSignature> = <template>
  {{#if @view.canGoBack}}
    <Button
      @variant="ghost"
      @size="icon-sm"
      type="button"
      data-jn-split-view-back
      ...attributes
      {{on "click" @view.back}}
    >
      <Icon @icon={{if @icon @icon ChevronLeft}} class="jn-rtl-flip" />
      <span {{visuallyHidden}}>{{if @label @label (t messages.splitViewBack)}}</span>
    </Button>
  {{/if}}
</template>

function widthsOf(column: 'sidebar' | 'content') {
  return WIDTHS[column]
}

function columnLabel(column: 'sidebar' | 'content') {
  return column === 'sidebar' ? messages.splitViewSidebarLabel : messages.splitViewContentLabel
}

function resizeLabel(column: 'sidebar' | 'content') {
  return column === 'sidebar' ? messages.splitViewResizeSidebar : messages.splitViewResizeContent
}

const isFalse = (value: unknown): boolean => value === false

const isOverlaid = (layout: string | undefined): boolean => layout === 'overlaid'

/** What a split view yields: its columns, its buttons and its state. */
export interface SplitViewParts {
  /** The first column: a `<section>` named `Sidebar`. */
  Sidebar: WithBoundArgs<typeof Leading, 'view' | 'column'>
  /** The optional middle column, for a list: a `<section>` named `Content`. */
  Content: WithBoundArgs<typeof Leading, 'view' | 'column'>
  /** The last column, for the main content: a `<section>` named `Detail`. */
  Detail: WithBoundArgs<typeof Detail, 'view'>
  /** A button that hides and shows the sidebar. */
  SidebarToggle: WithBoundArgs<typeof SidebarToggle, 'view'>
  /** A button that goes to the column before, in a compact view. */
  BackButton: WithBoundArgs<typeof BackButton, 'view'>
  /** Which columns a wide view shows. */
  visibility: SplitViewVisibility
  /** Sets which columns a wide view shows. */
  setVisibility: (visibility: SplitViewVisibility) => void
  /** Hides or shows the sidebar. In a compact view, it shows the sidebar column. */
  toggleSidebar: () => void
  /** Whether the view is narrower than `@compactBreakpoint`, and shows one column at a time. */
  isCompact: boolean
  /** The column a compact view shows. */
  compactColumn: SplitViewColumn
  /** Sets the column a compact view shows. Call it when the user picks an item. */
  showColumn: (column: SplitViewColumn) => void
  /** Goes to the column before the one a compact view shows. */
  back: () => void
}

export interface SplitViewSignature {
  Args: {
    /** Which columns a wide view shows, controlled: `all`, `double-column` or `detail-only`. */
    visibility?: SplitViewVisibility
    /** The first visibility, uncontrolled. Default `all`. */
    defaultVisibility?: SplitViewVisibility
    /** Called with each new visibility. */
    onVisibilityChange?: (visibility: SplitViewVisibility) => void
    /**
     * How the sidebar shows in a view that is too narrow for its columns side by side: `tile`
     * (the default), `overlay` (over the detail) or `displace` (it pushes the detail).
     */
    mode?: SplitViewMode
    /** Whether the separators move. Default `true`. `false` gives fixed widths and a 1px line. */
    resizable?: boolean
    /** The width in pixels below which the view shows one column at a time. Default 768. */
    compactBreakpoint?: number
    /** The column a compact view shows, controlled. */
    compactColumn?: SplitViewColumn
    /** The first compact column, uncontrolled. Default `sidebar`. */
    defaultCompactColumn?: SplitViewColumn
    /** Called with each new compact column. */
    onCompactColumnChange?: (column: SplitViewColumn) => void
    /**
     * The cookie for the visibility and the column widths. Default `split_view_state`; `false`
     * keeps no cookie. Read it with `splitViewStateFromCookie()`.
     */
    cookieName?: string | false
    /** Its name, for `SplitViewHarness` (`data-test-jn-name`). */
    name?: string
  }
  Blocks: { default: [SplitViewParts] }
  Element: HTMLDivElement
}

/**
 * Two or three columns side by side: a sidebar, an optional content list and a detail. Joinery's
 * own (shadcn/ui has no split view), after SwiftUI's `NavigationSplitView`. It is built on the
 * `Resizable` primitive, so each line between two columns is a `role="separator"`.
 *
 *   <SplitView as |view|>
 *     <view.Sidebar>…</view.Sidebar>
 *     <view.Content>…</view.Content>
 *     <view.Detail><view.SidebarToggle /> …</view.Detail>
 *   </SplitView>
 *
 * A view narrower than `@compactBreakpoint` shows one column at a time. It wraps the app, so it
 * is a wrapper for the harnesses (`data-test-jn-wrapper`), and its elements are styled by
 * `data-jn-split-view-*` attributes.
 */
export default class SplitView extends Component<SplitViewSignature> {
  visibilityState = controllable(this, 'visibility', 'all')
  columnState = controllable(this, 'compactColumn', 'sidebar')

  /** The view's own width in CSS pixels. Infinity before the first measure. */
  @tracked width = Infinity

  /**
   * @internal The resizable group that the tiled columns are panels of. A group scales its
   * panels when one comes or goes. Thus each set of columns has a new group, which starts from
   * the widths of the leading columns and gives the detail the rest.
   */
  @cached
  get group(): ResizableGroup {
    void this.visibility
    void this.isCompact
    void this.sidebarLayout
    return new ResizableGroup({
      disabled: () => this.args.resizable === false,
      disableCursor: () => this.args.resizable === false,
      onLayoutChanged: () => this.layoutChanged,
    })
  }

  #root: HTMLElement | undefined

  /** The width each column needs, which the columns tell when they render. 0 is no column. */
  #needs: Record<SplitViewColumn, number> = { sidebar: 0, content: 0, detail: 0 }

  /** The widths the user gave the leading columns, for the cookie and for a column that returns. */
  @tracked widths: { sidebar?: number; content?: number } = {}

  /** The element that had focus when an overlaid sidebar opened, for focus to go back to. */
  #opener: HTMLElement | undefined

  /** Whether the overlaid sidebar takes focus when it renders: only when the user opened it. */
  #focusSidebar = false

  /** Whether focus was in the view when a compact view changed its column. */
  #moveFocus = false

  get visibility(): SplitViewVisibility {
    return this.visibilityState.value
  }

  get compactColumn(): SplitViewColumn {
    return this.columnState.value
  }

  get isCompact(): boolean {
    return this.width < (this.args.compactBreakpoint ?? SPLIT_VIEW_COMPACT_BREAKPOINT)
  }

  get isSidebarShown(): boolean {
    return this.visibility === 'all'
  }

  get canGoBack(): boolean {
    return this.isCompact && this.compactColumn !== 'sidebar'
  }

  /**
   * How a wide view shows its sidebar. It is `overlaid` or `displaced` only while the view is
   * narrower than the widths its columns need. The needs are not tracked: they are known after
   * the first render, and the width is not known before that.
   */
  get sidebarLayout(): 'tiled' | 'overlaid' | 'displaced' | 'hidden' | undefined {
    if (this.isCompact) return undefined
    if (!this.isSidebarShown) return 'hidden'
    const needs = this.#needs
    const mode = this.args.mode ?? 'tile'
    if (mode === 'tile' || this.width >= needs.sidebar + needs.content + needs.detail) {
      return 'tiled'
    }
    return mode === 'overlay' ? 'overlaid' : 'displaced'
  }

  /** @internal A column tells the width it needs. */
  note = (column: SplitViewColumn, width: number): undefined => {
    this.#needs[column] = width
  }

  /** @internal Whether a leading column renders. A compact view renders each, and shows one. */
  shows = (column: 'sidebar' | 'content'): boolean =>
    this.isCompact ||
    (column === 'sidebar' ? this.isSidebarShown : this.visibility !== 'detail-only')

  /** @internal Whether a leading column is over the detail, not a panel of the group. */
  floats = (column: 'sidebar' | 'content'): boolean =>
    column === 'sidebar' && this.sidebarLayout === 'overlaid'

  /** @internal */
  columnId = (column: SplitViewColumn): string => idFor(this, column)

  /** @internal A column's first width: the one the user gave it, or its default. */
  widthOf = (column: 'sidebar' | 'content', fallback: number): number =>
    this.widths[column] ?? fallback

  setVisibility = (visibility: SplitViewVisibility): void => {
    const hides = this.isSidebarShown && visibility !== 'all'
    const active = this.#root?.ownerDocument.activeElement
    if (hides) this.#keepFocus(active)
    this.visibilityState.set(visibility)
    if (!hides && this.sidebarLayout === 'overlaid' && !this.#focusSidebar) {
      this.#opener = active instanceof HTMLElement ? active : undefined
      this.#focusSidebar = true
    }
    this.#save()
  }

  /**
   * The sidebar goes from the page when it hides, so focus in it would be lost. Focus goes to
   * the element that opened an overlaid sidebar, or to a toggle outside the sidebar.
   */
  #keepFocus(active: Element | null | undefined): void {
    const sidebar = this.#column('sidebar')
    const opener = this.#opener
    this.#opener = undefined
    if (!sidebar || !active || !(sidebar === active || sidebar.contains(active))) return
    const target = opener?.isConnected
      ? opener
      : [...this.#root!.querySelectorAll<HTMLElement>('[data-jn-split-view-toggle]')].find(
          toggle => !sidebar.contains(toggle),
        )
    target?.focus()
  }

  toggleSidebar = (): void => {
    if (this.isCompact) this.showColumn('sidebar')
    else if (!this.isSidebarShown) this.setVisibility('all')
    else this.setVisibility(this.#needs.content ? 'double-column' : 'detail-only')
  }

  showColumn = (column: SplitViewColumn): void => {
    const root = this.#root
    this.#moveFocus =
      this.isCompact &&
      column !== this.compactColumn &&
      !!root?.contains(root.ownerDocument.activeElement)
    this.columnState.set(column)
  }

  /**
   * A compact view hides the column that had focus, and a back button can go. Focus then goes
   * to the column that shows, so it is not lost to the body.
   */
  #focusColumn(column: SplitViewColumn): void {
    if (!this.#moveFocus) return
    this.#moveFocus = false
    const active = this.#root?.ownerDocument.activeElement
    // Focus is still on an element that shows: the user keeps it.
    if (active && active !== active.ownerDocument.body && active.getClientRects().length) return
    const target = this.#column(column)
    if (!target) return
    if (!target.hasAttribute('tabindex')) target.setAttribute('tabindex', '-1')
    target.focus({ preventScroll: true })
  }

  back = (): void => {
    const column = this.compactColumn
    if (column === 'detail') this.showColumn(this.#needs.content ? 'content' : 'sidebar')
    else if (column === 'content') this.showColumn('sidebar')
  }

  #column(column: SplitViewColumn): HTMLElement | null {
    return (
      this.#root?.querySelector<HTMLElement>(
        `:scope > [data-jn-split-view-group] > [data-jn-split-view-column="${column}"]`,
      ) ?? null
    )
  }

  /** The user moved a separator: keeps the widths of the leading columns. */
  layoutChanged = (_: number[], __: ResizableLayoutMap, meta: ResizableLayoutMeta): void => {
    if (!meta.isUserInteraction || this.isCompact) return
    const widths = { ...this.widths }
    for (const column of ['sidebar', 'content'] as const) {
      const width = this.#column(column)?.offsetWidth
      if (width && !this.floats(column)) widths[column] = width
    }
    this.widths = widths
    this.#save()
  }

  #save(): void {
    const name = this.args.cookieName ?? SPLIT_VIEW_COOKIE_NAME
    const doc = this.#root?.ownerDocument
    if (name === false || !doc) return
    const state: SplitViewState = { visibility: this.visibility, ...this.widths }
    const value = encodeURIComponent(JSON.stringify(state))
    doc.cookie = `${name}=${value}; path=/; max-age=${SPLIT_VIEW_COOKIE_MAX_AGE}`
  }

  /** @internal Measures the root (not the window), and hears Escape and the harness. */
  setup: PartModifier = part(() => {
    // The part runs again after each render that changes the column, when the column shows.
    this.#focusColumn(this.compactColumn)
    return this.#setup
  })

  #setup: PartSpec = {
    element: element => {
      this.#root = element
      const measure = () => {
        if (this.isDestroying) return
        // The width the group is wider by while the sidebar displaces the detail.
        element.style.setProperty('--jn-split-view-sidebar', `${this.#needs.sidebar}px`)
        if (element.offsetWidth !== this.width) this.width = element.offsetWidth
      }
      // Not during this render, which has read the width already.
      queueMicrotask(measure)
      const observer = new ResizeObserver(measure)
      observer.observe(element)
      const show = (event: Event) => this.showColumn((event as CustomEvent<SplitViewColumn>).detail)
      // For `SplitViewHarness.showColumn()`, which has no control of the app's to click.
      element.addEventListener('joinery:show-column', show)
      return () => {
        observer.disconnect()
        element.removeEventListener('joinery:show-column', show)
      }
    },
    on: {
      keydown: event => {
        if (event.key !== 'Escape' || this.sidebarLayout !== 'overlaid') return
        event.preventDefault()
        this.toggleSidebar()
      },
    },
  }

  /** @internal The overlaid sidebar takes focus when the user opened it. */
  floating: PartModifier = part(() => ({
    element: element => {
      if (this.#focusSidebar) element.focus({ preventScroll: true })
      this.#focusSidebar = false
    },
  }))

  <template>
    <div
      data-jn-split-view
      data-visibility={{this.visibility}}
      data-mode={{if @mode @mode "tile"}}
      data-sidebar={{this.sidebarLayout}}
      data-compact={{if this.isCompact ""}}
      data-compact-column={{this.compactColumn}}
      data-test-jn="split-view"
      data-test-jn-wrapper
      data-test-jn-name={{@name}}
      ...attributes
      {{this.setup}}
    >
      <div data-jn-split-view-group {{this.group.group disabled=(isFalse @resizable)}}>
        {{yield
          (hash
            Sidebar=(component Leading view=this column="sidebar")
            Content=(component Leading view=this column="content")
            Detail=(component Detail view=this)
            SidebarToggle=(component SidebarToggle view=this)
            BackButton=(component BackButton view=this)
            visibility=this.visibility
            setVisibility=this.setVisibility
            toggleSidebar=this.toggleSidebar
            isCompact=this.isCompact
            compactColumn=this.compactColumn
            showColumn=this.showColumn
            back=this.back
          )
        }}
      </div>
      {{#if (isOverlaid this.sidebarLayout)}}
        {{! A click away closes the sidebar. The keyboard has Escape and the toggle. }}
        <div data-jn-split-view-backdrop aria-hidden="true" {{on "click" this.toggleSidebar}}></div>
      {{/if}}
    </div>
  </template>
}
