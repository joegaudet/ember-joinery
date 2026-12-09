import { Harness } from './harness.ts'
import { accessibleName } from './-private/checkable.ts'

/**
 * Reads the shell toolbar of `@ember-joinery/ember`: the rail that `AppShell`, `WindowFrame`,
 * `SplitView` and `Inspector` render at the right, on a screen with a system rail.
 *
 *   const rail = new AppShellHarness('app').toolbar
 *   assert.deepEqual(rail.items.map(item => item.textContent), ['New post'])
 */
export class ShellToolbarHarness extends Harness {
  static override component = 'shell-toolbar'

  /** Its accessible name: `Toolbar`, translated. */
  get label(): string {
    return accessibleName(this.element)
  }

  /** The app's own controls at the top of the rail (the `Toolbar` block), in order. */
  get controls(): HTMLElement[] {
    return this.#children('lead')
  }

  /** What the pages put in it with `<ShellToolbarItems>`, in order. */
  get items(): HTMLElement[] {
    return this.#children('items')
  }

  #children(part: 'lead' | 'items'): HTMLElement[] {
    const holder = this.element.querySelector(`[data-jn-shell-toolbar-${part}]`)
    return Array.from(holder?.children ?? []) as HTMLElement[]
  }
}
