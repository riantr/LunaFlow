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
// Two modes:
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
// record could not be checked at all (the CLI was never built).
//
// Dependency-free, like the rest of the harness.

import { spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { requireCli } from './cli_bin.mjs';

const root = resolve(process.cwd());

function argOf(name, fallback) {
  const i = process.argv.indexOf(name);
  return i >= 0 && process.argv[i + 1] ? process.argv[i + 1] : fallback;
}

const RECORDING = process.argv.includes('--record');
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
function classify(evidence) {
  const m = /index \[(-?\d+),(-?\d+)\] vs length \[(-?\d+),(-?\d+)\]/.exec(evidence ?? '');
  if (!m) return 'anotherShape';
  const indexLow = Number(m[1]);
  const lengthLow = Number(m[3]);
  if (lengthLow === 0 && indexLow >= 0) return 'refutable';
  if (lengthLow > 0) return 'lengthAlreadyBounded';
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

  const member = arrived[0] ? arrived[0].project : null;
  const memberClaims = member ? diff.afterClaims.filter((c) => c.project === member) : [];
  const memberBefore = member ? diff.beforeClaims.filter((c) => c.project === member) : [];
  if (member) {
    const freshRow = fresh.after.rows.find((r) => r.project === member);
    row("4. THE PROJECT THAT ARRIVED", `${member}: .mbt files`, [freshRow ? freshRow.files : 0]);
    row("4. THE PROJECT THAT ARRIVED", `${member}: statements`, [freshRow ? freshRow.statements : 0]);
    row("4. THE PROJECT THAT ARRIVED", `${member}: steps`, [freshRow ? freshRow.steps : 0]);
    row("4. THE PROJECT THAT ARRIVED", `${member}: claims the before run made`, [memberBefore.length]);
    row("4. THE PROJECT THAT ARRIVED", `${member}: claims the after run made`, [memberClaims.length]);
    const byRule = new Map();
    for (const c of memberClaims) byRule.set(c.rule, (byRule.get(c.rule) ?? 0) + 1);
    for (const [rule, n] of [...byRule].sort((a, b) => b[1] - a[1])) {
      row("4. THE PROJECT THAT ARRIVED", `${member}: ${rule} claims`, [n]);
    }
  }

  for (const p of probeRows) {
    row('5. THE PROBES', `${p.name}: claims`, [p.claims]);
  }

  row('8. THE OPEN ITEM', 'INDEX-OOB claims the after run made', [afterIndexOob.length]);
  row('8. THE OPEN ITEM', 'claims a lower bound on the length would take back', [buckets.refutable]);
  row("8. THE OPEN ITEM", "claims whose length's lower bound is already above 0", [
    buckets.lengthAlreadyBounded,
  ]);
  row('8. THE OPEN ITEM', 'claims whose index may be negative', [buckets.indexMayBeNegative]);
  row('8. THE OPEN ITEM', 'claims whose evidence is of another shape', [buckets.anotherShape]);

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
      },
      arrived,
      left,
    },
    claim_difference: {
      granularity: 'project, rule, file, line',
      before: diff.before,
      after: diff.after,
      gone: diff.gone.map((c) => ({ rule: c.rule, project: c.project, file: c.file, line: c.line })),
      added: diff.added.map((c) => ({ rule: c.rule, project: c.project, file: c.file, line: c.line })),
    },
    new_member_claims: memberClaims.map((c) => ({
      rule: c.rule,
      project: c.project,
      file: c.file,
      line: c.line,
      evidence: c.evidence,
    })),
    refutability: {
      rule: 'INDEX-OOB',
      predicate:
        'the evidence says the length may be 0 and the index may be 0: index [lo,hi] vs length [lo,hi], length lower bound 0, index lower bound >= 0',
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
    `  the open item: ${buckets.refutable} of ${afterIndexOob.length} INDEX-OOB claim(s) a length lower bound would take back`,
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
    derived.lengthAlreadyBounded === refutability.buckets?.lengthAlreadyBounded &&
    derived.indexMayBeNegative === refutability.buckets?.indexMayBeNegative &&
    derived.anotherShape === refutability.buckets?.anotherShape,
  `the evidence yields ${JSON.stringify(derived)}, the record says ${JSON.stringify(refutability.buckets)}`,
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

// Two lists of the record meet here: the claims the project that arrived made,
// and the claims the open item is counted over.  They were measured apart --
// one from the sweep's per-project sidecars, one from the open item's own
// count -- and they have to agree, or the record says the arrived project is
// outside the class it is described as being in.
const arrivedIndexOob = (artefact.new_member_claims ?? []).filter(
  (c) => c.rule === 'INDEX-OOB',
);
const refutableKeys = new Set(
  committed
    .filter((c) => classify(c.evidence) === 'refutable')
    .map((c) => `${c.project}|${c.file}|${c.line}`),
);
check(
  'every INDEX-OOB claim the project that arrived made is in the open item\'s set',
  arrivedIndexOob.length > 0 &&
    arrivedIndexOob.every((c) => refutableKeys.has(`${c.project}|${c.file}|${c.line}`)),
  `${arrivedIndexOob.length} claim(s); ${arrivedIndexOob
    .filter((c) => !refutableKeys.has(`${c.project}|${c.file}|${c.line}`))
    .map((c) => `${c.file}:${c.line}`)
    .join(', ')} of them are not in the set`,
);

// The prose is what a reader reads.  The table is checked above; the SENTENCE
// that carries the number in the document and in the README is checked here,
// because a record whose prose drifts from its table is a record that cannot
// be acted on.
const openItem = `${refutability.buckets?.refutable} of the ${refutability.after}`;
check(
  'the document publishes the open item in prose, with the measured numbers',
  md.includes(openItem),
  `the document must say "${openItem}"`,
);
check(
  'the README publishes the open item in prose, with the measured numbers',
  readme.includes(openItem),
  `the README must say "${openItem}"`,
);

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
for (const p of artefact.probes ?? []) {
  const claims = probes[p.name] ?? [];
  // The COUNT is not enough.  A probe whose claims stay the same number but
  // MOVE -- to another line, or under another rule -- is a probe whose
  // verdict changed, and a count-only comparison cannot see it.  MEASURED on
  // this tree: the recorded lines of p2_while_guard were [11,12] while the
  // probe source in this file produces [12,13], and the count was 2 in both
  // cases -- so the count-only check was green over a stale record.
  const sorted = (xs) => [...xs].sort();
  const sameCount = claims.length === p.claims;
  const sameRules =
    JSON.stringify(sorted(claims.map((c) => c.rule))) === JSON.stringify(sorted(p.rules ?? []));
  const sameLines =
    JSON.stringify(sorted(claims.map((c) => c.line))) === JSON.stringify(sorted(p.lines ?? []));
  const same = sameCount && sameRules && sameLines;
  check(
    `the probe ${p.name} still makes the claims the record says it makes`,
    same,
    same
      ? ''
      : `the record says ${p.claims} claim(s) with rules [${(p.rules ?? []).join(', ')}] at lines [${(p.lines ?? []).join(', ')}], the analyser made ${claims.length} claim(s) with rules [${claims.map((c) => c.rule).join(', ')}] at lines [${claims.map((c) => c.line).join(', ')}]`,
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

console.log(`${checks - failures}/${checks} checked`);
process.exit(failures === 0 ? 0 : 1);
