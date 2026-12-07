import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { getRootElement, visit, waitFor, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, the } from '@ember-joinery/test-support'

const moduleOf = (id: string) => `[data-test-api-module="${id}"]`
const exportOf = (name: string) => `[data-test-api-export="${name}"]`

/** A Reference page: its modules and their exports, read by CSS selector. */
class ReferenceHarness extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The first element in `within` that matches `selector`, or `null`. */
  at(selector: string, within: Document | Element = getRootElement()): HTMLElement | null {
    return within.querySelector<HTMLElement>(selector)
  }

  /** The text of each element in `within` that matches `selector`. */
  textsOf(selector: string, within: Document | Element = getRootElement()): (string | undefined)[] {
    return [...within.querySelectorAll(selector)].map(element => element.textContent?.trim())
  }

  /** The id of each module on the page, in order. */
  get moduleIds(): (string | null)[] {
    return [...getRootElement().querySelectorAll('[data-test-api-module]')].map(element =>
      element.getAttribute('data-test-api-module'),
    )
  }

  /** Opens a module of the page's reference, and waits for its docs to render. */
  async open(id: string, expected: string): Promise<void> {
    await this.locate(this.at(`${moduleOf(id)} > summary`)).click()
    await waitFor(`${moduleOf(id)} ${expected}`, { timeout: 20000 })
  }
}

/**
 * The Reference pages are generated from each package's type declarations (Kolay's TypeDoc
 * JSON, refined by api-docs.mjs): every public module, and opened, each export's docs.
 */
module('Acceptance | API reference', function (hooks) {
  setupApplicationTest(hooks)

  test("a component's arguments, blocks and element, and its doc comment", async function () {
    await visit('/reference/ember.md')
    await waitFor('[data-test-api-module]', { timeout: 20000 })
    const page = new ReferenceHarness()
    await page.textOf(page.at('[data-test-api-count]')).should.include('modules')
    // modules start closed
    await page.attributeOf(page.at(moduleOf('components/button')), 'open').should.be.null()
    // and empty
    await page
      .locate(page.at(`${moduleOf('components/button')} ${exportOf('Button')}`))
      .should.be.absent()
    await page
      .textOf(page.at(`${moduleOf('components/button')} summary`))
      .should.include('Button, asButton')

    await page.open('components/button', `${exportOf('Button')} .typedoc__component-signature__arg`)
    const button = page.at(`${moduleOf('components/button')} ${exportOf('Button')}`)!
    await page.textOf(page.at('[data-test-api-kind]', button)).should.equal('component')
    const args = page.textsOf('.typedoc__component-signature__arg .typedoc__name', button)
    // the intersection of ButtonOptions and its own @as, merged
    await the([...args].sort()).should.eql(['@as', '@name', '@size', '@variant'])
    await waitUntil(() => page.at('.typedoc-rendered-comment pre', button), { timeout: 10000 })
    // the comment's example, as code
    await page
      .textOf(page.at('.typedoc-rendered-comment pre', button))
      .should.include('<Button @variant="outline"')
    await page
      .textOf(page.at(`${moduleOf('components/button')} pre.api-import`))
      .should.equal("import { Button, asButton, buttonAttributes } from '@ember-joinery/ember'")
    await page.locate(page.at(exportOf('asButton'))).should.not.be.absent()
    await page.textOf(page.at(exportOf('asButton'))).should.include('PartModifier')
    await a11yAudit()
  })

  test("a harness's own members, and the harness it extends", async function () {
    await visit('/reference/test-support.md')
    await waitFor('[data-test-api-module]', { timeout: 20000 })
    const page = new ReferenceHarness()
    await page.open('button', `${exportOf('ButtonHarness')} .typedoc__declaration-children`)
    const harness = page.at(exportOf('ButtonHarness'))!
    await page.textOf(page.at('.api-extends', harness)).should.equal('extends Harness')
    const members = page.textsOf(
      '.typedoc__declaration-children > li > .typedoc__declaration > .typedoc__declaration-name',
      harness,
    )
    // its own members
    await the(members.includes('label') && members.includes('click')).should.be.true()
    // not the base Harness's
    await the(members.includes('part')).should.be.false()
    // a getter's comment
    await page.textOf(harness).should.include('Its accessible name')
    await a11yAudit()
  })

  test('an add-on: its components, and its harness from /test-support', async function () {
    await visit('/reference/carousel.md')
    await waitFor('[data-test-api-module]', { timeout: 20000 })
    const page = new ReferenceHarness()
    await page
      .read('moduleIds')
      .should.eql(['components/carousel', 'embla', 'messages', 'test-support'])
    await page.open('test-support', `${exportOf('CarouselHarness')} .typedoc__declaration`)
    await page
      .textOf(page.at(`${moduleOf('test-support')} pre.api-import`))
      .should.equal("import { CarouselHarness } from '@ember-joinery/carousel/test-support'")
    await a11yAudit()
  })

  test("an open module's import line is highlighted as TypeScript", async function () {
    await visit('/reference/carousel.md')
    await waitFor('[data-test-api-module]', { timeout: 20000 })
    const page = new ReferenceHarness()
    const line = `${moduleOf('test-support')} pre.api-import`
    // a closed module has no import line
    await page.locate(page.at(line)).should.be.absent()

    await page.open('test-support', `${exportOf('CarouselHarness')} .typedoc__declaration`)
    // Shiki highlights the line
    await page.classesOf(page.at(line)).should.include('shiki')
    // the text of the line does not change
    await page
      .textOf(page.at(line))
      .should.equal("import { CarouselHarness } from '@ember-joinery/carousel/test-support'")
    const tokens = page.textsOf(`${line} .line > span`)
    // the keyword is a token
    await the(tokens.includes('import')).should.be.true()
    // the second keyword is a token
    await the(tokens.includes('from')).should.be.true()
    await a11yAudit()
  })
})
