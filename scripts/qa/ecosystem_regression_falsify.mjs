#!/usr/bin/env node
// THE FALSIFIER: the ecosystem regression check can go RED.
//
// WHY THIS EXISTS.  A check that compares a run against a baseline is only
// worth running if it CAN fail.  A checker that cannot go red is a rubber
// stamp: it would report PASS on a baseline that never matched, on a counter
// that never moved, on an analyser that crashes on every target -- because
// none of those states were ever asked about.  So each case here puts one
// thing wrong ON PURPOSE and requires the check to notice.
//
// EVERY CASE RUNS AGAINST COPIES.  The committed baseline is never written
// to, and the tree's sources are never touched: the copies live under
// `_build/qa/ecosystem_regression_falsify/`.
//
// THE CASES, AND WHAT EACH ONE PROVES
//
//   CONTROL   the committed baseline against a real measurement is green.
//             Without this, every red below would be explained by the check
//             being red for some other reason.
//   A         a COUNTER drifts by one -> red, and it names the counter.
//   B         a FAMILY's finding count drifts -> red, and it names the family.
//   C         a FILE's finding count drifts -> red, and it names the file.
//   D         the sidecar's SHA-256 drifts -> red, and it names the hash.
//   E         a target the registry cannot serve -> UNKNOWN (exit 2), NOT a
//             failure: "nobody knows" is not "the analyser is broken".
//   F         the analyser CRASHES -> red (exit 1): a crash on a pinned
//             target is a defect in the thing under test, not an UNKNOWN.
//
// Usage: node scripts/qa/ecosystem_regression_falsify.mjs
//
// Dependency-free, like the rest of the harness.

import { spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';

const root = resolve(process.cwd());
const CHECK = join(root, 'scripts', 'qa', 'ecosystem_regression.mjs');
const BASELINE_PATH = join(root, 'docs', 'qa', 'ecosystem', 'baseline.json');
const SCRATCH = join(root, '_build', 'qa', 'ecosystem_regression_falsify');
const MEASURED = join(root, '_build', 'qa', 'ecosystem_regression', 'measured.json');

let checks = 0;
let failures = 0;
const check = (name, ok, detail = '') => {
  checks += 1;
  if (!ok) failures += 1;
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${detail ? ' — ' + detail : ''}`);
};

mkdirSync(SCRATCH, { recursive: true });

///|
/// Run the check and return its exit code and its output.
function run(args, label) {
  const r = spawnSync('node', [CHECK, ...args], {
    cwd: root,
    encoding: 'utf8',
    timeout: 3600000,
    maxBuffer: 128 * 1024 * 1024,
  });
  const out = `${r.stdout ?? ''}${r.stderr ?? ''}`;
  if (label) {
    writeFileSync(join(SCRATCH, `${label}.txt`), out, 'utf8');
  }
  return { code: r.status, out };
}

///|
/// A COPY of the baseline with one thing changed.  The copy is what the check
/// is pointed at; the committed file is never written.
function copyBaseline(name, mutate) {
  const b = JSON.parse(readFileSync(BASELINE_PATH, 'utf8'));
  mutate(b);
  const p = join(SCRATCH, name);
  writeFileSync(p, JSON.stringify(b, null, 1), 'utf8');
  return p;
}

if (!existsSync(BASELINE_PATH)) {
  console.error(`UNKNOWN  the baseline is not on disk: ${BASELINE_PATH}`);
  process.exit(2);
}

// ---------------------------------------------------------------------------
// the measurement the cases compare against
// ---------------------------------------------------------------------------
console.log('== measuring the set (this is the run the cases reuse) ==');
const measured = run([], 'measure');
if (measured.code !== 0) {
  console.error(measured.out);
  console.error(
    `the check itself is not green (exit ${measured.code}) — the cases below would prove nothing`,
  );
  process.exit(1);
}
if (!existsSync(MEASURED)) {
  console.error(`UNKNOWN  the run wrote no measurement: ${MEASURED}`);
  process.exit(2);
}
// The cases that MEASURE (E and F) write the measurement where the check
// writes it -- so the good measurement is kept HERE, and every case that
// compares uses this copy.  Without it the closing control would compare the
// committed baseline against the CRASH measurement of case F.
const MEASUREMENT = join(SCRATCH, 'measured.json');
writeFileSync(MEASUREMENT, readFileSync(MEASURED, 'utf8'));
const base = JSON.parse(readFileSync(BASELINE_PATH, 'utf8'));
// The committed baseline, as it was BEFORE any case ran.  The cases write
// COPIES; this is what proves they did not.
const originalBaseline = readFileSync(BASELINE_PATH, 'utf8');
console.log(`   measured ${base.targets.length} target(s); the cases reuse that measurement\n`);

// ---------------------------------------------------------------------------
// CONTROL
// ---------------------------------------------------------------------------
console.log('== the control ==');
const control = run(['--measured', MEASUREMENT], 'control');
check(
  'the committed baseline against the measurement is green',
  control.code === 0,
  `exit ${control.code}`,
);

// ---------------------------------------------------------------------------
// A: a counter drifts
// ---------------------------------------------------------------------------
console.log('\n== case A: a counter drifts ==');
const a = copyBaseline('case_a.json', (b) => {
  const keys = Object.keys(b.targets[0].counters).filter((k) => typeof b.targets[0].counters[k] === 'number');
  b.targets[0].counters[keys[0]] += 1;
});
const aRun = run(['--measured', MEASUREMENT, '--baseline', a], 'case_a');
check('the check goes red on a drifted counter', aRun.code === 1, `exit ${aRun.code}`);
check('  and it names the counter that moved', /counter [a-z_]+: baseline/.test(aRun.out));

// ---------------------------------------------------------------------------
// B: a family drifts
// ---------------------------------------------------------------------------
console.log('\n== case B: a family drifts ==');
const b = copyBaseline('case_b.json', (b) => {
  const rules = Object.keys(b.targets[0].findings.by_rule);
  b.targets[0].findings.by_rule[rules[0]] += 1;
});
const bRun = run(['--measured', MEASUREMENT, '--baseline', b], 'case_b');
check('the check goes red on a drifted family count', bRun.code === 1, `exit ${bRun.code}`);
check('  and it names the family', /family [A-Z0-9-]+: baseline/.test(bRun.out));

// ---------------------------------------------------------------------------
// C: a file drifts
// ---------------------------------------------------------------------------
console.log('\n== case C: a file drifts ==');
const c = copyBaseline('case_c.json', (b) => {
  const files = Object.keys(b.targets[0].findings.by_file);
  b.targets[0].findings.by_file[files[0]] += 1;
});
const cRun = run(['--measured', MEASUREMENT, '--baseline', c], 'case_c');
check('the check goes red on a drifted file count', cRun.code === 1, `exit ${cRun.code}`);
check('  and it names the file', /file [^\s:]+: baseline/.test(cRun.out));

// ---------------------------------------------------------------------------
// D: the sidecar's hash drifts
// ---------------------------------------------------------------------------
console.log('\n== case D: the sidecar hash drifts ==');
const d = copyBaseline('case_d.json', (b) => {
  b.targets[0].findings.sha256 = '0'.repeat(64);
});
const dRun = run(['--measured', MEASUREMENT, '--baseline', d], 'case_d');
check('the check goes red on a drifted sidecar hash', dRun.code === 1, `exit ${dRun.code}`);
check('  and it says the sidecar differs', /the findings sidecar differs/.test(dRun.out));

// ---------------------------------------------------------------------------
// E: a target the registry cannot serve is an UNKNOWN, not a failure
// ---------------------------------------------------------------------------
console.log('\n== case E: a target that cannot be obtained ==');
const e = copyBaseline('case_e.json', (b) => {
  b.targets = [{ ...b.targets[0], version: '0.0.0-no-such-version' }];
});
const eRun = run(['--baseline', e], 'case_e');
check(
  'a target the registry will not serve is UNKNOWN, not a failure',
  eRun.code === 2,
  `exit ${eRun.code}`,
);
check('  and the output says UNKNOWN', /UNKNOWN/.test(eRun.out));
check('  and it does not call it a difference', !/FAIL/.test(eRun.out));

// ---------------------------------------------------------------------------
// F: the analyser crashes is a FAIL
// ---------------------------------------------------------------------------
console.log('\n== case F: the analyser crashes ==');
// The tree under test has no crashing target -- that is the point of it -- so
// the crash is staged with a STUB analyser that exits non-zero.  A stub is
// what makes this case possible without breaking the tree to find out.
const stub = process.platform === 'win32' ? join(SCRATCH, 'stub.cmd') : join(SCRATCH, 'stub.sh');
if (process.platform === 'win32') {
  writeFileSync(stub, '@echo off\r\nexit /b 1\r\n', 'utf8');
} else {
  writeFileSync(stub, '#!/bin/sh\nexit 1\n', 'utf8');
}
const f = copyBaseline('case_f.json', (b) => {
  b.targets = [b.targets[0]];
});
const fRun = run(['--baseline', f, '--cli', stub], 'case_f');
check('the analyser crashing is a FAIL, not an UNKNOWN', fRun.code === 1, `exit ${fRun.code}`);
check('  and the output says the analyser exited', /the analyser exited/.test(fRun.out));

// ---------------------------------------------------------------------------
// the control, once more: the committed baseline is untouched
// ---------------------------------------------------------------------------
console.log('\n== the committed baseline ==');
const after = readFileSync(BASELINE_PATH, 'utf8');
check(
  'the committed baseline was not written to by any case',
  after === originalBaseline,
);
const final = run(['--measured', MEASUREMENT], 'final');
check('the check is still green against the committed baseline', final.code === 0, `exit ${final.code}`);

console.log('');
console.log(
  failures === 0
    ? `RESULT: PASS (${checks} assertion(s), 0 failure(s))`
    : `RESULT: FAIL (${checks} assertion(s), ${failures} failure(s))`,
);
process.exit(failures === 0 ? 0 : 1);
