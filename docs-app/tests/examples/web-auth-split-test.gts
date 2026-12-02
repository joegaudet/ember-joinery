import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { AppShellHarness, ButtonHarness, InputHarness } from '@ember-joinery/test-support'
import WebAuthSplit from 'docs-app/examples/web-auth-split'
import { Example } from 'docs-app/components/example'

const text = (element: Element | null) => (element?.textContent ?? '').replace(/\s+/g, ' ').trim()
const shown = (element: Element) =>
  element.ownerDocument.defaultView!.getComputedStyle(element).display !== 'none'

/** The shell, as a page object: the brand panel and the sign-in form. */
class AuthSplit extends AppShellHarness {
  /** The brand panel: the shell's sidebar region, as an `<aside>`. */
  get brand(): HTMLElement {
    return this.sidebar
  }

  get email(): InputHarness {
    return new InputHarness({ within: this.main, index: 0 })
  }

  get password(): InputHarness {
    return new InputHarness({ within: this.main, index: 1 })
  }

  get submit(): ButtonHarness {
    return new ButtonHarness({ name: 'sign-in', within: this.main })
  }

  get status(): string {
    return text(this.main.querySelector('[role="status"]'))
  }
}

module('Example | web-auth-split', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a brand panel beside the sign-in form', async function (assert) {
    await render(<template><WebAuthSplit /></template>)
    const shell = new AuthSplit()
    assert.strictEqual(shell.brand.tagName, 'ASIDE')
    assert.dom(shell.brand).hasAttribute('aria-label', 'About Fernbank')
    assert.dom(shell.brand.querySelector('blockquote')).exists('a quote')
    assert.dom('nav').doesNotExist('it has no navigation')
    assert.dom(shell.main.querySelector('h1')).hasText('Sign in to Fernbank')
    const brand = shell.brand.getBoundingClientRect()
    const form = shell.main.getBoundingClientRect()
    assert.strictEqual(Math.round(brand.width), Math.round(form.width), 'two halves')
    assert.strictEqual(shell.email.label, 'Email')
    assert.strictEqual(shell.password.label, 'Password')
    assert.strictEqual(shell.password.type, 'password')
    assert.strictEqual(
      new ButtonHarness({ name: 'sso', within: shell.main }).text,
      'Continue with SSO',
    )
    assert.dom(shell.main.querySelector('[data-auth-sign-up]')).hasText('Sign up')

    await shell.email.fillIn('ada@fernbank.test')
    await shell.password.fillIn('correct horse')
    await shell.submit.click()
    assert.strictEqual(shell.status, 'Signing in as ada@fernbank.test…')
    await a11yAudit()
  })

  test('on a phone: the brand panel hides, and the form fills the screen', async function (assert) {
    await render(
      <template>
        <Example
          @name="web-auth-split"
          @title="web-auth-split"
          @block={{true}}
          @blockHeight={{800}}
        />
      </template>,
    )
    await click('[data-test-example-width="375"]')
    const frame = () => find('iframe[width="375"]') as HTMLIFrameElement | null
    await waitUntil(() => frame()?.contentDocument?.querySelector('[data-jn-app-shell-main] h1'))
    const shell = new AuthSplit({ within: frame()!.contentDocument!.body })
    assert.false(shown(shell.brand))
    assert.strictEqual(shell.main.getBoundingClientRect().width, 375)
    await shell.email.fillIn('ada@fernbank.test')
    await shell.password.fillIn('correct horse')
    await shell.submit.click()
    assert.strictEqual(shell.status, 'Signing in as ada@fernbank.test…')
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the brand panel is on the right of the form', async function (assert) {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebAuthSplit /></DirectionProvider>
      </template>,
    )
    const shell = new AuthSplit()
    assert.true(
      shell.brand.getBoundingClientRect().left >= shell.main.getBoundingClientRect().right - 1,
    )
    await a11yAudit()
  })

  test('glass: it has no bar, so it has no material', async function (assert) {
    await render(
      <template>
        <div data-jn-material="glass"><WebAuthSplit /></div>
      </template>,
    )
    const shell = new AuthSplit()
    assert.dom('.jn-material', shell.element).doesNotExist()
    assert.strictEqual(getComputedStyle(shell.brand, '::before').content, 'none')
    await a11yAudit()
  })
})
