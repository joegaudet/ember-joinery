import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AttachmentGroupHarness, AttachmentHarness, the } from '@ember-joinery/test-support'
import AttachmentDemo from 'docs-app/examples/attachment-demo'

module('Example | attachment-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a row of images, an upload in progress and a finished file', async function (assert) {
    await render(<template><AttachmentDemo /></template>)
    const group = new AttachmentGroupHarness()
    await group
      .read('titles')
      .should.eql(['workspace.png', 'desk-reference.jpg', 'office-reference.jpg'])
    await the(
      group.attachments.map(image => [image.orientation, image.mediaVariant, image.imageAlt]),
    ).should.eql([
      ['vertical', 'image', 'Workspace'],
      ['vertical', 'image', 'Desk'],
      ['vertical', 'image', 'Office'],
    ])
    const [, , , upload, file] = AttachmentHarness.findAll()
    await upload!.read('state').should.equal('uploading')
    // its title shimmers
    await upload!.read('isBusy').should.be.true()
    await upload!.read('description').should.equal('Uploading · 64%')
    assert.dom('[role="status"]', upload!.media).exists('a spinner, announced')
    await upload!.read('actionLabels').should.eql(['Cancel upload'])
    await file!.read('state').should.equal('done')
    await file!.read('title').should.equal('message-renderer.tsx')
    await file!.read('actionLabels').should.eql(['Remove message-renderer.tsx'])
    await a11yAudit()
  })
})
