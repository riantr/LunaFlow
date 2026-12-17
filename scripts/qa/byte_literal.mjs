// THE BYTE LITERAL IS READ, AND EVERY ROW IS FILED ON THE LINE IT IS ABOUT.
//
// This check MEASURES the three properties the QA round on
// `riantr/moonbit_openssl` reported, on a corpus it builds itself:
//
//   1. a finding is filed on the line the code is on. The byte literal
//      `b'\x00'` used to be read as three tokens, and the third one ate the
//      newline that ended its line -- so every line after it was one line too
//      low, and a finding could land on a blank line or on a doc comment.
//   2. the report's rows are the findings the sidecar holds. The sidecar
//      deduplicated and the tables did not, so one family could say 16 in the
//      summary, show 16 rows and hold 7 in the sidecar.
//   3. a table row is ONE line. A cell with a newline in it ends the row, and
//      the rest of the row is read as another one.
//
// The corpus is written to a scratch directory, the analyser is run on it, and
// the three properties are read out of the ARTEFACTS: the report, the
// sidecar and the summary. Nothing here is a constant of this file: every
// number is counted from the files the analyser wrote.
//
// Usage: node scripts/qa/byte_literal.mjs
//
// Exit codes: 0 pass, 1 fail, 2 could not decide.
//
// Dependency-free, like the rest of the harness.

import { spawnSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { requireCli } from './cli_bin.mjs';

const ROOT = resolve(new URL('../../', import.meta.url).pathname.replace(/^\/([A-Za-z]:)/, '$1'));

// The shared resolver: the executable is named `cli.exe` on EVERY platform,
// and a harness that resolves it itself is a harness that is wrong on the
// platform it was not written on.
const exe = requireCli(ROOT);

let checks = 0;
let failures = 0;
const check = (name, ok, detail = '') => {
  checks += 1;
  if (!ok) failures += 1;
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${detail ? '  — ' + detail : ''}`);
};




// --- the corpus ----------------------------------------------------------------

// The corpus is small and it says one thing: a byte literal at the end of a
// line, a byte literal inside a call, and an index on a later line. The
// index's line is the one every claim is about.
//
// It says a second thing too: a file under `.ref/`, which is where a project
// keeps a copy of somebody else's code -- `riantr/moonbit_openssl` keeps
// `moonbitlang/core` there, and 2,041 of its 2,754 findings are in it. A
// finding about that copy is not a finding about this module, and the report
// has to say which side it is on.
const CORPUS = `fn read_u32_be(b : FixedArray[Byte], off : Int32) -> UInt32 {
  let pad = b'\\x00'
  (b[off].to_uint() << 24) |
  (b[off + 1].to_uint() << 16) |
  (b[off + 2].to_uint() << 8) |
  b[off + 3].to_uint()
}

fn fill(outlen : Int32) -> FixedArray[Byte] {
  let out = FixedArray::make(outlen, b'\\x00')
  out
}

fn pick(x : FixedArray[Int32], i : Int32) -> Int32 {
  let z = b'\\x00'
  x[i]
}
`;

// The vendored copy. It is a dependency's file, and the report has to say so.
const VENDORED = `fn dep_pick(v : FixedArray[Int32], i : Int32) -> Int32 {
  let z = b'\\x00'
  v[i]
}
`;

const scratch = mkdtempSync(join(tmpdir(), 'lunaflow-byte-'));
const CORPUS_DIR = join(scratch, 'corpus');
const OUT_DIR = join(scratch, 'out');
mkdirSync(CORPUS_DIR, { recursive: true });
mkdirSync(join(CORPUS_DIR, '.ref', 'dep'), { recursive: true });
writeFileSync(join(CORPUS_DIR, 'lib.mbt'), CORPUS, 'utf8');
writeFileSync(join(CORPUS_DIR, '.ref', 'dep', 'dep.mbt'), VENDORED, 'utf8');
writeFileSync(join(CORPUS_DIR, 'moon.pkg'), 'supported_targets = "+native"\n\npkgtype(kind: "library")\n', 'utf8');

try {
  const r = spawnSync(
    exe,
    ['analyze', '--dir', CORPUS_DIR, '--out', OUT_DIR, '--funnel', '--trials', '4', '--quiet'],
    { cwd: ROOT, encoding: 'utf8', maxBuffer: 64 * 1024 * 1024, timeout: 600000 },
  );
  if (r.status !== 0) {
    console.error(`the analyser failed: exit=${r.status}`);
    console.error((r.stderr || '').slice(0, 2000));
    process.exit(2);
  }

  const files = readdirSync(OUT_DIR);
  const mdName = files.find((f) => f.endsWith('.md'));
  const jsonlName = files.find((f) => f.endsWith('_findings.jsonl'));
  const summaryName = files.find((f) => f.endsWith('_summary.json'));
  if (!mdName || !jsonlName || !summaryName) {
    console.error(`the analyser wrote no report set: ${files.join(', ')}`);
    process.exit(2);
  }

  const md = readFileSync(join(OUT_DIR, mdName), 'utf8');
  const rows = readFileSync(join(OUT_DIR, jsonlName), 'utf8')
    .split('\n')
    .filter(Boolean)
    .map((l) => JSON.parse(l));
  const summary = JSON.parse(readFileSync(join(OUT_DIR, summaryName), 'utf8'));

  // --- 1. the line a finding is filed on ----------------------------------------

  // The findings that name an index, and the source line they name: the line
  // has to carry an INDEX, because that is what the finding is about.
  //
  // A `[` is not enough. `fn read_u32_be(b : FixedArray[Byte], off : Int32)`
  // has one and no index on it -- the bracket belongs to a type -- and the
  // QA round counted those rows as off-site. So the test here is the
  // reporter's stricter one: an identifier that starts with a lower-case
  // letter, followed by a bracketed expression.
  const source = CORPUS.split('\n');
  const INDEX_RE = /(?:^|[^A-Za-z0-9_])[a-z_][A-Za-z0-9_]*\[[^\]]*\]/;
  const indexRows = rows.filter((r) => r.rule === 'TAINT-INDEX' || r.rule === 'TAINT-INDEX-RANGE');
  check('the corpus produced index findings to judge', indexRows.length > 0, `${indexRows.length} row(s)`);
  const offSite = indexRows.filter((r) => {
    const text = source[r.line - 1];
    return text === undefined || !INDEX_RE.test(text);
  });
  check(
    'every index finding is filed on a line that has an index on it',
    offSite.length === 0,
    offSite.length ? offSite.map((r) => `${r.file}:${r.line}`).join(', ') : `${indexRows.length} row(s)`,
  );

  // The EXPECTED lines: the index expressions of the corpus, read out of the
  // source itself rather than written here.
  const expected = [];
  for (let i = 0; i < source.length; i++) {
    if (source[i].includes('b[off') || source[i].includes('x[i]')) expected.push(i + 1);
  }
  const reported = [...new Set(indexRows.map((r) => r.line))].sort((a, b) => a - b);
  check(
    'the lines the findings name are the lines the indices are on',
    JSON.stringify(reported) === JSON.stringify(expected),
    `reported ${JSON.stringify(reported)} expected ${JSON.stringify(expected)}`,
  );

  // --- 2. the report's rows, the sidecar and the summary agree -----------------

  const byRule = new Map();
  for (const r of rows) byRule.set(r.rule, (byRule.get(r.rule) || 0) + 1);

  // The summary's DEAD-CODE count, read out of the summary.
  check(
    "the summary's dead_code count is the number of DEAD-CODE findings the sidecar holds",
    summary.dead_code === (byRule.get('DEAD-CODE') || 0),
    `summary ${summary.dead_code} sidecar ${byRule.get('DEAD-CODE') || 0}`,
  );

  // The findings TABLES of the report: the rows of the family-count table, the
  // rows of the findings tables, and the sidecar.
  const mdRows = md.split('\n').filter((l) => l.startsWith('| ') && l.endsWith(' |'));
  // The findings table has a shape of its own -- the header says how many
  // cells a row of it has -- and the FAMILY table has another (it counts by
  // family and by scope). Counting the rows of both would count a family row
  // as a finding.
  const findingsHeader = mdRows.find((l) => l.startsWith('| Rule |'));
  const shape = findingsHeader ? findingsHeader.split('|').length : 0;
  const deadTable = mdRows.filter(
    (l) => /^\| DEAD-CODE \|/.test(l) && l.split('|').length === shape,
  );
  check(
    'the report shows one DEAD-CODE row per DEAD-CODE finding',
    deadTable.length === (byRule.get('DEAD-CODE') || 0),
    `table ${deadTable.length} sidecar ${byRule.get('DEAD-CODE') || 0}`,
  );

  // The SAME row twice in the SAME table is a duplicate; the same row in two
  // different tables is the same finding in two places, which the report says
  // it does on purpose.
  let section = '';
  const seenInSection = new Map();
  let duplicates = 0;
  for (const line of md.split('\n')) {
    if (line.startsWith('#')) { section = line.trim(); continue; }
    if (!line.startsWith('| ') || !line.endsWith(' |')) continue;
    const key = section + '||' + line.trim();
    if (seenInSection.has(key)) duplicates += 1;
    else seenInSection.set(key, true);
  }
  check('no table shows the same row twice', duplicates === 0, `${duplicates} duplicate row(s)`);

  // --- 3. a table row is one line ----------------------------------------------

  // A row whose cell count differs from its header's is a row that broke.
  let broken = 0;
  let header = null;
  for (const line of md.split('\n')) {
    if (!line.startsWith('|')) { header = null; continue; }
    const cells = line.split('|').length;
    if (header === null) { header = cells; continue; }
    if (/^\|(\s*-+:?\s*\|)+$/.test(line.replace(/ /g, ''))) continue;
    if (cells !== header) broken += 1;
  }
  check('every table row has the shape of its header', broken === 0, `${broken} broken row(s)`);

  // --- the evidence says what it is ---------------------------------------------

  // The evidence of an index finding names the SOURCE's index expression, and
  // says that the value is the model's.
  const ev = indexRows.length ? indexRows[0].evidence : '';
  check(
    "the evidence names the source's index expression",
    /\[[A-Za-z_][A-Za-z0-9_ ]*[+\-]?/.test(ev),
    ev,
  );
  check(
    "the evidence says the value is the analyser's",
    ev.includes('synthesized input'),
    ev,
  );
  check(
    "the evidence says the array length is the analyser's",
    !ev.includes('array length') || ev.includes('as modelled'),
    ev,
  );

  // --- 4. the scope of every finding -------------------------------------------

  // The corpus has two source files: the module's own (`lib.mbt`) and a
  // vendored copy under `.ref/` (`dep.mbt`). A finding about the copy is not
  // a finding about this module, and the report has to say which side it is
  // on. The EXPECTATION is read off the corpus this script wrote, so the
  // rule is not written down twice -- the tool owns it (`scope.mbt`), and
  // this check asks whether what the tool did agrees with the tree.
  const expectedScope = (file) =>
    file.startsWith('.ref/')
      ? 'dependency'
      : file.endsWith('_test.mbt') || file.endsWith('_wbtest.mbt')
        ? 'test'
        : 'project';

  let sidecarWrong = 0;
  for (const r of rows) {
    if (r.scope !== expectedScope(r.file)) sidecarWrong += 1;
  }
  check(
    'every sidecar row says which side its finding is on',
    sidecarWrong === 0,
    sidecarWrong ? `${sidecarWrong} row(s) with the wrong scope` : `${rows.length} row(s)`,
  );

  const projectRows = rows.filter((r) => r.scope === 'project').length;
  const dependencyRows = rows.filter((r) => r.scope === 'dependency').length;
  const testRows = rows.filter((r) => r.scope === 'test').length;
  check(
    'the corpus produced findings on BOTH sides, so the scope split is not vacuous',
    projectRows > 0 && dependencyRows > 0,
    `project ${projectRows} dependency ${dependencyRows}`,
  );

  check(
    "the summary's scope counts add up to its finding count",
    summary.findings_project + summary.findings_test + summary.findings_dependency === summary.findings,
    `project ${summary.findings_project} test ${summary.findings_test} dependency ${summary.findings_dependency} total ${summary.findings}`,
  );
  check(
    "the summary's scope counts are the sidecar's",
    summary.findings_project === projectRows &&
      summary.findings_test === testRows &&
      summary.findings_dependency === dependencyRows,
    `summary ${summary.findings_project}/${summary.findings_test}/${summary.findings_dependency} sidecar ${projectRows}/${testRows}/${dependencyRows}`,
  );

  // The report's own scope section, and the scope cell of every findings row.
  const scopeSection = md.split('### 10.1')[1] || '';
  const reportProject = /\| project \| (\d+) \|/.exec(scopeSection);
  const reportDependency = /\| dependency \| (\d+) \|/.exec(scopeSection);
  const reportTest = /\| test \| (\d+) \|/.exec(scopeSection);
  check(
    "the report's scope section states the project's count",
    reportProject !== null && Number(reportProject[1]) === projectRows,
    reportProject ? reportProject[1] : 'no 10.1',
  );
  check(
    "the report's scope section states the dependency's count",
    reportDependency !== null && Number(reportDependency[1]) === dependencyRows,
    reportDependency ? reportDependency[1] : 'no 10.1',
  );
  check(
    "the report's scope section states the test's count",
    reportTest !== null && Number(reportTest[1]) === testRows,
    reportTest ? reportTest[1] : 'no 10.1',
  );

  // Every row of a findings table carries a scope cell, and it agrees with
  // the location in the same row.
  let wrongScopeCells = 0;
  let scopeCells = 0;
  for (const line of md.split('\n')) {
    if (!line.startsWith('| ') || !line.endsWith(' |')) continue;
    const cells = line.split('|').map((c) => c.trim());
    const loc = cells.find((c) => /:[0-9]+$/.test(c));
    if (!loc) continue;
    const i = cells.indexOf('project');
    const j = cells.indexOf('dependency');
    const k = cells.indexOf('test');
    if (i < 0 && j < 0 && k < 0) continue;
    scopeCells += 1;
    const want = expectedScope(loc.replace(/:[0-9]+$/, ''));
    const got = i >= 0 ? 'project' : j >= 0 ? 'dependency' : 'test';
    if (want !== got) wrongScopeCells += 1;
  }
  check(
    'every findings row carries the scope of its own location',
    scopeCells > 0 && wrongScopeCells === 0,
    `${scopeCells} row(s) with a scope cell, ${wrongScopeCells} wrong`,
  );
} finally {
  rmSync(scratch, { recursive: true, force: true });
}

console.log(`\nRESULT: ${failures === 0 ? 'PASS' : 'FAIL'} (${checks} passed, ${failures} failure(s))`);
process.exit(failures === 0 ? 0 : 1);
