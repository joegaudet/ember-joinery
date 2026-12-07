import { Harness } from '@ember-joinery/test-support'

/**
 * A plain element in a test's own template, found by its `data-test-<id>` attribute. It gives a
 * test of a primitive the harness readers (`attributeOf`, `classesOf`, `textOf`, `isFocusedAt`,
 * `styleOf`, `read`) and a `locate()` query for actions, so the test body does not read the DOM.
 *
 *   await new FixtureHarness('target').attributeOf('element', 'aria-hidden').should.equal('true')
 *   await new FixtureHarness('save').locate().click()
 *
 * It looks in the whole document, so it also finds an element in a portal or the top layer.
 */
export class FixtureHarness extends Harness {
  readonly #id: string
  readonly #at: number

  /**
   * @param id the `<id>` of `data-test-<id>` on the element.
   * @param index which match, counting from 0, when several elements have the attribute.
   */
  constructor(id: string, index = 0) {
    super()
    this.#id = id
    this.#at = index
  }

  /** Every element with the attribute, in document order. */
  get elements(): HTMLElement[] {
    return [...document.querySelectorAll<HTMLElement>(`[data-test-${this.#id}]`)]
  }

  override get element(): HTMLElement {
    const element = this.elements[this.#at]
    if (!element) throw new Error(`Joinery harness: no ${this} found`)
    return element
  }

  override get exists(): boolean {
    return this.elements[this.#at] !== undefined
  }

  /** How many elements have the attribute. */
  get count(): number {
    return this.elements.length
  }

  override toString(): string {
    return `[data-test-${this.#id}]${this.#at > 0 ? ` #${this.#at + 1}` : ''}`
  }
}
