// THE TOOL TAG EVERY OUTPUT FILE NAME CARRIES.
//
// MEASURED on the moonbit_causalnex QA round (2026-12-18): the output stem
// named only the analysed module and its version (e.g. `causalnex_0.1.1.md`),
// so a result file could not say which QA tool and version produced it, and
// two versions of the tool run over the same tree wrote the same names.
//
// Since 0.1.52 every output stem ends with `lunaflow-<version>`:
//
//   <module>_<version>_lunaflow-<tool version>.md
//   <module>_<version>_lunaflow-<tool version>_summary.json
//   <module>_<version>_lunaflow-<tool version>_findings.jsonl
//   ...
//
// The VERSION is read from `moon.mod` here -- not carried in this file -- so a
// release that bumps the manifest moves the tag with it.  The binary's own
// constant (`tool_version` in `src/command/command.mbt`) is pinned to the same
// value by `scripts/qa/root_package.mjs`, which checks the file name the
// built binary actually writes.
//
// Dependency-free, like the rest of the harness.

import { readFileSync } from 'node:fs';
import { join, resolve } from 'node:path';

const ROOT = resolve(new URL('../../', import.meta.url).pathname.replace(/^\/([A-Za-z]:)/, '$1'));

/// The manifest version of this module.
export function toolVersion(root = ROOT) {
  const manifest = readFileSync(join(root, 'moon.mod'), 'utf8');
  const m = /^version\s*=\s*"([^"]+)"/m.exec(manifest);
  if (!m) throw new Error(`${join(root, 'moon.mod')} declares no version`);
  return m[1];
}

/// The tag an output file stem ends with: `lunaflow-<version>`.
export function toolTag(root = ROOT) {
  return `lunaflow-${toolVersion(root)}`;
}

/// A target stem stamped with the tool tag: `<stem>_lunaflow-<version>`.
export function stamped(stem, root = ROOT) {
  return `${stem}_${toolTag(root)}`;
}
