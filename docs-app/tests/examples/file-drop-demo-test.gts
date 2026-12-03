import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FileDropHarness } from '@ember-joinery/test-support'
import FileDropDemo from 'docs-app/examples/file-drop-demo'

const cat = new File(['cat'], 'cat.png', { type: 'image/png' })
const dog = new File(['dog'], 'dog.jpg', { type: 'image/jpeg' })
const notes = new File(['notes'], 'notes.txt', { type: 'text/plain' })

module('Example | file-drop-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('drop or pick images, and see their names', async function () {
    await render(<template><FileDropDemo /></template>)
    const zone = new FileDropHarness()

    await zone.read('text').should.equal('Drag images here, or click to choose')
    await zone.read('accept').should.equal('image/*')
    await zone.read('isMultiple').should.be.true()
    await zone.element.textOf('parentElement').should.include('Nothing picked yet.')

    await zone.drag([cat])
    await zone.read('text').should.equal('Drop to upload')
    await zone.drop([cat, notes, dog])
    await zone.element.textOf('parentElement').should.include('Picked: cat.png, dog.jpg')

    await zone.pick([dog])
    await zone.element.textOf('parentElement').should.include('Picked: dog.jpg')
    await a11yAudit()
  })
})
