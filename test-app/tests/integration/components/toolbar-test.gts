import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, Toolbar } from '@ember-joinery/ember'
import { ToolbarHarness, tab } from '@ember-joinery/test-support'

const box = (element: Element) => element.getBoundingClientRect()

module('Integration | components | toolbar', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a toolbar with its groups, a separator and its controls', async function (assert) {
    await render(
      <template>
        <Toolbar @name="format" aria-label="Text formatting" as |t|>
          <t.Group aria-label="Style">
            <Button @variant="ghost" {{t.item}}>Bold</Button>
            <Button @variant="ghost" {{t.item}}>Italic</Button>
          </t.Group>
          <t.Separator />
          <t.Spacer />
          <Button {{t.item}}>Share</Button>
        </Toolbar>
      </template>,
    )
    const toolbar = new ToolbarHarness('format')
    assert
      .dom(toolbar.element)
      .hasTagName('div')
      .hasClass('jn-toolbar')
      .hasAttribute('role', 'toolbar')
      .hasAttribute('aria-orientation', 'horizontal')
      .hasAttribute('data-slot', 'toolbar')
      .hasAttribute('data-size', 'default')
    assert.strictEqual(toolbar.label, 'Text formatting')
    assert.strictEqual(toolbar.orientation, 'horizontal')
    assert.strictEqual(toolbar.size, 'default')
    assert.deepEqual(toolbar.labels, ['Bold', 'Italic', 'Share'])
    assert.strictEqual(toolbar.groups.length, 1)
    assert
      .dom(toolbar.groups[0])
      .hasClass('jn-toolbar-group')
      .hasAttribute('role', 'group')
      .hasAttribute('aria-label', 'Style')
    assert.strictEqual(toolbar.separators.length, 1)
    assert
      .dom(toolbar.separators[0])
      .hasClass('jn-toolbar-separator')
      .hasAttribute('role', 'separator')
      .hasAttribute('aria-orientation', 'vertical', 'the line in a row is vertical')
    assert.strictEqual(
      getComputedStyle(toolbar.element).display,
      'flex',
      'the style sheet lays it out',
    )
    assert.strictEqual(getComputedStyle(toolbar.element).minHeight, '40px')
    const [, , share] = toolbar.controls
    assert.ok(
      box(toolbar.element).right - box(share!).right < 2,
      'the spacer pushes what follows to the end',
    )
    await a11yAudit()
  })

  test('its controls share one tab stop, and the arrow keys move between them', async function (assert) {
    await render(
      <template>
        <button type="button">Before</button>
        <Toolbar aria-label="Actions" as |t|>
          <Button {{t.item}}>One</Button>
          <Button {{t.item}}>Two</Button>
          <Button disabled {{t.item focusable=false}}>Off</Button>
          <Button {{t.item}}>Three</Button>
        </Toolbar>
        <button type="button">After</button>
      </template>,
    )
    const toolbar = new ToolbarHarness()
    await toolbar.focus()
    assert.strictEqual(toolbar.focusedLabel, 'One', 'Tab enters on the first control')
    await toolbar.press('ArrowRight')
    assert.strictEqual(toolbar.focusedLabel, 'Two')
    await toolbar.press('ArrowRight')
    assert.strictEqual(toolbar.focusedLabel, 'Three', 'it skips a control that cannot take focus')
    await toolbar.press('ArrowRight')
    assert.strictEqual(toolbar.focusedLabel, 'One', 'and wraps round')
    await toolbar.press('ArrowLeft')
    assert.strictEqual(toolbar.focusedLabel, 'Three')
    await toolbar.press('Home')
    assert.strictEqual(toolbar.focusedLabel, 'One')
    await toolbar.press('End')
    assert.strictEqual(toolbar.focusedLabel, 'Three')
    await toolbar.press('ArrowDown')
    assert.strictEqual(toolbar.focusedLabel, 'Three', 'the other axis does nothing')
    assert.strictEqual(toolbar.tabStop, toolbar.focused, 'the control with focus is the tab stop')
    await tab()
    assert.dom(document.activeElement).hasText('After', 'Tab leaves the toolbar in one step')
    await tab({ shift: true })
    assert.strictEqual(toolbar.focusedLabel, 'Three', 'and comes back to the control it left')
    await a11yAudit()
  })

  test('@loop={{false}} stops at the ends', async function (assert) {
    await render(
      <template>
        <Toolbar @loop={{false}} aria-label="Actions" as |t|>
          <Button {{t.item}}>One</Button>
          <Button {{t.item}}>Two</Button>
        </Toolbar>
      </template>,
    )
    const toolbar = new ToolbarHarness()
    await toolbar.focus()
    await toolbar.press('ArrowLeft')
    assert.strictEqual(toolbar.focusedLabel, 'One')
    await toolbar.press('End')
    await toolbar.press('ArrowRight')
    assert.strictEqual(toolbar.focusedLabel, 'Two')
  })

  test('a vertical toolbar is a column, and the up and down arrows move', async function (assert) {
    await render(
      <template>
        <Toolbar @orientation="vertical" @size="sm" aria-label="Tools" as |t|>
          <Button {{t.item}}>Select</Button>
          <t.Separator />
          <Button {{t.item}}>Draw</Button>
        </Toolbar>
      </template>,
    )
    const toolbar = new ToolbarHarness()
    assert.strictEqual(toolbar.orientation, 'vertical')
    assert.strictEqual(toolbar.size, 'sm')
    assert
      .dom(toolbar.separators[0])
      .doesNotHaveAttribute('aria-orientation', 'horizontal is the default of a separator')
    const [select, draw] = toolbar.controls
    assert.ok(box(draw!).top >= box(select!).bottom, 'the controls stack')
    await toolbar.focus()
    await toolbar.press('ArrowRight')
    assert.strictEqual(toolbar.focusedLabel, 'Select', 'left and right do nothing')
    await toolbar.press('ArrowDown')
    assert.strictEqual(toolbar.focusedLabel, 'Draw')
    await toolbar.press('ArrowUp')
    assert.strictEqual(toolbar.focusedLabel, 'Select')
    await a11yAudit()
  })

  test('the thirds keep the centre centred', async function (assert) {
    await render(
      <template>
        <Toolbar @size="lg" aria-label="Window" style="width: 600px" as |t|>
          <t.Leading><Button {{t.item}}>Back</Button></t.Leading>
          <t.Center><Button {{t.item}}>Day</Button><Button {{t.item}}>Week</Button></t.Center>
          <t.Trailing><Button {{t.item}}>Search for something long</Button></t.Trailing>
        </Toolbar>
        <Toolbar @name="own" aria-label="Own" as |t|>
          <header {{t.leading}}>Start</header>
          <div {{t.center}}>Middle</div>
          <footer {{t.trailing}}>End</footer>
        </Toolbar>
      </template>,
    )
    const toolbar = new ToolbarHarness({ index: 0 })
    const middle = (element: Element) => (box(element).left + box(element).right) / 2
    assert.ok(
      Math.abs(middle(toolbar.part('center')) - middle(toolbar.element)) < 2,
      'the centre third is in the middle, whatever the ends hold',
    )
    assert.ok(
      box(toolbar.element).right - box(toolbar.controls.at(-1)!).right < 2,
      'the trailing third ends at the end',
    )
    const own = new ToolbarHarness('own')
    assert.dom(own.part('leading')).hasTagName('header').hasClass('jn-toolbar-leading')
    assert.dom(own.part('center')).hasClass('jn-toolbar-center')
    assert.dom(own.part('trailing')).hasTagName('footer').hasClass('jn-toolbar-trailing')
    await a11yAudit()
  })

  test('right to left, the left arrow moves forward', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Toolbar aria-label="إجراءات" as |t|>
            <Button {{t.item}}>واحد</Button>
            <Button {{t.item}}>اثنان</Button>
          </Toolbar>
        </DirectionProvider>
      </template>,
    )
    const toolbar = new ToolbarHarness()
    const [one, two] = toolbar.controls
    assert.ok(box(one!).left > box(two!).left, 'the first control is on the right')
    await toolbar.focus()
    await toolbar.press('ArrowLeft')
    assert.strictEqual(toolbar.focusedLabel, 'اثنان')
    await toolbar.press('ArrowRight')
    assert.strictEqual(toolbar.focusedLabel, 'واحد')
    await a11yAudit()
  })
})
