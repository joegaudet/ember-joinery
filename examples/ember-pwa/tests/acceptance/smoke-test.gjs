import { module, test } from 'qunit'
import { click, currentURL, find, findAll, visit, waitUntil } from '@ember/test-helpers'
import { setupApplicationTest } from 'ember-qunit'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  AppShellHarness,
  ButtonHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  PullToRefreshHarness,
  SwitchHarness,
  TabBarHarness,
  TitleBarHarness,
} from '@ember-joinery/test-support'
import { applyAppearance, loadAppearance } from 'ember-pwa/appearance'

const STORAGE_KEY = 'ember-pwa:appearance'
const root = document.documentElement

module('Acceptance | the phone shell', function (hooks) {
  setupApplicationTest(hooks)

  // Each test starts with the default appearance: glass, with full transparency.
  const reset = () => {
    localStorage.removeItem(STORAGE_KEY)
    applyAppearance(loadAppearance())
  }
  hooks.beforeEach(reset)
  hooks.afterEach(reset)

  test('the tabs change the route', async function (assert) {
    await visit('/')
    const shell = new AppShellHarness('app')
    const tabs = new TabBarHarness('tabs')

    assert.true(shell.isFullscreen, 'the shell fills the window')
    assert.false(shell.has('header'), 'a browser tab has no title bar of its own')
    assert.deepEqual(tabs.labels, ['Inbox', 'Library', 'Settings'])
    assert.strictEqual(tabs.current, 'Inbox')
    assert.strictEqual(new NavigationBarHarness('inbox').title, 'Inbox')
    assert.true(new NavigationBarHarness('inbox').hasLargeTitle)

    await tabs.select('Library')
    assert.strictEqual(currentURL(), '/library')
    assert.strictEqual(tabs.current, 'Library')
    assert.strictEqual(new NavigationBarHarness('library').title, 'Library')

    await tabs.select('Settings')
    assert.strictEqual(currentURL(), '/settings')
    assert.strictEqual(tabs.current, 'Settings')
    assert.strictEqual(new NavigationBarHarness('settings').title, 'Settings')

    await a11yAudit()
  })

  test('the stack pushes and pops with the router', async function (assert) {
    await visit('/library')
    const stack = new NavigationStackHarness('library')
    const bar = new NavigationBarHarness('library')

    assert.strictEqual(stack.depth, 0)
    assert.false(stack.canGoBack)
    assert.strictEqual(stack.backButton, null, 'the first screen has no back button')
    assert.true(bar.hasLargeTitle)

    await click(find('a[href="/library/forest"]'))
    assert.strictEqual(currentURL(), '/library/forest')
    assert.strictEqual(stack.depth, 1)
    assert.strictEqual(stack.direction, 'push')
    assert.strictEqual(bar.title, 'Forest')
    assert.false(bar.hasLargeTitle)
    assert.strictEqual(new TabBarHarness('tabs').current, 'Library', 'the tab stays current')
    await a11yAudit()

    await stack.back()
    assert.strictEqual(currentURL(), '/library')
    assert.strictEqual(stack.depth, 0)
    assert.strictEqual(stack.direction, 'pop')
    assert.strictEqual(bar.title, 'Library')

    // A deep link starts on the detail screen, and the back button still has a place to go.
    await visit('/library/city')
    assert.strictEqual(stack.depth, 1)
    await stack.back()
    assert.strictEqual(currentURL(), '/library')
  })

  test('the Refresh button and the pull gesture refresh the list', async function (assert) {
    await visit('/')
    const feed = new PullToRefreshHarness('inbox')
    const messages = () => findAll('[data-test-message]').length
    const idle = () => waitUntil(() => !feed.isRefreshing, { timeout: 5000 })

    assert.strictEqual(
      feed.element.getAttribute('data-scroll'),
      'element',
      "the shell's content scrolls, not the list",
    )
    assert.strictEqual(messages(), 3)

    await new ButtonHarness('refresh').click()
    assert.true(feed.isRefreshing)
    assert.strictEqual(feed.announcement, 'Refreshing')
    await idle()
    assert.strictEqual(messages(), 4, 'the button refreshes')

    await feed.refresh()
    await idle()
    assert.strictEqual(messages(), 5, 'the pull refreshes')

    await a11yAudit()
  })

  test('the settings change the materials, and the browser keeps them', async function (assert) {
    await visit('/settings')
    const surface = find('.jn-tab-bar-surface')
    const before = () => getComputedStyle(surface, '::before').content
    const glass = new SwitchHarness('glass')
    const reduce = new SwitchHarness('reduce-transparency')

    assert.strictEqual(root.dataset.jnMaterial, 'glass', 'glass is on at the start')
    assert.true(glass.isChecked)
    assert.false(reduce.isChecked)
    assert.notStrictEqual(before(), 'none', 'the tab bar is glass')

    await reduce.toggle()
    assert.strictEqual(root.dataset.jnTransparency, 'reduced')
    assert.strictEqual(before(), 'none', 'the tab bar is opaque')
    assert.true(JSON.parse(localStorage.getItem(STORAGE_KEY)).reduceTransparency)
    assert.true(loadAppearance().reduceTransparency, 'the next start reads the setting')
    await a11yAudit()

    await reduce.toggle()
    assert.strictEqual(root.dataset.jnTransparency, undefined)
    assert.notStrictEqual(before(), 'none')

    await glass.toggle()
    assert.strictEqual(root.dataset.jnMaterial, undefined)
    assert.strictEqual(before(), 'none', 'the tab bar is opaque with glass off')
    assert.false(loadAppearance().glass)
  })

  test('an installed desktop app has a title bar beside the window controls', async function (assert) {
    // Chrome has the overlay only in an installed app, so the test gives the page one.
    Object.defineProperty(navigator, 'windowControlsOverlay', {
      configurable: true,
      value: Object.assign(new EventTarget(), { visible: true }),
    })
    try {
      await visit('/')
      assert.true(new AppShellHarness('app').has('header'))
      const bar = new TitleBarHarness('window')
      assert.strictEqual(bar.controls, 'overlay')
      assert.true(bar.isDraggable, 'the user moves the window with it')
      await a11yAudit()
    } finally {
      delete navigator.windowControlsOverlay
    }
  })
})

module('The files that make the app installable', function () {
  test('index.html has the viewport, the manifest link and the theme colours', async function (assert) {
    const html = await (await fetch('/index.html')).text()
    const page = new DOMParser().parseFromString(html, 'text/html')
    const content = selector => page.querySelector(selector)?.getAttribute('content')

    assert.true(content('meta[name="viewport"]').includes('viewport-fit=cover'))
    assert.strictEqual(
      page.querySelector('link[rel="manifest"]').getAttribute('href'),
      '/manifest.webmanifest',
    )
    assert.strictEqual(page.documentElement.getAttribute('data-jn-material'), 'glass')
    assert.strictEqual(page.querySelectorAll('meta[name="theme-color"][media]').length, 2)
    assert.strictEqual(content('meta[name="mobile-web-app-capable"]'), 'yes')
    assert.strictEqual(content('meta[name="apple-mobile-web-app-capable"]'), 'yes')
  })

  test('the manifest has the fields that a browser needs to install the app', async function (assert) {
    const manifest = await (await fetch('/manifest.webmanifest')).json()

    assert.ok(manifest.name)
    assert.ok(manifest.short_name)
    assert.strictEqual(manifest.display, 'standalone')
    assert.deepEqual(manifest.display_override, ['window-controls-overlay', 'standalone'])
    assert.strictEqual(manifest.start_url, '/')
    assert.strictEqual(manifest.scope, '/')
    assert.ok(manifest.theme_color)
    assert.ok(manifest.background_color)
    assert.deepEqual(
      manifest.icons.map(icon => [icon.sizes, icon.purpose]),
      [
        ['any', 'any'],
        ['any', 'maskable'],
      ],
    )
    for (const icon of manifest.icons) {
      const response = await fetch(icon.src)
      assert.true(response.ok, `${icon.src} is there`)
    }
  })

  test('the service worker is there, and it starts a new version only on a message', async function (assert) {
    const source = await (await fetch('/sw.js')).text()
    const calls = source.match(/skipWaiting\(\)/g) ?? []
    assert.strictEqual(calls.length, 1, 'one call to skipWaiting')
    assert.true(/addEventListener\('message'[^]*?skipWaiting\(\)/.test(source))
    assert.false(/addEventListener\('install'[^)]*skipWaiting/.test(source))
  })
})
