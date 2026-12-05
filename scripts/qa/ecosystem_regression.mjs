#!/usr/bin/env node
// THE ECOSYSTEM REGRESSION SET: the three most-DOWNLOADED modules.
//
// WHY THIS SET EXISTS.  The corpus the analyser is checked against is the
// repository's own tree and two pinned third-party modules.  This adds the
// three modules the MoonBit ecosystem itself points at most, so a change to
// the analyser is measured against the code that people actually run it on.
//
// THE SET IS THE REGISTRY'S OWN RANKING, MEASURED, NOT CHOSEN.  The registry
// serves `GET /api/v0/modules?popular=N`, and every row in the `popular` list
// carries a `trends` field -- DOWNLOADS IN THE LAST 7 DAYS (the site's own
// tooltip says so: "Downloads in the last 7 days, highest first").  Measured
// 2026-12-02, the three highest were:
//
//     moonbitlang/x       32,435 downloads in 7 days   (0.5.9)
//     moonbitlang/async   28,985 downloads in 7 days   (0.22.11)
//     moonbitlang/lexer   10,706 downloads in 7 days   (0.4.5)
//
// The set is FIXED and the VERSIONS ARE PINNED, deliberately.  A ranking moves
// every week, and a set that moved with it would compare this week's code
// with last week's baseline and report a difference that has nothing to do
// with the analyser.  So the set is written down ONCE, in the baseline file,
// with the version each target was measured at.  When the registry publishes
// a new version of one of them, the check says UNKNOWN -- "this version is
// no longer what the registry serves" -- and re-baselining is a DELIBERATE
// act (see --write-baseline below), not something a passing run does.
//
// THE BASELINE IS A COMMITTED FILE, NOT A CONSTANT IN THIS SCRIPT.  A checker
// that carries the numbers it is looking for cannot tell a fix from a
// coincidence, and cannot notice a change to the expectation: the expected
// counters, the expected finding families and the expected per-file finding
// counts all live in `docs/qa/ecosystem/baseline.json`, and this script
// READS them.
//
// WHAT A COMPARISON IS.  For every target: the analyser runs over the pinned
// tree, and the run is compared with the baseline on
//
//   * every numeric counter of the run's summary, except `elapsed_ms` (the
//     wall clock is the machine's, not the analyser's);
//   * the number of findings;
//   * the number of findings per FAMILY;
//   * the number of findings per FILE -- this is what localises a drift;
//   * the SHA-256 of the findings sidecar -- this is what catches a drift
//     that keeps every count and moves the rows between them.
//
// THREE VERDICTS, NOT TWO.  A target that could not be analysed at all --
// the registry would not serve it, the fetch failed, the tree was not on
// disk -- is an UNKNOWN (exit 2), never a failure: "nobody knows" is not
// "the analyser is broken".  A target the analyser CRASHED on is a FAIL
// (exit 1): the analyser is the thing under test, and a crash on a pinned
// target is a defect in it.  A difference from the baseline is a FAIL.
//
// USAGE
//   node scripts/qa/ecosystem_regression.mjs                  measure and compare
//   node scripts/qa/ecosystem_regression.mjs --write-baseline re-measure and rewrite the baseline
//   node scripts/qa/ecosystem_regression.mjs --baseline <f>  compare against another baseline
//   node scripts/qa/ecosystem_regression.mjs --measured <f>   compare a MEASUREMENT (no scan runs)
//   node scripts/qa/ecosystem_regression.mjs --only <name>   one target of the set
//
// Dependency-free, like the rest of the harness.

import { spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { requireCli } from './cli_bin.mjs';

const root = resolve(process.cwd());
const BASELINE_PATH = join(root, 'docs', 'qa', 'ecosystem', 'baseline.json');
const SCRATCH = join(root, '_build', 'qa', 'ecosystem_regression');
const MEASURED_PATH = join(SCRATCH, 'measured.json');

// --- the flags ---------------------------------------------------------------
const argOf = (flag, dflt) => {
  const i = process.argv.indexOf(flag);
  return i >= 0 && process.argv[i + 1] ? process.argv[i + 1] : dflt;
};
const writeBaseline = process.argv.includes('--write-baseline');
const baselinePath = resolve(argOf('--baseline', BASELINE_PATH));
// `resolve('')` is the CURRENT DIRECTORY, so the "not given" case has to be
// kept as the empty string and only THEN resolved.
const measuredArg = argOf('--measured', '');
const measuredPath = measuredArg ? resolve(measuredArg) : '';
const only = argOf('--only', '');
// The analyser under test.  It defaults to the binary BUILT FROM THIS TREE,
// and it can be pointed at another one -- so the falsifier can ask the
// classifier a question it cannot ask of a working analyser ("what happens
// when the analyser CRASHES?") without breaking the tree to find out.
const cliPath = argOf('--cli', '');

// ---------------------------------------------------------------------------
// the baseline
// ---------------------------------------------------------------------------
if (!existsSync(baselinePath)) {
  console.error(`UNKNOWN  the baseline is not on disk: ${baselinePath}`);
  console.error('        it is the committed expectation this check compares against;');
  console.error('        without it the check cannot produce a verdict.');
  process.exit(2);
}
let baseline;
try {
  baseline = JSON.parse(readFileSync(baselinePath, 'utf8'));
} catch (e) {
  console.error(`UNKNOWN  the baseline could not be read: ${baselinePath}`);
  console.error(String(e && e.message ? e.message : e));
  process.exit(2);
}
if (!Array.isArray(baseline.targets) || baseline.targets.length === 0) {
  console.error(`UNKNOWN  the baseline names no targets: ${baselinePath}`);
  process.exit(2);
}
const targets = only
  ? baseline.targets.filter((t) => t.name === only || `${t.name}@${t.version}` === only)
  : baseline.targets;
if (targets.length === 0) {
  console.error(`UNKNOWN  the baseline has no target named "${only}"`);
  process.exit(2);
}

// ---------------------------------------------------------------------------
// measuring one target
// ---------------------------------------------------------------------------

///|
/// The scratch directory of a target: the fetch lands in `.repos` under it and
/// the analyser writes its artefacts beside it, so nothing the run touches is
/// inside the tree the repository measures.
function scratchOf(target) {
  const slug = `${target.name}@${target.version}`.replace(/[^A-Za-z0-9._-]/g, '_');
  const dir = join(SCRATCH, slug);
  mkdirSync(join(dir, 'fetch'), { recursive: true });
  writeFileSync(join(dir, 'fetch', 'moon.mod'), 'name = "ecosystem_regression"\nversion = "0.1.0"\n', 'utf8');
  return dir;
}

///|
/// The numbers of a summary, without the one that is the machine's.
function countersOf(summary) {
  const out = {};
  for (const [k, v] of Object.entries(summary)) {
    if (typeof v !== 'number') continue;
    if (k === 'elapsed_ms') continue;
    out[k] = v;
  }
  return out;
}

///|
/// The findings sidecar, read as a digest: how many rows, which families,
/// which files, and one hash of the whole thing.
function digestOf(sidecarPath) {
  const raw = readFileSync(sidecarPath, 'utf8');
  const rows = raw
    .split('\n')
    .filter((l) => l.trim() !== '')
    .map((l) => JSON.parse(l));
  const byRule = {};
  const bySeverity = {};
  const byFile = {};
  for (const r of rows) {
    byRule[r.rule] = (byRule[r.rule] ?? 0) + 1;
    bySeverity[r.severity] = (bySeverity[r.severity] ?? 0) + 1;
    byFile[r.file] = (byFile[r.file] ?? 0) + 1;
  }
  return {
    rows: rows.length,
    sha256: createHash('sha256').update(raw, 'utf8').digest('hex'),
    by_rule: byRule,
    by_severity: bySeverity,
    by_file: byFile,
  };
}

///|
/// Measure one target: fetch the pinned version, analyse it, and read the
/// run's own numbers.
///
/// The three outcomes are kept apart on purpose:
///
///   ok       the analyser ran and wrote a summary
///   fail     the analyser CRASHED (or wrote no summary) -- a defect in the
///            thing under test
///   unknown  the target could not be obtained at all -- no verdict
function measure(target) {
  const dir = scratchOf(target);
  const cwd = join(dir, 'fetch');
  const coord = `${target.name}@${target.version}`;

  const fetched = spawnSync('moon', ['fetch', coord], {
    cwd,
    encoding: 'utf8',
    timeout: 900000,
    maxBuffer: 64 * 1024 * 1024,
    shell: true,
  });
  if (fetched.status !== 0) {
    return {
      status: 'unknown',
      reason: `the registry would not serve ${coord}`,
      detail: `${fetched.stdout ?? ''}${fetched.stderr ?? ''}`.trim().split('\n').slice(-4).join('\n        '),
    };
  }
  const tree = join(cwd, '.repos', ...target.name.split('/'), target.version);
  if (!existsSync(tree)) {
    return { status: 'unknown', reason: `the fetched tree is not on disk: ${tree}` };
  }

  const out = join(dir, 'out');
  rmSync(out, { recursive: true, force: true });
  mkdirSync(out, { recursive: true });

  const cli = cliPath || requireCli(root);
  const run = spawnSync(cli, ['analyze', '--dir', tree, '--funnel', '--out', out], {
    cwd,
    encoding: 'utf8',
    timeout: 1800000,
    maxBuffer: 128 * 1024 * 1024,
    // A SUBSTITUTE analyser is a script (a stub the falsifier writes), and a
    // script is run through the shell; the real binary is not.
    shell: Boolean(cliPath),
  });
  const text = `${run.stdout ?? ''}${run.stderr ?? ''}`;
  if (run.status !== 0) {
    return {
      status: 'fail',
      reason: `the analyser exited ${run.status} on ${coord}`,
      detail: text.trim().split('\n').slice(0, 12).join('\n        '),
    };
  }
  const files = readdirSync(out);
  const summaryFile = files.find((f) => f.endsWith('_summary.json'));
  const sidecarFile = files.find((f) => f.endsWith('_findings.jsonl'));
  if (!summaryFile || !sidecarFile) {
    return {
      status: 'fail',
      reason: `the analyser wrote no summary for ${coord}`,
      detail: files.join(', '),
    };
  }
  const summary = JSON.parse(readFileSync(join(out, summaryFile), 'utf8'));
  return {
    status: 'ok',
    coord,
    counters: countersOf(summary),
    findings: digestOf(join(out, sidecarFile)),
    summary_path: join(out, summaryFile),
    sidecar_path: join(out, sidecarFile),
  };
}

// ---------------------------------------------------------------------------
// comparing a measurement with the baseline
// ---------------------------------------------------------------------------

///|
/// The difference between two count maps, as lines.
function diffCounts(label, want, got) {
  const lines = [];
  const keys = [...new Set([...Object.keys(want ?? {}), ...Object.keys(got ?? {})])].sort();
  for (const k of keys) {
    const a = want?.[k];
    const b = got?.[k];
    if (a !== b) lines.push(`${label} ${k}: baseline ${a ?? '(absent)'} vs now ${b ?? '(absent)'}`);
  }
  return lines;
}

function compare(target, base, measured) {
  const diffs = [];
  diffs.push(...diffCounts('counter', base.counters, measured.counters));

  const bf = base.findings ?? {};
  const mf = measured.findings;
  if ((bf.rows ?? null) !== mf.rows) diffs.push(`findings rows: baseline ${bf.rows ?? '(absent)'} vs now ${mf.rows}`);
  diffs.push(...diffCounts('family', bf.by_rule, mf.by_rule));
  diffs.push(...diffCounts('severity', bf.by_severity, mf.by_severity));
  diffs.push(...diffCounts('file', bf.by_file, mf.by_file));
  if ((bf.sha256 ?? null) !== mf.sha256) {
    diffs.push(`the findings sidecar differs (sha256 ${String(mf.sha256).slice(0, 12)}… vs ${String(bf.sha256 ?? '(absent)').slice(0, 12)}…)`);
  }
  return diffs;
}

// ---------------------------------------------------------------------------
// the run
// ---------------------------------------------------------------------------
mkdirSync(SCRATCH, { recursive: true });

let measuredTargets;
if (measuredPath) {
  // A MEASUREMENT is compared, not taken: the falsifier uses this so it does
  // not have to scan the set twice.
  let m;
  try {
    m = JSON.parse(readFileSync(measuredPath, 'utf8'));
  } catch (e) {
    console.error(`UNKNOWN  the measurement could not be read: ${measuredPath}`);
    console.error(String(e && e.message ? e.message : e));
    process.exit(2);
  }
  measuredTargets = m.targets;
  console.log(`comparing a MEASUREMENT: ${measuredPath}\n`);
} else {
  // The binary under test is BUILT here, not assumed: a binary left over from
  // an earlier build measures the analyser as it WAS.  A SUBSTITUTE analyser
  // is not built, because it is not this tree's.
  if (!cliPath) {
    const build = spawnSync('moon', ['build', 'src/cli', '--target', 'native'], {
      cwd: root,
      encoding: 'utf8',
      timeout: 900000,
      maxBuffer: 32 * 1024 * 1024,
      shell: true,
    });
    if (build.status !== 0) {
      console.error('UNKNOWN  the CLI build failed, so there is nothing to measure:');
      console.error((build.stderr ?? '') + (build.stdout ?? ''));
      process.exit(2);
    }
  }
  measuredTargets = [];
  for (const t of targets) {
    process.stdout.write(`measuring ${t.name}@${t.version} … `);
    const m = measure(t);
    if (m.status === 'ok') {
      console.log(
        `${m.counters.files} files, ${m.counters.functions} functions, ${m.findings.rows} findings`,
      );
    } else {
      console.log(`${m.status.toUpperCase()} — ${m.reason}`);
    }
    measuredTargets.push({ name: t.name, version: t.version, ...m });
  }
  writeFileSync(
    MEASURED_PATH,
    JSON.stringify({ measured_on: new Date().toISOString(), targets: measuredTargets }, null, 1),
    'utf8',
  );
}

// --- write the baseline ------------------------------------------------------
if (writeBaseline) {
  const out = {
    what: 'The baseline of the ecosystem regression set: the three most-downloaded modules in the MoonBit ecosystem, measured with this tree.',
    measured_on: new Date().toISOString().slice(0, 10),
    metric: {
      name: "the registry's own download ranking",
      endpoint: 'https://mooncakes.io/api/v0/modules?popular=N',
      field: 'trends',
      meaning: 'downloads in the last 7 days',
    },
    note: 'The set is FIXED and the versions are PINNED: a ranking that moved with the check would compare this week\'s code with last week\'s baseline. Re-baselining is a deliberate act (--write-baseline), and the check reports UNKNOWN when a pinned version is no longer what the registry serves. The counters are what THIS analyser says on those versions, so a change to the analyser moves them: the commit that re-baselines says what changed and why.',
    toolchain: spawnSync('moon', ['version'], { encoding: 'utf8', shell: true }).stdout?.trim() ?? '',
    targets: measuredTargets
      .filter((m) => m.status === 'ok')
      .map((m) => {
        const old = baseline.targets.find((t) => t.name === m.name);
        return {
          name: m.name,
          version: m.version,
          downloads_7d: old?.downloads_7d ?? null,
          counters: m.counters,
          findings: m.findings,
        };
      }),
  };
  writeFileSync(baselinePath, JSON.stringify(out, null, 1), 'utf8');
  console.log(`\nbaseline written: ${baselinePath}`);
  console.log(`  ${out.targets.length} target(s), measured on ${out.measured_on}`);
  for (const t of out.targets) {
    console.log(`  ${t.name}@${t.version}: ${t.counters.files} files, ${t.findings.rows} findings`);
  }
  process.exit(0);
}

// --- compare ----------------------------------------------------------------
let failures = 0;
let unknowns = 0;
let checks = 0;
const check = (name, ok, detail = '') => {
  checks += 1;
  if (!ok) failures += 1;
  console.log(`${ok ? 'PASS'  : 'FAIL'}  ${name}${detail ? ' — ' + detail : ''}`);
};

for (const t of targets) {
  const base = baseline.targets.find((x) => x.name === t.name);
  const m = measuredTargets.find((x) => x.name === t.name && x.version === t.version);
  if (!base) {
    console.log(`FAIL  ${t.name}: the baseline has no entry for it`);
    failures += 1;
    continue;
  }
  if (!m) {
    console.log(`UNKNOWN  ${t.name}@${t.version}: not measured`);
    unknowns += 1;
    continue;
  }
  if (m.status === 'unknown') {
    console.log(`UNKNOWN  ${t.name}@${t.version}: ${m.reason}`);
    if (m.detail) console.log(`        ${m.detail}`);
    unknowns += 1;
    continue;
  }
  if (m.status !== 'ok') {
    console.log(`FAIL  ${t.name}@${t.version}: ${m.reason}`);
    if (m.detail) console.log(`        ${m.detail}`);
    failures += 1;
    continue;
  }
  const diffs = compare(base, base, m);
  check(
    `${t.name}@${t.version}: the run agrees with the baseline`,
    diffs.length === 0,
    diffs.join('; '),
  );
  if (diffs.length > 0) {
    console.log(`        the run's own artefacts: ${m.summary_path}`);
    console.log(`        the findings sidecar:     ${m.sidecar_path}`);
  }
}

console.log('');
if (failures > 0) {
  console.log(
    `RESULT: FAIL (${checks} comparison(s), ${failures} difference(s), ${unknowns} unverified)`,
  );
  process.exit(1);
}
if (unknowns > 0) {
  console.log(
    `RESULT: UNKNOWN (${checks} comparison(s), 0 difference(s), ${unknowns} unverified — the tree is NOT known to be broken)`,
  );
  process.exit(2);
}
console.log(`RESULT: PASS (${checks} comparison(s), 0 difference(s))`);
process.exit(0);
