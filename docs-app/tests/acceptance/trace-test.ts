import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { getRootElement, visit, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, the } from '@ember-joinery/test-support'

/** The guide page, read by CSS selector: the examples' columns have no harness parts. */
class PageHarness extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The first element that matches `selector`, or `null`. */
  at(selector: string): HTMLElement | null {
    return getRootElement().querySelector<HTMLElement>(selector)
  }
}

/**
 * Trace's chat examples hold their messages in a column of upstream's utilities,
 * `min-h-72 … py-6`, which isn't a Joinery part. On ui.shadcn.com preflight sizes it
 * `border-box`, so its 288px take the padding in; the guide gives those examples, and no others,
 * that sizing (examples.css), on the parity route and in the frame alike, keyed on the stage's
 * own `data-parity` or `data-example`.
 */
module('Acceptance | trace examples', function (hooks) {
  setupApplicationTest(hooks)

  test("on the parity route, the chat's column is 288px tall, padding included", async function () {
    const page = new PageHarness()
    for (const name of ['trace-thinking', 'trace-tool-calls']) {
      await visit(`/parity/${name}`)
      await waitUntil(() => page.at(`[data-parity="${name}"] > div`))
      const column = page.at(`[data-parity="${name}"] > div`)!
      // the column of this example
      await page.styleOf(column, 'box-sizing').should.equal('border-box')
      // min-h-72, as upstream's
      await the(column.offsetHeight).should.equal(288)
    }
    await a11yAudit({ rules: { region: { enabled: false } } })
  })

  test("in the guide's frame, the stage names its example", async function () {
    await visit('/components/trace.md')
    const page = new PageHarness()
    await waitUntil(() => page.at('[data-example="trace-tool-calls"] > div'))
    for (const name of ['trace-demo', 'trace-thinking', 'trace-tool-calls']) {
      // the column of this example
      await page
        .styleOf(page.at(`[data-example="${name}"] > div`), 'box-sizing')
        .should.equal('border-box')
    }
    // every other example shows Joinery as an app without Tailwind does
    await page
      .styleOf(page.at('[data-example="trace-open"] > div'), 'box-sizing')
      .should.equal('content-box')
    await a11yAudit()
  })
})
