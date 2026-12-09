// THE STRUCTURAL DRIFT CHECK: the local gate's step list against CI's.
//
// WHY THIS EXISTS.  `scripts/qa/peer_scan.mjs` was CI step 56 and was NOT one of
// the local gate's steps, so five consecutive commits reported "gate 55/55
// green" while CI was failing on that exact step.  The lists drifted once; this
// check is what makes the second time impossible.
//
// THE INVARIANT IS ONE-DIRECTIONAL, ON PURPOSE:
//
//     EVERY CHECK CI RUNS MUST ALSO BE RUN BY THE LOCAL GATE.
//
// Not equality.  A check the local gate runs and CI does not is harmless: the
// local gate is then STRICTER, and a CI green means only that CI did not measure
// that thing.  The dangerous direction is the other one -- a check that protects
// CI but not the local gate -- and that is what this asserts.
//
// THE UNIT OF COMPARISON IS THE SCRIPT, NOT THE ARGUMENT STRING.  Measured, not
// assumed: CI runs `readme_table.mjs --no-selfscan` and `moon test
// --enable-coverage` where the local gate runs `readme_table.mjs` (the FULL
// mode, which is stricter) and `moon test`.  Comparing whole command strings
// called those drift; they are not -- the same check runs, with different
// arguments.  So the comparison keys on what is invoked, and argument
// differences are REPORTED as notes for a reader to see.
//
// THE COMPARISON IS ALSO NOT A STRING MATCH ON THE RAW FILE: CI CHAINS commands
// (`size_taint && size_taint --no-build --falsify`) and uses `run: |` blocks
// with one command per line.  Both forms are split into single commands first.
//
// Usage:
//   node scripts/qa/gate_parity.mjs [--steps <f>] [--ci <f>] [--falsify]
//                                   [--ci-log <f>] [--readme <f>]
//                                   [--citation <f>] [--run-head-sha <sha>]
//                                   [--run <id>] [--write-citation]
//
//   --falsify  prove the check can go red, on COPIES -- the tracked files are
//              never touched
//   --ci-log   the log of a CI RUN.  With it, the README's gate table is
//              compared with what that run MEASURED; without it, the table is
//              only checked for shape, and the comparison is reported as not
//              made.
//   --run-head-sha  the commit the run in --ci-log was made from.  The log of
//              a run and the cells of a tree are only comparable when the run
//              IS that tree's run.
//   --run      the NUMBER of that run.  It is the other half of the citation:
//              a run nobody can name is a run nobody can read.
//   --write-citation  rewrite the citation from the measurement just made, so
//              that the tree's account of which run measured the cells is
//              re-derived and not typed.  It refuses without a log: a
//              comparison that was not made cannot be recorded.  The CI never
//              passes it -- the CI only CHECKS.
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { join } from 'node:path';
import { spawnSync } from 'node:child_process';

let checks = 0;
let failures = 0;
const check = (name, ok, detail = '') => {
  checks += 1;
  if (!ok) failures += 1;
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${detail ? '  — ' + detail : ''}`);
};
const note = (s) => console.log(`note  ${s}`);

const argOf = (flag, dflt) => {
  const i = process.argv.indexOf(flag);
  return i >= 0 && process.argv[i + 1] ? process.argv[i + 1] : dflt;
};

const STEPS_PATH = argOf('--steps', 'scripts/qa/gate-steps.json');
const CI_PATH = argOf('--ci', '.github/workflows/ci.yml');
const README_PATH = argOf('--readme', 'README.md');
const CITATION_PATH = argOf('--citation', 'docs/qa/GATE_TABLE_CITATION.json');
const CI_LOG = argOf('--ci-log', null);
const RUN_HEAD_SHA = argOf('--run-head-sha', null);
const CITATION_RUN = argOf('--run', '');
const WRITE_CITATION = process.argv.includes('--write-citation');
const falsify = process.argv.includes('--falsify');

const norm = (s) => s.replace(/\s+/g, ' ').trim();

// What a command INVOKES, independent of its arguments.
//   `node scripts/qa/x.mjs --flag`  ->  scripts/qa/x.mjs
//   `python .github/scripts/y.py`   ->  .github/scripts/y.py
//   `moon test --target wasm`       ->  moon test
//   `typos`                         ->  typos
// A command with no such identity is not a check (`moon update`, `mkdir`, the
// toolchain version probe, `tail`, ...).
function keyOf(cmd) {
  const script = /\b((?:\.github\/)?scripts\/[A-Za-z0-9_./-]+)/.exec(cmd);
  if (script) return script[1];
  const moonVerb = /^moon (check|test|fmt|build)\b/.exec(cmd);
  if (moonVerb) return `moon ${moonVerb[1]}`;
  if (/^typos$/.test(cmd)) return 'typos';
  return null;
}

// ---------------------------------------------------------------------------
function readSteps(path) {
  return JSON.parse(readFileSync(path, 'utf8')).map(norm);
}

function readCiCommands(path) {
  const lines = readFileSync(path, 'utf8').split('\n');
  const raw = [];
  for (let i = 0; i < lines.length; i++) {
    const m = /^(\s*)run:\s*(.*)$/.exec(lines[i]);
    if (!m) continue;
    const indent = m[1].length;
    const inline = m[2].trim();
    if (!(inline === '' || /^[|>]/.test(inline))) {
      raw.push(inline);
      continue;
    }
    // A `run: |` block holds ONE COMMAND PER LINE (joining them with spaces
    // produced commands that matched nothing).  A line ending in `&&` or `\`
    // continues onto the next.
    let pending = '';
    for (let j = i + 1; j < lines.length; j++) {
      const l = lines[j];
      if (l.trim() === '') continue;
      if (l.length - l.trimStart().length <= indent) break;
      const t = l.trim();
      if (t.startsWith('#')) continue;
      pending = pending === '' ? t : pending + ' ' + t;
      if (/&&\s*$/.test(pending) || /\\\s*$/.test(pending)) continue;
      raw.push(pending);
      pending = '';
    }
    if (pending !== '') raw.push(pending);
  }
  const out = [];
  for (const entry of raw) {
    for (const part of entry.split(' && ')) {
      const c = norm(part);
      if (c) out.push(c);
    }
  }
  return out;
}

// ---------------------------------------------------------------------------
function compare(steps, ciCommands) {
  const localKeys = new Map(); // key -> array of full commands
  for (const s of steps) {
    const k = keyOf(s);
    if (!k) continue;
    if (!localKeys.has(k)) localKeys.set(k, []);
    localKeys.get(k).push(s);
  }
  const ciKeyed = [];
  for (const c of ciCommands) {
    const k = keyOf(c);
    if (k) ciKeyed.push({ cmd: c, key: k });
  }
  const ciKeys = new Set(ciKeyed.map((x) => x.key));

  const missing = [...ciKeys].filter((k) => !localKeys.has(k)).sort();
  const argDiffers = [];
  for (const { cmd, key } of ciKeyed) {
    const locals = localKeys.get(key);
    if (!locals) continue;
    if (!locals.some((l) => l === cmd)) argDiffers.push({ key, ci: cmd, local: locals });
  }
  const localOnly = [...localKeys.keys()].filter((k) => !ciKeys.has(k)).sort();
  return { missing, argDiffers, localOnly, localKeys, ciKeys };
}

// ---------------------------------------------------------------------------
// THE README'S GATE TABLE, AND THE RUN IT CITES.
// ---------------------------------------------------------------------------
//
// The step list above is the gate's PLAN.  The README's gate table is what
// the gate PUBLISHED: a row per check, with the number of checks that passed.
// Those numbers were measured OUT OF BAND -- by a reader holding the log of a
// CI run -- and nothing in the tree compared them with anything.  A cell could
// read "91 passed" while the check it names said 92, and the tree would not
// have said a word about it.
//
// So the table is checked here, IN the tree:
//
//   * every row must name a command the gate or the CI actually runs -- a row
//     that names nothing is a measurement of a thing that does not happen;
//   * every number a cell publishes is compared with the number the run
//     MEASURED, when that run's log is at hand (`--ci-log`);
//   * the CITATION -- the commit and the run the README says the cells were
//     measured against -- must name a commit that is in this history, and the
//     run's log must agree with the cells.
//
// The citation is DATA (`docs/qa/GATE_TABLE_CITATION.json`), not prose: a
// number a reader can compare is a number a machine can compare, and the
// README repeats the same numbers so that a reader sees them where the claim
// is made.
//
// THE LOG IS OPTIONAL, AND ITS ABSENCE IS NOT A PASS.  Without a log the
// cells are not compared with anything, and the check says so -- it does not
// report a comparison it did not make.  The CI makes the comparison on every
// run: the second job downloads the log of the run the citation names.

const TABLE_HEADING = '### The gate, step by step';

///|
/// The README's gate table: every row's command, and the cell that publishes
/// its result.
function readGateTable(md) {
  const start = md.indexOf(TABLE_HEADING);
  if (start < 0) return null;
  const rows = [];
  let inTable = false;
  for (const line of md.slice(start).split('\n')) {
    const t = line.trim();
    if (!t.startsWith('|')) {
      if (inTable) break;
      continue;
    }
    const cells = t
      .replace(/^\|/, '')
      .replace(/\|$/, '')
      .split('|')
      .map((c) => c.trim());
    if (cells.length < 2) continue;
    if (cells.every((c) => /^:?-{2,}:?$/.test(c))) continue;
    if (cells[0] === 'Command') {
      inTable = true;
      continue;
    }
    rows.push({ cmd: cells[0].replace(/`/g, ''), cell: cells[1] });
  }
  return rows;
}

///|
/// The number a cell publishes, or null when the row publishes none.
///
/// The shape is the one the table uses everywhere: a bold "N passed".  A row
/// that says "every check agrees" or "exit 0" publishes no number, and saying
/// so is the point: a count that cannot be compared is a count nobody has to
/// defend.
function publishedOf(cell) {
  const m = /\*\*(\d+)\s+passed/.exec(cell);
  return m ? Number(m[1]) : null;
}

///|
/// The steps of a CI log, with the command each one ran.
///
/// The log's shape is `<job>\t<step>\t<timestamp>\t<message>`, and the
/// message that opens a step is `##[group]Run <command>`.
function parseCiLog(text) {
  const steps = [];
  let current = null;
  for (const line of text.split(/\r?\n/)) {
    const fields = line.split('\t');
    const tail = fields[fields.length - 1] ?? '';
    const group = /##\[group\]Run\s+(.+?)\s*$/.exec(tail);
    if (group) {
      current = { cmd: group[1], name: fields[1] ?? '', lines: [] };
      steps.push(current);
      continue;
    }
    if (current) current.lines.push(tail);
  }
  return steps;
}

///|
/// The commands a step ran, as the CI echoed them.
///
/// A step may run SEVERAL commands -- a `run: |` block holds one command per
/// line -- and then its output holds the counts of ALL of them: the count the
/// test run printed after a coverage check is not the count of the coverage
/// check.  So a count is only read from a step that ran ONE command.
///
/// The colour codes come in TWO shapes: the log GitHub serves holds the ESC
/// byte, and a log copied through a PowerShell pipeline holds the two
/// characters `^[` that PowerShell prints for it.  Both are accepted, or the
/// check would read nothing from a log that was saved on this machine.
function echoedCommands(step) {
  const out = [];
  const shape = /(?:\x1b|\^\[)\[36;1m(.*)(?:\x1b|\^\[)\[0m\s*$/;
  for (const line of step.lines) {
    const m = shape.exec(line);
    if (!m) continue;
    const cmd = m[1].trim();
    if (cmd.startsWith('#')) continue;
    out.push(cmd);
  }
  return out;
}

///|
/// The count a step's own output carries, in the shapes the harnesses use.
///
/// The FIRST count in the step is the one that belongs to the step's own
/// command: a step may run several commands (`moon test --enable-coverage`
/// after a coverage check), and the count of the LAST one would be the count
/// of a different check.
function countOfStep(step) {
  const shapes = [
    /Total tests: (\d+), passed: (\d+), failed: (\d+)/,
    /RESULT: (?:PASS )?\(?(\d+)\s+passed/,
    /RESULT: (\d+)\/(\d+) checks passed/,
    /(\d+)\/(\d+) checks passed/,
    /(\d+)\/(\d+) scenarios passed/,
    /(\d+)\/(\d+) covered/,
    /(\d+)\/(\d+) checked/,
  ];
  for (const line of step.lines) {
    for (const shape of shapes) {
      const m = shape.exec(line);
      if (m) return { passed: Number(m[1]), line: line.trim() };
    }
  }
  return null;
}

///|
/// The step of the log that ran a command, or null.
///
/// The CI may run the same script with other arguments, so a command matches
/// when it is the same command or when one is the other with arguments
/// added.
function stepFor(steps, cmd) {
  const want = norm(cmd);
  for (const s of steps) {
    const got = norm(s.cmd);
    if (got === want) return s;
    if (got.startsWith(want + ' ')) return s;
    if (want.startsWith(got + ' ')) return s;
  }
  return null;
}

///|
/// Everything the tree has to say about the README's gate table.
///
/// It is a FUNCTION and not a block of checks so that the falsifier can run
/// it again on a MUTATED copy and watch the claim it breaks go red.
function tableVerdict({ md, steps, ciCommands, ciKeys, citation, logSteps, runHeadSha }) {
  const results = [];
  const add = (name, ok, detail = '') => results.push({ name, ok, detail });

  const table = readGateTable(md);
  add(
    'the README publishes a gate table',
    table !== null && table.length > 0,
    table ? `${table.length} row(s)` : `${TABLE_HEADING} is not in the README`,
  );
  if (!table || table.length === 0) return { results, table: null };

  // 1. every row names a command the gate or the CI actually runs.
  const local = new Set(steps.map(norm));
  const orphans = [];
  for (const row of table) {
    const n = norm(row.cmd);
    if (/gate\.ps1/.test(n)) continue; // the gate's own runner: it IS the gate
    if (local.has(n)) continue;
    const inCi = ciCommands.some((c) => {
      const cn = norm(c);
      return cn === n || cn.startsWith(n + ' ') || n.startsWith(cn + ' ');
    });
    if (!inCi) orphans.push(row.cmd);
  }
  add(
    'every row of the gate table names a command the gate or the CI runs',
    orphans.length === 0,
    orphans.length ? `no step runs: ${orphans.join(' | ')}` : `${table.length} row(s)`,
  );

  // 2. the citation.
  if (!citation) {
    add('the gate table has a citation, as data', false, 'no citation was read');
    return { results, table };
  }
  const commit = String(citation.commit ?? '');
  const exists = spawnSync('git', ['cat-file', '-e', `${commit}^{commit}`], { encoding: 'utf8' });
  add('the cited commit is in this history', exists.status === 0, commit);
  const ancestor = spawnSync('git', ['merge-base', '--is-ancestor', commit, 'HEAD'], {
    encoding: 'utf8',
  });
  add('the cited commit is an ancestor of HEAD', ancestor.status === 0, commit);

  // 3. the citation's own numbers, re-derived from the table and the CI list.
  const withNumber = table.filter((r) => publishedOf(r.cell) !== null);
  const noNumber = table.length - withNumber.length;
  const ciRuns = withNumber.filter((r) => ciKeys.has(keyOf(r.cmd)));
  const gateOnly = withNumber.filter((r) => !ciKeys.has(keyOf(r.cmd)));
  const t = citation.table ?? {};
  add(
    "the citation publishes the table's own shape",
    t.rows === table.length &&
      t.cellsWithNumber === withNumber.length &&
      t.cellsTheCiRuns === ciRuns.length &&
      t.cellsTheGateRunsOnly === gateOnly.length &&
      t.rowsWithNoNumber === noNumber,
    `rows ${table.length}/${t.rows}, with a number ${withNumber.length}/${t.cellsWithNumber}, the CI runs ${ciRuns.length}/${t.cellsTheCiRuns}, gate-only ${gateOnly.length}/${t.cellsTheGateRunsOnly}, no number ${noNumber}/${t.rowsWithNoNumber}`,
  );

  // 4. the README repeats the citation's numbers, where the claim is made.
  const c = citation.comparison ?? {};
  const prose = [
    `**${c.matched}** of the **${c.measured}** cells`,
    `**${c.drift}** drift`,
    `the CI runs **${t.cellsTheCiRuns}** of the **${t.cellsWithNumber}** cells`,
    `the other **${t.cellsTheGateRunsOnly}** are gate-only`,
    `**${t.rowsWithNoNumber}** of the rows publish no number`,
  ];
  // The prose is searched with the line breaks flattened: the README wraps
  // its bullets, and a fragment that a line break happens to split is still
  // a fragment the reader sees.
  const flat = md.replace(/\s+/g, ' ');
  const missingProse = prose.filter((p) => !flat.includes(p));
  add(
    "the README repeats the citation's numbers in prose",
    missingProse.length === 0,
    missingProse.length ? `not in the README: ${missingProse.join(' | ')}` : prose.join(' / '),
  );

  // 5. the cells against what the run MEASURED -- only with the log.
  const comparison = { matched: 0, drift: 0, notMeasured: 0, drifted: [], multi: [] };
  if (logSteps) {
    for (const row of withNumber) {
      const step = stepFor(logSteps, row.cmd);
      const found = step ? countOfStep(step) : null;
      const ran = step ? echoedCommands(step) : [];
      if (!found || ran.length !== 1) {
        // Either the run did not measure this cell, or the step ran several
        // commands and its counts belong to more than one of them.
        comparison.notMeasured += 1;
        if (step && ran.length !== 1) {
          comparison.multi.push(`${row.cmd}: the step ran ${ran.length} command(s)`);
        }
        continue;
      }
      const published = publishedOf(row.cell);
      if (found.passed === published) {
        comparison.matched += 1;
      } else {
        comparison.drift += 1;
        comparison.drifted.push(
          `${row.cmd}: the README publishes ${published}, the run measured ${found.passed}`,
        );
      }
    }
    add(
      'every cell the run measured agrees with the cell the README publishes',
      comparison.drift === 0,
      comparison.drift
        ? comparison.drifted.join(' | ')
        : `${comparison.matched} matched, ${comparison.notMeasured} not measured by this run`,
    );
    add(
      'the citation publishes the comparison that was made',
      c.matched === comparison.matched &&
        c.drift === comparison.drift &&
        c.notMeasured === comparison.notMeasured &&
        c.measured === comparison.matched + comparison.drift,
      `matched ${comparison.matched}/${c.matched}, drift ${comparison.drift}/${c.drift}, not measured ${comparison.notMeasured}/${c.notMeasured}, measured ${comparison.matched + comparison.drift}/${c.measured}`,
    );
    if (runHeadSha) {
      add(
        'the run compared against is the run of the cited commit',
        String(commit).startsWith(String(runHeadSha)) || String(runHeadSha).startsWith(String(commit)),
        `the run is ${runHeadSha}, the citation names ${commit}`,
      );
    }
  }

  return {
    results,
    table,
    withNumber,
    noNumber,
    ciRuns,
    gateOnly,
    comparison,
  };
}

// ---------------------------------------------------------------------------
const steps = readSteps(STEPS_PATH);
const ciCommands = readCiCommands(CI_PATH);

console.log(`local gate steps : ${steps.length}   (${STEPS_PATH})`);
console.log(`CI run: commands : ${ciCommands.length}   (${CI_PATH})`);

check('every step in the local list is a non-empty command', steps.every((s) => s.length > 0));

const dupes = steps.filter((s, i) => steps.indexOf(s) !== i);
check(
  'the local list has no duplicate step',
  dupes.length === 0,
  dupes.length ? `duplicated: ${[...new Set(dupes)].join(' | ')}` : `${new Set(steps).size} distinct`,
);

const { missing, argDiffers, localOnly, localKeys, ciKeys } = compare(steps, ciCommands);

// THE INVARIANT.
check(
  'every check CI runs is also run by the local gate',
  missing.length === 0,
  missing.length
    ? `${missing.length} check(s) CI runs are NOT run by the local gate: ${missing.join(' | ')}`
    : `${ciKeys.size} check(s) CI runs, all of them also in the local gate`,
);

if (localOnly.length > 0) {
  note(`${localOnly.length} check(s) the local gate runs that CI does not -- the harmless direction, CI is not protecting something the gate is not:`);
  for (const k of localOnly) note('    ' + k);
}

if (argDiffers.length > 0) {
  note(`${argDiffers.length} check(s) run by BOTH, with different arguments (the check is covered; the arguments are reported so the difference is visible):`);
  for (const d of argDiffers) {
    note('    ' + d.key);
    note('      CI    : ' + d.ci);
    for (const l of d.local) note('      local : ' + l);
  }
}

// --- the README's gate table, and the run it cites --------------------------
const md = readFileSync(README_PATH, 'utf8');
let citation = null;
try {
  citation = JSON.parse(readFileSync(CITATION_PATH, 'utf8'));
} catch (e) {
  note(`the citation could not be read: ${CITATION_PATH} — ${e && e.message ? e.message : e}`);
}
const logSteps = CI_LOG ? parseCiLog(readFileSync(CI_LOG, 'utf8')) : null;
if (!CI_LOG) {
  note(
    'no CI log was given: the cells were NOT compared with a run -- pass --ci-log <the log of the run the citation names> to make that comparison',
  );
}
const verdict = tableVerdict({
  md,
  steps,
  ciCommands,
  ciKeys,
  citation,
  logSteps,
  runHeadSha: RUN_HEAD_SHA,
});
for (const r of verdict.results) check(r.name, r.ok, r.detail);

// --- the citation, WRITTEN from the measurement just made --------------------
//
// The citation is the tree's own account of WHICH RUN measured the cells the
// README publishes.  When the cells change, that account has to change too --
// and it has to be re-measured, not typed, because a typed citation is a
// number nobody checked.
//
// So the SAME code that compares the cells with a run can WRITE the account
// of that comparison: `--write-citation` rewrites the citation from the
// measurement it just made, and the CI's job never passes it -- the CI only
// CHECKS.  That is the two-commit rhythm: the commit that publishes new cells
// is measured by its own run, and the commit after it carries the citation
// that names that run.
//
// WITHOUT A LOG THERE IS NOTHING TO WRITE: a comparison that was not made
// cannot be recorded, so the mode refuses rather than writing an account of
// a measurement that never happened.
if (WRITE_CITATION) {
  if (!logSteps) {
    console.error(
      'cannot write the citation: no log was given, so no comparison was made -- pass --ci-log <the log of the run>',
    );
    process.exit(2);
  }
  if (!RUN_HEAD_SHA) {
    console.error(
      'cannot write the citation: the run\'s commit was not given -- pass --run-head-sha <the commit the run was made from>',
    );
    process.exit(2);
  }
  const c = verdict.comparison;
  const t = verdict.table ?? [];
  const withNumber = verdict.withNumber ?? [];
  const ciRuns = verdict.ciRuns ?? [];
  const gateOnly = verdict.gateOnly ?? [];
  const written = {
    commit: String(RUN_HEAD_SHA).slice(0, 7),
    run: String(CITATION_RUN),
    measuredOn: new Date().toISOString().replace(/\.\d+Z$/, 'Z'),
    table: {
      rows: t.length,
      cellsWithNumber: withNumber.length,
      cellsTheCiRuns: ciRuns.length,
      cellsTheGateRunsOnly: gateOnly.length,
      rowsWithNoNumber: t.length - withNumber.length,
    },
    comparison: {
      matched: c.matched,
      drift: c.drift,
      notMeasured: c.notMeasured,
      measured: c.matched + c.drift,
    },
  };
  writeFileSync(CITATION_PATH, JSON.stringify(written, null, 1) + '\n', 'utf8');
  console.log(`the citation was written from the measurement: ${CITATION_PATH}`);
  console.log(`  commit ${written.commit}, run ${written.run}`);
  console.log(
    `  matched ${written.comparison.matched}, drift ${written.comparison.drift}, not measured ${written.comparison.notMeasured}`,
  );
}

// The falsification: prove the invariant check can go RED, on copies.
if (falsify) {
  const dir = join(process.cwd(), '_build', 'qa', 'gate_parity_falsify');
  mkdirSync(dir, { recursive: true });

  // CASE 1 -- drop a check the CI side runs; it must be reported as missing.
  const dropped = [...ciKeys][0];
  const stepsWithout = steps.filter((s) => keyOf(s) !== dropped);
  const c1 = compare(stepsWithout, ciCommands);

  // CASE 2 -- a CI check that no longer exists must stop being reported.
  const ciRaw = readFileSync(CI_PATH, 'utf8');
  const victim = [...ciKeys].find((k) => k.includes('scripts/')) ?? dropped;
  const ciMutated = ciRaw
    .split('\n')
    .map((l) => (l.includes(victim) ? l.replace(victim, 'true') : l))
    .join('\n');
  const ciCopy = join(dir, 'ci.yml');
  writeFileSync(ciCopy, ciMutated, 'utf8');
  const c2 = compare(steps, readCiCommands(ciCopy));

  // CASE 3 -- the CONTROL: the unmodified pair reports exactly what the main
  // run reported, so the comparison is not order- or copy-dependent.
  const c3 = compare(readSteps(STEPS_PATH), readCiCommands(CI_PATH));

  check(
    'removing a local step makes the check red',
    c1.missing.includes(dropped),
    `dropped ${dropped} -> reported missing: ${c1.missing.length}`,
  );
  check(
    'a CI check that no longer exists stops being reported',
    !c2.missing.includes(victim),
    victim,
  );
  check(
    'the control: the unmodified lists give the same answer',
    JSON.stringify(c3.missing) === JSON.stringify(missing),
  );

  // CASE 4 -- a row of the gate table that names a command NOTHING runs: it
  // must be reported.  A row that measures a thing that does not happen is a
  // number nobody measured.
  if (verdict.table && verdict.table.length > 0) {
    const first = verdict.table[0];
    const mdOrphan = md.replace('`' + first.cmd + '`', '`node scripts/qa/not_a_step.mjs`');
    const v4 = tableVerdict({
      md: mdOrphan,
      steps,
      ciCommands,
      ciKeys,
      citation,
      logSteps: null,
      runHeadSha: null,
    });
    const orphan = v4.results.find((r) => r.name.startsWith('every row of the gate table'));
    check(
      'a table row that names no step makes the check red',
      orphan !== undefined && !orphan.ok,
      orphan ? orphan.detail : 'the check was not reported',
    );
  }

  // CASE 5 -- a citation that miscounts the table: it must be reported.
  if (citation) {
    const citationWrong = {
      ...citation,
      table: { ...(citation.table ?? {}), cellsWithNumber: (citation.table?.cellsWithNumber ?? 0) + 1 },
    };
    const v5 = tableVerdict({
      md,
      steps,
      ciCommands,
      ciKeys,
      citation: citationWrong,
      logSteps: null,
      runHeadSha: null,
    });
    const shape = v5.results.find((r) => r.name.includes("the citation publishes the table's own shape"));
    check(
      'a citation that miscounts the table makes the check red',
      shape !== undefined && !shape.ok,
      shape ? shape.detail : 'the check was not reported',
    );
  }

  // CASE 6 -- a log that measures a DIFFERENT number for one cell: the cell
  // comparison must go red, and the CONTROL -- the same log with the numbers
  // the table publishes -- must stay green.
  if (verdict.withNumber && verdict.withNumber.length > 0) {
    const fakeLog = (wrongFirst) => {
      const lines = [];
      for (const row of verdict.withNumber) {
        const published = publishedOf(row.cell);
        const measured = wrongFirst && row === verdict.withNumber[0] ? published + 1 : published;
        lines.push(`check\tA step\t2026-01-01T00:00:00.000Z ##[group]Run ${row.cmd}`);
        // The CI echoes the command it runs; the count is only read from a
        // step that ran ONE command, so the fake log has to echo one.
        lines.push(`check\tA step\t2026-01-01T00:00:00.500Z [36;1m${row.cmd}[0m`);
        lines.push(
          `check\tA step\t2026-01-01T00:00:01.000Z RESULT: ${measured}/${measured} checks passed`,
        );
      }
      return parseCiLog(lines.join('\n'));
    };
    const driftCheck = (v) => v.results.find((r) => r.name.startsWith('every cell the run measured'));
    const v6 = tableVerdict({
      md,
      steps,
      ciCommands,
      ciKeys,
      citation,
      logSteps: fakeLog(true),
      runHeadSha: null,
    });
    const v7 = tableVerdict({
      md,
      steps,
      ciCommands,
      ciKeys,
      citation,
      logSteps: fakeLog(false),
      runHeadSha: null,
    });
    check(
      'a log that measures a different number makes the check red',
      driftCheck(v6) !== undefined && !driftCheck(v6).ok,
      driftCheck(v6) ? driftCheck(v6).detail : 'the check was not reported',
    );
    check(
      'the control: a log that measures what the table publishes stays green',
      driftCheck(v7) !== undefined && driftCheck(v7).ok,
      driftCheck(v7) ? driftCheck(v7).detail : 'the check was not reported',
    );
  }

  // CASE 7 -- the citation WRITER must refuse to record a comparison that was
  // not made.  Without a log there is no measurement, so the writer has to
  // exit UNKNOWN (2) and leave the citation exactly as it was: a citation
  // that records a comparison nobody made is worse than no citation.
  {
    const copy = join(dir, 'citation.json');
    const before = readFileSync(CITATION_PATH, 'utf8');
    writeFileSync(copy, before, 'utf8');
    const r = spawnSync(
      process.execPath,
      [
        join(process.cwd(), 'scripts/qa/gate_parity.mjs'),
        '--write-citation',
        '--citation',
        copy,
      ],
      { encoding: 'utf8', timeout: 120000 },
    );
    const after = readFileSync(copy, 'utf8');
    check(
      'the citation writer refuses to record a comparison that was not made',
      r.status === 2 && after === before,
      `exit=${r.status}, the citation ${after === before ? 'is unchanged' : 'was REWRITTEN'}`,
    );
  }
}

console.log(`\n${checks - failures}/${checks} checks passed`);
process.exit(failures === 0 ? 0 : 1);
