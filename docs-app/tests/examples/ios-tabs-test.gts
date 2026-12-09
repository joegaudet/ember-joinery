import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, getRootElement, render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  Harness,
  InputHarness,
  ItemHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  TabBarHarness,
  child,
  the,
  setupSystemRail,
} from '@ember-joinery/test-support'
import IosTabs from 'docs-app/examples/ios-tabs'
import { Example } from 'docs-app/components/example'

/** The shell, as a page object: the frame, the tab bar, and the stack of the current tab. */
class Shell extends AppShellHarness {
  @child(TabBarHarness) declare tabs: TabBarHarness
  @child(NavigationStackHarness) declare stack: NavigationStackHarness
  @child(NavigationBarHarness) declare bar: NavigationBarHarness

  get rows(): ItemHarness[] {
    return this.findAll(ItemHarness)
  }

  /** A row, by its title. */
  row(title: string): ItemHarness {
    return this.rows.find(row => row.title === title)!
  }
  /** The number of `main` landmarks in the shell. */
  get mainLandmarks(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `h1` headings in the shell. */
  get topHeadings(): number {
    return this.element.querySelectorAll('h1').length
  }

  /** Whether the tab bar is in the footer. */
  get tabsInFooter(): boolean {
    return this.footer.contains(this.tabs.element)
  }

  /** Clicks the search tab. */
  async openSearch(): Promise<void> {
    await click(this.tabs.search!)
  }

  /** Sets the height of the shell, as a short window does. */
  resize(height: string): void {
    this.element.style.height = height
  }

  /** Scrolls the content to `top`, and waits for the scroll event. */
  async scrollMainTo(top: number): Promise<void> {
    const done = scrolled(this.main)
    this.main.scrollTop = top
    await done
  }
}

const scrolled = (element: Element) =>
  new Promise(resolve => element.addEventListener('scroll', resolve, { once: true }))

/** The guide's example frame, with its width switcher. */
class Frame extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The document of the frame at 375px, once it shows. */
  get phoneDocument(): Document | null | undefined {
    return this.element.querySelector<HTMLIFrameElement>('iframe[width="375"]')?.contentDocument
  }

  /** Shows the example at 375px, and waits for the first item in the frame. */
  async showPhone(): Promise<HTMLElement> {
    await click(this.element.querySelector('[data-test-example-width="375"]')!)
    await waitUntil(() => this.phoneDocument?.querySelector('[data-test-jn="item"]'))
    return this.phoneDocument!.body
  }
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{760}} />
    </template>,
  )
  return new Frame().showPhone()
}

module('Example | ios-tabs', function (hooks) {
  setupRenderingTest(hooks)

  test('the wide layout: a centred column, four tabs with a stack each, and a search', async function () {
    await render(<template><IosTabs /></template>)
    const app = new Shell()
    // only the content scrolls
    await app.read('isFullscreen').should.be.true()
    // a column of 30rem at most
    await app.styleOf('element', 'max-width').should.equal('480px')
    const marginLeft = await app.styleOf('element', 'margin-left')
    // in the centre
    await app.styleOf('element', 'margin-right').should.equal(marginLeft)
    // with a border at each side
    await app.styleOf('element', 'border-left-width').should.equal('1px')
    await app.read('mainLandmarks').should.equal(1)
    await app.read('topHeadings').should.equal(1)

    // the tab bar is in the footer
    await app.read('tabsInFooter').should.be.true()
    // the capsule is the material
    await app.classesOf('footer').should.not.include('jn-material')
    await app.tabs.read('variant').should.equal('floating')
    await app.tabs.read('labels').should.eql(['Listen', 'Browse', 'Radio', 'Library'])
    await app.tabs.read('current').should.equal('Listen')
    await app.tabs.attributeOf('search', 'aria-label').should.equal('Search')
    await app.tabs.textOf('accessory').should.include('Low Tide')
    await app.bar.read('title').should.equal('Listen')
    await app.bar.read('largeTitle').should.equal('Listen')

    await app.row('Morning Mix').click()
    await app.stack.read('depth').should.equal(1)
    await app.bar.read('title').should.equal('Morning Mix')
    await app.stack.read('backLabel').should.equal('Listen')

    await app.tabs.select('Library')
    await app.tabs.read('current').should.equal('Library')
    // each tab has its own stack
    await app.stack.read('depth').should.equal(0)
    await app.bar.read('title').should.equal('Library')

    await app.tabs.select('Listen')
    // a tab keeps its screen
    await app.bar.read('title').should.equal('Morning Mix')
    await app.tabs.select('Listen')
    // the current tab goes back to its first screen
    await app.stack.read('depth').should.equal(0)

    await app.openSearch()
    await app.tabs.read('current').should.be.null()
    await app.tabs.attributeOf('search', 'aria-current').should.equal('page')
    await app.bar.read('title').should.equal('Search')
    const search = app.find(InputHarness)
    await search.read('label').should.equal('Search music')
    await search.fillIn('tide')
    await the(app.rows.map(row => row.title)).should.eql(['Low Tide', 'Tidewater FM'])
    await a11yAudit()
  })

  test('a scroll down makes the tab bar small, and the mini player plays and stops', async function () {
    await render(<template><IosTabs /></template>)
    const app = new Shell()
    // A short window, so the list scrolls at each size of the test's browser.
    app.resize('400px')
    await app.tabs.read('isMinimized').should.be.false()
    await app.scrollMainTo(40)
    await app.scrollMainTo(300)
    await waitUntil(() => app.tabs.isMinimized)
    await app.tabs.read('isMinimized').should.be.true()

    const player = new ButtonHarness({ within: app.tabs.accessory! })
    await player.read('label').should.equal('Pause')
    await player.click()
    await player.read('label').should.equal('Play')
    await a11yAudit()
  })

  test('on a phone: the tab bar changes the screen, a row pushes a screen and Back returns', async function () {
    const page = await phoneFrame('ios-tabs')
    const app = new Shell({ within: page })
    const box = await app.boxOf()
    // the full width
    await the(box.width).should.equal(375)
    // no border
    await app.styleOf('element', 'border-left-width').should.equal('0px')
    for (const item of [...app.tabs.items, app.tabs.search!]) {
      const { width, height } = await app.tabs.boxOf(item)
      // a tab is a 44px target
      await the(width >= 44 && height >= 44).should.be.true()
    }
    const bar = await app.tabs.boxOf(app.tabs.part('surface'))
    const content = await app.boxOf('main')
    // the content scrolls under the tab bar
    await the(bar.top < content.bottom).should.be.true()

    await app.tabs.select('Radio')
    await app.tabs.read('current').should.equal('Radio')
    await app.bar.read('title').should.equal('Radio')

    await app.row('Tidewater FM').click()
    await app.stack.read('depth').should.equal(1)
    await app.bar.read('title').should.equal('Tidewater FM')
    const backButton = await app.stack.boxOf('backButton')
    // Back is 44px
    await the(backButton.height >= 44).should.be.true()

    await app.stack.back()
    await app.stack.read('depth').should.equal(0)
    await app.bar.read('title').should.equal('Radio')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the first tab is at the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IosTabs /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const first = await app.tabs.boxOf(app.tabs.item('Listen'))
    const last = await app.tabs.boxOf(app.tabs.item('Library'))
    const search = await app.tabs.boxOf('search')
    // the first tab is on the right of the last
    await the(first.left >= last.right).should.be.true()
    // and the search is on the left of the tabs
    await the(search.right <= last.left).should.be.true()

    await app.row('Morning Mix').click()
    const back = await app.stack.boxOf('backButton')
    const title = await app.bar.boxOf('titleElement')
    // Back is on the right of the title
    await the(back.left >= title.right).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><IosTabs /></div>
      </template>,
    )
    const bar = (property: string) => {
      const tabs = new Shell().tabs
      return tabs.styleOf(tabs.part('surface'), property, '::before')
    }
    // the tab bar blurs what scrolls under it
    await bar('backdrop-filter').should.include('blur')
    await a11yAudit()

    await render(<template><IosTabs /></template>)
    // no glass without the attribute
    await bar('content').should.equal('none')
    await a11yAudit()
  })
})

module('Example | ios-tabs | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const rail = setupSystemRail(hooks)

  test('the rail shows, and the tab bar stays at the bottom', async function (assert) {
    await render(<template><IosTabs /></template>)
    const app = new Shell()
    assert.true(app.hasShellToolbar)
    assert.deepEqual(app.shellToolbar.controls, [])
    assert.deepEqual(app.shellToolbar.items, [])
    assert.dom('[data-test-jn="tab-bar"]', app.footer).exists()
    await a11yAudit()

    rail.set(false)
    await settled()
    assert.false(app.hasShellToolbar)
  })
})
