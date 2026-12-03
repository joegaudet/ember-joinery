import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import {
  QuestionnaireHarness,
  ToasterHarness,
  setupToaster,
  the,
} from '@ember-joinery/test-support'
import QuestionnaireResume from 'docs-app/examples/questionnaire-resume'

module('Example | questionnaire-resume', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('saved answers come back, and a reset restores them', async function () {
    await render(
      <template>
        <QuestionnaireResume />
        <Toaster />
      </template>,
    )
    const q = new QuestionnaireHarness()
    // it resumes on the saved item
    await q.read('activeItem').should.equal('verification')
    await q.read('checked').should.eql(['tests', 'typecheck'])
    await q.read('checked', 'change').should.eql(['incremental'])
    await q.choose('manual')
    await q.next()
    await the(q.input()!.value).should.equal('Keep the existing public API stable.')
    await q.fillIn('Ship behind a flag.')

    await click(q.form.querySelector('button[type="reset"]')!)
    await new ToasterHarness().toast().read('title').should.equal('Saved answers restored')
    await q.read('activeItem').should.equal('verification')
    await q.read('checked').should.eql(['tests', 'typecheck'])
    await the(q.input('notes')!.value).should.equal('Keep the existing public API stable.')
    await a11yAudit()
  })
})
