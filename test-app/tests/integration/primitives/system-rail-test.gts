import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { settled } from '@ember/test-helpers'
import { destroy } from '@ember/destroyable'
import { isRailInset, systemRail } from '@ember-joinery/primitives/system-rail'

/** Gives every rail probe the safe area at the right that Safari gives on the Duo. */
function emulateRail(): HTMLStyleElement {
  const style = document.createElement('style')
  style.textContent = '[data-jn-system-rail-probe] { padding-right: 84px !important; }'
  document.head.append(style)
  window.dispatchEvent(new Event('resize'))
  return style
}

module('Integration | primitives | system-rail', function (hooks) {
  setupRenderingTest(hooks)

  test('the Duo puts its rail in the safe area at the right only', function (assert) {
    assert.true(isRailInset(0, 84), 'the Duo outer screen, portrait and landscape')
    assert.false(isRailInset(0, 0), 'an iPhone in portrait, a desktop')
    assert.false(isRailInset(47, 47), 'an iPhone in landscape')
    assert.false(isRailInset(59, 59), 'an iPhone with the Dynamic Island in landscape')
    assert.false(isRailInset(0, 12), 'a small inset')
    assert.false(isRailInset(84, 0), 'an inset at the left: the rail column is at the right')
  })

  test('it reads the safe areas, and follows a change', async function (assert) {
    const owner = {}
    const rail = systemRail(owner)
    assert.false(rail.matches, 'the test browser has no safe areas')
    assert
      .dom('[data-jn-system-rail-probe]', document.body)
      .exists({ count: 1 }, 'a hidden probe reads them')
    assert.dom('[data-jn-system-rail-probe]', document.body).hasAttribute('aria-hidden', 'true')

    const style = emulateRail()
    assert.true(rail.matches, 'the safe area of the Duo: a rail')

    style.remove()
    window.dispatchEvent(new Event('resize'))
    assert.false(rail.matches, 'no safe area: no rail')

    destroy(owner)
    await settled()
    assert
      .dom('[data-jn-system-rail-probe]', document.body)
      .doesNotExist('the probe goes with its owner')
    const again = emulateRail()
    assert.false(rail.matches, 'and it stops listening')
    again.remove()
  })

  test('it has no rail where there is no window', function (assert) {
    assert.false(systemRail({}, undefined).matches)
  })
})
