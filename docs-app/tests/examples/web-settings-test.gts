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
  the,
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

  test('the desktop layout: a header, the sub-navigation and a settings page', async function () {
    await render(<template><WebSettings /></template>)
    const shell = new Settings()
    await the(text(shell.header).includes('Back to app')).should.be.true()
    await the(shell.sidebar.tagName).should.equal('NAV')
    await shell.attributeOf('sidebar', 'aria-label').should.equal('Settings')
    await the(shell.links.map(text)).should.eql([
      'Profile',
      'Account',
      'Notifications',
      'Billing',
      'Team',
    ])
    await shell.read('current').should.equal('Profile')
    await shell.page.read('variant').should.equal('settings')
    await shell.page.read('title').should.equal('Profile')
    await shell.read('sections').should.eql(['Public profile', 'Contact'])
    const name = new InputHarness({ within: shell.page })
    await name.read('label').should.equal('Name')
    await name.read('value').should.equal('Ada Okafor')
    // a wide window has no back button
    await the(shown(shell.page.nav)).should.be.false()

    await shell.pick('Notifications')
    await shell.read('current').should.equal('Notifications')
    await shell.page.read('title').should.equal('Notifications')
    await shell.read('sections').should.eql(['Email', 'Push', 'Digest'])
    const comments = new SwitchHarness({ within: shell.page })
    await comments.read('label').should.equal('Comments')
    await comments.read('isChecked').should.be.true()
    await comments.toggle()
    await comments.read('isChecked').should.be.false()

    await shell.pick('Team')
    await shell.read('sections').should.eql(['Members', 'Invite'])
    await a11yAudit()
  })

  test('on a phone: the list of sections, then one page with a back button', async function () {
    const page = await phoneFrame('web-settings')
    const shell = new Settings({ within: page })
    // the list of sections is the first screen
    await the(shown(shell.sidebar)).should.be.true()
    await the(shown(shell.main)).should.be.false()
    // at the full width
    await the(shell.sidebar.getBoundingClientRect().width).should.equal(375)
    // a touch target
    await the(shell.links[0]!.getBoundingClientRect().height >= 44).should.be.true()

    await shell.pick('Billing')
    await the(shown(shell.sidebar)).should.be.false()
    await the(shown(shell.main)).should.be.true()
    await shell.page.read('title').should.equal('Billing')
    const back = new ButtonHarness({ name: 'back', within: shell.page })
    // the back button is in the page's nav
    await the(shell.page.nav.contains(back.element)).should.be.true()
    await back.click()
    // back to the list
    await the(shown(shell.sidebar)).should.be.true()
    await the(shown(shell.main)).should.be.false()
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the sub-navigation is on the right of the page', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebSettings /></DirectionProvider>
      </template>,
    )
    const shell = new Settings()
    await the(
      shell.sidebar.getBoundingClientRect().left >= shell.main.getBoundingClientRect().right - 1,
    ).should.be.true()
    await a11yAudit()
  })

  test('glass: the header and the sub-navigation are materials', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebSettings /></div>
      </template>,
    )
    const shell = new Settings()
    for (const bar of [shell.header, shell.sidebar]) {
      await the(getComputedStyle(bar, '::before').backdropFilter.includes('blur')).should.be.true()
    }
    shell.removeGlass()
    // opaque
    await shell.styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})
