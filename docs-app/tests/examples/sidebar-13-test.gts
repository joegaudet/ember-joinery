import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BreadcrumbHarness, DialogHarness, SidebarHarness, the } from '@ember-joinery/test-support'
import Sidebar13 from 'docs-app/examples/sidebar-13'

/** The settings dialog, as a page object: its sidebar of sections and its breadcrumb. */
class SettingsDialog extends DialogHarness {
  get sidebar(): SidebarHarness {
    return new SidebarHarness({ within: this.content! })
  }

  get breadcrumb(): BreadcrumbHarness {
    return new BreadcrumbHarness({ within: this.content! })
  }

  /** The panel beside the sidebar, which scrolls. */
  get panel(): HTMLElement {
    return this.content!.querySelector<HTMLElement>('main > .overflow-y-auto')!
  }
}

const SECTIONS = [
  'Notifications',
  'Navigation',
  'Home',
  'Appearance',
  'Messages & media',
  'Language & region',
  'Accessibility',
  'Mark as read',
  'Audio & video',
  'Connected accounts',
  'Privacy & visibility',
  'Advanced',
]

module('Example | sidebar-13', function (hooks) {
  setupRenderingTest(hooks)

  test('a settings dialog that starts open, with a sidebar of sections and a breadcrumb', async function () {
    await render(<template><Sidebar13 /></template>)
    const dialog = new SettingsDialog()
    // it opens at once
    await dialog.read('isOpen').should.be.true()
    await dialog.read('isModal').should.be.true()
    // its visually hidden title names it
    await dialog.read('label').should.equal('Settings')
    await dialog.read('descriptionText').should.equal('Customize your settings here.')

    const sidebar = dialog.sidebar
    await sidebar.read('collapsible').should.equal('none')
    await sidebar.read('menuButtonLabels').should.eql(SECTIONS)
    // the section shown is the active one
    await the(
      sidebar.menuButtons.filter(button => button.isActive).map(button => button.label),
    ).should.eql(['Messages & media'])
    // each section is a link
    await sidebar.menuButton('Home').read('href').should.equal('#')

    await dialog.breadcrumb.read('links').should.eql(['Settings'])
    await dialog.breadcrumb.read('current').should.equal('Messages & media')

    const main = dialog.content!.querySelector('main')!
    // h-[480px]
    await the(main.offsetHeight).should.equal(480)
    // ten placeholders
    await the(dialog.panel.children).should.have.length(10)
    // they scroll inside the panel, not the dialog
    await the(dialog.panel.scrollHeight > dialog.panel.clientHeight).should.be.true()
    await a11yAudit()
  })

  test('it opens with focus on its panel, the first thing in it that takes focus but a link', async function () {
    await render(<template><Sidebar13 /></template>)
    const dialog = new SettingsDialog()
    await dialog.read('hasFocus').should.be.true()
    // the panel, which scrolls, so the keyboard can scroll it
    await dialog.isFocusedAt('panel').should.be.true()
    await the(dialog.panel.getAttribute('tabindex')).should.equal('0')
    await a11yAudit()
  })

  test('closed, the dialog opens again from its button', async function () {
    await render(<template><Sidebar13 /></template>)
    const dialog = new SettingsDialog()
    await dialog.pressEscape()
    await dialog.read('isOpen').should.be.false()
    await the(dialog.trigger.textContent?.trim()).should.equal('Open Dialog')
    await a11yAudit()

    await dialog.open()
    await dialog.read('isOpen').should.be.true()
    // opened again, focus goes to the panel
    await dialog.isFocusedAt('panel').should.be.true()
    await a11yAudit()

    await dialog.close()
    await dialog.read('isOpen').should.be.false()
    // focus goes back to the button
    await dialog.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })

  test('at md and up, the dialog is 700px wide at most and the sidebar shows', async function () {
    await render(<template><Sidebar13 /></template>)
    const dialog = new SettingsDialog()
    const content = dialog.content!
    // The test runs at 1440px: lg's max-w-[800px] applies over md's 700px.
    // lg:max-w-[800px]
    await the(content.offsetWidth <= 800).should.be.true()
    // md:max-h-[500px]
    await the(content.offsetHeight <= 500).should.be.true()
    // p-0
    await the(getComputedStyle(content).paddingTop).should.equal('0px')
    // md:flex
    await dialog.sidebar.styleOf('panel', 'display').should.not.equal('none')
    await a11yAudit()
  })
})
