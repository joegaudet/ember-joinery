// The Joinery CLI: shadcn's `add`, for Ember. The engine @ember-workbench/copy has the commands
// (add and list), the copy record joinery.json and the updates. This file names the tool.
//
//   npx ember-joinery add <component...> [options]
//   npx ember-joinery list
import { run as runTool } from '@ember-workbench/copy'

export { installCommand, unifiedDiff } from '@ember-workbench/copy'

/** The tool descriptor of the Joinery CLI. */
export const tool = {
  name: 'joinery',
  cli: 'ember-joinery',
  package: '@ember-joinery/ember',
  registryDir: new URL('../registry', import.meta.url),
  notes: {
    css:
      "Joinery's CSS styles the copies: install @ember-joinery/ember and import its CSS " +
      '(https://joegaudet.com/ember-joinery/guide/getting-started/installation.md).',
  },
}

/**
 * Runs the CLI. `io` has the folder, the terminal, the prompt and the installer, so the tests
 * can drive it (see @ember-workbench/copy). Resolves to the exit code.
 */
export const run = (argv, io = {}) => runTool(argv, io, tool)
