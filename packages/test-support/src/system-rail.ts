import type { TestHooks } from './test-hooks.ts'

export interface SystemRailEmulation {
  /** Whether the emulated screen has a system rail now. */
  readonly matches: boolean
  /** Gives the screen the Duo's rail (`true`) or takes it away (`false`). Listeners hear it. */
  set(matches: boolean): void
}

/**
 * Emulates a screen with a system rail (the iPhone Duo outer screen), so a shell with
 * `@toolbar="auto"` renders its rail in a test. `systemRail()` reads the safe areas with a
 * hidden probe; the emulation gives each probe the Duo's safe area at the right (84px) and sends
 * `resize`, as a turn of the phone does. After each test it takes the rule away.
 *
 *   module('posts on the Duo', function (hooks) {
 *     setupRenderingTest(hooks)
 *     const rail = setupSystemRail(hooks) // the rail is there
 *
 *     test('the actions move', async function (assert) {
 *       await render(<template><Posts /></template>)
 *       assert.true(new AppShellHarness().hasShellToolbar)
 *       rail.set(false)
 *       await settled()
 *       assert.false(new AppShellHarness().hasShellToolbar)
 *     })
 *   })
 */
export function setupSystemRail(
  hooks: TestHooks,
  options: { matches?: boolean } = {},
): SystemRailEmulation {
  let style: HTMLStyleElement | undefined

  const set = (matches: boolean) => {
    if (matches && !style) {
      style = document.createElement('style')
      style.textContent = '[data-jn-system-rail-probe] { padding-right: 84px !important; }'
      document.head.append(style)
    } else if (!matches && style) {
      style.remove()
      style = undefined
    } else {
      return
    }
    window.dispatchEvent(new Event('resize'))
  }

  hooks.beforeEach(() => set(options.matches ?? true))
  hooks.afterEach(() => set(false))

  return {
    get matches() {
      return style !== undefined
    },
    set,
  }
}
