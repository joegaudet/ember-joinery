import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BadgeHarness, the } from '@ember-joinery/test-support'
import BadgeColors from 'docs-app/examples/badge-colors'

module('Example | badge-colors', function (hooks) {
  setupRenderingTest(hooks)

  test('utility classes give each badge its own colours, over the default variant', async function () {
    await render(<template><BadgeColors /></template>)
    const badges = BadgeHarness.findAll()
    await the(badges.map(badge => badge.text)).should.eql(['Blue', 'Green', 'Sky', 'Purple', 'Red'])
    const backgrounds = new Set(
      badges.map(badge => getComputedStyle(badge.element).backgroundColor),
    )
    // five fills
    await the(backgrounds.size).should.equal(5)
    for (const badge of badges) {
      await badge.read('variant').should.equal('default')
      await badge.classesOf().should.include('jn-badge-variant-default')
    }
    const probe = document.createElement('span')
    probe.style.backgroundColor = 'var(--primary)'
    badges[0]!.element.after(probe)
    // none is the default variant's --primary: the classes win, as they do upstream
    await the(Boolean(backgrounds.has(getComputedStyle(probe).backgroundColor))).should.be.false()
    probe.remove()
    await a11yAudit()
  })
})
