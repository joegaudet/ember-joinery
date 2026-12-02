import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SplitViewHarness } from '@ember-joinery/test-support'
import SplitViewThreeColumn from 'docs-app/examples/split-view-three-column'

module('Example | split-view-three-column', function (hooks) {
  setupRenderingTest(hooks)

  test('wide: mailboxes, messages and a message; the toggle hides the mailboxes', async function (assert) {
    await render(
      <template>
        <div style="width: 1100px"><SplitViewThreeColumn /></div>
      </template>,
    )
    const view = new SplitViewHarness()

    assert.deepEqual(view.columnNames, ['sidebar', 'content', 'detail'])
    assert.dom(view.sidebar).hasClass('jn-material')
    assert.dom(view.detail).includesText('Launch plan')
    await click(view.content.querySelectorAll('li button')[1]!)
    assert.dom(view.detail).includesText('Invoice 1042')
    await view.toggleSidebar()
    assert.strictEqual(view.visibility, 'double-column')
    assert.deepEqual(view.columnNames, ['content', 'detail'])
    await a11yAudit()
  })

  test('narrow: a column at a time, from the mailboxes to a message and back', async function (assert) {
    await render(
      <template>
        <div style="width: 400px"><SplitViewThreeColumn /></div>
      </template>,
    )
    const view = new SplitViewHarness()

    assert.true(view.isCompact)
    assert.deepEqual(view.columnNames, ['sidebar'])
    await click(view.sidebar.querySelectorAll('button')[2]!)
    assert.deepEqual(view.columnNames, ['content'])
    assert.dom(view.content).includesText('Sent')
    await click(view.content.querySelectorAll('li button')[2]!)
    assert.deepEqual(view.columnNames, ['detail'])
    assert.dom(view.detail).includesText('Lunch on Friday')
    await view.back()
    assert.strictEqual(view.compactColumn, 'content')
    await a11yAudit()
  })
})
