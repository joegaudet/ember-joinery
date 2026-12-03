import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SelectHarness } from '@ember-joinery/test-support'
import SelectHeadless from 'docs-app/examples/select-headless'

module('Example | select-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('the headless select, below its trigger, named by its label', async function (assert) {
    await render(<template><SelectHeadless /></template>)
    const select = new SelectHarness()
    await select.read('label').should.equal('Fruit')
    await select.read('valueText').should.equal('Banana')
    await select.open()
    await select.read('position').should.equal('popper')
    await select.read('side').should.equal('bottom')
    await select.read('isOptionSelected', 'banana').should.be.true()
    await select.read('isOptionDisabled', 'cherry').should.be.true()
    assert.dom('[data-test-jn-part="option-indicator"]', select.option('banana')).hasText('✓')
    await select.pressKey('ArrowUp')
    await select.pressKey('Enter')
    await select.read('valueText').should.equal('Apple')
    await a11yAudit()
  })
})
