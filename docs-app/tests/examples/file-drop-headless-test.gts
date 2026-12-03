import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FileDropHarness, tab } from '@ember-joinery/test-support'
import FileDropHeadless from 'docs-app/examples/file-drop-headless'

const cat = new File(['cat'], 'cat.png', { type: 'image/png' })

module('Example | file-drop-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('a dashed zone of its own, reached by Tab, that takes images', async function () {
    await render(<template><FileDropHeadless /></template>)
    const zone = new FileDropHarness()

    await zone.read('text').should.equal('Drop images here, or click to choose')
    await tab()
    // Tab reaches its hidden input
    await zone.read('isFocused').should.be.true()
    await zone.drag([cat])
    await zone.read('isDragging').should.be.true()
    await zone.styleOf('element', 'border-top-style').should.equal('solid')
    await zone.drop([cat])
    await zone.element.textOf('parentElement').should.include('Picked: cat.png')
    await a11yAudit()
  })
})
