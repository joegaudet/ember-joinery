import { tracked } from '@glimmer/tracking'
import { registerDestructor } from '@ember/destroyable'

/**
 * The screen that has a system rail: the iPhone Duo outer screen, in portrait. Its system
 * controls are in a rail at the right, and Safari lets the page draw under it. No other phone is
 * this wide and this short in portrait.
 *
 * shortcut: WebKit gives no device check and no `env()` value for the rail, so this is the
 * screen's size; replace it when WebKit gives a real signal.
 */
export const SYSTEM_RAIL_QUERY =
  '(orientation: portrait) and (min-width: 440px) and (max-width: 520px) and (max-height: 720px)'

/** Whether the screen has a system rail. Reading `matches` is reactive. */
export interface SystemRail {
  readonly matches: boolean
}

class Rail implements SystemRail {
  @tracked matches = false
}

/**
 * Whether the screen has a system rail (`SYSTEM_RAIL_QUERY`), followed until `parent` is
 * destroyed:
 *
 *   rail = systemRail(this)
 *   get hasRail() { return this.rail.matches }
 *
 * `view` is the window to ask, the page's by default. Without one (in Node), there is no rail.
 */
export function systemRail(
  parent: object,
  view: Pick<Window, 'matchMedia'> | undefined = globalThis.window,
): SystemRail {
  const rail = new Rail()
  if (!view) return rail
  const query = view.matchMedia(SYSTEM_RAIL_QUERY)
  rail.matches = query.matches
  const change = (event: MediaQueryListEvent) => (rail.matches = event.matches)
  query.addEventListener('change', change)
  registerDestructor(parent, () => query.removeEventListener('change', change))
  return rail
}
