import type { TestHooks } from './test-hooks.ts'

/**
 * `@ember-joinery/primitives/system-rail`'s `SYSTEM_RAIL_QUERY`. The test-support package does
 * not depend on primitives, so it keeps a copy; a test checks that the two are the same.
 */
export const EMULATED_SYSTEM_RAIL_QUERY =
  '(orientation: portrait) and (min-width: 440px) and (max-width: 520px) and (max-height: 720px)'

export interface SystemRailEmulation {
  /** Whether the emulated screen has a system rail now. */
  readonly matches: boolean
  /** Turns the emulated phone: `true` is the Duo outer screen in portrait. Listeners hear it. */
  set(matches: boolean): void
}

class EmulatedRailList extends EventTarget implements MediaQueryList {
  readonly media = EMULATED_SYSTEM_RAIL_QUERY
  onchange: ((this: MediaQueryList, event: MediaQueryListEvent) => unknown) | null = null
  readonly #matches: () => boolean
  readonly #legacy = new Set<(event: MediaQueryListEvent) => void>()

  constructor(matches: () => boolean) {
    super()
    this.#matches = matches
  }

  get matches(): boolean {
    return this.#matches()
  }

  addListener(listener: ((event: MediaQueryListEvent) => void) | null): void {
    if (listener) this.#legacy.add(listener)
  }

  removeListener(listener: ((event: MediaQueryListEvent) => void) | null): void {
    if (listener) this.#legacy.delete(listener)
  }

  notify(): void {
    const event = new MediaQueryListEvent('change', { matches: this.matches, media: this.media })
    this.dispatchEvent(event)
    this.onchange?.call(this, event)
    for (const listener of this.#legacy) listener(event)
  }
}

/**
 * Emulates a screen with a system rail (the iPhone Duo outer screen, in portrait), so a shell
 * with `@toolbar="auto"` renders its rail in a test. Before each test it makes
 * `matchMedia(SYSTEM_RAIL_QUERY)` answer from the emulation; after each, it puts it back.
 *
 *   module('posts on the Duo', function (hooks) {
 *     setupRenderingTest(hooks)
 *     const rail = setupSystemRail(hooks) // the rail is there
 *
 *     test('the actions move', async function (assert) {
 *       await render(<template><Posts /></template>)
 *       assert.true(new AppShellHarness().hasShellToolbar)
 *       rail.set(false) // turned to landscape
 *       await settled()
 *       assert.false(new AppShellHarness().hasShellToolbar)
 *     })
 *   })
 */
export function setupSystemRail(
  hooks: TestHooks,
  options: { matches?: boolean } = {},
): SystemRailEmulation {
  let matches = options.matches ?? true
  let list: EmulatedRailList | undefined
  let original: typeof window.matchMedia | undefined

  hooks.beforeEach(() => {
    matches = options.matches ?? true
    list = undefined
    const real = window.matchMedia
    original = real
    window.matchMedia = (query: string): MediaQueryList => {
      if (query !== EMULATED_SYSTEM_RAIL_QUERY) return real.call(window, query)
      return (list ??= new EmulatedRailList(() => matches))
    }
  })

  hooks.afterEach(() => {
    if (original) window.matchMedia = original
    original = undefined
  })

  return {
    get matches() {
      return matches
    },
    set(value: boolean) {
      if (value === matches) return
      matches = value
      list?.notify()
    },
  }
}
