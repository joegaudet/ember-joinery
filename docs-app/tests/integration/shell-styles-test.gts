import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import type { ComponentLike } from '@glint/template'

/*
 * The guide and the demo have no Tailwind preflight, and Joinery's reset covers only its parts
 * (`[data-slot]` and what it holds). A layout component (App Shell, Split View) wraps the
 * caller's content without the reset, so a shell's own markup in it must not rely on
 * preflight: a border names its colour, and a box sized to its parent sizes from its border edge.
 */
const shells = import.meta.glob<{ default: ComponentLike }>('../../app/examples/*.gts', {
  eager: true,
})
const SHELL = /\/((?:web|macos|ipados|ios)-[a-z0-9-]+)\.gts$/
const SIDES = ['Top', 'Right', 'Bottom', 'Left'] as const

/** What in the rendered shell relies on preflight, one line for each element. */
function reliesOnPreflight(root: Element): string[] {
  const found: string[] = []
  for (const element of root.querySelectorAll<HTMLElement>('*')) {
    if (element.closest('[data-slot]')) continue
    const style = getComputedStyle(element)
    const tag = `<${element.localName} class="${element.getAttribute('class') ?? ''}">`
    const uncoloured = SIDES.filter(
      side =>
        parseFloat(style[`border${side}Width`]) > 0 &&
        style[`border${side}Style`] !== 'none' &&
        style[`border${side}Color`] === style.color,
    )
    if (uncoloured.length) found.push(`a border in the text colour: ${tag}`)
    const fullSize = /(^|\s)(h|w|size)-full(\s|$)/.test(element.className)
    const insets =
      parseFloat(style.paddingTop) +
      parseFloat(style.paddingLeft) +
      parseFloat(style.borderTopWidth)
    if (fullSize && insets > 0 && style.boxSizing === 'content-box') {
      found.push(`full size, padded, from its content edge: ${tag}`)
    }
  }
  return found
}

module('Integration | shell styles', function (hooks) {
  setupRenderingTest(hooks)

  for (const [path, module_] of Object.entries(shells)) {
    const name = SHELL.exec(path)?.[1]
    if (!name) continue
    const Shell = module_.default

    test(`${name}: its own borders and boxes do not rely on Tailwind's preflight`, async function (assert) {
      // In a stage, as the guide shows it: the guide's own box-sizing reset stops there.
      await render(
        <template>
          <div class="guide-stage"><Shell /></div>
        </template>,
      )
      assert.deepEqual(reliesOnPreflight(this.element.querySelector('.guide-stage')!), [])
    })
  }
})
