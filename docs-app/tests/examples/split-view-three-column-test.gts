import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, SplitViewHarness } from '@ember-joinery/test-support'
import SplitViewThreeColumn from 'docs-app/examples/split-view-three-column'

/** The mail view: a page object, with its mailboxes and its messages. */
class Mail extends SplitViewHarness {
  /** The button of the mailbox with this name, in the sidebar. */
  mailbox(name: string): ButtonHarness {
    const mailbox = this.findAll(ButtonHarness).find(button => button.text === name)
    if (!mailbox) throw new Error(`no mailbox "${name}"`)
    return mailbox
  }

  /** Opens the message with this subject, from the list in the content column. */
  async openMessage(subject: string): Promise<void> {
    const message = [...this.content.querySelectorAll<HTMLElement>('li button')].find(button =>
      button.textContent?.includes(subject),
    )
    if (!message) throw new Error(`no message "${subject}"`)
    await click(message)
  }
}

module('Example | split-view-three-column', function (hooks) {
  setupRenderingTest(hooks)

  test('wide: mailboxes, messages and a message; the toggle hides the mailboxes', async function (assert) {
    await render(
      <template>
        <div style="width: 1100px"><SplitViewThreeColumn /></div>
      </template>,
    )
    const view = new Mail()

    assert.deepEqual(view.columnNames, ['sidebar', 'content', 'detail'])
    assert.dom(view.sidebar).hasClass('jn-material')
    assert.dom(view.detail).includesText('Launch plan')
    await view.openMessage('Invoice 1042')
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
    const view = new Mail()

    assert.true(view.isCompact)
    assert.deepEqual(view.columnNames, ['sidebar'])
    await view.mailbox('Sent').click()
    assert.deepEqual(view.columnNames, ['content'])
    assert.dom(view.content).includesText('Sent')
    await view.openMessage('Lunch on Friday')
    assert.deepEqual(view.columnNames, ['detail'])
    assert.dom(view.detail).includesText('Lunch on Friday')
    await view.back()
    assert.strictEqual(view.compactColumn, 'content')
    await a11yAudit()
  })
})
