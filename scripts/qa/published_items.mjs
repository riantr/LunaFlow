#!/usr/bin/env node
// THE ITEMS, CHECKED IN THE PUBLISHED ARTEFACT.
//
// Every other check in this repository measures the LOCAL build. The registry
// serves a different artefact -- the wasm one, built by CI -- and that is the
// one a consumer actually runs. So this runs the PUBLISHED module over a
// corpus and checks the three items in ITS report:
//
//   1. the findings table is bounded, the count table above it is the whole
//      set, and the sidecar keeps every finding the bound left out;
//   2. D1: the allocation-size rule fires (it was dead code once, and it
//      fired on no input);
//   3. D2: the same finding in two files is two findings (the key had no file
//      in it, and the second was dropped);
//   4. the counterexample section (§5.12) is there, its table and its
//      sidecar agree, and they are the SAME counterexamples the local build
//      computes -- the feature is what the release notes say it is.
//
// And it compares the published report with the LOCAL build's report on the
// same corpus: if the published artefact behaves differently, the release
// does not carry the repair.
//
// `moonx` materialises the module's source into the CURRENT directory's
// .repos/, so this runs from a scratch directory of its own -- never from the
// repository root, whose .repos/ holds the peer corpus.
//
// THE VERSION IS THE REGISTRY'S, AND THE REGISTRY-ONLY MODE IS THE GATE'S.
//
// The version defaults to what the registry currently serves, NOT to this
// tree's own version: the gate runs this check on every commit, and a version
// this tree has not published yet is not what a consumer gets.
//
// `--registry-only` skips the two comparisons with the LOCAL build.  Those
// hold only when the tree IS the published version: on any other commit the
// published artefact is an OLDER analyser and the comparison would report a
// difference that is not a defect but a version.  The mode is chosen on the
// COMMAND LINE and not by the tree's state, so the number of checks a run
// makes is the same on every commit -- a cell that changes shape with the
// tree cannot be compared with a run.
//
// Usage: node scripts/qa/published_items.mjs [version] [scratch-dir] [--registry-only]
//
// Dependency-free, like the rest of the harness.

import { spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
// The count table's HEADER is the SHARED one (`report_matrix.mjs`): a second
// copy of a string the tool owns is a second thing to forget to update.
import { cellsOf, countShapeOf, parseTables } from './report_matrix.mjs';
// The registry's current version: one implementation, shared with the other
// check that asks the same question.
import { latestVersion } from './registry.mjs';

const root = resolve(process.cwd());

// The arguments: two POSITIONAL ones (the version, the scratch directory)
// and the flags.  A flag that takes a value takes it with it, so the value
// can never be mistaken for a positional argument.
const argv = process.argv.slice(2);
const option = (name, fallback) => {
  const i = argv.indexOf(name);
  return i >= 0 && argv[i + 1] !== undefined ? argv[i + 1] : fallback;
};
const positional = [];
for (let i = 0; i < argv.length; i += 1) {
  const a = argv[i];
  if (a === '--local-artefacts') {
    i += 1;
    continue;
  }
  if (a.startsWith('--')) continue;
  positional.push(a);
}
const REGISTRY_ONLY = argv.includes('--registry-only');
const SCRATCH = resolve(positional[1] ?? join(root, '_build', 'published_items'));
const CORPUS = join(root, 'fixtures', 'vuln_demo');
const CAP = '3';

let VERSION = positional[0] ?? null;
if (!VERSION) {
  try {
    VERSION = await latestVersion('riantr/LunaFlow');
  } catch (e) {
    console.error(`UNKNOWN  the registry could not be reached: ${e && e.message ? e.message : e}`);
    process.exit(2);
  }
}

let checks = 0;
let failures = 0;
const check = (name, ok, detail = '') => {
  checks += 1;
  if (!ok) failures += 1;
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${detail ? ' — ' + detail : ''}`);
};
// A note is not a check: it says what the run did NOT measure, and why.
const note = (s) => console.log(`note  ${s}`);

///|
/// Run the published module's CLI over a directory.
function published(dir, out) {
  rmSync(out, { recursive: true, force: true });
  mkdirSync(out, { recursive: true });
  const r = spawnSync(
    'moonx',
    [
      `riantr/LunaFlow@${VERSION}`,
      'analyze',
      '--dir',
      dir,
      '--out',
      out,
      '--funnel',
      '--counterexamples',
      '--max-findings',
      CAP,
    ],
    { cwd: SCRATCH, encoding: 'utf8', timeout: 1800000, maxBuffer: 64 * 1024 * 1024, shell: true },
  );
  if (r.status !== 0) {
    console.error(((r.stderr ?? '') + (r.stdout ?? '')).slice(-2000));
    return null;
  }
  const mdFile = readdirSync(out).find((f) => f.endsWith('.md') && !f.includes('summary'));
  const sideFile = readdirSync(out).find((f) => f.endsWith('_findings.jsonl'));
  const lines = readFileSync(join(out, mdFile), 'utf8').split('\n');
  const findings = readFileSync(join(out, sideFile), 'utf8')
    .split('\n')
    .filter((l) => l.trim().length > 0)
    .map((l) => JSON.parse(l));
  const mix = new Map();
  for (const o of findings) {
    const k = o.family ?? o.rule ?? 'unknown';
    mix.set(k, (mix.get(k) ?? 0) + 1);
  }
  // The counterexample sidecar, if the published artefact wrote one.
  const cxFile = readdirSync(out).find((f) => f.endsWith('_counterexamples.jsonl'));
  const cx = cxFile ? readFileSync(join(out, cxFile), 'utf8') : null;
  return { lines, findings, mix, cx };
}

///|
/// The bounded tables of a report: the marker row, and the count table above
/// it, which must sum to the whole set the marker names.
///
/// THE COUNT TABLE IS FOUND BY ITS HEADER, NOT BY ITS CELL COUNT.  The report
/// used to print one number per family ("| Family | Findings |") and now prints
/// the two scopes and their total ("| Family | Project | Dependency | Total
/// |").  A reader that hard-codes the OLD shape reads the NEW table as no
/// table at all -- and that is how this check went red against a published
/// artefact that was perfectly good.  The shapes are the SHARED ones
/// (`report_matrix.mjs`), so there is one string the tool owns.
function boundedTables(lines) {
  const num = (s) => Number(s.replace(/,/g, ''));
  const out = [];
  const tables = parseTables(lines.join('\n'));
  for (let i = 0; i < tables.length; i += 1) {
    const t = tables[i];
    const marker = t.rows.find((r) => /\(truncated at (\d+) of ([\d,]+) rows?\)/.test(r));
    if (!marker) continue;
    const m = /\(truncated at (\d+) of ([\d,]+) rows?\)/.exec(marker);
    // The count table is the table right above the findings table.
    const prev = i > 0 ? tables[i - 1] : null;
    const shape = prev ? countShapeOf(prev.header.trim()) : null;
    const rows = [];
    if (shape && prev) {
      for (const r of prev.rows) {
        const cells = cellsOf(r);
        if (cells.length !== shape.cells) continue;
        if (!/^[\d,]+$/.test(cells[shape.total])) continue;
        rows.push({ family: cells[0], cells });
      }
    }
    // No count table above the marker means there is nothing to sum, and the
    // sum is 0 -- which is what makes the check go red instead of quietly
    // passing a table it could not read.
    const sum = shape ? rows.reduce((a, x) => a + num(x.cells[shape.total]), 0) : 0;
    // The two scopes and their total: the scopes have to add up to the total,
    // or the table is not counting what it says it counts.
    let disagree = 0;
    if (shape && !shape.legacy) {
      for (const x of rows) {
        const p = num(x.cells[shape.project]);
        const t = shape.test != null ? num(x.cells[shape.test]) : 0;
        const d = num(x.cells[shape.dependency]);
        if (p + t + d !== num(x.cells[shape.total])) disagree += 1;
      }
    }
    out.push({
      cap: Number(m[1]),
      whole: Number(m[2].replace(/,/g, '')),
      sum,
      rows: rows.length,
      shape,
      disagree,
    });
  }
  return out;
}

rmSync(SCRATCH, { recursive: true, force: true });
mkdirSync(SCRATCH, { recursive: true });

console.log(`-- the PUBLISHED riantr/LunaFlow@${VERSION} over ${CORPUS} --`);
const art = published(CORPUS, join(SCRATCH, 'out'));
if (!art) {
  console.error('the published run failed');
  process.exit(2);
}
console.log(`   the scratch directory: ${SCRATCH}\n`);

// --- 1. the table is bounded, the sidecar is lossless ------------------------
const tables = boundedTables(art.lines);
check('the published report bounds its findings tables', tables.length > 0, `${tables.length} bounded table(s)`);
for (const t of tables) {
  check(
    `a published table is capped at ${t.cap} and its count table sums to the whole set it names`,
    t.cap > 0 && t.cap < t.whole && t.sum === t.whole,
    `cap ${t.cap} of ${t.whole}, the count table sums to ${t.sum} over ${t.rows} row(s)${
      t.shape ? '' : ' -- and no count table was found above it'
    }`,
  );
  if (t.shape && !t.shape.legacy) {
    check(
      'the count table\'s two scopes add up to its total',
      t.disagree === 0,
      `${t.disagree} of ${t.rows} row(s) disagree`,
    );
  }
}
const shown = tables.reduce((a, t) => a + t.cap, 0);
check(
  'the published sidecar holds every finding the tables did not show',
  art.findings.length > shown,
  `${art.findings.length} findings in the sidecar, ${shown} shown`,
);
check(
  'the published report says the sidecar keeps every finding',
  art.lines.some((l) => /every finding.*sidecar|_findings\.jsonl` sidecar/.test(l)),
);

// --- 2. D1: the allocation-size rule fires ----------------------------------
check(
  'D1: the published analyser reports a tainted allocation size',
  (art.mix.get('TAINT-ALLOC') ?? 0) > 0,
  `${art.mix.get('TAINT-ALLOC') ?? 0} TAINT-ALLOC finding(s)`,
);

// --- 3. D2: the same finding in two files is two findings -------------------
const d2dir = join(SCRATCH, 'd2');
rmSync(d2dir, { recursive: true, force: true });
mkdirSync(d2dir, { recursive: true });
const SAME = `pub fn f(n : Int) -> Array[Int] {
  Array::make(n, 0)
}
`;
writeFileSync(join(d2dir, 'a.mbt'), SAME, 'utf8');
writeFileSync(join(d2dir, 'b.mbt'), SAME.replace('pub fn f', 'pub fn g'), 'utf8');
const d2 = published(d2dir, join(SCRATCH, 'd2out'));
if (!d2) {
  check('the published analyser ran on the two-file module', false);
} else {
  const alloc = d2.findings.filter(
    (o) => (o.family ?? o.rule) === 'TAINT-ALLOC' && o.method === 'L2-abstract',
  );
  check('D2: the same finding in two files is two findings', alloc.length === 2, `${alloc.length} L2 finding(s)`);
  const files = [...new Set(alloc.map((o) => o.file))].sort();
  check(
    'D2: and the two findings name the two files',
    files.length === 2 && files.some((f) => f.includes('a.mbt')) && files.some((f) => f.includes('b.mbt')),
    files.join(', '),
  );
}

// --- 4. the counterexamples, in the PUBLISHED artefact ----------------------
//
// The section shipped in 0.1.34, and the checks that came with it all
// measured the LOCAL build.  The registry serves a different artefact --
// the wasm one, built by CI -- and that is the one a reader runs.  So the
// published artefact has to carry the section too.
//
// The table and the sidecar are compared by `scripts/qa/counterexamples.mjs
// --artefacts`: the SAME comparison the local artefacts go through, and
// the one `counterexamples_falsify.mjs` has already proved able to fail.
// This check reuses it rather than re-implementing it.
check(
  'the published artefact carries the counterexample section',
  art.cx !== null,
  art.cx === null ? 'no _counterexamples.jsonl was written' : `${art.cx.split(/\r?\n/).filter((l) => l.trim()).length} row(s)`,
);
if (art.cx !== null) {
  const cmp = spawnSync(
    process.execPath,
    [join(root, 'scripts', 'qa', 'counterexamples.mjs'), '--artefacts', join(SCRATCH, 'out')],
    { cwd: root, encoding: 'utf8', timeout: 600000, maxBuffer: 32 * 1024 * 1024 },
  );
  check(
    'the published counterexamples agree with the published report',
    cmp.status === 0,
    cmp.status === 0
      ? 'the table, the sidecar and the counts all agree'
      : `the counterexample check exited ${cmp.status}` +
        ((cmp.stdout ?? '').split(/\r?\n/).filter((l) => l.startsWith('FAIL')).join(' | ')),
  );

  // And the SAME counterexamples the local build computes: a published tool
  // that found a different minimal input would be a different analyser
  // wearing the same version number.
  // The local side can be pointed at a COPY, so a falsifier can break it
  // without touching a tracked file.
  //
  // IN `--registry-only` MODE THIS IS NOT MEASURED, and the mode says so:
  // the published version is not this tree on any commit but a release one,
  // and comparing an OLDER published analyser with THIS tree would report a
  // version difference as if it were a defect.
  if (REGISTRY_ONLY) {
    note(
      'the local build is NOT compared with the published artefact: --registry-only, and the published version is not this tree',
    );
  } else {
    const localGiven = option('--local-artefacts', null);
    const localOut = localGiven ? resolve(localGiven) : join(SCRATCH, 'local');
    if (!localGiven) {
      rmSync(localOut, { recursive: true, force: true });
      mkdirSync(localOut, { recursive: true });
    }
    const local = localGiven
      ? { status: 0 }
      : spawnSync(
          'moon',
          [
            'run',
            'src/cli',
            '--target',
            'native',
            '--',
            'analyze',
            '--dir',
            CORPUS,
            '--out',
            localOut,
            '--funnel',
            '--counterexamples',
          ],
          { cwd: root, encoding: 'utf8', timeout: 1800000, maxBuffer: 64 * 1024 * 1024, shell: true },
        );
    const localCxFile =
      local.status === 0
        ? readdirSync(localOut).find((f) => f.endsWith('_counterexamples.jsonl'))
        : null;
    const localCx = localCxFile ? readFileSync(join(localOut, localCxFile), 'utf8') : null;
    check(
      'the published counterexamples are byte-identical to the local build\'s',
      localCx !== null && localCx === art.cx,
      localCx === null
        ? `the local run produced none (exit ${local.status})`
        : `${localCx.length} B vs ${art.cx.length} B`,
    );
  }
}

// --- the published report matches the local build ----------------------------
//
// Like the counterexamples above, this holds only when the published version
// IS this tree: `--registry-only` does not measure it, and says so.
if (REGISTRY_ONLY) {
  note(
    'the published report is NOT compared with the local build: --registry-only, and the published version is not this tree',
  );
} else {
  const localDir = join(root, '_build', 'qa', 'loop_acceptance', 'fixture');
  let same = false;
  let localCount = null;
  if (existsSync(localDir)) {
    const lf = readdirSync(localDir).find((f) => f.endsWith('_findings.jsonl'));
    if (lf) {
      const local = readFileSync(join(localDir, lf), 'utf8')
        .split('\n')
        .filter((l) => l.trim().length > 0)
        .map((l) => JSON.parse(l));
      localCount = local.length;
      const localMix = new Map();
      for (const o of local) {
        const k = o.family ?? o.rule ?? 'unknown';
        localMix.set(k, (localMix.get(k) ?? 0) + 1);
      }
      same =
        local.length === art.findings.length &&
        [...localMix].every(([k, v]) => (art.mix.get(k) ?? 0) === v);
    }
  }
  check(
    'the published report matches the local build on the same corpus',
    same,
    localCount === null
      ? 'no local reference run'
      : `local ${localCount} findings vs published ${art.findings.length}`,
  );
}

console.log('');
console.log(
  `RESULT: ${failures === 0 ? 'PASS' : 'FAIL'} (${checks - failures} passed, ${failures} failure(s))`,
);
console.log(
  failures === 0
    ? `PUBLISHED ${VERSION}: the registry serves the items.`
    : `PUBLISHED ${VERSION}: ${failures} of ${checks} checks FAILED.`,
);
process.exit(failures === 0 ? 0 : 1);
