import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, ProgressHarness, the } from '@ember-joinery/test-support'
import ProgressLabel from 'docs-app/examples/progress-label'

module('Example | progress-label', function (hooks) {
  setupRenderingTest(hooks)

  test('a bar at 66%, named by the label above it', async function () {
    await render(<template><ProgressLabel /></template>)
    const field = new FieldHarness()
    const upload = field.find(ProgressHarness)

    await upload.read('value').should.equal(66)
    await upload.read('label').should.equal('Upload progress 66%')
    await field.read('label').should.equal('Upload progress 66%')
    const [title, percent] = field.labelElement!.querySelectorAll('span')
    // the percentage at the far end
    await the(Math.round(percent!.getBoundingClientRect().right)).should.equal(
      Math.round(field.labelElement!.getBoundingClientRect().right),
    )
    await the(
      title!.getBoundingClientRect().right < percent!.getBoundingClientRect().left,
    ).should.be.true()
    await a11yAudit()
  })
})
