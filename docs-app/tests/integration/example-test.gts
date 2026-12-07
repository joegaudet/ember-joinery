import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import {
  getRootElement,
  render,
  select,
  settled,
  triggerKeyEvent,
  waitUntil,
} from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, NavigationMenuHarness, the } from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'

const tab = (name: string) => `[data-test-example-tab="${name}"]`

/** Every file in dashboard-01's folder, as the Template tab names them. */
const dashboardFiles = Object.keys(
  import.meta.glob([
    '../../app/examples/dashboard-01/*.gts',
    '../../app/examples/dashboard-01/*.ts',
  ]),
)
  .map(path => path.slice('../../app/examples/'.length))
  .sort()

/** The `<Example>` frame, read by CSS selector: the guide's own markup has no harness parts. */
class ExampleHarness extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The first element in `within` that matches `selector`, or `null`. */
  at<E extends Element = HTMLElement>(
    selector: string,
    within: Document | Element = getRootElement(),
  ): E | null {
    return within.querySelector<E>(selector)
  }

  /** Every element in `within` that matches `selector`, in document order. */
  every<E extends Element = HTMLElement>(
    selector: string,
    within: Document | Element = getRootElement(),
  ): E[] {
    return [...within.querySelectorAll<E>(selector)]
  }

  /** The tab with `data-test-example-tab="<name>"`. */
  tab(name: string): HTMLElement | null {
    return this.at(tab(name))
  }

  /** The frame's control with `data-test-example-<name>`, as `rtl` or `width="375"`. */
  control(name: string): HTMLElement | null {
    return this.at(`[data-test-example-${name}]`)
  }

  get preview(): HTMLElement | null {
    return this.at('.example-preview')
  }

  get code(): HTMLElement | null {
    return this.at('.example-code')
  }

  get copyButton(): HTMLElement | null {
    return this.at('.example-copy')
  }

  /** The `<iframe>` a block or a width preset shows the preview in. */
  get frame(): HTMLIFrameElement | null {
    return this.at<HTMLIFrameElement>('iframe')
  }

  /** The first element in a frame's page that matches `selector`, or `null`. */
  inFrame<E extends Element = HTMLElement>(
    selector: string,
    frame: HTMLIFrameElement | null = this.frame,
  ): E | null {
    return frame?.contentDocument?.querySelector<E>(selector) ?? null
  }

  /** The names of the files the Template tab shows, in order. */
  get fileNames(): string[] {
    return this.every('.example-file').map(file => file.textContent!.trim())
  }

  /** The value the preview sets for a custom property. */
  previewToken(property: string): string {
    return this.preview!.style.getPropertyValue(property)
  }

  async openTab(name: string): Promise<void> {
    await this.locate(this.tab(name)).click()
  }

  async copy(): Promise<void> {
    await this.locate(this.copyButton).click()
  }

  /** Clicks the frame's control with `data-test-example-<name>`. */
  async clickControl(name: string): Promise<void> {
    await this.locate(this.control(name)).click()
  }
}

module('Integration | <Example>', function (hooks) {
  setupRenderingTest(hooks)

  test('shows the example live, then its source and its test', async function () {
    await render(<template><Example @name="introduction" @title="A first example" /></template>)
    const example = new ExampleHarness()

    await example
      .textOf(example.at('[data-test-example="introduction"] .example-title'))
      .should.equal('A first example')
    await the(example.every('[role="tab"]')).should.have.length(3)
    await example.attributeOf(example.tab('preview'), 'aria-selected').should.equal('true')
    await example.attributeOf(example.tab('preview'), 'tabindex').should.equal('0')
    await example
      .attributeOf(example.at('[role="tabpanel"]'), 'aria-labelledby')
      .should.equal('example-introduction-tab-preview')
    await example.textOf(example.at('.example-preview button')).should.equal('Bold')
    await example.attributeOf('preview', 'data-align').should.equal('center')

    await example.openTab('template')
    await example.attributeOf(example.tab('template'), 'aria-selected').should.equal('true')
    await example.attributeOf(example.tab('preview'), 'aria-selected').should.equal('false')
    await example.attributeOf(example.tab('preview'), 'tabindex').should.equal('-1')
    // highlighted by Shiki
    await example.locate(example.at('.example-code pre.shiki')).should.not.be.absent()
    await example.textOf('code').should.include('export default class IntroductionExample')

    await example.openTab('test')
    await example.textOf('code').should.include("module('Example | introduction'")

    await a11yAudit()
  })

  test('the Template tab also shows the files the example imports, which Copy includes', async function () {
    const copied: string[] = []
    Object.defineProperty(navigator, 'clipboard', {
      configurable: true,
      value: { writeText: async (text: string) => void copied.push(text) },
    })
    try {
      await render(<template><Example @name="load-on-demand" /></template>)
      const example = new ExampleHarness()
      await example.openTab('template')
      await example.textOf('code').should.include("import('./lazy/revenue-summary.gts')")
      // the file, by name
      await example.textOf(example.at('.example-file')).should.equal('lazy/revenue-summary.gts')
      // and its source
      await the(example.every('.example-code pre.shiki')).should.have.length(2)
      await example.textOf('code').should.include('const RevenueSummary')

      await example.copy()
      // copied with the example
      await the(copied[0]).should.include('// lazy/revenue-summary.gts')
      await the(copied[0]).should.include('const RevenueSummary')
      await a11yAudit()
    } finally {
      delete (navigator as { clipboard?: unknown }).clipboard
    }
  })

  test("a block's Template tab, and Copy, hold every file in its folder, those its files import too", async function () {
    const copied: string[] = []
    Object.defineProperty(navigator, 'clipboard', {
      configurable: true,
      value: { writeText: async (text: string) => void copied.push(text) },
    })
    try {
      await render(
        <template>
          <Example
            @name="dashboard-01"
            @title="dashboard-01"
            @block={{true}}
            @blockHeight={{1000}}
          />
        </template>,
      )
      const example = new ExampleHarness()
      await example.openTab('template')
      const shown = example.fileNames
      // the page's own imports first, in its order
      await the(shown.slice(0, 6)).should.eql([
        'dashboard-01/app-sidebar.gts',
        'dashboard-01/chart-area-interactive.gts',
        'dashboard-01/data-table.gts',
        'dashboard-01/section-cards.gts',
        'dashboard-01/site-header.gts',
        'dashboard-01/data.ts',
      ])
      // then app-sidebar.gts's
      await the(shown).should.include('dashboard-01/nav-main.gts')
      // and data-table.gts's
      await the(shown).should.include('dashboard-01/sortable.ts')
      // every file in the folder, once
      await the([...shown].sort()).should.eql(dashboardFiles)
      // each with its source
      await the(example.every('.example-code pre.shiki')).should.have.length(
        dashboardFiles.length + 1,
      )

      await example.copy()
      const missing = dashboardFiles.filter(path => !copied[0]?.includes(`// ${path}\n`))
      // Copy holds them all, so the copied block builds
      await the(missing).should.eql([])
      await a11yAudit()
    } finally {
      delete (navigator as { clipboard?: unknown }).clipboard
    }
  })

  test('arrow keys, Home and End move between the tabs', async function () {
    await render(<template><Example @name="introduction" /></template>)
    const example = new ExampleHarness()

    await triggerKeyEvent(tab('preview'), 'keydown', 'ArrowRight')
    await example.attributeOf(example.tab('template'), 'aria-selected').should.equal('true')
    await example.isFocusedAt(example.tab('template')).should.be.true()

    await triggerKeyEvent(tab('template'), 'keydown', 'End')
    await example.attributeOf(example.tab('test'), 'aria-selected').should.equal('true')
    await example.isFocusedAt(example.tab('test')).should.be.true()

    await triggerKeyEvent(tab('test'), 'keydown', 'ArrowRight')
    await example.attributeOf(example.tab('preview'), 'aria-selected').should.equal('true')
    // wraps around
    await example.isFocusedAt(example.tab('preview')).should.be.true()

    await triggerKeyEvent(tab('preview'), 'keydown', 'ArrowLeft')
    await example.attributeOf(example.tab('test'), 'aria-selected').should.equal('true')
    // and back
    await example.isFocusedAt(example.tab('test')).should.be.true()

    await triggerKeyEvent(tab('test'), 'keydown', 'Home')
    await example.attributeOf(example.tab('preview'), 'aria-selected').should.equal('true')
    await example.isFocusedAt(example.tab('preview')).should.be.true()
  })

  test('the copy button copies the file the tab shows', async function () {
    const copied: string[] = []
    Object.defineProperty(navigator, 'clipboard', {
      configurable: true,
      value: { writeText: async (text: string) => void copied.push(text) },
    })
    try {
      await render(<template><Example @name="introduction" /></template>)
      const example = new ExampleHarness()
      await example.openTab('template')
      await example.copy()
      await example.textOf('copyButton').should.equal('Copied')
      await example.textOf(example.at('.example-copied[role="status"]')).should.equal('Copied')
      await the(copied[0]).should.include('export default class IntroductionExample')

      await example.openTab('test')
      // a new tab starts over
      await example.textOf('copyButton').should.equal('Copy')
      await example.copy()
      await the(copied[1]).should.include("module('Example | introduction'")
      await waitUntil(() => example.copyButton?.textContent?.trim() === 'Copy', {
        timeout: 3000,
      })
    } finally {
      // Back to the browser's own, on Navigator.prototype.
      delete (navigator as { clipboard?: unknown }).clipboard
    }
  })

  test("the guide's own styles stop at the preview", async function () {
    await render(
      <template>
        <article class="guide-prose">
          <table data-test-prose><tbody><tr><th>Prose</th><td><code
                  >prose</code></td></tr></tbody></table>
          <a href="#prose" data-test-prose>a link</a>
          <Example @name="introduction" />
        </article>
      </template>,
    )
    const example = new ExampleHarness()
    // The kinds of element a Table, Typography or Breadcrumb example renders.
    example.preview!.insertAdjacentHTML(
      'beforeend',
      `<table data-test-stage><tbody><tr><th>Stage</th><td><code>stage</code></td></tr></tbody></table>
       <h2 data-test-stage>A heading</h2>
       <a href="#stage" data-test-stage>a link</a>
       <div data-test-stage-box style="width: 100px; padding: 10px"></div>`,
    )
    const style = (selector: string, property: string) =>
      example.styleOf(example.at(selector), property)

    // The prose rules apply to the page's own elements…
    await style('table[data-test-prose]', 'display').should.equal('block')
    await style('[data-test-prose] th', 'text-transform').should.equal('uppercase')
    await style('[data-test-prose] code', 'background-color').should.not.equal('rgba(0, 0, 0, 0)')

    // …and not to an example's.
    await style('table[data-test-stage]', 'display').should.equal('table')
    await style('[data-test-stage] th', 'text-transform').should.equal('none')
    // the browser's own
    await style('[data-test-stage] td', 'padding-top').should.equal('1px')
    await style('[data-test-stage] code', 'background-color').should.equal('rgba(0, 0, 0, 0)')
    await style('h2[data-test-stage]', 'border-top-width').should.equal('0px')
    // the guide's link colour stays out
    await style('a[data-test-stage]', 'color').should.not.equal(
      await style('a[data-test-prose]', 'color'),
    )

    // The guide's box-sizing reset covers the guide, the frame and the stage itself, and stops
    // there: inside, a box sizes as Joinery's CSS says, as in an app without Tailwind.
    await style('.guide-prose', 'box-sizing').should.equal('border-box')
    await style('.example-bar', 'box-sizing').should.equal('border-box')
    await style('.example-preview', 'box-sizing').should.equal('border-box')
    await style('[data-test-stage-box]', 'box-sizing').should.equal('content-box')
    await the(example.at('[data-test-stage-box]')!.offsetWidth).should.equal(120)

    // The text styles the page passes down start over, as in upstream's preview.
    // line-height 1.5
    await style('.example-preview', 'line-height').should.equal('24px')
    await style('.example-preview', 'font-size').should.equal('16px')
    // the font family starts with Geist
    await style('.example-preview', 'font-family').should.match(/^Geist/)
  })

  test("Joinery's layer wins over the guide's rules, whatever their specificity", async function () {
    // A rule as joinery.css writes them: zero specificity, in Joinery's layer.
    const sheet = document.createElement('style')
    sheet.textContent = '@layer joinery { :where(.probe) { color: rgb(1, 2, 3); } }'
    document.head.append(sheet)
    try {
      await render(
        <template>
          <article class="guide-prose"><a href="#probe" class="probe">a link</a></article>
          <button type="button" class="intro-toggle probe">a guide class</button>
        </template>,
      )
      const example = new ExampleHarness()
      await example.styleOf(example.at('a.probe'), 'color').should.equal('rgb(1, 2, 3)')
      await example.styleOf(example.at('button.probe'), 'color').should.equal('rgb(1, 2, 3)')
    } finally {
      sheet.remove()
    }
  })

  test('@dir lays the preview out right to left, and only the preview', async function () {
    await render(<template><Example @name="introduction" @dir="rtl" /></template>)
    const example = new ExampleHarness()
    await example.attributeOf('preview', 'dir').should.equal('rtl')
    await example.styleOf(example.at('.example-preview button'), 'direction').should.equal('rtl')
    // not the frame
    await example.styleOf(example.at('.example-bar'), 'direction').should.equal('ltr')
    await a11yAudit()

    await render(<template><Example @name="introduction" /></template>)
    // without it, the page decides
    await example.attributeOf('preview', 'dir').should.be.null()
  })

  test('@fullWidth stretches the example across the preview', async function () {
    // Upstream widens the chart demo's preview child (`[&_.preview>div]:w-full`). Centred
    // without it, a card with no width of its own shrinks to its content, and its chart to
    // nothing.
    const svg = '.example-preview [data-slot="chart"] svg.recharts-surface'
    await render(<template><Example @name="chart-demo" /></template>)
    const example = new ExampleHarness()
    await example.attributeOf('preview', 'data-full-width').should.be.null()
    await example.locate(example.at(svg)).should.be.absent()

    await render(<template><Example @name="chart-demo" @fullWidth={{true}} /></template>)
    const preview = example.preview!
    await example.attributeOf(preview, 'data-full-width').should.equal('true')
    const card = example.at('.example-preview > [data-slot="card"]')!
    const padding = parseFloat(await example.styleOf(preview, 'padding-left')) * 2
    // the preview less its padding
    await the(card.offsetWidth).should.equal(preview.clientWidth - padding)
    await waitUntil(() => example.at(svg))
    // the chart draws
    await example.locate(example.at(svg)).should.not.be.absent()
    await a11yAudit()
  })

  test('@previewClass and @overflow give the frame upstream’s preview height and overflow', async function () {
    // The Navigation Menu page's previews, as upstream's previewClassName="h-96" and
    // className="overflow-visible": the viewport hangs below the list without being in the top
    // layer, so a frame that clips cuts its content off.
    await render(<template><Example @name="navigation-menu-demo" /></template>)
    const example = new ExampleHarness()
    await example.attributeOf(example.at('.example'), 'data-overflow').should.be.null()
    // clipped
    await example.styleOf(example.at('.example'), 'overflow').should.equal('hidden')
    // its 18rem
    await example.styleOf('preview', 'height').should.equal('288px')

    await render(
      <template>
        <Example @name="navigation-menu-demo" @previewClass="h-96" @overflow="visible" />
      </template>,
    )
    const frame = example.at('.example')!
    const preview = example.preview!
    await example.attributeOf(frame, 'data-overflow').should.equal('visible')
    await example.classesOf(preview).should.include('h-96')
    // h-96, as upstream’s
    await example.styleOf(preview, 'height').should.equal('384px')
    // nothing clipped
    await example.styleOf(frame, 'overflow').should.equal('visible')
    // the corners round themselves
    await example.styleOf(example.at('.example-bar'), 'border-top-left-radius').should.equal('15px')
    await example.styleOf(preview, 'border-bottom-right-radius').should.equal('15px')

    const components = new NavigationMenuHarness().item('Components')
    await components.open()
    const content = await example.boxOf(components.content)
    const box = await example.boxOf(frame)
    // the open content reaches past the frame…
    await the(content.bottom).should.be.above(box.bottom)
    const covering = document.elementFromPoint(
      content.left + content.width / 2,
      (box.bottom + content.bottom) / 2,
    )
    // …and shows there, over what follows
    await the(components.content!.contains(covering)).should.be.true()
    await a11yAudit()
  })

  test('the switchers show the preview in another style, base colour, radius and mode', async function () {
    await render(<template><Example @name="button-default" /></template>)
    const example = new ExampleHarness()
    const button = () => example.at('.example-preview [data-slot="button"]')

    await example.attributeOf('preview', 'data-style').should.equal('nova')
    await example.classesOf('preview').should.not.include('dark')
    await example.read('previewToken', '--radius').should.equal('0.625rem')
    // Nova's h-8
    await example.styleOf(button(), 'height').should.equal('32px')

    await select('[data-test-example-style]', 'lyra')
    await example.attributeOf('preview', 'data-style').should.equal('lyra')
    // Lyra's own radius, and none of Nova's rules
    await example.styleOf(button(), 'border-top-left-radius').should.not.equal('10px')

    const primary = await example.styleOf(button(), 'background-color')
    await select('[data-test-example-base-color]', 'mauve')
    // mauve tokens
    await example.styleOf(button(), 'background-color').should.not.equal(primary)

    await select('[data-test-example-style]', 'nova')
    await select('[data-test-example-radius]', '0')
    await example.read('previewToken', '--radius').should.equal('0rem')
    await example.styleOf(button(), 'border-top-left-radius').should.equal('0px')

    const light = await example.styleOf('preview', 'background-color')
    await example.clickControl('dark')
    await example.attributeOf(example.control('dark'), 'aria-pressed').should.equal('true')
    await example.classesOf('preview').should.include('dark')
    // dark tokens
    await example.styleOf('preview', 'background-color').should.not.equal(light)
    await a11yAudit()
  })

  test('the radius switcher scales the radius steps the style sheets use', async function () {
    await render(<template><Example @name="button-size" @align="start" /></template>)
    const example = new ExampleHarness()
    const radius = (size: string) =>
      example.styleOf(
        example.at(`.example-preview [data-size="${size}"]`),
        'border-top-left-radius',
      )

    // Nova rounds its small sizes to min(var(--radius-md), …), and --radius-md is 0.8 of
    // --radius, set on the preview as joinery.css sets it on :root.
    // min(0.8 × 10px, 10px)
    await radius('xs').should.equal('8px')
    // min(0.8 × 10px, 12px)
    await radius('sm').should.equal('8px')
    // rounded-lg: --radius
    await radius('default').should.equal('10px')

    await select('[data-test-example-radius]', '1')
    // min(12.8px, 10px)
    await radius('xs').should.equal('10px')
    // min(12.8px, 12px)
    await radius('sm').should.equal('12px')
    await radius('default').should.equal('16px')

    await select('[data-test-example-radius]', '0.3')
    // 0.8 × 4.8px
    await radius('xs').should.equal('3.84px')
    await a11yAudit()
  })

  test('the Glass switch asks for glass on the preview, as an app does on its root', async function () {
    await render(<template><Example @name="materials-surfaces" /></template>)
    const example = new ExampleHarness()
    await example.attributeOf('preview', 'data-jn-material').should.be.null()
    await example.attributeOf(example.control('glass'), 'aria-pressed').should.equal('false')

    await example.clickControl('glass')
    await example.attributeOf('preview', 'data-jn-material').should.equal('glass')
    await example.attributeOf(example.control('glass'), 'aria-pressed').should.equal('true')

    await example.clickControl('glass')
    await example.attributeOf('preview', 'data-jn-material').should.be.null()
    await a11yAudit()
  })

  test('the RTL switch lays the preview out right to left, and back', async function () {
    await render(<template><Example @name="button-default" /></template>)
    const example = new ExampleHarness()
    await example.attributeOf('preview', 'dir').should.be.null()
    await example.attributeOf(example.control('rtl'), 'aria-pressed').should.equal('false')

    await example.clickControl('rtl')
    await example.attributeOf('preview', 'dir').should.equal('rtl')
    await example.attributeOf(example.control('rtl'), 'aria-pressed').should.equal('true')

    await example.clickControl('rtl')
    await example.attributeOf('preview', 'dir').should.be.null()
    await a11yAudit()

    await render(<template><Example @name="button-rtl" @dir="rtl" /></template>)
    // an RTL example starts on
    await example.attributeOf(example.control('rtl'), 'aria-pressed').should.equal('true')
    await example.clickControl('rtl')
    await example.attributeOf('preview', 'dir').should.equal('ltr')
    // Upstream's destructive button is 4.0:1 in Nova (--destructive on bg-destructive/10), under
    // AA's 4.5:1. Joinery keeps upstream's tokens; the stage's opaque background lets axe see it.
    await a11yAudit({
      include: [['#ember-testing']],
      exclude: [['.example-preview [data-variant="destructive"]']],
    })
  })

  test('a width preset shows the preview in a viewport that wide', async function () {
    await render(<template><Example @name="button-demo" @title="Button" /></template>)
    const example = new ExampleHarness()
    await example.attributeOf(example.control('width="fit"'), 'aria-pressed').should.equal('true')
    await example.locate('frame').should.be.absent()

    await example.clickControl('width="375"')
    await waitUntil(() => example.inFrame('[data-slot="button"]'))
    const frame = example.frame!
    await example.attributeOf(frame, 'width').should.equal('375')
    await example.attributeOf(frame, 'title').should.equal('Button, 375px wide')
    await the(frame.contentDocument!.documentElement.clientWidth).should.equal(375)
    // the style sheets are there
    await example.styleOf(example.inFrame('[data-slot="button"]'), 'height').should.equal('32px')
    await example.attributeOf(example.control('width="375"'), 'aria-pressed').should.equal('true')

    await example.clickControl('width="fit"')
    await example.locate('frame').should.be.absent()
    // back in the page
    await example.locate(example.at('.example-preview [data-slot="button"]')).should.not.be.absent()
    await a11yAudit()
  })

  test('a block shows its screen in a frame of its own, the preview wide', async function () {
    await render(
      <template><Example @name="sidebar-menu" @title="Menu" @block={{true}} /></template>,
    )
    const example = new ExampleHarness()
    await waitUntil(() => example.inFrame('[data-slot="sidebar-wrapper"]'))
    const frame = example.frame!
    await example.attributeOf(frame, 'title').should.equal('Menu')
    await example.attributeOf(frame, 'data-fill').should.equal('true')
    // as wide as the preview
    await example.attributeOf(frame, 'width').should.be.null()
    // a fixed height, as a screen has
    await the(frame.style.height).should.equal('600px')
    const view = frame.contentWindow!
    const stage = example.inFrame('.example-preview', frame)
    await example.attributeOf(stage, 'data-block').should.equal('true')
    // nothing around the screen
    await example.styleOf(stage, 'padding-top').should.equal('0px')
    // min-h-svh is the frame's height
    await example
      .styleOf(example.inFrame('[data-slot="sidebar-wrapper"]', frame), 'min-height')
      .should.equal(`${view.innerHeight}px`)
    const container = await example.boxOf(example.inFrame('[data-slot="sidebar-container"]', frame))
    // fixed to the frame, not the page
    await the(container.top).should.equal(0)

    await example.clickControl('width="375"')
    await waitUntil(() => example.inFrame('[data-slot="sidebar-wrapper"]'))
    const narrow = example.frame!
    await example.attributeOf(narrow, 'width').should.equal('375')
    await example.attributeOf(narrow, 'title').should.equal('Menu, 375px wide')
    await the(narrow.style.height).should.equal('600px')
    // The provider measures the window it renders in: the frame's, narrower than the breakpoint.
    await waitUntil(() => !example.inFrame('.jn-sidebar', narrow))
    // a sheet on a phone, so no desktop panel
    await example
      .locate(example.inFrame('[data-slot="sidebar-wrapper"]', narrow))
      .should.not.be.absent()
    await a11yAudit()
  })

  test('@blockHeight frames a Blocks page’s block as ui.shadcn.com/blocks does', async function () {
    await render(
      <template>
        <Example @name="login-01" @title="login-01" @block={{true}} @blockHeight={{930}} />
      </template>,
    )
    const example = new ExampleHarness()
    await waitUntil(() => example.inFrame('form'))
    const frame = example.frame!
    // the blocks viewer's height, not 600px
    await the(frame.style.height).should.equal('930px')
    // its window, which svh measures, is the frame inside its border
    await the(frame.contentWindow!.innerHeight).should.equal(frame.clientHeight)

    await example.clickControl('width="375"')
    await waitUntil(() =>
      example.inFrame('form', example.at<HTMLIFrameElement>('iframe[width="375"]')),
    )
    // at any width
    await the(example.frame!.style.height).should.equal('930px')
    await a11yAudit()
  })

  test("a form in the frame that submits to nowhere doesn't empty it", async function () {
    await render(<template><Example @name="login-01" @title="Login" @block={{true}} /></template>)
    const example = new ExampleHarness()
    await waitUntil(() => example.inFrame('form'))
    const frame = example.frame!
    const doc = frame.contentDocument!
    const form = example.inFrame<HTMLFormElement>('form')!
    for (const input of example.every<HTMLInputElement>('input', form))
      input.value = 'm@example.com'
    let prevented = false
    doc.addEventListener('submit', event => (prevented = event.defaultPrevented))
    form.requestSubmit()
    // the submit stops at the frame
    await the(prevented).should.be.true()
    // the frame keeps its page
    await the(frame.contentDocument).should.equal(doc)
    // and the block in it
    await example.locate(example.at('[data-slot="card"]', doc)).should.not.be.absent()
    await a11yAudit()
  })

  test('a link to a fragment in the frame moves within it, rather than loading the guide there', async function () {
    await render(<template><Example @name="login-01" @title="Login" @block={{true}} /></template>)
    const example = new ExampleHarness()
    await waitUntil(() => example.inFrame('form'))
    const frame = example.frame!
    const doc = frame.contentDocument!
    const view = frame.contentWindow!
    const prevented: boolean[] = []
    doc.addEventListener('click', event => prevented.push(event.defaultPrevented))

    // `#` resolves against the frame's base, the guide page's own address.
    const links = example.every<HTMLAnchorElement>('a[href="#"]', doc)
    await the(links.map(link => link.textContent?.trim())).should.eql([
      'Forgot your password?',
      'Sign up',
    ])
    for (const link of links) link.click()
    // each click stops at the frame
    await the(prevented).should.eql([true, true])
    await settled()
    // the frame keeps its page
    await the(frame.contentDocument).should.equal(doc)
    await the(view.location.href).should.equal('about:srcdoc')
    // and the block in it
    await example.locate(example.at('[data-slot="card"]', doc)).should.not.be.absent()

    // As on a page of its own: a fragment goes to the element it names, `#` to the top.
    const spacer = doc.createElement('div')
    spacer.style.height = '3000px'
    const terms = Object.assign(doc.createElement('h2'), { id: 'terms', textContent: 'Terms' })
    const toTerms = Object.assign(doc.createElement('a'), { textContent: 'Terms' })
    toTerms.setAttribute('href', '#terms')
    doc.body.append(spacer, terms, toTerms)
    try {
      toTerms.click()
      const top = terms.getBoundingClientRect().top
      // scrolled to #terms
      await the(top >= 0 && top < view.innerHeight).should.be.true()
      links[0]!.click()
      // and back to the top
      await the(view.scrollY).should.equal(0)
      await the(frame.contentDocument).should.equal(doc)
    } finally {
      for (const node of [spacer, terms, toTerms]) node.remove()
    }
    await a11yAudit()
  })

  test('a missing example says so instead of failing the page', async function () {
    await render(<template><Example @name="no-such-example" /></template>)
    const example = new ExampleHarness()
    await example
      .textOf(example.at('.example-missing[role="alert"]'))
      .should.include('no-such-example')
    await example.locate('preview').should.be.absent()
  })
})
