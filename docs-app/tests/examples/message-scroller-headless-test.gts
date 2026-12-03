import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, MessageScrollerHarness } from '@ember-joinery/test-support'
import { chatTiming } from 'docs-app/examples/chat/scripted-chat'
import MessageScrollerHeadless from 'docs-app/examples/message-scroller-headless'

/** The rendered example as a whole, with its own send button. */
class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The example's own button, outside the scroller's parts. */
  get send(): HTMLElement {
    return this.element.querySelector('button:not([data-test-jn-part])')!
  }
}

module('Example | message-scroller-headless', function (hooks) {
  setupRenderingTest(hooks)
  // The reply streams in at once, with no delay between its words.
  hooks.beforeEach(() => void (chatTiming.scale = 0))
  hooks.afterEach(() => void (chatTiming.scale = 1))

  test('the headless parts, with markup and styles of your own', async function () {
    await render(<template><MessageScrollerHeadless /></template>)
    const chat = new MessageScrollerHarness()
    await chat.settle()
    // no styled frame
    await chat.attributeOf('element', 'data-slot').should.be.null()
    await chat.read('messageIds').should.have.length(2)
    await chat.textOf(chat.button()).should.equal('Jump to latest')
    await chat.attributeOf(chat.button(), 'inert').should.not.be.null()
    const example = new Example()
    await click(example.send)
    await chat.settle()
    // a turn and its streamed reply
    await chat.read('messageIds').should.have.length(4)
    // the script has run out
    await example.attributeOf('send', 'disabled').should.not.be.null()
    await a11yAudit()
  })
})
