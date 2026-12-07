import { modifier } from 'ember-modifier'

/**
 * Gives each section heading (h2, h3 with an id) a link to itself, so a section can be shared,
 * then scrolls to the heading `hash` names. Pages render after the browser has already tried
 * the hash, so without this a link like `changesets.md#setup` lands at the top. Returns whether
 * the hash's target was there to scroll to.
 */
export function linkHeadings(element: HTMLElement, hash: string): boolean {
  for (const heading of element.querySelectorAll<HTMLElement>('h2[id], h3[id]')) {
    // An example's own headings belong to the example, not to the page's outline.
    if (heading.closest('.example') || heading.querySelector('a.heading-anchor')) continue
    const link = document.createElement('a')
    link.className = 'heading-anchor'
    link.href = `#${heading.id}`
    link.setAttribute('aria-label', `Link to “${heading.textContent?.trim()}”`)
    link.textContent = '#'
    heading.append(link)
  }
  const id = decodeURIComponent(hash.slice(1))
  const target = id ? element.querySelector(`[id="${CSS.escape(id)}"]`) : null
  target?.scrollIntoView()
  return Boolean(target)
}

/**
 * A table of the prose scrolls when it is wider than the text (46rem), so the keyboard must
 * reach it (axe's scrollable-region-focusable).
 */
export function focusableTables(element: HTMLElement): void {
  for (const table of element.querySelectorAll('table')) {
    if (!table.closest('.example') && !table.hasAttribute('tabindex')) table.tabIndex = 0
  }
}

/**
 * Runs once the page's prose is in the DOM, and again as parts of it render later (API docs,
 * examples): their headings get links too, and the hash scrolls once its target appears.
 */
export const headingAnchors = modifier((element: HTMLElement) => {
  let hash = window.location.hash
  const run = () => {
    addCopyButtons(element)
    focusableTables(element)
    if (linkHeadings(element, hash)) hash = ''
  }
  // Adding a link is itself a mutation, but the second pass finds nothing new and stops.
  const observer = new MutationObserver(run)
  observer.observe(element, { childList: true, subtree: true })
  run()
  return () => observer.disconnect()
})
/**
 * Gives each code block of the prose a button that copies its code (BRAND.md section 12). An
 * example has a copy button of its own.
 */
export function addCopyButtons(element: HTMLElement): void {
  for (const pre of element.querySelectorAll('pre')) {
    if (pre.closest('.example, .api-reference') || pre.querySelector('button.code-copy')) continue
    const button = document.createElement('button')
    button.type = 'button'
    button.className = 'code-copy'
    button.textContent = 'Copy'
    button.addEventListener('click', () => {
      const code = pre.querySelector('code')?.textContent ?? ''
      void navigator.clipboard?.writeText(code).then(() => (button.textContent = 'Copied'))
    })
    pre.append(button)
  }
}
