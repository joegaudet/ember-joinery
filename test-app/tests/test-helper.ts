import '@harnessed-ts/should/register'
import Application from 'test-app/app'
import config from 'test-app/config/environment'
import * as QUnit from 'qunit'
import { setApplication } from '@ember/test-helpers'
import { setup } from 'qunit-dom'
import { install } from '@harnessed-ts/qunit'
import { start as qunitStart, setupEmberOnerrorValidation } from 'ember-qunit'

export function start() {
  setApplication(Application.create(config.APP))
  setup(QUnit.assert)
  // Each passed `should` check counts as an assertion, so a test of only those passes.
  install(QUnit)
  setupEmberOnerrorValidation()
  qunitStart()
}
