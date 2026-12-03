import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, fillIn, focus, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, tab } from '@ember-joinery/test-support'
import FocusScopeTrap from 'docs-app/examples/focus-scope-trap'

/** The example: a profile, an Edit button, and the trapped panel it opens. */
class ProfileEditorHarness extends Harness {
  static component = 'profile-editor'

  get summary() {
    return this.part('summary').textContent!.trim()
  }

  get editButton() {
    return this.part('edit')
  }

  get isOpen() {
    return this.queryPart('panel') !== null
  }

  field(name: 'name' | 'username' | 'cancel' | 'save') {
    return this.part(name)
  }

  async edit() {
    await click(this.editButton)
  }
}

module('Example | focus-scope-trap', function (hooks) {
  setupRenderingTest(hooks)

  test('focus moves in, Tab goes round inside, and focus returns on close', async function () {
    await render(<template><FocusScopeTrap /></template>)
    const editor = new ProfileEditorHarness()
    await editor.edit()
    await editor.read('isOpen').should.be.true()
    // focus moves to the first field
    await editor.isFocusedAt(editor.field('name')).should.be.true()

    await tab()
    await editor.isFocusedAt(editor.field('username')).should.be.true()
    await tab()
    await tab()
    await editor.isFocusedAt(editor.field('save')).should.be.true()
    await tab()
    // Tab from the last goes round to the first
    await editor.isFocusedAt(editor.field('name')).should.be.true()
    await tab({ shift: true })
    // and Shift+Tab back to the last
    await editor.isFocusedAt(editor.field('save')).should.be.true()

    await focus(editor.editButton)
    // focus can’t leave while it is open
    await editor.isFocusedAt(editor.field('save')).should.be.true()

    await click(editor.field('cancel'))
    await editor.read('isOpen').should.be.false()
    // focus returns to the button that opened it
    await editor.isFocusedAt('editButton').should.be.true()
    await a11yAudit()
  })

  test('saving closes it too, and returns focus', async function () {
    await render(<template><FocusScopeTrap /></template>)
    const editor = new ProfileEditorHarness()
    await editor.edit()
    await fillIn(editor.field('username'), 'countess')
    await click(editor.field('save'))
    await editor.read('summary').should.equal('Ada Lovelace (@countess)')
    await editor.isFocusedAt('editButton').should.be.true()
    await a11yAudit()
  })
})
