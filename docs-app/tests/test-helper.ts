import '@harnessed-ts/should/register'
import Application from 'docs-app/app'
import config from 'docs-app/config/environment'
import * as QUnit from 'qunit'
import { setApplication } from '@ember/test-helpers'
import { setup } from 'qunit-dom'
import { start as qunitStart, setupEmberOnerrorValidation } from 'ember-qunit'

// QUnit fails a test that ran no QUnit assertion. A test that asserts only with `should` runs
// none, so this counts one pass for it. A failed `should` throws, and so fails the test.
QUnit.hooks.afterEach(function (assert) {
  if (QUnit.config.current.assertions.length === 0) assert.ok(true, 'its should assertions passed')
})

export function start() {
  setApplication(Application.create(config.APP))
  setup(QUnit.assert)
  setupEmberOnerrorValidation()
  qunitStart()
}
