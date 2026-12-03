import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'

const THICKNESSES = ['ultrathin', 'thin', 'regular', 'thick']
const SURFACES = ['bar', 'sidebar', 'sheet', 'popover', 'hud']
const MATERIALS = [...THICKNESSES, ...SURFACES]
const BACKDROPS = ['#000', '#fff']
const SCHEMES = ['light', 'dark']

/** The test's element with this `data-case`. */
const surface = (name: string) =>
  getRootElement().querySelector<HTMLElement>(`[data-case="${name}"]`)!

/** One pixel of `colors` painted over each other in turn, as the browser composites them. */
function composite(...colors: string[]): [number, number, number] {
  const canvas = document.createElement('canvas')
  canvas.width = canvas.height = 1
  const context = canvas.getContext('2d', { willReadFrequently: true })!
  for (const color of colors) {
    context.fillStyle = color
    context.fillRect(0, 0, 1, 1)
  }
  const [r, g, b] = context.getImageData(0, 0, 1, 1).data
  return [r!, g!, b!]
}

/** WCAG's relative luminance of an sRGB colour. */
function luminance([r, g, b]: [number, number, number]): number {
  const linear = (channel: number) => {
    const value = channel / 255
    return value <= 0.03928 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4
  }
  return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
}

/** WCAG's contrast ratio of two colours. */
function contrast(a: [number, number, number], b: [number, number, number]): number {
  const [light, dark] = [luminance(a), luminance(b)].sort((x, y) => y - x) as [number, number]
  return (light + 0.05) / (dark + 0.05)
}

module('Integration | materials', function (hooks) {
  setupRenderingTest(hooks)

  test('a material is opaque until the app asks for glass', async function (assert) {
    await render(
      <template>
        <div class="jn-material" data-case="plain">Plain</div>
        <div data-jn-material="glass">
          <div class="jn-material" data-case="glass">Glass</div>
          <div class="jn-material" data-jn-material="opaque" data-case="kept">Kept opaque</div>
        </div>
        <div class="jn-material" data-jn-material="glass" data-case="own">Its own</div>
      </template>,
    )
    const before = (name: string) => getComputedStyle(surface(name), '::before')
    const fill = (name: string) => getComputedStyle(surface(name)).backgroundColor
    const clear = 'rgba(0, 0, 0, 0)'

    assert.notStrictEqual(fill('plain'), clear, 'opaque: the element has the fill')
    assert.strictEqual(before('plain').content, 'none', 'and no blur layer')

    assert.strictEqual(fill('glass'), clear, 'glass: the element is clear')
    assert.strictEqual(before('glass').content, '""', 'and its ::before is the material')
    assert.true(before('glass').backdropFilter.includes('blur(30px)'), 'which blurs the backdrop')
    assert.true(before('glass').backdropFilter.includes('saturate(1.8)'), 'and saturates it')
    assert.strictEqual(before('glass').pointerEvents, 'none', 'and takes no clicks')
    assert.strictEqual(
      getComputedStyle(surface('glass')).backdropFilter,
      'none',
      'the element has no backdrop-filter of its own, so it contains no fixed descendants',
    )

    assert.notStrictEqual(fill('kept'), clear, 'data-jn-material="opaque" keeps one opaque')
    assert.strictEqual(before('kept').content, 'none')

    assert.strictEqual(fill('own'), clear, 'data-jn-material="glass" on the element is enough')
    assert.strictEqual(before('own').content, '""')
    await a11yAudit()
  })

  test('each thickness is its own blur, and a surface picks one and a colour', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass">
          {{#each MATERIALS as |material|}}
            <div class="jn-material" data-material={{material}} data-case={{material}}>
              {{material}}
            </div>
          {{/each}}
        </div>
      </template>,
    )
    const blur = (name: string) =>
      parseFloat(
        /blur\(([\d.]+)px\)/.exec(getComputedStyle(surface(name), '::before').backdropFilter)![1]!,
      )
    assert.deepEqual(THICKNESSES.map(blur), [12, 20, 30, 40], 'thicker blurs more')
    assert.strictEqual(blur('sidebar'), 40, 'a sidebar blurs as a thick material')
    assert.strictEqual(blur('popover'), 20, 'a popover as a thin one')
    const token = (name: string) =>
      getComputedStyle(surface(name)).getPropertyValue('--jn-material-color').trim()
    const theme = (name: string) =>
      getComputedStyle(document.documentElement).getPropertyValue(name).trim()
    assert.strictEqual(token('sidebar'), theme('--sidebar'), "a sidebar's colour is the sidebar's")
    assert.strictEqual(token('sheet'), theme('--popover'), "a sheet's is the popover's")
    assert.strictEqual(token('regular'), theme('--background'), "a thickness's is the page's")
  })

  test('the app can turn glass off for a user who needs less transparency', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass" data-jn-transparency="reduced">
          <div class="jn-material" data-case="reduced">Reduced</div>
        </div>
      </template>,
    )
    assert.notStrictEqual(
      getComputedStyle(surface('reduced')).backgroundColor,
      'rgba(0, 0, 0, 0)',
      'the element has the fill again',
    )
    assert.strictEqual(getComputedStyle(surface('reduced'), '::before').content, 'none')
  })

  test('native: a behind-window material draws nothing, so the window shows through', async function (assert) {
    await render(
      <template>
        <div data-jn-material="native">
          <div class="jn-material" data-material-blending="behind-window" data-case="window">
            Sidebar
          </div>
          <div class="jn-material" data-case="within">Toolbar</div>
        </div>
      </template>,
    )
    const before = (name: string) => getComputedStyle(surface(name), '::before')
    assert.strictEqual(before('window').backgroundColor, 'rgba(0, 0, 0, 0)')
    assert.strictEqual(before('window').backdropFilter, 'none')
    assert.true(before('within').backdropFilter.includes('blur'), 'the rest stays glass')
  })

  test('a scroll edge is a line or a fade', async function (assert) {
    await render(
      <template>
        <div class="jn-material" data-scroll-edge="hard" data-case="hard">Bar</div>
        <div class="jn-material" data-scroll-edge="soft" data-case="soft">Bar</div>
      </template>,
    )
    assert.strictEqual(getComputedStyle(surface('hard')).borderBottomWidth, '1px')
    const fade = getComputedStyle(surface('soft'), '::after')
    assert.strictEqual(fade.content, '""')
    assert.true(fade.backgroundImage.includes('linear-gradient'))
    assert.strictEqual(fade.height, '24px')
  })

  test('a hard scroll edge is a line without the material too', async function (assert) {
    await render(
      <template>
        <div data-scroll-edge="hard" data-case="plain">Bar</div>
        <div data-scroll-edge="hard" data-scroll-edge-side="top" data-case="top">Bar</div>
        <div data-scroll-edge="soft" data-case="soft">Bar</div>
      </template>,
    )
    assert.strictEqual(getComputedStyle(surface('plain')).borderBottomWidth, '1px')
    assert.strictEqual(getComputedStyle(surface('plain')).borderTopWidth, '0px')
    assert.strictEqual(getComputedStyle(surface('top')).borderTopWidth, '1px', 'the line is on top')
    assert.strictEqual(getComputedStyle(surface('top')).borderBottomWidth, '0px')
    assert.strictEqual(
      getComputedStyle(surface('soft'), '::after').content,
      'none',
      'the fade has the colour of the material, so it needs one',
    )
  })

  test('no material lets the text over it fall under 4.5:1, whatever is behind it', async function (assert) {
    await render(
      <template>
        {{#each SCHEMES as |scheme|}}
          <div class={{scheme}} data-jn-material="glass">
            {{#each MATERIALS as |material|}}
              <div
                class="jn-material"
                data-material={{material}}
                data-case="{{scheme}}-{{material}}"
                style={{textColor material}}
              >{{material}}</div>
            {{/each}}
          </div>
        {{/each}}
      </template>,
    )
    for (const scheme of SCHEMES) {
      for (const material of MATERIALS) {
        const element = surface(`${scheme}-${material}`)
        const fill = getComputedStyle(element, '::before').backgroundColor
        const text = composite(getComputedStyle(element).color)
        for (const backdrop of BACKDROPS) {
          const ratio = contrast(text, composite(backdrop, fill))
          assert.ok(ratio >= 4.5, `${scheme} ${material} over ${backdrop}: ${ratio.toFixed(2)}:1`)
        }
      }
    }
  })
})

/** The text a surface holds: the theme's, set here since the scheme is on a wrapper. */
function textColor(material: string): string {
  if (material === 'hud') return ''
  return `color: var(${material === 'sidebar' ? '--sidebar-foreground' : '--foreground'})`
}
