import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TraceHarness, type TraceLineHarness } from '@ember-joinery/test-support'
import TraceStatus from 'docs-app/examples/trace-status'

/** The trace, with the spinner of each line. */
class StatusTrace extends TraceHarness {
  spinnerOf(line: TraceLineHarness): SVGSVGElement {
    return line.icons[0]!.querySelector('svg')!
  }
}

module('Example | trace-status', function (hooks) {
  setupRenderingTest(hooks)

  test('done, error, running and pending lines, the status said in each title', async function () {
    await render(<template><TraceStatus /></template>)
    const trace = new StatusTrace()
    const [done, error, running, pending] = trace.lines
    await done!.read('status').should.be.null()
    await done!.read('title').should.equal('Ran pnpm install')
    await error!.read('isError').should.be.true()
    await error!.read('title').should.equal('Failed to run pnpm lint')
    await running!.read('isRunning').should.be.true()
    await running!.read('title').should.equal('Running pnpm build')
    // the running title shimmers
    await running!.styleOf('titleElement', 'background-image').should.not.equal('none')
    // its spinner turns (animate-spin)
    await trace.styleOf(trace.spinnerOf(running!), 'animation-name').should.equal('spin')
    await pending!.read('isPending').should.be.true()
    await pending!.styleOf('element', 'opacity').should.equal('0.6')
    await a11yAudit()
  })
})
