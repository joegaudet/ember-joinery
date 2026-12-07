import { module, test } from 'qunit'
import { Harness, the } from '@ember-joinery/test-support'
import { linkHeadings } from 'docs-app/heading-anchors'

/** An article of prose, not in the document: its headings and their links. */
class ProseHarness extends Harness {
  readonly #root: HTMLElement

  constructor() {
    super()
    this.#root = document.createElement('article')
    this.#root.innerHTML =
      '<h1>Title</h1><h2 id="setup">Setup</h2><p>…</p><h3 id="more">More</h3><h2>No id</h2>'
  }

  override get element(): HTMLElement {
    return this.#root
  }

  override get exists(): boolean {
    return true
  }

  /** The first element in the article that matches `selector`, or `null`. */
  at(selector: string): HTMLElement | null {
    return this.#root.querySelector<HTMLElement>(selector)
  }

  /** How many heading links the article has. */
  get anchorCount(): number {
    return this.#root.querySelectorAll('a.heading-anchor').length
  }
}

module('Unit | linkHeadings', function () {
  test('gives every h2 and h3 with an id a link to itself', async function () {
    const prose = new ProseHarness()
    linkHeadings(prose.element, '')
    await prose.attributeOf(prose.at('#setup a.heading-anchor'), 'href').should.equal('#setup')
    await prose.attributeOf(prose.at('#more a.heading-anchor'), 'href').should.equal('#more')
    await prose.locate(prose.at('h1 a')).should.be.absent()
    await prose.read('anchorCount').should.equal(2)
    await prose
      .attributeOf(prose.at('#setup a.heading-anchor'), 'aria-label')
      .should.equal('Link to “Setup”')
  })

  test("leaves an example's own headings alone", async function () {
    const prose = new ProseHarness()
    prose.element.insertAdjacentHTML(
      'beforeend',
      '<figure class="example"><div><h2 id="typography">Typography</h2></div></figure>',
    )
    linkHeadings(prose.element, '')
    await prose.locate(prose.at('#typography a')).should.be.absent()
    await prose.read('anchorCount').should.equal(2)
  })

  test('scrolls to the heading the hash names', async function () {
    const prose = new ProseHarness()
    const scrolled: string[] = []
    prose.at('#more')!.scrollIntoView = () => scrolled.push('more')
    // it found the target
    await the(linkHeadings(prose.element, '#more')).should.be.true()
    await the(scrolled).should.eql(['more'])
  })

  test('ignores a hash that names nothing, and running twice adds one link', async function () {
    const prose = new ProseHarness()
    // not there (yet)
    await the(linkHeadings(prose.element, '#nothing')).should.be.false()
    linkHeadings(prose.element, '')
    await prose.read('anchorCount').should.equal(2)
  })
})
