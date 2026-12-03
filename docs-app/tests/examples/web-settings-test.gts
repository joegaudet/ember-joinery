import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  InputHarness,
  PageHarness,
  SwitchHarness,
  child,
} from '@ember-joinery/test-support'
import WebSettings from 'docs-app/examples/web-settings'
import { Example } from 'docs-app/components/example'

const text = (element: Element | null) => (element?.textContent ?? '').replace(/\s+/g, ' ').trim()
const shown = (element: Element) =>
  element.ownerDocument.defaultView!.getComputedStyle(element).display !== 'none'

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  await click('[data-test-example-width="375"]')
  const body = () =>
    (find('iframe[width="375"]') as HTMLIFrameElement | null)?.contentDocument?.body
  await waitUntil(() => body()?.querySelector('[data-jn-app-shell-sidebar] a'))
  return body()!
}

/** The shell, as a page object: its sub-navigation and the page it shows. */
class Settings extends AppShellHarness {
  @child(PageHarness) declare page: PageHarness

  get links(): HTMLAnchorElement[] {
    return [...this.sidebar.querySelectorAll('a')]
  }

  get current(): string {
    return text(this.sidebar.querySelector('[aria-current="page"]'))
  }

  /** The titles of the annotated sections on the page. */
  get sections(): string[] {
    return [...this.page.body.querySelectorAll('section h2')].map(text)
  }

  async pick(label: string): Promise<void> {
    await click(this.links.find(link => text(link) === label)!)
  }

  /** Takes away the glass that the test's wrapper asks for. */
  removeGlass(): void {
    this.element.closest('[data-jn-material]')!.removeAttribute('data-jn-material')
  }
}

module('Example | web-settings', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a header, the sub-navigation and a settings page', async function (assert) {
    await render(<template><WebSettings /></template>)
    const shell = new Settings()
    assert.true(text(shell.header).includes('Back to app'))
    assert.strictEqual(shell.sidebar.tagName, 'NAV')
    assert.dom(shell.sidebar).hasAttribute('aria-label', 'Settings')
    assert.deepEqual(shell.links.map(text), [
      'Profile',
      'Account',
      'Notifications',
      'Billing',
      'Team',
    ])
    assert.strictEqual(shell.current, 'Profile')
    assert.strictEqual(shell.page.variant, 'settings')
    assert.strictEqual(shell.page.title, 'Profile')
    assert.deepEqual(shell.sections, ['Public profile', 'Contact'])
    const name = new InputHarness({ within: shell.page })
    assert.strictEqual(name.label, 'Name')
    assert.strictEqual(name.value, 'Ada Okafor')
    assert.false(shown(shell.page.nav), 'a wide window has no back button')

    await shell.pick('Notifications')
    assert.strictEqual(shell.current, 'Notifications')
    assert.strictEqual(shell.page.title, 'Notifications')
    assert.deepEqual(shell.sections, ['Email', 'Push', 'Digest'])
    const comments = new SwitchHarness({ within: shell.page })
    assert.strictEqual(comments.label, 'Comments')
    assert.true(comments.isChecked)
    await comments.toggle()
    assert.false(comments.isChecked)

    await shell.pick('Team')
    assert.deepEqual(shell.sections, ['Members', 'Invite'])
    await a11yAudit()
  })

  test('on a phone: the list of sections, then one page with a back button', async function (assert) {
    const page = await phoneFrame('web-settings')
    const shell = new Settings({ within: page })
    assert.true(shown(shell.sidebar), 'the list of sections is the first screen')
    assert.false(shown(shell.main))
    assert.strictEqual(shell.sidebar.getBoundingClientRect().width, 375, 'at the full width')
    assert.true(shell.links[0]!.getBoundingClientRect().height >= 44, 'a touch target')

    await shell.pick('Billing')
    assert.false(shown(shell.sidebar))
    assert.true(shown(shell.main))
    assert.strictEqual(shell.page.title, 'Billing')
    const back = new ButtonHarness({ name: 'back', within: shell.page })
    assert.true(shell.page.nav.contains(back.element), "the back button is in the page's nav")
    await back.click()
    assert.true(shown(shell.sidebar), 'back to the list')
    assert.false(shown(shell.main))
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the sub-navigation is on the right of the page', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebSettings /></DirectionProvider>
      </template>,
    )
    const shell = new Settings()
    assert.true(
      shell.sidebar.getBoundingClientRect().left >= shell.main.getBoundingClientRect().right - 1,
    )
    await a11yAudit()
  })

  test('glass: the header and the sub-navigation are materials', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><WebSettings /></div>
      </template>,
    )
    const shell = new Settings()
    for (const bar of [shell.header, shell.sidebar]) {
      assert.true(getComputedStyle(bar, '::before').backdropFilter.includes('blur'))
    }
    shell.removeGlass()
    assert.strictEqual(getComputedStyle(shell.header, '::before').content, 'none', 'opaque')
    await a11yAudit()
  })
})
