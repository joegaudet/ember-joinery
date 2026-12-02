import {
  setupApplicationTest as upstreamSetupApplicationTest,
  setupRenderingTest as upstreamSetupRenderingTest,
  setupTest as upstreamSetupTest,
  type SetupTestOptions,
} from 'ember-qunit'

// This file exists to provide wrappers around ember-qunit's
// test setup functions. This way, you can easily extend the setup that is
// needed per test type.

function setupApplicationTest(hooks: NestedHooks, options?: SetupTestOptions) {
  upstreamSetupApplicationTest(hooks, options)

  // Additional setup for application tests can be done here.
  //
  // For example, if you need an authenticated session for each
  // application test, you could do:
  //
  // hooks.beforeEach(async function () {
  //   await authenticateSession(); // ember-simple-auth
  // });
  //
  // This is also a good place to call test setup functions coming
  // from other addons:
  //
  // setupIntl(hooks, 'en-us'); // ember-intl
  // setupMirage(hooks); // ember-cli-mirage
}

function setupRenderingTest(hooks: NestedHooks, options?: SetupTestOptions) {
  upstreamSetupRenderingTest(hooks, options)

  // Additional setup for rendering tests can be done here.
}

function setupTest(hooks: NestedHooks, options?: SetupTestOptions) {
  upstreamSetupTest(hooks, options)

  // Additional setup for unit tests can be done here.
}

/**
 * A computed alignment value (`align-items`, `justify-content`, `align-self`, `justify-self`),
 * with the name that all Chrome versions agree on. For `flex-start` and `flex-end` in the CSS,
 * Chrome 158 reports `flow-start` and `flow-end`. Older versions report `flex-start` and
 * `flex-end`. All other values stay as they are.
 */
function flexAlignment(value: string): string {
  return value.replace(/\bflow-(start|end)\b/, 'flex-$1')
}

export { flexAlignment, setupApplicationTest, setupRenderingTest, setupTest }
