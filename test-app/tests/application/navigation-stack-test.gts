import { module, test } from 'qunit'
import { setupApplicationTest } from 'test-app/tests/helpers'
import { click, currentURL, settled, visit, waitUntil } from '@ember/test-helpers'
import { setTesting } from '@ember/debug'
import { LinkTo } from '@ember/routing'
import Route from '@ember/routing/route'
import type RouterService from '@ember/routing/router-service'
import type Owner from '@ember/owner'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { NavigationStack } from '@ember-joinery/ember'
import { NavigationStackHarness, setupRouting } from '@ember-joinery/test-support'

/** The routes of a contacts app: a list, a contact, and a screen to edit the contact. */
function contacts(owner: Owner): RouterService {
  const router = setupRouting(owner, function () {
    this.route('contacts', function () {
      this.route('contact', { path: '/:id' }, function () {
        this.route('edit')
      })
    })
    this.route('about')
  })
  // The app's own application template is the live demo: the test registers its own.
  owner.register(
    'template:application',
    <template>
      <NavigationStack @name="contacts" @root="contacts" as |stack|>
        <stack.BackButton />
        {{outlet}}
      </NavigationStack>
    </template>,
  )
  owner.register(
    'template:contacts/index',
    <template>
      <h1>Contacts</h1>
      <LinkTo @route="contacts.contact" @model="7">Ada</LinkTo>
    </template>,
  )
  owner.register(
    'template:contacts/contact/index',
    <template>
      <h1>Ada</h1>
      <LinkTo @route="contacts.contact.edit">Edit</LinkTo>
    </template>,
  )
  owner.register(
    'template:contacts/contact/edit',
    <template>
      <h1>Edit Ada</h1>
    </template>,
  )
  owner.register(
    'template:about',
    <template>
      <h1>About</h1>
    </template>,
  )
  return router
}

/** The contacts stack: a page object, with the screen's heading and its links. */
class Contacts extends NavigationStackHarness {
  static override named = 'contacts'

  /** The heading of the screen on show. */
  get heading(): HTMLElement | null {
    return this.element.querySelector('h1')
  }

  /** Follows the link with this text on the screen on show. */
  async follow(text: string): Promise<void> {
    const link = [...this.element.querySelectorAll('a')].find(
      candidate => candidate.textContent?.trim() === text,
    )
    if (!link) throw new Error(`no link "${text}" in ${this}`)
    await click(link)
  }
}

module('Application | components | navigation-stack', function (hooks) {
  setupApplicationTest(hooks)

  test('nested routes are the stack: links push, and back goes to the parent route', async function (assert) {
    contacts(this.owner)
    await visit('/contacts')
    const stack = new Contacts()
    assert.strictEqual(stack.depth, 0, 'a trailing index does not count')
    assert.false(stack.canGoBack)
    assert.strictEqual(stack.backButton, null)

    await stack.follow('Ada')
    assert.strictEqual(currentURL(), '/contacts/7')
    assert.strictEqual(stack.depth, 1)
    assert.strictEqual(stack.direction, 'push')
    assert.strictEqual(stack.backLabel, 'Back')

    await stack.follow('Edit')
    assert.strictEqual(currentURL(), '/contacts/7/edit')
    assert.strictEqual(stack.depth, 2)
    assert.strictEqual(stack.direction, 'push')

    await stack.back()
    assert.strictEqual(currentURL(), '/contacts/7', 'the parent route, with its dynamic segment')
    assert.strictEqual(stack.depth, 1)
    assert.strictEqual(stack.direction, 'pop')

    await stack.back()
    assert.strictEqual(currentURL(), '/contacts')
    assert.strictEqual(stack.depth, 0)
    assert.dom(stack.heading).hasText('Contacts')
    await a11yAudit()
  })

  test('a deep link still has a back, to the parent route and not to the history', async function (assert) {
    contacts(this.owner)
    await visit('/contacts/7/edit')
    const stack = new Contacts()
    assert.strictEqual(stack.depth, 2)
    assert.true(stack.canGoBack)
    await stack.back()
    assert.strictEqual(currentURL(), '/contacts/7')
    await a11yAudit()
  })

  test('a route outside @root is depth 0', async function (assert) {
    contacts(this.owner)
    await visit('/about')
    const stack = new Contacts()
    assert.strictEqual(stack.depth, 0)
    assert.false(stack.canGoBack)
    await a11yAudit()
  })

  test('in a test, the stack leaves the transition alone', async function (assert) {
    const router = contacts(this.owner)
    await visit('/contacts')
    let aborted = 0
    router.on('routeWillChange', transition => {
      if (transition.isAborted) aborted++
    })
    await router.transitionTo('contacts.contact', '7')
    assert.strictEqual(aborted, 0, 'settled() can wait for the one transition')
    assert.strictEqual(currentURL(), '/contacts/7')
    await a11yAudit()
  })

  /*
   * The stack starts no view transition in a test, because settled() cannot wait for the
   * browser to call back. These tests turn the test mode off, as in an app, and wait for the
   * URL themselves.
   */
  module('as in an app, with view transitions', function (hooks) {
    /** No view transition runs: the stack animates one at a time, and the next can start. */
    const idle = () =>
      waitUntil(() => !document.documentElement.matches(':active-view-transition'), {
        timeout: 5000,
      })

    hooks.beforeEach(async () => {
      await idle()
      setTesting(false)
    })
    hooks.afterEach(() => setTesting(true))

    const arrives = async (url: string) => {
      await waitUntil(() => currentURL() === url, { timeout: 5000 })
      await idle()
      await settled()
    }

    test('a change of depth runs again inside a view transition', async function (assert) {
      assert.true('startViewTransition' in document, 'this browser has View Transitions')
      const router = contacts(this.owner)
      await visit('/contacts')
      const stack = new Contacts()
      const seen: string[] = []
      router.on('routeWillChange', transition => {
        if (transition.to && transition.to.name !== transition.from?.name) {
          seen.push(transition.to.name)
        }
      })

      // The attribute is there only while the stack's own view transition runs.
      let marked = 0
      const observer = new MutationObserver(() => {
        if (stack.element.hasAttribute('data-transitioning')) marked++
      })
      observer.observe(stack.element, { attributeFilter: ['data-transitioning'] })
      assert.dom(stack.element).doesNotHaveAttribute('data-transitioning')

      await stack.follow('Ada')
      await arrives('/contacts/7')
      observer.disconnect()
      assert.strictEqual(marked, 1, 'the stack had the attribute during its view transition')
      assert.dom(stack.element).doesNotHaveAttribute('data-transitioning', 'and not after it')
      assert.deepEqual(
        seen,
        ['contacts.contact.index', 'contacts.contact.index'],
        'a listener sees it two times: the stack aborted the transition, then ran it again',
      )
      assert.strictEqual(stack.depth, 1)
      assert.strictEqual(stack.direction, 'push')

      await stack.back()
      await arrives('/contacts')
      assert.deepEqual(seen.slice(2), ['contacts.index', 'contacts.index'])
      assert.strictEqual(stack.direction, 'pop')
      await a11yAudit()
    })

    test('a redirected or aborted transition does not leave the stack pending', async function (assert) {
      const router = contacts(this.owner)
      this.owner.register(
        'route:contacts.contact.edit',
        class extends Route {
          beforeModel() {
            router.transitionTo('about')
          }
        },
      )
      await visit('/contacts/7')
      const stack = new Contacts()
      await stack.follow('Edit')
      await arrives('/about')
      assert.strictEqual(stack.depth, 0, 'the redirect ends')

      // The promise of the transition that the stack aborts rejects, as the guide says.
      router.transitionTo('contacts.contact', '7').catch(() => {})
      await arrives('/contacts/7')
      let refuse = true
      let refused = 0
      router.on('routeWillChange', transition => {
        if (!refuse || transition.to?.name !== 'contacts.index') return
        refused++
        transition.abort()
      })
      await stack.back()
      // The first time is the transition that the stack aborts; the second is its new try.
      await waitUntil(() => refused === 2, { timeout: 5000 })
      await arrives('/contacts/7')
      assert.strictEqual(currentURL(), '/contacts/7', 'the abort stands')
      assert.strictEqual(stack.depth, 1)

      refuse = false
      await stack.back()
      await arrives('/contacts')
      assert.strictEqual(stack.depth, 0, 'and the next transition still runs in a view transition')
      await a11yAudit()
    })
  })

  test('@animated={{false}} leaves the transition alone', async function (assert) {
    const router = contacts(this.owner)
    this.owner.register(
      'template:application',
      <template>
        <NavigationStack @root="contacts" @animated={{false}}>{{outlet}}</NavigationStack>
      </template>,
    )
    await visit('/contacts')
    let aborted = 0
    router.on('routeWillChange', transition => {
      if (transition.isAborted) aborted++
    })
    await router.transitionTo('contacts.contact', '7')
    await settled()
    assert.strictEqual(currentURL(), '/contacts/7')
    assert.strictEqual(aborted, 0, 'the same transition ends')
    assert.strictEqual(new NavigationStackHarness().depth, 1)
    await a11yAudit()
  })
})
