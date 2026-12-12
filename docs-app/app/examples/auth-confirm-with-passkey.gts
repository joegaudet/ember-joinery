import Component from '@glimmer/component'
import type Owner from '@ember/owner'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { AuthError, type MemoryAdapter } from '@ember-joinery/auth'
import { Alert, Button } from '@ember-joinery/ember'
import { DEMO_USER, useDemoAdapter } from './auth/demo.ts'

// Ask for a passkey (Face ID, Touch ID, Windows Hello) before a delete. The host keeps the
// time of the answer in the session, and the delete endpoint checks it. The demo deletes
// nothing.
export default class AuthConfirmWithPasskeyExample extends Component {
  @tracked outcome: 'deleted' | 'cancelled' | 'refused' | undefined
  @tracked busy = false
  adapter: MemoryAdapter

  constructor(owner: Owner, args: object) {
    super(owner, args)
    this.adapter = useDemoAdapter(this, 'cookie')
    this.adapter.signInAs(DEMO_USER)
  }

  delete = async () => {
    this.busy = true
    this.outcome = undefined
    try {
      await this.adapter.confirmWithPasskey()
      // Then call the endpoint, for example:
      // await authFetch(adapter)('/studio/api/drafts/42', { method: 'DELETE' })
      this.outcome = 'deleted'
    } catch (e) {
      if (!(e instanceof AuthError)) throw e
      this.outcome = e.code === 'cancelled' ? 'cancelled' : 'refused'
    } finally {
      this.busy = false
    }
  }

  <template>
    <div class="flex w-full max-w-sm flex-col gap-4">
      <Button
        @variant="destructive"
        @name="delete"
        disabled={{this.busy}}
        {{on "click" this.delete}}
      >Delete draft</Button>
      {{#if this.outcome}}
        <Alert
          @name="outcome"
          @variant={{if (eq this.outcome "deleted") "default" "destructive"}}
          role="status"
          as |a|
        >
          {{#if (eq this.outcome "deleted")}}
            <a.Title>Draft deleted</a.Title>
            <a.Description>You confirmed with your passkey.</a.Description>
          {{else if (eq this.outcome "cancelled")}}
            <a.Title>Draft kept</a.Title>
            <a.Description>You closed the prompt.</a.Description>
          {{else}}
            <a.Title>Draft kept</a.Title>
            <a.Description>The site did not accept that passkey.</a.Description>
          {{/if}}
        </Alert>
      {{/if}}
    </div>
  </template>
}

const eq = (a: unknown, b: unknown) => a === b
