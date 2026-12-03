import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, NavigationBarHarness } from '@ember-joinery/test-support'
import NavigationBarLargeTitle from 'docs-app/examples/navigation-bar-large-title'

/** The contacts in the list under the bar. The list is beside the bar, not in it. */
const contacts = () => [...getRootElement().querySelectorAll<HTMLElement>('li')]

module('Example | navigation-bar-large-title', function (hooks) {
  setupRenderingTest(hooks)

  test('a large title over a list, with one heading', async function (assert) {
    await render(<template><NavigationBarLargeTitle /></template>)
    const bar = new NavigationBarHarness()

    assert.true(bar.hasLargeTitle)
    assert.strictEqual(bar.title, 'Contacts')
    assert.strictEqual(bar.largeTitle, 'Contacts')
    assert.dom(bar.titleElement).hasTagName('h1', 'the title in the bar is the heading')
    assert.dom(bar.largeTitleElement).hasAttribute('aria-hidden', 'true', 'the copy is hidden')
    assert.strictEqual(bar.find(ButtonHarness).label, 'Add contact')
    assert.strictEqual(contacts().length, 17)
    await a11yAudit()
  })
})
