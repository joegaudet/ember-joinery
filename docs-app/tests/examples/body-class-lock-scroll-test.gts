import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DocumentHarness, Harness, the } from '@ember-joinery/test-support'
import BodyClassLockScroll from 'docs-app/examples/body-class-lock-scroll'

class ScrollLockHarness extends Harness {
  static component = 'scroll-lock'

  get status() {
    return this.part('status').textContent!.replace(/\s+/g, ' ').trim()
  }

  async toggle() {
    await click(this.part('toggle'))
  }
}

module('Example | body-class-lock-scroll', function (hooks) {
  setupRenderingTest(hooks)

  test('the class is on <body> while the lock is', async function () {
    await render(<template><BodyClassLockScroll /></template>)
    const lock = new ScrollLockHarness()
    await new DocumentHarness().classesOf('body').should.not.include('scroll-locked')

    await lock.toggle()
    await new DocumentHarness().classesOf('body').should.include('scroll-locked')
    await new DocumentHarness().styleOf('body', 'overflow').should.equal('hidden')
    await lock.read('status').should.equal("The page can't scroll.")

    await lock.toggle()
    await new DocumentHarness().classesOf('body').should.not.include('scroll-locked')
    await lock.read('status').should.equal('The page scrolls.')
    await a11yAudit()
  })
})
