import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { currentURL, getRootElement, visit, waitFor, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, the } from '@ember-joinery/test-support'

/** The guide page, read by CSS selector: the guide's own markup has no harness parts. */
class PageHarness extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The first element that matches `selector`, or `null`. */
  at(selector: string): HTMLElement | null {
    return getRootElement().querySelector<HTMLElement>(selector)
  }

  /** The page's error message, when it has one. */
  get error(): string | undefined {
    return this.at('.guide-error')?.textContent?.trim()
  }

  /** The section headings of the page's own prose, not of an example. */
  get sectionHeadings(): HTMLElement[] {
    return [
      ...getRootElement().querySelectorAll<HTMLElement>('.guide-prose h2[id]:not(.example h2)'),
    ]
  }

  /** The link a heading has to itself. */
  anchorOf(heading: Element): Element | null {
    return heading.querySelector('a.heading-anchor')
  }

  /** Every `<Example>` on the page. */
  get examples(): HTMLElement[] {
    return [...getRootElement().querySelectorAll<HTMLElement>('[data-test-example]')]
  }

  /** Whether an example still loads its file. */
  isLoading(example: Element): boolean {
    return example.querySelector('.example-loading') !== null
  }

  /** An example's preview: in the page, or in the example's own frame. */
  previewOf(example: Element): Element | null {
    return (
      example.querySelector('.example-preview') ??
      example.querySelector('iframe')?.contentDocument?.querySelector('.example-preview') ??
      null
    )
  }

  /** The labels of the sidebar's sections: each one's text, without the list of its pages. */
  get sidebarSections(): string[] {
    return [...getRootElement().querySelectorAll('.guide-sidebar nav > ul > li')].map(li =>
      [...li.childNodes]
        .filter(node => !(node instanceof HTMLUListElement))
        .map(node => node.textContent)
        .join('')
        .trim(),
    )
  }
}

/**
 * Every guide page, as `<section>/<page>.md`, straight from docs-app/app/templates: a new page
 * is tested as soon as it exists, with no list to edit.
 */
const PAGES = Object.keys(
  import.meta.glob('../../app/templates/**/*.md', { query: '?raw', import: 'default' }),
)
  .map(path => path.replace('../../app/templates/', ''))
  .sort()

/**
 * The axe rules a page turns off, each with its reason. A page belongs here only when what it
 * shows can't meet the rule; every other rule still runs on it.
 */
const AUDIT_EXCEPTIONS: Record<string, { rules: Record<string, { enabled: false }> }> = {
  // Typography's specimens are real headings, h1 to h4, each under its own section's h2, as on
  // ui.shadcn.com: a specimen resets the outline, so the h4 comes right after an h2.
  'components/typography.md': { rules: { 'heading-order': { enabled: false } } },
}

/**
 * Where upstream's own colours fall short of the 4.5:1 WCAG AA asks of small text, in its light
 * themes, and Joinery keeps them, the component lists those elements in
 * `upstream-contrast/<component>.ts`, with its reason (its page's Accessibility notes say so
 * too, and how an app can darken them): one file each, so components land side by side. A
 * page's colour-contrast audit leaves those elements out, and every other rule runs on them.
 */
const UPSTREAM_CONTRAST = Object.values(
  import.meta.glob<string[]>('./upstream-contrast/*.ts', { eager: true, import: 'default' }),
).flat()
const CONTRAST_BUT_UPSTREAM = {
  include: [['#ember-testing-container']],
  exclude: UPSTREAM_CONTRAST.map(selector => [selector]),
}

/**
 * The axe rules that judge a page as a whole, which a page of examples can fail though each
 * example is fine on its own (its test audits it alone):
 *
 * - `landmark-unique`: upstream's examples name their landmarks as upstream's components do, so
 *   every Breadcrumb is a nav called `breadcrumb`, every Pagination one called `pagination`, and
 *   a page that shows several has several of the same.
 * - `heading-order` wants each heading at most one level below the one before it, but an
 *   example's headings are a component's, as an app would use it: an accordion's items are
 *   `<h3>`s, as upstream's, and the first example sits right under the page's `<h1>`, as on
 *   ui.shadcn.com.
 *
 * So the page's audit runs these rules over the guide's own content, leaving the examples'
 * previews out.
 */
const PAGE_RULES = ['heading-order', 'landmark-unique']
const GUIDE_CONTENT = {
  include: [['#ember-testing-container']],
  exclude: [['.example-preview']],
}

/**
 * The page's first audit runs every rule over all of it but the page's own exceptions, the
 * page rules above and `color-contrast`, which the audits after it run over their own share of
 * the page. A page's own exceptions apply to all three.
 */
const SCOPED_RULES = Object.fromEntries(
  ['color-contrast', ...PAGE_RULES].map(rule => [rule, { enabled: false as const }]),
)

module('Acceptance | guide pages', function (hooks) {
  setupApplicationTest(hooks)

  test('every section of the plan has pages', async function () {
    const sections = new Set(PAGES.map(page => page.split('/')[0]))
    for (const section of [
      'getting-started',
      'accessibility',
      'internationalization',
      'components',
      'primitives',
      'charts',
      'blocks',
      'shells',
      'formwright',
      'reference',
    ]) {
      // section
      await the(sections.has(section)).should.be.true()
    }
  })

  for (const page of PAGES) {
    test(`${page} renders`, async function () {
      await visit(`/${page}`)
      await waitFor('.guide-prose h1, .guide-error', { timeout: 15000 })
      const guide = new PageHarness()
      // page error: the page shows no error
      await the(guide.error ?? '').should.equal('')
      // the page has its h1
      await guide.locate(guide.at('.guide-prose h1')).should.not.be.absent()
      // Every section heading links to itself, so it can be shared.
      for (const heading of guide.sectionHeadings) {
        await guide.attributeOf(guide.anchorOf(heading), 'href').should.equal(`#${heading.id}`)
      }
      // Every <Example> on the page found its file and rendered it: a block, in its own frame.
      // The audits below don't enter a block's frame; its example's own test audits it.
      for (const example of guide.examples) {
        await waitUntil(() => !guide.isLoading(example), { timeout: 15000 })
        await waitUntil(() => guide.previewOf(example), { timeout: 15000 })
        // the example rendered
        await guide.locate(guide.previewOf(example)).should.not.be.absent()
      }
      const exceptions = AUDIT_EXCEPTIONS[page]?.rules ?? {}
      await a11yAudit({ rules: { ...exceptions, ...SCOPED_RULES } })
      if (!exceptions['color-contrast'])
        await a11yAudit(CONTRAST_BUT_UPSTREAM, { runOnly: ['color-contrast'] })
      await a11yAudit(GUIDE_CONTENT, { runOnly: PAGE_RULES.filter(rule => !exceptions[rule]) })
    })
  }

  test('the sidebar lists the sections and pages in order', async function () {
    await visit('/getting-started/introduction.md')
    await waitFor('.guide-prose h1', { timeout: 15000 })
    const page = new PageHarness()
    // the sections, in the plan’s order
    await the(page.sidebarSections.slice(0, 10)).should.eql([
      'Getting Started',
      'Accessibility',
      'Internationalization',
      'Components',
      'Primitives',
      'Charts',
      'Blocks',
      'Shells',
      'Formwright',
      'Reference',
    ])
    await page.textOf(page.at('.guide-sidebar a.active')).should.equal('Introduction')
  })

  // Pages that moved keep their old addresses: READMEs on npm and other guides link to them.
  for (const [from, to, heading] of [
    ['/getting-started/accessibility.md', '/accessibility/index.md', 'Accessibility'],
    ['/getting-started/i18n.md', '/internationalization/index.md', 'Internationalization'],
    ['/getting-started/rtl.md', '/internationalization/rtl.md', 'RTL'],
  ] as const) {
    test(`${from} goes to ${to}`, async function () {
      await visit(from)
      await waitFor('.guide-prose h1', { timeout: 15000 })
      const page = new PageHarness()
      await the(currentURL()).should.equal(to)
      await page.textOf(page.at('.guide-prose h1')).should.equal(heading)
    })
  }

  test('the guide starts at the introduction', async function () {
    await visit('/')
    await waitFor('.guide-prose h1', { timeout: 15000 })
    const page = new PageHarness()
    await page.textOf(page.at('.guide-prose h1')).should.equal('Introduction')
  })
})
