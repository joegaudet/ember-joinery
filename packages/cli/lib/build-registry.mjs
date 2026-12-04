#!/usr/bin/env node
// Builds the registry that the CLI copies from: each component in the src/components folder of
// @ember-joinery/ember, the -private files that it imports, and manifest.json, which says what
// each component needs. The package's `build` and `prepack` run it, so the tarball carries the
// source of its own version. The registry is build output (gitignored).
//
//   node lib/build-registry.mjs   from packages/cli: reads ../ember, writes ./registry
//
// The engine @ember-workbench/copy writes the registry (format 2) and checks it: its README has
// the format. Paths are relative to src/, and a copy keeps that layout, so relative imports stay
// valid.
import { readFileSync } from 'node:fs'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'
import { buildRegistry as build } from '@ember-workbench/copy'

export { checkRegistry, imports } from '@ember-workbench/copy'

const pkg = resolve(dirname(fileURLToPath(import.meta.url)), '..')

/** The source of the copies: the components of @ember-joinery/ember. */
export const sources = [
  {
    name: 'ember',
    dir: join(pkg, '../ember'),
    items: [{ glob: 'components/*.gts', kind: 'component' }],
  },
]

/** The public exports of @ember-joinery/ember that are no component (barrel paths). */
export const notCopyable = ['messages.ts']

/** Writes the registry to `outDir`. `emberDir` is the package folder of @ember-joinery/ember. */
export function buildRegistry({ emberDir = sources[0].dir, outDir, version }) {
  return build({
    tool: 'joinery',
    version,
    outDir,
    sources: sources.map(source => ({ ...source, dir: emberDir })),
    notCopyable,
  })
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const { version } = JSON.parse(readFileSync(join(pkg, 'package.json'), 'utf8'))
  buildRegistry({ outDir: join(pkg, 'registry'), version })
}
