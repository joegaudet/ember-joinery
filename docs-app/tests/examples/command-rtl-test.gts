import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CommandHarness, the } from '@ember-joinery/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import CommandRtl from 'docs-app/examples/command-rtl'

module('Example | command-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, in Arabic', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><CommandRtl /></DirectionProvider>
      </template>,
    )
    const command = new CommandHarness()
    await command.styleOf('element', 'direction').should.equal('rtl')
    await command.read('headings').should.eql(['اقتراحات', 'الإعدادات'])
    const icon = command.input.parentElement!.querySelector('svg')!.getBoundingClientRect()
    // the icon is on the right
    await the(icon.left > command.input.getBoundingClientRect().left).should.be.true()
    const profile = command.items[3]!
    const shortcut = profile.querySelector('[data-slot="command-shortcut"]')!
    // the shortcut ends the item, on the left
    await the(
      shortcut.getBoundingClientRect().left <
        profile.querySelector('span')!.getBoundingClientRect().left,
    ).should.be.true()
    await command.press('ArrowDown')
    await command.read('selected').should.equal('البحث عن الرموز التعبيرية')
    await command.search('الإعدادات')
    await command.read('itemValues').should.eql(['الإعدادات ⌘S'])
    await a11yAudit()
  })
})
