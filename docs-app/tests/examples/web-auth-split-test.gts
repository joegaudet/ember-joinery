import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render, settled, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShellHarness,
  ButtonHarness,
  DocumentHarness,
  InputHarness,
  setupSystemRail,
  the,
} from '@ember-joinery/test-support'
import WebAuthSplit from 'docs-app/examples/web-auth-split'
import { Example } from 'docs-app/components/example'

const text = (element: Element | null) => (element?.textContent ?? '').replace(/\s+/g, ' ').trim()
/** The guide's example frame: its width switcher, and the page in its 375px frame. */
class GuideFrame extends DocumentHarness {
  get phone(): HTMLIFrameElement | null {
    return this.element.querySelector<HTMLIFrameElement>('iframe[width="375"]')
  }

  /** Shows the example at 375px, and gives the frame's body once `ready` renders in it. */
  async phoneBody(ready: string): Promise<HTMLElement> {
    await click(this.element.querySelector<HTMLElement>('[data-test-example-width="375"]')!)
    await waitUntil(() => this.phone?.contentDocument?.querySelector(ready))
    return this.phone!.contentDocument!.body
  }
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new GuideFrame().phoneBody('[data-jn-app-shell-main] h1')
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
    await shell.tagNameOf('brand').should.equal('aside')
    await shell.attributeOf('brand', 'aria-label').should.equal('About Fernbank')
    // a quote
    await shell.locate('quote').should.not.be.absent()
    // it has no navigation
    await shell.read('hasNavigation').should.be.false()
    await shell.textOf('heading').should.equal('Sign in to Fernbank')
    const brand = await shell.boxOf('brand')
    const form = await shell.boxOf('main')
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
    // hidden
    await shell.styleOf('brand', 'display').should.equal('none')
    await the((await shell.boxOf('main')).width).should.equal(375)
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
      (await shell.boxOf('brand')).left >= (await shell.boxOf('main')).right - 1,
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

module('Example | web-auth-split | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const rail = setupSystemRail(hooks)

  test('the page has no controls or actions for the rail, and the rail does no harm', async function (assert) {
    await render(<template><WebAuthSplit /></template>)
    const app = new AuthSplit()
    assert.true(app.hasShellToolbar)
    assert.deepEqual(app.shellToolbar.controls, [], 'no controls in the rail')
    assert.deepEqual(app.shellToolbar.items, [], 'no items in the rail')
    assert.dom(app.main).includesText('Sign in', 'the form stays in place')
    await a11yAudit()

    rail.set(false)
    await settled()
    assert.false(app.hasShellToolbar)
    assert.dom(app.main).includesText('Sign in')
  })
})
