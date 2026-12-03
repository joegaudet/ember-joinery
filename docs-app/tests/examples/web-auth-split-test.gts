import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, find, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { AppShellHarness, ButtonHarness, InputHarness, the } from '@ember-joinery/test-support'
import WebAuthSplit from 'docs-app/examples/web-auth-split'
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
  await waitUntil(() => body()?.querySelector('[data-jn-app-shell-main] h1'))
  return body()!
}

/** The shell, as a page object: the brand panel and the sign-in form. */
class AuthSplit extends AppShellHarness {
  /** The brand panel: the shell's sidebar region, as an `<aside>`. */
  get brand(): HTMLElement {
    return this.sidebar
  }

  /** The quote in the brand panel. */
  get quote(): HTMLElement | null {
    return this.brand.querySelector('blockquote')
  }

  /** The title of the form: the shell's one `<h1>`. */
  get heading(): HTMLElement | null {
    return this.main.querySelector('h1')
  }

  /** Whether the shell has a `<nav>`. */
  get hasNavigation(): boolean {
    return this.element.querySelector('nav') !== null
  }

  /** The link to the sign-up page. */
  get signUp(): HTMLElement | null {
    return this.main.querySelector('[data-auth-sign-up]')
  }

  /** The elements in the shell that are materials. */
  get materials(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('.jn-material')]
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

  get sso(): ButtonHarness {
    return new ButtonHarness({ name: 'sso', within: this.main })
  }

  get status(): string {
    return text(this.main.querySelector('[role="status"]'))
  }
}

module('Example | web-auth-split', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a brand panel beside the sign-in form', async function () {
    await render(<template><WebAuthSplit /></template>)
    const shell = new AuthSplit()
    await the(shell.brand.tagName).should.equal('ASIDE')
    await shell.attributeOf('brand', 'aria-label').should.equal('About Fernbank')
    // a quote
    await shell.locate('quote').should.not.be.absent()
    // it has no navigation
    await shell.read('hasNavigation').should.be.false()
    await shell.textOf('heading').should.equal('Sign in to Fernbank')
    const brand = shell.brand.getBoundingClientRect()
    const form = shell.main.getBoundingClientRect()
    // two halves
    await the(Math.round(brand.width)).should.equal(Math.round(form.width))
    await shell.email.read('label').should.equal('Email')
    await shell.password.read('label').should.equal('Password')
    await shell.password.read('type').should.equal('password')
    await shell.sso.read('text').should.equal('Continue with SSO')
    await shell.textOf('signUp').should.equal('Sign up')

    await shell.email.fillIn('ada@fernbank.test')
    await shell.password.fillIn('correct horse')
    await shell.submit.click()
    await shell.read('status').should.equal('Signing in as ada@fernbank.test…')
    await a11yAudit()
  })

  test('on a phone: the brand panel hides, and the form fills the screen', async function () {
    const page = await phoneFrame('web-auth-split')
    const shell = new AuthSplit({ within: page })
    await the(shown(shell.brand)).should.be.false()
    await the(shell.main.getBoundingClientRect().width).should.equal(375)
    await shell.email.fillIn('ada@fernbank.test')
    await shell.password.fillIn('correct horse')
    await shell.submit.click()
    await shell.read('status').should.equal('Signing in as ada@fernbank.test…')
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the brand panel is on the right of the form', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebAuthSplit /></DirectionProvider>
      </template>,
    )
    const shell = new AuthSplit()
    await the(
      shell.brand.getBoundingClientRect().left >= shell.main.getBoundingClientRect().right - 1,
    ).should.be.true()
    await a11yAudit()
  })

  test('glass: it has no bar, so it has no material', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebAuthSplit /></div>
      </template>,
    )
    const shell = new AuthSplit()
    await shell.read('materials').should.have.length(0)
    await shell.styleOf('brand', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})
