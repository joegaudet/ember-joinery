import { module, test } from 'qunit'
import { setupApplicationTest } from 'test-app/tests/helpers'
import { currentURL, find, visit } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  BreadcrumbHarness,
  CardHarness,
  DialogHarness,
  DropdownMenuHarness,
  SidebarHarness,
} from '@ember-joinery/test-support'
import { SHELLS, demo, shellGroups } from 'test-app/components/demo/shells'
import { ChartHarness } from '@ember-joinery/chart/test-support'
import { DataTableHarness } from '@ember-joinery/data-table/test-support'

/**
 * Upstream draws the avatar's initials `--muted-foreground` on `--muted`, under the 4.5:1 WCAG
 * AA asks of their text (the Avatar page's Accessibility notes say how an app can darken it).
 * So the audit runs every rule but colour contrast over the whole demo, then colour contrast
 * over all of it but the initials.
 */
const ALL_BUT_CONTRAST = { rules: { 'color-contrast': { enabled: false } } }
const BUT_THE_INITIALS = {
  include: [['#ember-testing-container']],
  exclude: [['[data-slot="avatar-fallback"]']],
  runOnly: ['color-contrast'],
}

/** The settings dialog the demo opens at /settings, as a page object. */
class SettingsDialog extends DialogHarness {
  static override named = 'settings'

  get sections(): SidebarHarness {
    return new SidebarHarness({ within: this.content! })
  }

  get breadcrumb(): BreadcrumbHarness {
    return new BreadcrumbHarness({ within: this.content! })
  }

  /** The panel beside the sections, which scrolls. */
  get panel(): HTMLElement {
    return this.content!.querySelector<HTMLElement>('.overflow-y-auto[tabindex="0"]')!
  }

  /** The section the dialog shows: its active link, and the breadcrumb's page. */
  get section(): string | undefined {
    return this.sections.menuButtons.find(button => button.isActive)?.label
  }
}

module('Application | the live demo', function (hooks) {
  setupApplicationTest(hooks)

  test('the dashboard: its sidebar, section cards, chart and table', async function (assert) {
    await visit('/')
    const sidebar = new SidebarHarness('demo')
    assert.strictEqual(sidebar.variant, 'inset')
    assert.strictEqual(sidebar.state, 'expanded')
    assert.deepEqual(sidebar.groupLabels, ['Documents'])
    assert.strictEqual(sidebar.menuButton('Settings').href, '/settings', 'Settings is a route')

    assert.deepEqual(
      CardHarness.findAll()
        .slice(0, 4)
        .map(card => card.description),
      ['Total Revenue', 'New Customers', 'Active Accounts', 'Growth Rate'],
    )
    assert.strictEqual(new ChartHarness().series.length, 2)
    const table = new DataTableHarness()
    assert.strictEqual(table.rowCount, 10)
    assert.strictEqual(table.column('header')[0], 'Cover page')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS)
  })

  test("Tailwind's utilities lay the demo out, and only the demo", async function (assert) {
    await visit('/')
    const sidebar = new SidebarHarness('demo')
    const header = sidebar.inset!.querySelector('header')!
    assert.strictEqual(getComputedStyle(header).display, 'flex', 'in the demo, `flex` lays out')
    assert.strictEqual(getComputedStyle(sidebar.container!).width, '288px', '--spacing is set')

    const outside = document.createElement('div')
    outside.className = 'flex'
    document.querySelector('#ember-testing')!.append(outside)
    try {
      assert.strictEqual(getComputedStyle(outside).display, 'block', 'outside it, nothing')
    } finally {
      outside.remove()
    }
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS)
  })

  test("the sidebar's Settings opens the settings dialog, a section at a time", async function (assert) {
    await visit('/')
    const settings = new SidebarHarness('demo').menuButton('Settings')
    await settings.click()
    assert.strictEqual(currentURL(), '/settings')
    const dialog = new SettingsDialog()
    assert.true(dialog.isOpen)
    assert.strictEqual(dialog.label, 'Settings')
    assert.dom(dialog.panel).isFocused('it opens with focus on its panel, as the block does')
    assert.strictEqual(dialog.section, 'Messages & media', "upstream's, until one is picked")
    assert.strictEqual(dialog.breadcrumb.current, 'Messages & media')

    await dialog.sections.menuButton('Appearance').click()
    assert.strictEqual(currentURL(), '/settings?section=Appearance')
    assert.strictEqual(dialog.section, 'Appearance')
    assert.strictEqual(dialog.breadcrumb.current, 'Appearance')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS)

    await dialog.pressEscape()
    assert.strictEqual(currentURL(), '/', 'closing it goes back to the dashboard')
    assert.false(dialog.exists)
    assert.true(settings.isFocused, 'and focus goes back to the link that opened it')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS)
  })

  test('a section has a URL of its own', async function (assert) {
    await visit('/settings?section=Advanced')
    const dialog = new SettingsDialog()
    assert.true(dialog.isOpen)
    assert.strictEqual(dialog.section, 'Advanced')
    assert.strictEqual(dialog.breadcrumb.current, 'Advanced')
    await dialog.breadcrumb.clickLink('Settings')
    assert.strictEqual(currentURL(), '/settings', "the breadcrumb's Settings")
    assert.strictEqual(dialog.section, 'Messages & media')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS)
  })
})

module('Application | the live demo | shells', function (hooks) {
  setupApplicationTest(hooks)
  hooks.afterEach(() => {
    demo.glass = false
  })

  const root = () => find('[data-jn-demo]')!
  const mains = () => root().querySelectorAll('main').length

  test('the switcher lists the dashboard, glass, and every shell by family', async function (assert) {
    await visit('/')
    const menu = new DropdownMenuHarness('shells')
    await menu.open()
    assert.deepEqual(
      menu.labels,
      shellGroups().map(group => group.family),
      'a group for each family that has shells',
    )
    assert.deepEqual(menu.items.slice(0, 2), ['Dashboard', 'Glass'])
    assert.strictEqual(menu.items.length, SHELLS.length + 2, 'and an item for each shell')
    assert.strictEqual(menu.item('Dashboard').getAttribute('aria-current'), 'page')
    const [first] = SHELLS
    assert.ok(
      menu.itemElements.some(item => item.getAttribute('href') === `/shells/${first}`),
      'each shell is a link to its route',
    )
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS)
  })

  test('a shell takes the place of the dashboard, and the switcher goes back', async function (assert) {
    const [first] = SHELLS
    await visit(`/shells/${first}`)
    assert.strictEqual(currentURL(), `/shells/${first}`)
    assert.false(new SidebarHarness('demo').exists, 'the dashboard is gone')
    assert.strictEqual(mains(), 1, "the screen has one main: the shell's")

    const menu = new DropdownMenuHarness('shells')
    await menu.open()
    assert.strictEqual(menu.item('Dashboard').getAttribute('aria-current'), null)
    await menu.select('Dashboard')
    assert.strictEqual(currentURL(), '/')
    assert.true(new SidebarHarness('demo').exists, 'the dashboard is back')
  })

  test('Glass asks for glass on the whole demo', async function (assert) {
    await visit('/shells/web-sidebar')
    assert.dom(root()).doesNotHaveAttribute('data-jn-material')
    const menu = new DropdownMenuHarness('shells')
    await menu.open()
    assert.false(menu.isChecked('Glass'))
    await menu.select('Glass')
    assert.dom(root()).hasAttribute('data-jn-material', 'glass')
    const bar = root().querySelector('.jn-material')!
    assert.true(
      getComputedStyle(bar, '::before').backdropFilter.includes('blur'),
      "a shell's bar is then glass",
    )
    await menu.open()
    assert.true(menu.isChecked('Glass'))
  })

  test('an address with no shell says so', async function (assert) {
    await visit('/shells/no-such-shell')
    assert.dom('[data-demo-shell-missing="no-such-shell"]').exists()
    assert.strictEqual(mains(), 1)
    await a11yAudit()
  })

  for (const name of SHELLS) {
    test(`/shells/${name} renders the guide's shell, laid out by Tailwind's utilities`, async function (assert) {
      await visit(`/shells/${name}`)
      assert.dom('[data-demo-shell-missing]').doesNotExist()
      assert.strictEqual(mains(), 1, 'one main')
      assert.ok(root().querySelector('h1'), 'and a heading')
      const main = root().querySelector('main')!
      assert.ok(main.getBoundingClientRect().height > 0, 'which is on the screen')
    })
  }
})
