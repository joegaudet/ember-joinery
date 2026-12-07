import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { currentRouteName, getRootElement, visit, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, the } from '@ember-joinery/test-support'
import { exampleNames } from 'docs-app/examples/index'

/** The parity page, read by CSS selector: the stage has no harness parts. */
class ParityHarness extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The first element that matches `selector`, or `null`. */
  at(selector: string): HTMLElement | null {
    return getRootElement().querySelector<HTMLElement>(selector)
  }

  /** The `<html>` element, where the route puts the colour scheme. */
  get page(): HTMLElement {
    return document.documentElement
  }

  /** The stage the example renders in. */
  get stage(): HTMLElement | null {
    return this.at('[data-parity]')
  }

  /** The button of a button example. */
  get button(): HTMLElement | null {
    return this.at('[data-parity] [data-slot="button"]')
  }

  /** The box-sizing a new `<div>` gets inside the stage. */
  get boxSizingInStage(): string {
    const box = document.createElement('div')
    this.stage!.append(box)
    const sizing = getComputedStyle(box).boxSizing
    box.remove()
    return sizing
  }
}

module('Acceptance | parity route', function (hooks) {
  setupApplicationTest(hooks)

  test('renders one example with no frame and no guide around it', async function () {
    await visit('/parity/introduction')
    const parity = new ParityHarness()
    await the(currentRouteName()).should.equal('parity')
    await parity.locate(parity.at('[data-parity="introduction"]')).should.not.be.absent()
    await parity.textOf(parity.at('[data-parity] button')).should.equal('Bold')
    // no example frame
    await parity.locate(parity.at('[data-test-example]')).should.be.absent()
    // no guide header
    await parity.locate(parity.at('.guide-header')).should.be.absent()
    // no sidebar
    await parity.locate(parity.at('.guide-sidebar')).should.be.absent()
    await parity.attributeOf('stage', 'data-align').should.equal('center')
    await parity.attributeOf('stage', 'dir').should.equal('ltr')
    // Light unless asked otherwise, whatever the browser prefers.
    await parity.classesOf('page').should.include('light')
    await parity.classesOf('page').should.not.include('dark')
    await parity.styleOf('page', 'color-scheme').should.equal('light')
    // The stage starts the text styles over, as upstream's preview does.
    await parity.styleOf('stage', 'line-height').should.equal('24px')
    // The guide's box-sizing reset stops at the stage, so the example sizes as in an app
    // without Tailwind; the stage itself fits the viewport.
    await parity.read('boxSizingInStage').should.equal('content-box')
    await parity.styleOf('stage', 'box-sizing').should.equal('border-box')
    // Parity pages are screenshots, not documents: the audit skips the page-level rules.
    await a11yAudit({ rules: { region: { enabled: false } } })
  })

  test('material and block show a shell as an app does: as glass, on the whole page', async function () {
    await visit('/parity/app-shell-fullscreen?material=glass&block=true')
    const parity = new ParityHarness()
    const stage = parity.stage!
    await parity.attributeOf(stage, 'data-jn-material').should.equal('glass')
    await parity.attributeOf(stage, 'data-block').should.equal('true')
    // the page is the example's
    await parity.styleOf(stage, 'padding').should.equal('0px')
    // the shell fills it
    await the(stage.firstElementChild!.getBoundingClientRect().width).should.equal(
      (await parity.boxOf(stage)).width,
    )

    await visit('/parity/app-shell-fullscreen')
    await parity.attributeOf('stage', 'data-jn-material').should.be.null()
    await parity.attributeOf('stage', 'data-block').should.be.null()
  })

  test('theme, dir and align set the page up as the comparison asks', async function () {
    await visit('/parity/introduction?theme=dark&dir=rtl&align=start')
    const parity = new ParityHarness()
    await parity.classesOf('page').should.include('dark')
    await parity.classesOf('page').should.not.include('light')
    await parity.styleOf('page', 'color-scheme').should.equal('dark')
    await parity.attributeOf('stage', 'dir').should.equal('rtl')
    await parity.attributeOf('stage', 'data-align').should.equal('start')

    await visit('/parity/introduction?theme=light')
    await parity.classesOf('page').should.include('light')
    await parity.classesOf('page').should.not.include('dark')
    await parity.styleOf('page', 'color-scheme').should.equal('light')

    await visit('/getting-started/introduction.md')
    // leaving the route undoes it
    await parity.classesOf('page').should.not.include('dark')
    await parity.classesOf('page').should.not.include('light')
    // the guide follows the browser again
    await parity.styleOf('page', 'color-scheme').should.equal('light dark')
  })

  test('style and base pick the style and base colour the example shows in', async function () {
    await visit('/parity/button-default')
    const parity = new ParityHarness()
    // Nova by default
    await parity.attributeOf('stage', 'data-style').should.equal('nova')
    const neutral = await parity.styleOf('button', 'background-color')
    // Nova's h-8
    await parity.styleOf('button', 'height').should.equal('32px')
    await parity.styleOf('button', 'border-top-left-radius').should.equal('10px')

    await visit('/parity/button-default?style=lyra')
    await parity.attributeOf('stage', 'data-style').should.equal('lyra')
    // Lyra's square corners, and none of Nova's rules
    await parity.styleOf('button', 'border-top-left-radius').should.equal('0px')

    await visit('/parity/button-default?base=mauve')
    await parity.attributeOf('stage', 'data-style').should.equal('nova')
    const mauve = await parity.styleOf('button', 'background-color')
    // mauve tokens
    await the(mauve).should.not.equal(neutral)

    await visit('/parity/button-default?base=mauve&theme=dark')
    await parity.classesOf('stage').should.include('dark')
    // mauve's dark tokens
    await parity.styleOf('button', 'background-color').should.not.equal(mauve)

    // A new style is a new stage (see the controller's stageKey); the page stays dark.
    await visit('/parity/button-default?base=mauve&theme=dark&style=nova')
    await visit('/parity/button-default?base=mauve&theme=dark&style=lyra')
    await parity.attributeOf('stage', 'data-style').should.equal('lyra')
    await parity.classesOf('stage').should.include('dark')
    await parity.styleOf('button', 'border-top-left-radius').should.equal('0px')
    await parity.classesOf('page').should.include('dark')
    await parity.classesOf('page').should.not.include('light')
    await parity.styleOf('page', 'color-scheme').should.equal('dark')
    await a11yAudit({ rules: { region: { enabled: false } } })
  })

  test('fullWidth stretches the example across the stage, so a chart in it has room', async function () {
    const svg = '[data-parity] [data-slot="chart"] svg.recharts-surface'
    await visit('/parity/chart-line-interactive')
    const parity = new ParityHarness()
    await parity.attributeOf('stage', 'data-full-width').should.be.null()
    // centred, the card shrinks to its content and the chart to nothing
    await parity.locate(parity.at(svg)).should.be.absent()

    await visit('/parity/chart-line-interactive?fullWidth=true')
    await parity.attributeOf('stage', 'data-full-width').should.equal('true')
    const card = parity.at('[data-parity] > [data-slot="card"]')!
    const padding = parseFloat(await parity.styleOf('stage', 'padding-left')) * 2
    // the stage less its padding
    await the(card.offsetWidth).should.equal(parity.stage!.clientWidth - padding)
    // The stage stays (only ?style= renders a new one), so the chart already observes its
    // container, and settled() waits for a resize observer's first entry only: the entry for
    // the new width comes a frame or so later.
    await waitUntil(() => parity.at(svg))
    // and the chart draws
    await parity.locate(parity.at(svg)).should.not.be.absent()
    await a11yAudit({ rules: { region: { enabled: false } } })
  })

  test('an unknown example says so', async function () {
    await visit('/parity/no-such-example')
    const parity = new ParityHarness()
    await parity.locate(parity.at('[data-parity-missing="no-such-example"]')).should.not.be.absent()
    await parity.locate('stage').should.be.absent()
  })

  test('every example renders on its own', async function () {
    const parity = new ParityHarness()
    for (const name of exampleNames()) {
      await visit(`/parity/${name}`)
      // the example renders
      await parity.locate(parity.at(`[data-parity="${name}"]`)).should.not.be.absent()
    }
  })
})
