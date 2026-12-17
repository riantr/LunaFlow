#!/usr/bin/env node
// THE WORKBUDDY CORPUS RECORD, AND THE CORPUS THAT MOVED UNDER IT.
//
// The round's record is `docs/qa/WORKBUDDY_REPORT.md` beside the measurement
// it was made from, `docs/qa/WORKBUDDY_MEASUREMENTS.json`.  The corpus is NOT
// in this repository -- it is a directory on the machine the round ran on --
// and it MOVED: a project arrived after the round was measured, so the census
// the record publishes is a census of a corpus that no longer exists.
//
// This is the record of that move, and it is the same SHAPE as the round's
// record, so the same rule applies to it: every number it publishes has to be
// a number that was measured, and the measurement has to be committed.
//
//   docs/qa/WORKBUDDY_CORPUS_ADDENDUM.json   the measurement
//   docs/qa/WORKBUDDY_CORPUS_ADDENDUM.md     the document that publishes it
//
// Three modes:
//
//   node scripts/qa/workbuddy_corpus_check.mjs
//       the CHECK.  It compares the document with the measurement, the same
//       way `workbuddy_report_check.mjs` compares the round's pair, and it
//       RE-MEASURES the probes: the probe sources it carries are written out
//       and analysed again, and the claims they produce are compared with the
//       ones the record says they produced.  That is what makes the record
//       falsifiable -- if a repair changes what the analyser says about these
//       shapes, the check goes red and the RECORD is what has to be
//       corrected.
//
//       It also RE-DERIVES the open item.  The record publishes a count of
//       the claims a lower bound on the length would take back, and the
//       claims it is counted over are committed WITH their evidence, so the
//       count is computed from them here rather than transcribed from the
//       document.  The same numbers are then required to appear in the
//       document's table, in the document's prose and in the README's prose.
//
//   node scripts/qa/workbuddy_corpus_check.mjs --corpus <the corpus's path>
//       the DRIFT CHECK.  The corpus is not in this repository, so the census
//       the record publishes can only be compared with a corpus that is
//       PRESENT -- and the gate runs where it is not, and the CI runs where
//       it is not.  So the comparison is a MODE and not a gate step.  It walks
//       the corpus with the committed driver, compares the census with the
//       one the record carries, and prints what arrived, what left and what
//       changed when it does not match.
//
//   node scripts/qa/workbuddy_corpus_check.mjs --record \
//       --measurement <the fresh measurement json> \
//       --before <the before sweep's directory> \
//       --after <the after sweep's directory> \
//       --out docs/qa/WORKBUDDY_CORPUS_ADDENDUM.json
//       the RECORDER.  It needs the corpus, so it runs OUT OF BAND, and it
//       writes the measurement the check compares against.  The fresh
//       measurement is the output of the committed driver
//       `scripts/qa/workbuddy_measure.mjs` -- the census is NOT re-implemented
//       here, because a second copy of the walk is a second thing to forget
//       to update.
//
// Exit codes: 0 the record and the measurement agree, 1 they do not, 2 the
// record could not be checked at all (the CLI was never built, or the corpus
// the drift check was pointed at is not there -- both are UNKNOWN, and an
// UNKNOWN is not a failure).
//
// Dependency-free, like the rest of the harness.

import { spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { existsSync, mkdirSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { requireCli } from './cli_bin.mjs';

const root = resolve(process.cwd());

function argOf(name, fallback) {
  const i = process.argv.indexOf(name);
  return i >= 0 && process.argv[i + 1] ? process.argv[i + 1] : fallback;
}

const RECORDING = process.argv.includes('--record');
// THE ADJUDICATION, committed as DATA.  A verdict is a judgement and not a
// measurement -- it is the one thing about the corpus that cannot be
// re-derived by running something -- so it lives in its own file, and the
// recorder COPIES it into the measurement instead of inventing it here.
const VERDICTS = resolve(argOf('--verdicts', join(root, 'docs/qa/WORKBUDDY_ARRIVED_VERDICTS.json')));
const ROUND_ARTEFACT = resolve(argOf('--round-artefact', join(root, 'docs/qa/WORKBUDDY_MEASUREMENTS.json')));
const OUT = resolve(argOf('--out', join(root, 'docs/qa/WORKBUDDY_CORPUS_ADDENDUM.json')));
const DOCUMENT = resolve(argOf('--document', join(root, 'docs/qa/WORKBUDDY_CORPUS_ADDENDUM.md')));
const README = resolve(argOf('--readme', join(root, 'README.md')));
const SCRATCH = join(root, '_build', 'qa', 'length_guard_probes');

/// The probes, in the order the record publishes them.
///
/// THE SOURCES ARE HERE, NOT IN FILES.  A `.mbt` file committed under
/// `scripts/qa/` would be part of the tree the analyser's SELF-SCAN reads, and
/// the self-scan's counts are published in three places -- this README, the
/// phase document and the design record -- so a probe file would move
/// published numbers every time a probe was added.  The corpus of a check
/// belongs to the check, not to the tree it measures, and
/// `scripts/qa/byte_literal.mjs` writes its corpus the same way: the sources
/// are strings, and the check writes them out when it runs.
const PROBES = [
  {
    name: 'p1_expr_guard',
    shape: 'an EXPRESSION compared with a length',
    source: `// The shape the round's own open item names: an EXPRESSION compared with a
// length. \`i + 1 < args.length()\` says the index \`i + 1\` is inside the array,
// and the index that is read is the same expression -- so the program cannot
// reach an out-of-bounds read.
pub fn f(args : Array[Int]) -> Int {
  let i = 1
  if i + 1 < args.length() {
    args[i + 1]
  } else {
    0
  }
}
`,
  },
  {
    name: 'p2_while_guard',
    shape: 'a WHILE guard over the length',
    source: `// The shape the project that arrived has: a WHILE guard over the length, and
// an insertion sort that reads a DIFFERENT index than the one the guard
// bounds. \`while i < pairs.length()\` says the array has more than one
// element, and \`j = i - 1\` says \`j\` is below \`i\`, so \`pairs[j]\` and
// \`pairs[j + 1]\` are inside the array -- and the program cannot reach an
// out-of-bounds read.
pub fn g(pairs : Array[Int]) -> Array[Int] {
  let mut i = 1
  while i < pairs.length() {
    let cur = pairs[i]
    let mut j = i - 1
    while j >= 0 && pairs[j] > cur {
      pairs[j + 1] = pairs[j]
      j = j - 1
    }
    pairs[j + 1] = cur
    i = i + 1
  }
  pairs
}
`,
  },
  {
    name: 'p3_for_range',
    shape: 'a FOR over a range that ends at the length',
    source: `// The shape the already-swept corpus has: a FOR over a range that ends at the
// length. \`1..<arr.length()\` says every value of \`i\` is below the length,
// and \`j = i - 1\` says \`j\` is below \`i\` -- so the index is inside the array,
// and the program cannot reach an out-of-bounds read.
pub fn h(arr : Array[Int]) -> Array[Int] {
  for i in 1..<arr.length() {
    let cur = arr[i]
    let mut j = i - 1
    while j >= 0 && arr[j] > cur {
      arr[j + 1] = arr[j]
      j = j - 1
    }
    arr[j + 1] = cur
  }
  arr
}
`,
  },
  {
    name: 'p4_control_out_of_bounds',
    shape: 'the CONTROL: an index that really is out of bounds',
    source: `// The CONTROL: an index that really is out of bounds, with no guard at all.
//
// \`arr[arr.length()]\` is one past the last element, always. The family is not
// dead -- the analyser still reports it, and this shape is what says so.
pub fn k(arr : Array[Int]) -> Int {
  arr[arr.length()]
}
`,
  },
  {
    name: 'p5_int32_operand',
    shape: 'an unbounded Int32 operand',
    source: `// The INTEGER-OVERFLOW shape: an unbounded Int32 operand in \`i + 1\`.
//
// The parameter \`i\` carries no range, so \`i + 1\` can leave the type's range
// before the guard is even read. This is the shape the round's INTEGER-OVERFLOW
// verdict calls true, and the new corpus member has it.
pub fn m(args : Array[Int], i : Int32) -> Int {
  if i + 1 >= args.length() {
    0
  } else {
    args[i + 1]
  }
}
`,
  },
  {
    name: 'p6_guarded_length',
    shape: 'a length whose lower bound is ALREADY above 0',
    source: `// The shape the open item's PREDICATE misses.
//
// The predicate is "the length's lower bound is 0 and the index's lower bound
// is not negative".  Here the length's lower bound is 2 -- the guard says so
// -- so the predicate does not name this claim, and a repair written to the
// predicate would leave it behind.
//
// The index is the loop counter and the loop is bounded by the length, so
// \`i <= length - 2\` and \`arr[i]\` is inside the array.  The claim is false,
// and the predicate cannot see that it is false.
pub fn s(arr : Array[Int]) -> Int {
  if arr.length() < 2 {
    return 0
  }
  let count = arr.length() - 1
  let mut sum = 0
  for i in 0..<count {
    sum = sum + arr[i]
  }
  sum
}
`,
  },
  {
    name: 'p7_control_guarded_length',
    shape: 'the CONTROL: an index that really is out of bounds, with the length\'s lower bound above 0',
    source: `// The CONTROL for p6: the same length whose lower bound is above 0, and
// an index that really is out of bounds.
//
// \`arr[arr.length()]\` is one past the last element, always.  The family is
// not dead in this shape either: a repair that silenced the claims whose
// length's lower bound is above 0 would silence this one too, and this is
// what says so.
pub fn t(arr : Array[Int]) -> Int {
  if arr.length() < 2 {
    return 0
  }
  arr[arr.length()]
}
`,
  },
];

// ---------------------------------------------------------------------------
// the claims of a sweep, read out of the per-project sidecars
// ---------------------------------------------------------------------------

///|
/// The claims of one sweep, keyed by WHERE they are made.
///
/// The key is the project, the rule, the file and the line -- NOT the
/// evidence.  A claim that is still made, with a different evidence, is the
/// same claim: counting it as one gone and one added would report a change
/// that did not happen.  MEASURED on the corpus: the fine key says 24 gone
/// and 8 added, the key here says 17 gone and 1 added, and the 17 and the 1
/// are the round's own numbers.
function claimsOf(rootDir) {
  const out = [];
  for (const project of readdirSync(rootDir)) {
    const dir = join(rootDir, project);
    let names;
    try {
      names = readdirSync(dir);
    } catch {
      continue;
    }
    const file = names.find((x) => x.endsWith('_findings.jsonl'));
    if (!file) continue;
    for (const line of readFileSync(join(dir, file), 'utf8').split(/\r?\n/)) {
      if (!line.trim()) continue;
      let c;
      try {
        c = JSON.parse(line);
      } catch {
        continue;
      }
      out.push({
        project,
        rule: c.rule,
        file: c.file,
        line: c.line,
        evidence: c.evidence,
        message: c.message,
      });
    }
  }
  return out;
}

const claimKey = (c) => `${c.project}|${c.rule}|${c.file}|${c.line}`;

///|
/// The FINGERPRINT of a census: one hash over every project's file count.
///
/// The corpus is not in this repository, so the census the record publishes is
/// a SNAPSHOT of a directory on the machine the round ran on -- and that
/// directory MOVES.  It moved twice in two days: `moonbit_Acunetix` arrived
/// on 2026-12-06, and `moonbit_BurpSuiteProfessional` on 2026-12-08.  A
/// snapshot that cannot be compared with anything is a claim nobody can
/// check, so the snapshot carries a fingerprint: a reader who walks their own
/// corpus computes the same hash over the same table and knows, in one
/// comparison, whether the corpus under the record is still the corpus.
///
/// The hash is over `project:count` lines in the driver's own order, so the
/// driver and the check cannot disagree about what a census is.
function fingerprintOf(rows) {
  const text = rows.map((r) => `${r.project}:${r.mbt}`).join('\n') + '\n';
  return createHash('sha256').update(text, 'utf8').digest('hex');
}

///|
/// The evidence of an `INDEX-OOB` claim, read apart.
function parseEvidence(evidence) {
  const m = /index \[(-?\d+),(-?\d+)\] vs length \[(-?\d+),(-?\d+)\]/.exec(evidence ?? '');
  if (!m) return null;
  return { il: Number(m[1]), ih: Number(m[2]), ll: Number(m[3]), lh: Number(m[4]) };
}

///|
/// The verdict of ONE `INDEX-OOB` claim, read out of its evidence.
///
/// The round's open item is that a `.length()` guard does not bound the index
/// it guards.  A claim is refutable by such a guard when the LENGTH may be
/// below the index: the evidence says the length's lower bound is 0 and the
/// index's lower bound is not negative.  The evidence shape is
/// `index [lo,hi] vs length [lo,hi]`.
///
/// THE VERDICT IS HERE, NOT IN THE DOCUMENT.  The record publishes a COUNT of
/// the claims a repair would take back, and a count that cannot be re-derived
/// from a committed measurement is a number nobody checked -- so the claims it
/// is counted over are committed WITH their evidence, and this function
/// re-counts them.  Every bucket below is a statement about the evidence, not
/// a guess about the program.
///
/// THE SECOND BUCKET IS THE ONE THE PREDICATE MISSES.  The analyser computes
/// the index's range FROM the length (`for i in 0..<count`, `count =
/// arr.length()`) and then compares the index's range against the length's
/// range INDEPENDENTLY -- `il < 0 || ih >= lo_len` (`eva.mbt`).  The relation
/// is lost, and a claim fires that the loop bound already disproved.  When
/// the length's lower bound is 0, the first bucket names it; when it is
/// already above 0, NOTHING names it, and that is what this bucket is for.
function classify(evidence) {
  const p = parseEvidence(evidence);
  if (!p) return 'anotherShape';
  if (p.ll === 0 && p.il >= 0) return 'refutable';
  if (p.il >= 0 && p.ih >= p.ll && (p.lh - p.ih === 1 || p.lh - p.ih === 2)) {
    return 'derivedFromLength';
  }
  if (p.ll > 0) return 'lengthAlreadyBounded';
  return 'indexMayBeNegative';
}

///|
/// The claims one sweep has and the other does not.
function claimDifference(beforeDir, afterDir) {
  const before = claimsOf(beforeDir);
  const after = claimsOf(afterDir);
  const b = new Set(before.map(claimKey));
  const a = new Set(after.map(claimKey));
  return {
    before: before.length,
    after: after.length,
    beforeClaims: before,
    afterClaims: after,
    gone: before.filter((c) => !a.has(claimKey(c))),
    added: after.filter((c) => !b.has(claimKey(c))),
  };
}

// ---------------------------------------------------------------------------
// the probes, measured
// ---------------------------------------------------------------------------

///|
/// The claims the analyser makes about each probe.
///
/// Each probe is its OWN module in the scratch directory, so one run reads
/// one program and a claim cannot be borrowed from another probe.  The
/// sources are the ones above, so the measurement is of THIS tree.
function measureProbes() {
  const cli = requireCli(root);
  rmSync(SCRATCH, { recursive: true, force: true });
  mkdirSync(SCRATCH, { recursive: true });
  const out = {};
  for (const probe of PROBES) {
    const dir = join(SCRATCH, probe.name);
    mkdirSync(dir, { recursive: true });
    writeFileSync(join(dir, 'demo.mbt'), probe.source, 'utf8');
    writeFileSync(join(dir, 'moon.mod'), `name = "${probe.name}"\nversion = "0.1.0"\n`, 'utf8');
    const outDir = join(SCRATCH, `${probe.name}_out`);
    const run = spawnSync(
      cli,
      ['analyze', '--dir', dir, '--out', outDir, '--funnel', '--quiet'],
      { cwd: root, encoding: 'utf8', timeout: 600000, maxBuffer: 64 * 1024 * 1024 },
    );
    if (run.status !== 0) {
      console.error(`the analyser failed on the probe ${probe.name}: exit ${run.status}`);
      process.exit(2);
    }
    const sidecar = readdirSync(outDir).find((x) => x.endsWith('_findings.jsonl'));
    const claims = [];
    if (sidecar) {
      for (const line of readFileSync(join(outDir, sidecar), 'utf8').split(/\r?\n/)) {
        if (!line.trim()) continue;
        const c = JSON.parse(line);
        claims.push({ rule: c.rule, file: c.file, line: c.line, evidence: c.evidence });
      }
    }
    out[probe.name] = claims;
  }
  return out;
}

// ---------------------------------------------------------------------------
// the RECORDING
// ---------------------------------------------------------------------------

if (RECORDING) {
  const MEASUREMENT = argOf('--measurement', '');
  const BEFORE = argOf('--before', '');
  const AFTER = argOf('--after', '');
  if (!MEASUREMENT || !BEFORE || !AFTER) {
    console.error('recording needs --measurement, --before and --after');
    process.exit(2);
  }
  const round = JSON.parse(readFileSync(ROUND_ARTEFACT, 'utf8'));
  const fresh = JSON.parse(readFileSync(resolve(MEASUREMENT), 'utf8'));

  // The adjudication of the arrived claims, read from the committed file.  It
  // is a judgement and not a measurement, so the recorder COPIES it and never
  // invents it: the check re-counts it against the claims the sweep made.
  if (!existsSync(VERDICTS)) {
    console.error(`cannot record: the adjudication is not at ${VERDICTS}`);
    process.exit(2);
  }
  const verdicts = JSON.parse(readFileSync(VERDICTS, 'utf8'));

  const oldNames = new Set(round.census.rows.map((r) => r.project));
  const freshNames = new Set(fresh.census.rows.map((r) => r.project));
  const arrived = fresh.census.rows.filter((r) => !oldNames.has(r.project));
  const left = round.census.rows.filter((r) => !freshNames.has(r.project));

  const diff = claimDifference(resolve(BEFORE), resolve(AFTER));

  // The open item, counted over the claims the after sweep made: the ones a
  // lower bound on the length would take back.  The claims are committed with
  // their evidence, so the count is RE-DERIVED by the check and not
  // transcribed into a document nobody can check.
  const afterIndexOob = diff.afterClaims.filter((c) => c.rule === 'INDEX-OOB');
  const beforeIndexOob = diff.beforeClaims.filter((c) => c.rule === 'INDEX-OOB');
  const bucket = (v) => afterIndexOob.filter((c) => classify(c.evidence) === v).length;
  const buckets = {
    refutable: bucket('refutable'),
    derivedFromLength: bucket('derivedFromLength'),
    lengthAlreadyBounded: bucket('lengthAlreadyBounded'),
    indexMayBeNegative: bucket('indexMayBeNegative'),
    anotherShape: bucket('anotherShape'),
  };

  const probes = measureProbes();
  const probeRows = [];
  for (const probe of PROBES) {
    const claims = probes[probe.name];
    probeRows.push({
      name: probe.name,
      shape: probe.shape,
      claims: claims.length,
      rules: claims.map((c) => c.rule),
      lines: claims.map((c) => c.line),
    });
  }

  const familiesOf = (side) => Object.keys(side.families).length;
  const rows = [];
  const row = (section, label, cells) => rows.push({ section, label, cells: cells.map(String) });

  row('1. THE CORPUS', 'projects in the corpus', [fresh.census.projects]);
  row('1. THE CORPUS', 'projects with a module manifest', [fresh.census.modules]);
  row('1. THE CORPUS', '.mbt files the analyser reads', [fresh.census.mbtFiles]);
  row('1. THE CORPUS', 'projects the round measured', [round.census.projects]);
  row('1. THE CORPUS', 'projects that arrived since the round', [arrived.length]);
  row('1. THE CORPUS', 'projects that left since the round', [left.length]);
  for (const r of arrived) {
    row('1. THE CORPUS', `the project that arrived: ${r.project} .mbt files`, [r.mbt]);
    row('1. THE CORPUS', `the project that arrived: ${r.project} has a module manifest`, [
      r.hasMoonMod ? 'yes' : 'no',
    ]);
  }

  row('2. THE SWEEP', 'steps', [fresh.before.steps, fresh.after.steps, fresh.after.steps - fresh.before.steps]);
  row('2. THE SWEEP', 'findings', [
    fresh.before.findings,
    fresh.after.findings,
    fresh.after.findings - fresh.before.findings,
  ]);
  row('2. THE SWEEP', 'statements the frontend could not model', [
    fresh.before.unsupported,
    fresh.after.unsupported,
    fresh.after.unsupported - fresh.before.unsupported,
  ]);
  row('2. THE SWEEP', 'families', [
    familiesOf(fresh.before),
    familiesOf(fresh.after),
    familiesOf(fresh.after) - familiesOf(fresh.before),
  ]);
  row('2. THE SWEEP', 'INDEX-OOB claims', [
    beforeIndexOob.length,
    afterIndexOob.length,
    afterIndexOob.length - beforeIndexOob.length,
  ]);

  row('3. THE CLAIM-LEVEL DIFFERENCE', 'claims the repairs took back', [diff.gone.length]);
  row('3. THE CLAIM-LEVEL DIFFERENCE', 'claims the repairs made', [diff.added.length]);
  row('3. THE CLAIM-LEVEL DIFFERENCE', 'claims the before run made', [diff.before]);
  row('3. THE CLAIM-LEVEL DIFFERENCE', 'claims the after run made', [diff.after]);

  // THE PROJECTS THAT ARRIVED.  It is a LIST and not a single project: the
  // corpus moved TWICE under this record -- `moonbit_Acunetix` on 2026-12-06
  // and `moonbit_BurpSuiteProfessional` on 2026-12-08 -- and a record that
  // named one of them would be wrong about the other.
  const arrivedNames = arrived.map((r) => r.project);
  const arrivedClaims = diff.afterClaims.filter((c) => arrivedNames.includes(c.project));
  const arrivedBefore = diff.beforeClaims.filter((c) => arrivedNames.includes(c.project));
  for (const member of arrivedNames) {
    const memberClaims = arrivedClaims.filter((c) => c.project === member);
    const memberBefore = arrivedBefore.filter((c) => c.project === member);
    const freshRow = fresh.after.rows.find((r) => r.project === member);
    row("4. THE PROJECTS THAT ARRIVED", `${member}: .mbt files`, [freshRow ? freshRow.files : 0]);
    row("4. THE PROJECTS THAT ARRIVED", `${member}: statements`, [freshRow ? freshRow.statements : 0]);
    row("4. THE PROJECTS THAT ARRIVED", `${member}: steps`, [freshRow ? freshRow.steps : 0]);
    row("4. THE PROJECTS THAT ARRIVED", `${member}: claims the before run made`, [memberBefore.length]);
    row("4. THE PROJECTS THAT ARRIVED", `${member}: claims the after run made`, [memberClaims.length]);
    const byRule = new Map();
    for (const c of memberClaims) byRule.set(c.rule, (byRule.get(c.rule) ?? 0) + 1);
    for (const [rule, n] of [...byRule].sort((a, b) => b[1] - a[1])) {
      row("4. THE PROJECTS THAT ARRIVED", `${member}: ${rule} claims`, [n]);
    }
    // AND WHAT THE VERDICTS SAID ABOUT THEM.  The adjudication is committed as
    // data, so the count of the claims that are true and the count of the ones
    // that are false positives are RE-COUNTED, not asserted in prose.
    const memberVerdicts = verdicts.verdicts.filter((v) => v.project === member);
    const memberTrue = memberVerdicts
      .filter((v) => v.verdict === 'true')
      .reduce((a, v) => a + v.claims, 0);
    const memberFalse = memberVerdicts
      .filter((v) => v.verdict === 'false-positive')
      .reduce((a, v) => a + v.claims, 0);
    row("4. THE PROJECTS THAT ARRIVED", `${member}: claims the verdict calls true`, [memberTrue]);
    row("4. THE PROJECTS THAT ARRIVED", `${member}: claims the verdict calls a false positive`, [
      memberFalse,
    ]);
  }

  for (const p of probeRows) {
    row('5. THE PROBES', `${p.name}: claims`, [p.claims]);
  }

  // WHAT THE REPAIR TOOK BACK.  The two sweeps read the SAME corpus with the
  // SAME walk, and the only thing that differs between them is the analyser:
  // the binary at the commit before the repair and the binary with it.  So
  // every difference in the numbers is the repair's doing and not the
  // corpus's.
  const goneIndexOob = diff.gone.filter((c) => c.rule === 'INDEX-OOB');
  const goneTaintIndex = diff.gone.filter((c) => c.rule === 'TAINT-INDEX');
  const goneByRule = new Map();
  for (const c of diff.gone) goneByRule.set(c.rule, (goneByRule.get(c.rule) ?? 0) + 1);
  // WHERE the claims the repair took back sat, in the buckets the record has
  // always used.  This is the number that says the repair reached BEYOND the
  // class the open item named -- and it is re-derived from the committed
  // evidence by the check, so it cannot drift from it.
  const goneBuckets = {};
  for (const c of goneIndexOob) {
    const v = classify(c.evidence);
    goneBuckets[v] = (goneBuckets[v] ?? 0) + 1;
  }

  row('8. THE REPAIR', 'claims the repair took back', [diff.gone.length]);
  row('8. THE REPAIR', 'claims the repair made', [diff.added.length]);
  row('8. THE REPAIR', 'INDEX-OOB claims the repair took back', [goneIndexOob.length]);
  row('8. THE REPAIR', 'TAINT-INDEX claims the repair took back', [goneTaintIndex.length]);
  row('8. THE REPAIR', 'INDEX-OOB claims the before run made', [beforeIndexOob.length]);
  row('8. THE REPAIR', 'INDEX-OOB claims the after run made', [afterIndexOob.length]);
  // WHERE the INDEX-OOB claims the repair took back sat.  The repair reached
  // further than the class the open item named -- it is the INDEX being
  // provably below the length, not a rise in the length's lower bound -- and
  // these are the numbers that say so.
  row('8. THE REPAIR', "INDEX-OOB claims the repair took back from the open item's class", [
    goneBuckets.refutable ?? 0,
  ]);
  row('8. THE REPAIR', 'INDEX-OOB claims the repair took back from the shape the predicate could not reach', [
    goneBuckets.derivedFromLength ?? 0,
  ]);
  row('8. THE REPAIR', 'INDEX-OOB claims the repair took back whose length lower bound was already above 0', [
    goneBuckets.lengthAlreadyBounded ?? 0,
  ]);
  row('8. THE REPAIR', 'INDEX-OOB claims the repair took back whose index may be negative', [
    goneBuckets.indexMayBeNegative ?? 0,
  ]);
  // What REMAINS, in the buckets the record has always used.  The class the
  // open item named is NOT empty -- the claims whose length may be 0 and
  // whose index may not be negative are still there -- and that is not a
  // failure of the repair: the repair follows a GUARD, and a claim with no
  // guard is not a false positive, it is a claim about an array that really
  // may be empty.  The bucket that says so is the one the record publishes.
  row('8. THE REPAIR', 'claims that remain a lower bound on the length would take back', [
    buckets.refutable,
  ]);
  row('8. THE REPAIR', 'claims that remain whose index came from the length', [
    buckets.derivedFromLength,
  ]);
  row("8. THE REPAIR", "claims that remain whose length's lower bound is already above 0", [
    buckets.lengthAlreadyBounded,
  ]);
  row('8. THE REPAIR', 'claims that remain whose index may be negative', [buckets.indexMayBeNegative]);
  row('8. THE REPAIR', 'claims that remain whose evidence is of another shape', [buckets.anotherShape]);
  row('8. THE REPAIR', 'steps the before run took', [fresh.before.steps]);
  row('8. THE REPAIR', 'steps the after run took', [fresh.after.steps]);

  const artefact = {
    corpus: fresh.corpus,
    round: {
      artefact: ROUND_ARTEFACT.replace(root, '').replace(/\\/g, '/'),
      census: {
        projects: round.census.projects,
        modules: round.census.modules,
        mbtFiles: round.census.mbtFiles,
      },
    },
    now: {
      census: {
        projects: fresh.census.projects,
        modules: fresh.census.modules,
        mbtFiles: fresh.census.mbtFiles,
        // EVERY PROJECT'S FILE COUNT, so that the snapshot can be compared
        // with a corpus rather than only asserted about.
        rows: fresh.census.rows,
      },
      // WHEN this census was taken.  A census of a directory that is not in
      // this repository is a snapshot, and a snapshot without a date is a
      // claim about the present tense.
      measured_at: new Date().toISOString().replace(/\.\d+Z$/, 'Z'),
      // WHAT this census is, as one hash: a reader who walks their own
      // corpus computes the same hash and knows whether it is the same
      // corpus.
      fingerprint: fingerprintOf(fresh.census.rows),
      arrived,
      left,
    },
    claim_difference: {
      granularity: 'project, rule, file, line',
      before: diff.before,
      after: diff.after,
      // WITH THE EVIDENCE, so the check can classify the claims the repair
      // took back and hold the repair to its own invariant: it silences a
      // claim only when the index cannot be negative.
      gone: diff.gone.map((c) => ({
        rule: c.rule,
        project: c.project,
        file: c.file,
        line: c.line,
        evidence: c.evidence,
      })),
      added: diff.added.map((c) => ({
        rule: c.rule,
        project: c.project,
        file: c.file,
        line: c.line,
        evidence: c.evidence,
      })),
    },
    // THE REPAIR, as a block of its own: what it is, what it took back, and
    // what it made.  The counts are re-derived by the check from the
    // committed claim list.
    repair: {
      what:
        'the index is provably below the length: the relation carries the MARGIN -- how far below the length the value is at most -- so a guard that bounds the index puts the read inside the array',
      taken_back: diff.gone.length,
      made: diff.added.length,
      by_rule: Object.fromEntries([...goneByRule].sort()),
      // WHERE the INDEX-OOB claims it took back sat, in the buckets the
      // record has always used.  The repair reached further than the class
      // the open item named, and this is the number that says so.
      by_bucket: goneBuckets,
      before_findings: fresh.before.findings,
      after_findings: fresh.after.findings,
      before_index_oob: beforeIndexOob.length,
      after_index_oob: afterIndexOob.length,
    },
    arrived_claims: arrivedClaims.map((c) => ({
      rule: c.rule,
      project: c.project,
      file: c.file,
      line: c.line,
      evidence: c.evidence,
    })),
    // THE SAME CLAIMS AS THE BEFORE RUN MADE THEM.  The repair took some of
    // them back -- and the ones it kept are the ones whose index may be
    // negative -- so the check can hold both lists to that against the
    // committed evidence.
    arrived_claims_before: arrivedBefore.map((c) => ({
      rule: c.rule,
      project: c.project,
      file: c.file,
      line: c.line,
      evidence: c.evidence,
    })),
    // THE ADJUDICATION, copied from the committed file: one entry per
    // DISTINCT claim, with the number of claims it covers, the verdict, and
    // the reason that came from reading the source.  The check re-counts it
    // against the claims the sweep made, so the counts the document publishes
    // are re-derived and not asserted.
    arrived_verdicts: verdicts.verdicts.map((v) => ({
      project: v.project,
      rule: v.rule,
      file: v.file,
      line: v.line,
      claims: v.claims,
      verdict: v.verdict,
      reason: v.reason,
    })),
    arrived_verdict_counts: {
      claims: verdicts.verdicts.reduce((a, v) => a + v.claims, 0),
      true: verdicts.verdicts
        .filter((v) => v.verdict === 'true')
        .reduce((a, v) => a + v.claims, 0),
      false_positive: verdicts.verdicts
        .filter((v) => v.verdict === 'false-positive')
        .reduce((a, v) => a + v.claims, 0),
    },
    refutability: {
      rule: 'INDEX-OOB',
      predicate:
        'the evidence says the length may be 0 and the index may be 0: index [lo,hi] vs length [lo,hi], length lower bound 0, index lower bound >= 0',
      // EVERY BUCKET CARRIES ITS OWN RULE.  A count without the rule that
      // produced it is a number nobody can check: the reader would have to
      // open `classify()` in the check to learn what the nine of the second
      // bucket MEAN.  So the rule travels with the count, in the artefact
      // itself, and the check requires one for every bucket.
      bucket_rules: {
        refutable:
          "the length may be 0 and the index may not be negative: the length lower bound is 0 and the index lower bound is >= 0 -- the class the open item named.  A claim still in it has NO guard that bounds the index, so the array really may be empty and the claim is not a false positive",
        derivedFromLength:
          "the index was DERIVED FROM the length and the length lower bound is already above 0: the index lower bound is >= 0, the index upper bound is at least the length lower bound, and the length upper bound is 1 or 2 above the index upper bound -- the same defect, in a shape the open item's predicate could not reach",
        lengthAlreadyBounded:
          "the length lower bound is already above 0 and the index did not come from the length.  The repair is NOT a rise in the length's lower bound -- it is the INDEX being provably below the length -- so this bucket is REACHABLE by the repair: a guard puts the index inside the array whether or not the length's lower bound moved",
        indexMayBeNegative:
          "the index may be negative: the index lower bound is below 0.  A bound on the length says nothing about the lower side, and the repair does not touch these -- the analyser's own rule refuses to silence a claim whose index may be negative",
        anotherShape:
          'the evidence is not of the shape `index [lo,hi] vs length [lo,hi]`',
      },
      before: beforeIndexOob.length,
      after: afterIndexOob.length,
      buckets,
      claims: afterIndexOob.map((c) => ({
        project: c.project,
        file: c.file,
        line: c.line,
        evidence: c.evidence,
      })),
    },
    probes: probeRows,
    rows,
  };
  writeFileSync(OUT, JSON.stringify(artefact, null, 1) + '\n');
  console.log(`the addendum measurement: ${OUT}`);
  console.log(`  the corpus: ${fresh.census.projects} project(s), ${fresh.census.mbtFiles} .mbt file(s)`);
  console.log(`  the claim difference: ${diff.gone.length} gone, ${diff.added.length} added`);
  console.log(
    `  the repair: ${diff.gone.length} claim(s) taken back (${goneIndexOob.length} INDEX-OOB, ${goneTaintIndex.length} TAINT-INDEX), ${diff.added.length} made`,
  );
  console.log(
    `  what remains: ${afterIndexOob.length} INDEX-OOB claim(s), of which ${buckets.refutable} are in the class the open item named -- and the repair took back none of them`,
  );
  for (const p of probeRows) console.log(`  the probe ${p.name}: ${p.claims} claim(s)`);
  process.exit(0);
}

// ---------------------------------------------------------------------------
// the CHECK
// ---------------------------------------------------------------------------

if (!existsSync(OUT)) {
  console.error(`cannot check: the measurement is not at ${OUT}`);
  process.exit(2);
}
if (!existsSync(DOCUMENT)) {
  console.error(`cannot check: the document is not at ${DOCUMENT}`);
  process.exit(2);
}
if (!existsSync(README)) {
  console.error(`cannot check: the README is not at ${README}`);
  process.exit(2);
}

const artefact = JSON.parse(readFileSync(OUT, 'utf8'));
const md = readFileSync(DOCUMENT, 'utf8');
const readme = readFileSync(README, 'utf8');

// The document's tables, by section: section -> label -> cells.  The rule is
// the round check's rule, read the same way.
const tables = new Map();
const rowCounts = new Map();
let section = '';
const lines = md.split(/\r?\n/);
const isSep = (cells) => cells.every((c) => /^:?-{2,}:?$/.test(c) || /^-+$/.test(c));
for (let i = 0; i < lines.length; i += 1) {
  const line = lines[i];
  if (/^#{1,6}\s/.test(line)) {
    section = line.replace(/^#{1,6}\s+/, '').trim();
    continue;
  }
  if (!line.trim().startsWith('|')) continue;
  const cells = line
    .trim()
    .replace(/^\|/, '')
    .replace(/\|$/, '')
    .split('|')
    .map((c) => c.trim());
  if (cells.length < 2) continue;
  if (isSep(cells)) continue;
  const next = lines[i + 1];
  if (next && next.trim().startsWith('|')) {
    const nextCells = next
      .trim()
      .replace(/^\|/, '')
      .replace(/\|$/, '')
      .split('|')
      .map((c) => c.trim());
    if (isSep(nextCells)) continue;
  }
  const label = cells[0].replace(/[`*]/g, '').trim();
  const values = cells.slice(1).map((c) => c.replace(/[`*]/g, '').trim());
  if (!tables.has(section)) tables.set(section, new Map());
  const t = tables.get(section);
  if (!t.has(label)) t.set(label, values);
  rowCounts.set(section, (rowCounts.get(section) ?? 0) + 1);
}

let checks = 0;
let failures = 0;
const check = (name, ok, detail = '') => {
  checks += 1;
  if (!ok) failures += 1;
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${detail ? ' -- ' + detail : ''}`);
};

const rows = artefact.rows ?? [];
check('the measurement has rows', rows.length > 0, `${rows.length} row(s)`);

for (const row of rows) {
  const t = tables.get(row.section);
  if (!t) {
    check(`${row.section} / ${row.label}`, false, 'the document has no such section');
    continue;
  }
  const label = row.label.replace(/[`*]/g, '').trim();
  const got = t.get(label);
  if (!got) {
    check(`${row.section} / ${row.label}`, false, 'the document does not publish it');
    continue;
  }
  const want = row.cells.map((c) => String(c).replace(/[`*]/g, '').trim());
  const same = got.length === want.length && got.every((g, i) => g === want[i]);
  check(
    `${row.section} / ${row.label}`,
    same,
    same ? '' : `the document says [${got}], the measurement says [${want}]`,
  );
}

for (const [sec, t] of tables) {
  if (!rows.some((r) => r.section === sec)) continue;
  for (const [label, values] of t) {
    if (rows.some((r) => r.section === sec && r.label.replace(/[`*]/g, '').trim() === label)) continue;
    check(`${sec} / ${label}`, false, 'the document publishes it and the measurement does not have it');
  }
}

// --- the corpus the record is about -----------------------------------------
//
// The corpus is not in this repository, so the census cannot be re-walked
// here.  What CAN be checked is that the record says what it is about: the
// census it publishes is the round's census plus the projects that arrived
// and minus the projects that left, and the claim difference it publishes is
// the difference of the two sweeps it names.
const census = artefact.now?.census ?? {};
const roundCensus = artefact.round?.census ?? {};
const arrived = artefact.now?.arrived ?? [];
const left = artefact.now?.left ?? [];
// A project that arrived brings its manifest with it, so the module count
// moves with the project count -- and one that left takes its away.
const arrivedModules = arrived.filter((r) => r.hasMoonMod).length;
const leftModules = left.filter((r) => r.hasMoonMod).length;
check(
  'the census the record publishes is the round\'s census plus what arrived and minus what left',
  census.projects === roundCensus.projects + arrived.length - left.length &&
    census.modules === roundCensus.modules + arrivedModules - leftModules &&
    census.mbtFiles ===
      roundCensus.mbtFiles + arrived.reduce((a, r) => a + r.mbt, 0) - left.reduce((a, r) => a + r.mbt, 0),
  `the round measured ${roundCensus.projects}, ${arrived.length} arrived, ${left.length} left, the record says ${census.projects}`,
);
check(
  'the record names the granularity its claim difference is counted in',
  artefact.claim_difference?.granularity === 'project, rule, file, line',
  `"${artefact.claim_difference?.granularity}"`,
);

// --- the snapshot, and whether it is still the corpus ------------------------
//
// The corpus is not in this repository, so the census the record publishes is
// a SNAPSHOT of a directory that MOVES -- it moved twice in two days.  A
// snapshot that cannot be compared with anything is a claim nobody can check,
// so the record carries the whole table, a date, and a FINGERPRINT: a reader
// who walks their own corpus computes the same hash over the same table and
// knows, in one comparison, whether the corpus under the record is still the
// corpus.
//
// The fingerprint is re-derived here from the committed table, so a table and
// a hash that disagree are caught without the corpus.
const censusRows = census.rows ?? [];
check(
  'the record carries every project\'s file count, so the census can be compared',
  censusRows.length === census.projects,
  `${censusRows.length} row(s), the record says ${census.projects} project(s)`,
);
check(
  'the census\'s fingerprint is the hash of the census the record carries',
  typeof artefact.now?.fingerprint === 'string' &&
    artefact.now.fingerprint === fingerprintOf(censusRows),
  `"${artefact.now?.fingerprint}"`,
);
check(
  'the census is dated, because it is a snapshot and not a present tense',
  typeof artefact.now?.measured_at === 'string' && artefact.now.measured_at.length >= 19,
  `"${artefact.now?.measured_at}"`,
);
// THE PROSE IS WRAPPED, SO IT IS MATCHED WITH THE WHITESPACE FLATTENED.  A
// sentence that carries a number is broken between two lines all the time,
// and a check that cannot see that is a check somebody will loosen by hand
// the first time a paragraph is rewrapped.  The flat form is what a reader
// sees anyway: one sentence, one space between its words.
const flatten = (t) => String(t ?? '').replace(/\s+/g, ' ');
check(
  'the document publishes the date the census was taken',
  flatten(md).includes(flatten(artefact.now?.measured_at ?? '')),
  `the document must say "${artefact.now?.measured_at}"`,
);
check(
  'the document publishes the census\'s fingerprint',
  flatten(md).includes(flatten(artefact.now?.fingerprint ?? '')),
  `the document must say "${artefact.now?.fingerprint}"`,
);
check(
  'the README publishes the census\'s fingerprint',
  flatten(readme).includes(flatten(artefact.now?.fingerprint ?? '')),
  `the README must say "${artefact.now?.fingerprint}"`,
);

// --- the open item, re-derived -----------------------------------------------
//
// The record publishes a COUNT of the claims a lower bound on the length would
// take back.  The claims it is counted over are committed WITH their
// evidence, so the count is RE-DERIVED here instead of transcribed: a number
// that cannot be re-derived from a committed measurement is a number nobody
// checked.  This is the whole point of committing the evidence -- without it
// the count would be one more number the record asks the reader to trust.
const refutability = artefact.refutability ?? {};
const committed = refutability.claims ?? [];
const verdicts = committed.map((c) => classify(c.evidence));
const derived = {
  refutable: verdicts.filter((v) => v === 'refutable').length,
  derivedFromLength: verdicts.filter((v) => v === 'derivedFromLength').length,
  lengthAlreadyBounded: verdicts.filter((v) => v === 'lengthAlreadyBounded').length,
  indexMayBeNegative: verdicts.filter((v) => v === 'indexMayBeNegative').length,
  anotherShape: verdicts.filter((v) => v === 'anotherShape').length,
};
check(
  'the record carries the evidence of every INDEX-OOB claim the after run made',
  committed.length === refutability.after,
  `${committed.length} claim(s), the record says ${refutability.after}`,
);
check(
  'the open item is re-derived from the committed evidence, not transcribed',
  derived.refutable === refutability.buckets?.refutable &&
    derived.derivedFromLength === refutability.buckets?.derivedFromLength &&
    derived.lengthAlreadyBounded === refutability.buckets?.lengthAlreadyBounded &&
    derived.indexMayBeNegative === refutability.buckets?.indexMayBeNegative &&
    derived.anotherShape === refutability.buckets?.anotherShape,
  `the evidence yields ${JSON.stringify(derived)}, the record says ${JSON.stringify(refutability.buckets)}`,
);
// Every bucket has to say WHAT IT IS, in the artefact itself.  A count
// without the rule that produced it is a number nobody can check: the reader
// would have to open this file to learn what the nine of the second bucket
// mean.  So the rules travel with the counts, and this says so.
const bucketRules = refutability.bucket_rules ?? {};
const bucketNames = Object.keys(refutability.buckets ?? {});
const bucketsWithoutARule = bucketNames.filter(
  (k) => typeof bucketRules[k] !== 'string' || bucketRules[k].trim().length < 20,
);
check(
  'every bucket says what it is, so the count can be read without the check',
  bucketNames.length > 0 &&
    bucketsWithoutARule.length === 0 &&
    Object.keys(bucketRules).length === bucketNames.length,
  `${bucketNames.length} bucket(s), ${Object.keys(bucketRules).length} rule(s); without one: ${bucketsWithoutARule.join(', ')}`,
);

check(
  'every INDEX-OOB claim the corpus carries is in exactly one bucket',
  derived.refutable +
    derived.derivedFromLength +
    derived.lengthAlreadyBounded +
    derived.indexMayBeNegative +
    derived.anotherShape ===
    committed.length,
  `${Object.values(derived).reduce((a, b) => a + b, 0)} claim(s) over ${committed.length}`,
);
const sweepIndexOob = rows.find(
  (r) => r.section === '2. THE SWEEP' && r.label === 'INDEX-OOB claims',
);
check(
  'the open item counts the same INDEX-OOB claims the sweep counts',
  !!sweepIndexOob && Number(sweepIndexOob.cells[1]) === refutability.after,
  sweepIndexOob
    ? `the sweep counts ${sweepIndexOob.cells[1]}, the open item counts ${refutability.after}`
    : 'the sweep has no INDEX-OOB row',
);

// Two lists of the record meet here: the claims the projects that arrived
// made, and the claims the repair took back.  They were measured apart --
// one from the sweep's per-project sidecars, one from the repair's own
// difference -- and they have to agree, or the record says an arrived
// project is outside the class it is described as being in.
//
// THE CLASS IS NOT "THE CLASS THE REPAIR TOOK BACK" ANY MORE -- IT IS THE
// CLASS THE OPEN ITEM NAMED, AND THE REPAIR REACHED FURTHER THAN IT.
//
// The repair is not "a lower bound on the length rises".  It is the INDEX
// being provably below the length, because the relation carries the MARGIN --
// how far below the length the value is at most -- and a margin of one already
// puts the index inside the array.  So the repair takes back claims in three
// buckets: the open item's own, the one its predicate could not reach, and the
// one whose length's lower bound was already above 0.  What it takes back in
// NO bucket is the claim whose index may be negative -- the analyser's own
// rule refuses to silence that one, because a bound on the length says
// nothing about the lower side of the index.
//
// So the invariant the check asserts is the analyser's own, RE-DERIVED from
// the committed evidence: not one of the claims the repair took back was one
// whose index may be negative.
const goneClaims = artefact.claim_difference?.gone ?? [];
const goneIndexOob = goneClaims.filter((c) => c.rule === 'INDEX-OOB');
const claimKeyOf = (c) => `${c.project}|${c.file}|${c.line}`;
// The index's lower bound, read out of the evidence.  An evidence of another
// shape counts as "may be negative": a claim the check cannot read is a claim
// it must not say the repair silenced.
const indexMayBeNegative = (c) => {
  const p = parseEvidence(c.evidence);
  return p === null || p.il < 0;
};
check(
  'not one claim the repair took back is one whose index may be negative',
  goneIndexOob.length > 0 && goneIndexOob.every((c) => !indexMayBeNegative(c)),
  `${goneIndexOob.length} claim(s) taken back; ${goneIndexOob.filter((c) => indexMayBeNegative(c)).length} of them have an index that may be negative`,
);

// AND THE TWO LISTS PARTITION THE ARRIVED CLAIMS.  Every INDEX-OOB claim the
// projects that arrived made is either one the repair took back, or one whose
// index may be negative -- the one the repair had to KEEP, because the read
// really can be negative.  A claim that is neither would be a claim the two
// lists the record measured apart do not account for.
const goneIndexOobKeys = new Set(goneIndexOob.map((c) => claimKeyOf(c)));
const arrivedIndexOob = (artefact.arrived_claims_before ?? []).filter((c) => c.rule === 'INDEX-OOB');
const arrivedKept = arrivedIndexOob.filter((c) => !goneIndexOobKeys.has(claimKeyOf(c)));
check(
  'every INDEX-OOB claim the projects that arrived made is either one the repair took back, or one whose index may be negative',
  arrivedIndexOob.length > 0 &&
    arrivedIndexOob.every((c) => goneIndexOobKeys.has(claimKeyOf(c)) || indexMayBeNegative(c)),
  `${arrivedIndexOob.length} claim(s): ${arrivedIndexOob.length - arrivedKept.length} taken back, ${arrivedKept.length} kept; the kept ones whose index may be negative: ${arrivedKept.filter((c) => indexMayBeNegative(c)).length}; neither: ${arrivedIndexOob
    .filter((c) => !goneIndexOobKeys.has(claimKeyOf(c)) && !indexMayBeNegative(c))
    .map((c) => `${c.project}/${c.file}:${c.line}`)
    .join(', ')}`,
);

// AND THE RECORD'S OWN ACCOUNT OF THE REPAIR AGREES WITH THE CLAIM
// DIFFERENCE IT WAS MEASURED FROM, and of where those claims sat.  A repair
// block that says something else is a block nobody can check.
const repairBlock = artefact.repair ?? {};
const derivedGoneBuckets = {};
for (const c of goneIndexOob) {
  const v = classify(c.evidence);
  derivedGoneBuckets[v] = (derivedGoneBuckets[v] ?? 0) + 1;
}
const sameCounters = (a, b) => {
  const ka = Object.keys(a ?? {});
  const kb = Object.keys(b ?? {});
  return ka.length === kb.length && ka.every((k) => a[k] === b[k]);
};
const countByRule = (claims) => {
  const out = {};
  for (const c of claims) out[c.rule] = (out[c.rule] ?? 0) + 1;
  return out;
};
check(
  "the record's account of the repair agrees with the claim difference it was measured from",
  repairBlock.taken_back === goneClaims.length &&
    repairBlock.made === (artefact.claim_difference?.added ?? []).length &&
    sameCounters(repairBlock.by_rule, countByRule(goneClaims)),
  `the record says ${repairBlock.taken_back} taken back and ${repairBlock.made} made; the difference says ${goneClaims.length} and ${(artefact.claim_difference?.added ?? []).length}`,
);
check(
  "the record's account of where the claims the repair took back sat is re-derived from the committed evidence",
  sameCounters(repairBlock.by_bucket, derivedGoneBuckets),
  `the record says ${JSON.stringify(repairBlock.by_bucket ?? {})}; the evidence yields ${JSON.stringify(derivedGoneBuckets)}`,
);

// The ADJUDICATION.  A verdict is a JUDGEMENT and not a measurement: it is
// the one thing about the corpus that cannot be re-derived by running
// something.  It can still be RE-COUNTED against the claims the sweep made,
// and that is what makes the document's "four of the eleven are false
// positives" a number somebody checked instead of a number somebody typed.
//
// The adjudication is committed as data -- one entry per DISTINCT claim, with
// the number of claims it covers -- so the check can ask three questions of
// it: does it cover every claim the arrived projects made, does it add up,
// and does every judgement say why.
const adjudication = artefact.arrived_verdicts ?? [];
const arrivedClaimKeys = new Map();
for (const c of artefact.arrived_claims ?? []) {
  const k = `${c.project}|${c.rule}|${c.file}|${c.line}`;
  arrivedClaimKeys.set(k, (arrivedClaimKeys.get(k) ?? 0) + 1);
}
const verdictKeys = new Map();
for (const v of adjudication) {
  const k = `${v.project}|${v.rule}|${v.file}|${v.line}`;
  verdictKeys.set(k, (verdictKeys.get(k) ?? 0) + v.claims);
}
const uncovered = [...arrivedClaimKeys.keys()].filter((k) => !verdictKeys.has(k));
const notMade = [...verdictKeys.keys()].filter((k) => !arrivedClaimKeys.has(k));
const miscounted = [...verdictKeys.keys()].filter(
  (k) => arrivedClaimKeys.has(k) && arrivedClaimKeys.get(k) !== verdictKeys.get(k),
);
check(
  'the adjudication covers every claim the projects that arrived made, one for one',
  adjudication.length > 0 && uncovered.length === 0 && notMade.length === 0 && miscounted.length === 0,
  `${adjudication.length} verdict(s) over ${arrivedClaimKeys.size} distinct claim(s); not covered: ${uncovered.join(', ')}; not made: ${notMade.join(', ')}; miscounted: ${miscounted.join(', ')}`,
);
const verdictClaims = adjudication.reduce((a, v) => a + v.claims, 0);
const verdictTrue = adjudication
  .filter((v) => v.verdict === 'true')
  .reduce((a, v) => a + v.claims, 0);
const verdictFalse = adjudication
  .filter((v) => v.verdict === 'false-positive')
  .reduce((a, v) => a + v.claims, 0);
check(
  'the adjudication adds up, and every judgement says why',
  verdictClaims === (artefact.arrived_claims ?? []).length &&
    verdictTrue + verdictFalse === verdictClaims &&
    adjudication.every(
      (v) =>
        (v.verdict === 'true' || v.verdict === 'false-positive') &&
        typeof v.reason === 'string' &&
        v.reason.trim().length >= 20,
    ),
  `${verdictClaims} claim(s) judged: ${verdictTrue} true, ${verdictFalse} false positive`,
);
check(
  'the record\'s verdict counts are the ones the adjudication yields',
  artefact.arrived_verdict_counts?.claims === verdictClaims &&
    artefact.arrived_verdict_counts?.true === verdictTrue &&
    artefact.arrived_verdict_counts?.false_positive === verdictFalse,
  `the adjudication yields ${verdictClaims}/${verdictTrue}/${verdictFalse}, the record says ${JSON.stringify(artefact.arrived_verdict_counts)}`,
);
const verdictPair = `${verdictFalse} of the ${verdictClaims}`;
check(
  'the document publishes the adjudication in prose, with the measured numbers',
  flatten(md).includes(flatten(verdictPair)),
  `the document must say "${verdictPair}"`,
);
check(
  'the README publishes the adjudication in prose, with the measured numbers',
  flatten(readme).includes(flatten(verdictPair)),
  `the README must say "${verdictPair}"`,
);

// The prose is what a reader reads.  The table is checked above; the SENTENCE
// that carries the number in the document and in the README is checked here,
// because a record whose prose drifts from its table is a record that cannot
// be acted on.
const repair = artefact.repair ?? {};
const repairPair = `${repair.taken_back} of the ${repair.before_findings}`;
const repairIndexOob = `${repair.by_rule?.['INDEX-OOB']} INDEX-OOB`;
const repairTaintIndex = `${repair.by_rule?.['TAINT-INDEX']} TAINT-INDEX`;
const repairBuckets = repair.by_bucket ?? {};
const repairFrom = {
  named: `${repairBuckets.refutable ?? 0} from the class the open item named`,
  missed: `${repairBuckets.derivedFromLength ?? 0} from the shape the predicate could not reach`,
  bounded: `${repairBuckets.lengthAlreadyBounded ?? 0} whose length lower bound was already above 0`,
};
for (const [where, text] of [
  ['the document', md],
  ['the README', readme],
]) {
  check(
    `${where} publishes the repair in prose, with the measured numbers`,
    flatten(text).includes(flatten(repairPair)),
    `it must say "${repairPair}"`,
  );
  check(
    `${where} publishes the repair's families, with the measured numbers`,
    flatten(text).includes(flatten(repairIndexOob)) &&
      flatten(text).includes(flatten(repairTaintIndex)),
    `it must say "${repairIndexOob}" and "${repairTaintIndex}"`,
  );
  check(
    `${where} publishes where the claims the repair took back sat, with the measured numbers`,
    flatten(text).includes(flatten(repairFrom.named)) &&
      flatten(text).includes(flatten(repairFrom.missed)) &&
      flatten(text).includes(flatten(repairFrom.bounded)),
    `it must say "${repairFrom.named}", "${repairFrom.missed}" and "${repairFrom.bounded}"`,
  );
}

// AND THE OPEN ITEM'S COUNT IS IN THE PROSE OF BOTH DOCUMENTS TOO.  It is the
// number a reader acts on -- the claims the corpus still carries that the open
// item named -- so it is checked in the sentence that carries it, not only in
// the table.
const openItemPair = `${refutability.buckets?.refutable} of the ${refutability.after}`;
for (const [where, text] of [
  ['the document', md],
  ['the README', readme],
]) {
  check(
    `${where} publishes the open item in prose, with the measured numbers`,
    flatten(text).includes(flatten(openItemPair)),
    `it must say "${openItemPair}"`,
  );
}

// --- the claims that changed, listed ----------------------------------------
//
// The counts are checked above, in the rows the measurement carries.  The
// LIST is checked here: the document names every claim the repairs took back
// and every claim they made, and names nothing else.  A list that drifts
// from the measurement is a list that cannot be acted on.
const changedSection = '6. THE CLAIMS THAT CHANGED';
const changedTable = tables.get(changedSection) ?? new Map();
const goneKeys = new Set(
  (artefact.claim_difference?.gone ?? []).map((c) => `${c.rule} ${c.project}/${c.file}:${c.line}`),
);
const addedKeys = new Set(
  (artefact.claim_difference?.added ?? []).map((c) => `${c.rule} ${c.project}/${c.file}:${c.line}`),
);
check(
  'the document lists every claim the repairs took back',
  [...goneKeys].every((k) => changedTable.has(k)),
  [...goneKeys].filter((k) => !changedTable.has(k)).join(' | '),
);
check(
  'the document lists every claim the repairs made',
  [...addedKeys].every((k) => changedTable.has(k)),
  [...addedKeys].filter((k) => !changedTable.has(k)).join(' | '),
);
check(
  'the document lists no claim the measurement does not have',
  [...changedTable.keys()].every((k) => goneKeys.has(k) || addedKeys.has(k)),
  [...changedTable.keys()].filter((k) => !goneKeys.has(k) && !addedKeys.has(k)).join(' | '),
);
check(
  'the document lists every changed claim, duplicates included',
  (rowCounts.get(changedSection) ?? 0) ===
    (artefact.claim_difference?.gone?.length ?? 0) + (artefact.claim_difference?.added?.length ?? 0),
  `the document lists ${rowCounts.get(changedSection) ?? 0}, the measurement has ${(artefact.claim_difference?.gone?.length ?? 0) + (artefact.claim_difference?.added?.length ?? 0)}`,
);

// --- the probes, re-measured --------------------------------------------------
//
// This is the part that can be falsified: the probe sources are written out
// and analysed again, and the claims they produce are compared with the ones
// the record says they produced.  A repair that changes what the analyser says
// about these shapes makes this go red -- and the RECORD is then what has to
// be corrected, because a record that no longer says what the tool does is
// not evidence of anything.
const probes = measureProbes();
// THE RETIRED CLAIMS.  The record is a measurement of the tree of 2026-12-10
// and stays frozen.  One later rule change takes a claim back: round 12 (0.1.51)
// S2 -- an observed index that is inside the modelled array is not a violation
// finding, so the observed-in-range `TAINT-INDEX-RANGE` row is no longer
// emitted at all.  The claim the record made that the rule retires is NAMED
// here, with its rule and line, and every other claim the record made must
// still be made by the analyser, exactly.  A retirement that does not match a
// recorded claim is an error, not an allowance.
const RETIRED_PROBE_CLAIMS = {
  p5_int32_operand: [
    {
      rule: 'TAINT-INDEX-RANGE',
      line: 10,
      since: '0.1.51',
      why: 'S2 (round 12): an observed in-range index is no longer a finding',
    },
  ],
};
for (const p of artefact.probes ?? []) {
  const claims = probes[p.name] ?? [];
  // The COUNT is not enough.  A probe whose claims stay the same number but
  // MOVE -- to another line, or under another rule -- is a probe whose
  // verdict changed, and a count-only comparison cannot see it.  MEASURED on
  // this tree: the recorded lines of p2_while_guard were [11,12] while the
  // probe source in this file produces [12,13], and the count was 2 in both
  // cases -- so the count-only check was green over a stale record.
  const sorted = (xs) => [...xs].sort();
  const recordPairs = (p.rules ?? []).map((r, i) => ({
    rule: r,
    line: String((p.lines ?? [])[i] ?? ''),
  }));
  const retired = RETIRED_PROBE_CLAIMS[p.name] ?? [];
  let retiredOk = true;
  for (const r of retired) {
    const i = recordPairs.findIndex((e) => e.rule === r.rule && e.line === String(r.line));
    if (i < 0) retiredOk = false;
    else recordPairs.splice(i, 1);
  }
  const measuredPairs = claims.map((c) => ({ rule: c.rule, line: String(c.line) }));
  const sameCount = claims.length === p.claims - retired.length;
  const sameRules =
    JSON.stringify(sorted(claims.map((c) => c.rule))) ===
    JSON.stringify(sorted(recordPairs.map((e) => e.rule)));
  const sameLines =
    JSON.stringify(sorted(measuredPairs.map((e) => e.line))) ===
    JSON.stringify(sorted(recordPairs.map((e) => e.line)));
  const same = retiredOk && sameCount && sameRules && sameLines;
  check(
    `the probe ${p.name} still makes the claims the record says it makes`,
    same,
    same
      ? ''
      : `the record says ${p.claims} claim(s) with rules [${(p.rules ?? []).join(', ')}] at lines [${(p.lines ?? []).join(', ')}] (retired: ${retired.map((r) => `${r.rule}@${r.line} since ${r.since}`).join(', ') || 'none'}), the analyser made ${claims.length} claim(s) with rules [${claims.map((c) => c.rule).join(', ')}] at lines [${claims.map((c) => c.line).join(', ')}]`,
  );
}

// --- the CONTROL -------------------------------------------------------------
//
// The family is not dead.  A repair that silenced it would be a repair that
// stopped saying anything at all, and this is what says so.
const control = probes['p4_control_out_of_bounds'] ?? [];
check(
  'the CONTROL still fires: the analyser still reports an index that really is out of bounds',
  control.some((c) => c.rule === 'INDEX-OOB'),
  `${control.length} claim(s): ${control.map((c) => `${c.rule} at line ${c.line}`).join(', ')}`,
);

// The CONTROL for the SECOND shape: the same length whose lower bound is
// above 0, and an index that really is out of bounds.  A repair that silenced
// the claims in that shape would silence this one too, and this is what says
// so.
const control2 = probes['p7_control_guarded_length'] ?? [];
check(
  'the CONTROL for the second shape still fires: an index that really is out of bounds, with the length\'s lower bound above 0',
  control2.some((c) => c.rule === 'INDEX-OOB'),
  `${control2.length} claim(s): ${control2.map((c) => `${c.rule} at line ${c.line}`).join(', ')}`,
);

// The SECOND SHAPE IS LIVE.  The open item's predicate names the claims whose
// length's lower bound is 0; the shape the predicate MISSES is the one whose
// length's lower bound is already above 0, and the analyser must still report
// it -- otherwise there is nothing to repair.
// THE SHAPE THE PREDICATE MISSED IS SILENT NOW.  The open item's predicate
// named the claims whose length's lower bound is 0; the shape the predicate
// MISSED is the one whose length's lower bound is already above 0, and it was
// the one a repair written to the predicate alone would have left behind.  The
// repair followed the guard, so the analyser does not report it any more --
// and the CONTROL above still fires, which is what says the family is not
// dead.
const secondShape = probes['p6_guarded_length'] ?? [];
check(
  "the shape the open item's predicate missed is silent now: the repair took it back",
  secondShape.length === 0,
  secondShape.length === 0
    ? 'the analyser makes no claim about it'
    : `the analyser still makes ${secondShape.length} claim(s): ${secondShape.map((c) => `${c.rule} at line ${c.line}`).join(', ')}`,
);
check(
  'the shape the open item\'s predicate missed is gone: nothing of it is left to check',
  secondShape.length === 0,
  secondShape.length === 0 ? '' : 'the shape still makes claims',
);
// --- the corpus, compared ----------------------------------------------------
//
// THE DRIFT CHECK, and it is out of band ON PURPOSE.  The corpus is not in
// this repository, so the census the record publishes can only be compared
// with a corpus that is PRESENT -- and the gate runs where it is not, and the
// CI runs where it is not.  So the comparison is a MODE of this check, not a
// gate step: `node scripts/qa/workbuddy_corpus_check.mjs --corpus
// D:/src/WorkBuddy`.
//
// THE THREE VERDICTS, as everywhere: the corpus is not there -> UNKNOWN (2);
// the corpus is there and it has MOVED -> FAIL (1); the corpus is there and it
// has not moved -> pass (0).
const CORPUS_ARG = argOf('--corpus', '');
if (CORPUS_ARG) {
  const corpusDir = resolve(CORPUS_ARG);
  if (!existsSync(corpusDir)) {
    console.log('');
    console.log(`UNKNOWN: the corpus is not at ${corpusDir}; the census cannot be compared.`);
    console.log(`${checks - failures}/${checks} checked, and the corpus is UNKNOWN`);
    process.exit(2);
  }
  const censusOut = join(root, '_build', 'qa', 'corpus_census_now.json');
  const run = spawnSync(
    process.execPath,
    [
      join(root, 'scripts', 'qa', 'workbuddy_measure.mjs'),
      '--census-only',
      '--corpus',
      corpusDir,
      '--out',
      censusOut,
    ],
    { cwd: root, encoding: 'utf8', timeout: 600000, maxBuffer: 64 * 1024 * 1024 },
  );
  if (run.status !== 0) {
    console.log('');
    console.log(`UNKNOWN: the census could not be taken (exit ${run.status}); ${run.stderr ?? ''}`);
    process.exit(2);
  }
  const live = JSON.parse(readFileSync(censusOut, 'utf8')).census;
  const liveFingerprint = fingerprintOf(live.rows);
  const same =
    liveFingerprint === artefact.now?.fingerprint &&
    live.projects === census.projects &&
    live.modules === census.modules &&
    live.mbtFiles === census.mbtFiles;
  check(
    'the corpus is still the corpus the record measured',
    same,
    same
      ? `${live.projects} project(s), ${live.mbtFiles} .mbt file(s), fingerprint ${liveFingerprint}`
      : `the corpus now holds ${live.projects} project(s) and ${live.mbtFiles} .mbt file(s) (fingerprint ${liveFingerprint}); the record says ${census.projects} and ${census.mbtFiles} (fingerprint ${artefact.now?.fingerprint})`,
  );
  if (!same) {
    const was = new Map(censusRows.map((r) => [r.project, r.mbt]));
    const now = new Map(live.rows.map((r) => [r.project, r.mbt]));
    const added = [...now.keys()].filter((p) => !was.has(p));
    const gone = [...was.keys()].filter((p) => !now.has(p));
    const moved = [...now.keys()].filter((p) => was.has(p) && was.get(p) !== now.get(p));
    if (added.length) console.log(`  arrived: ${added.join(', ')}`);
    if (gone.length) console.log(`  left:    ${gone.join(', ')}`);
    if (moved.length) {
      console.log('  changed:');
      for (const p of moved) console.log(`    ${p}: ${was.get(p)} -> ${now.get(p)} .mbt file(s)`);
    }
  }
}

console.log(`${checks - failures}/${checks} checked`);
process.exit(failures === 0 ? 0 : 1);
