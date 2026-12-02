import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { PageHarness, TabsHarness } from '@ember-joinery/test-support'
import PageTabs from 'docs-app/examples/page-tabs'

/** The activity page: a page object, with the items of its body. */
class ActivityPage extends PageHarness {
  /** The list items in the body. */
  get items(): HTMLElement[] {
    return [...this.body.querySelectorAll<HTMLElement>('li')]
  }
}

module('Example | page-tabs', function (hooks) {
  setupRenderingTest(hooks)

  test("a sticky header with tabs in its footer, which pick the body's content", async function (assert) {
    await render(<template><PageTabs /></template>)
    const page = new ActivityPage()
    const tabs = new TabsHarness()
    assert.true(page.isHeaderSticky)
    assert.dom(page.header).hasClass('jn-material')
    assert.dom(page.titleElement).hasTagName('h2')
    assert.true(page.headerFooter.contains(tabs.list), "the tabs are the header's footer")
    assert.strictEqual(tabs.selected, 'all')
    assert.strictEqual(page.items.length, 16)
    await tabs.select('mentions')
    assert.dom(page.body).includesText('No mentions yet.')
    await a11yAudit()
  })
})
