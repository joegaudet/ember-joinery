import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, EmptyHarness, IconHarness, the } from '@ember-joinery/test-support'
import EmptyDemo from 'docs-app/examples/empty-demo'

module('Example | empty-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('an empty state with an icon, two actions and a link', async function (assert) {
    await render(<template><EmptyDemo /></template>)
    const empty = new EmptyHarness()
    await empty.read('title').should.equal('No Projects Yet')
    await empty
      .read('description')
      .should.equal(
        "You haven't created any projects yet. Get started by creating your first project.",
      )
    await empty.read('mediaVariant').should.equal('icon')
    await empty.find(IconHarness).read('isDecorative').should.be.true()

    const [create, imported, learn] = empty.findAll(ButtonHarness)
    await create!.read('label').should.equal('Create Project')
    await imported!.read('label').should.equal('Import Project')
    await imported!.read('variant').should.equal('outline')
    // flex-row: the actions side by side
    await the(
      create!.element.getBoundingClientRect().left < imported!.element.getBoundingClientRect().left,
    ).should.be.true()
    assert.dom(learn!.element).hasTagName('a').hasAttribute('href', '#')
    await learn!.read('label').should.equal('Learn More')
    await learn!.read('variant').should.equal('link')
    await learn!.read('size').should.equal('sm')
    await a11yAudit()
  })
})
