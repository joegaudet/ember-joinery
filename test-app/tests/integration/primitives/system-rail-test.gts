import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { waitUntil } from '@ember/test-helpers'
import { destroy } from '@ember/destroyable'
import { SYSTEM_RAIL_QUERY, systemRail } from '@ember-joinery/primitives/system-rail'

/** A frame of this size: its window answers media queries for that viewport. */
async function screen(width: number, height: number): Promise<HTMLIFrameElement> {
  const frame = document.createElement('iframe')
  frame.style.cssText = `width: ${width}px; height: ${height}px; border: 0`
  document.querySelector('#ember-testing')!.append(frame)
  await waitUntil(() => frame.contentWindow?.document.readyState === 'complete')
  return frame
}

const view = (frame: HTMLIFrameElement) => frame.contentWindow as Window

module('Integration | primitives | system-rail', function (hooks) {
  setupRenderingTest(hooks)

  test('the query matches only the Duo outer screen in portrait', async function (assert) {
    const sizes: Array<[number, number, boolean, string]> = [
      [466, 680, true, 'the Duo outer screen, portrait'],
      [390, 844, false, 'an iPhone'],
      [430, 932, false, 'a large iPhone'],
      [680, 466, false, 'the Duo outer screen, landscape'],
      [1024, 768, false, 'a desktop window'],
    ]
    for (const [width, height, expected, name] of sizes) {
      const frame = await screen(width, height)
      assert.strictEqual(view(frame).matchMedia(SYSTEM_RAIL_QUERY).matches, expected, name)
      frame.remove()
    }
  })

  test('it tells whether the screen has a system rail, and follows a change', async function (assert) {
    const frame = await screen(466, 680)
    const owner = {}
    const rail = systemRail(owner, view(frame))
    assert.true(rail.matches, 'the Duo outer screen has a rail')

    frame.style.width = '680px'
    frame.style.height = '466px'
    await waitUntil(() => !rail.matches)
    assert.false(rail.matches, 'it turns to landscape: no rail')

    destroy(owner)
    frame.style.width = '466px'
    frame.style.height = '680px'
    await waitUntil(() => view(frame).matchMedia(SYSTEM_RAIL_QUERY).matches)
    assert.false(rail.matches, 'after its owner is destroyed, it stops listening')
    frame.remove()
  })

  test('it has no rail where there is no window', function (assert) {
    assert.false(systemRail({}, undefined).matches)
  })
})
