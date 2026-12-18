// Round 16 (LunaPack QA) -- re-derive every pinned claim from the pinned files.
//
// Run from the repository root:
//   node docs/qa/round16/probes/verify.cjs
'use strict';

const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');

const HERE = __dirname;
const ROUND = path.dirname(HERE);
const MEASUREMENTS = JSON.parse(fs.readFileSync(path.join(ROUND, 'MEASUREMENTS.json'), 'utf8'));

let checks = 0;
let failures = 0;
function check(name, ok, detail) {
  checks += 1;
  if (ok) {
    console.log(`PASS  ${name}${detail ? ' -- ' + detail : ''}`);
  } else {
    failures += 1;
    console.log(`FAIL  ${name}${detail ? ' -- ' + detail : ''}`);
  }
}
function readText(name) {
  return fs.readFileSync(path.join(ROUND, name), 'utf8');
}
function readJson(name) {
  return JSON.parse(readText(name));
}
function readJsonl(name) {
  return readText(name)
    .split('\n')
    .filter((l) => l.trim() !== '')
    .map((l) => JSON.parse(l));
}
function countBy(rows, key) {
  const m = {};
  for (const r of rows) {
    const v = key(r);
    m[v] = (m[v] || 0) + 1;
  }
  return m;
}
function sameJson(a, b) {
  return JSON.stringify(a) === JSON.stringify(b);
}

// ---------------------------------------------------------------- pins ----
const pins = Object.keys(MEASUREMENTS.sha256);
check('the measurements pin 14 files', pins.length === 14, String(pins.length));
for (const name of pins) {
  const bytes = fs.readFileSync(path.join(ROUND, name));
  const got = crypto.createHash('sha256').update(bytes).digest('hex');
  check(`sha256 ${name}`, got === MEASUREMENTS.sha256[name], got.slice(0, 16));
}
for (const name of pins) {
  const bytes = fs.readFileSync(path.join(ROUND, name));
  const text = bytes.toString('utf8');
  check(`${name} is LF-normalised`, !text.includes('\r\n'));
}

// ------------------------------------------------------- LunaPack checkout ----
const lunaBefore = readJson('luna_before_summary.json');
const lunaAfter = readJson('luna_after_summary.json');
const lunaBeforeRows = readJsonl('luna_before_findings.jsonl');
const lunaAfterRows = readJsonl('luna_after_findings.jsonl');

const lunaBeforeRef = MEASUREMENTS.lunapack_checkout.before;
const lunaAfterRef = MEASUREMENTS.lunapack_checkout.after;
for (const [field, want] of Object.entries({
  files: 74, functions: 1250, statements: 10465, cfg_functions: 965, cfg_universe: 965,
  unsupported_functions: 193, findings: 353, findings_test_excluded: 54, findings_certain: 10,
  findings_error: 227, findings_warning: 124, findings_info: 2, findings_budget: 56,
  clusters: 40, observations: 13707, findings_provenance: 51, tree_digest: '30238c9821a611fe',
})) {
  check(`luna before ${field} = ${want}`, lunaBefore[field] === want && lunaBeforeRef[field] === want, JSON.stringify(lunaBefore[field]));
}
check('luna before is the 0.1.54 binary', lunaBefore.analyzer_version === '0.1.54', lunaBefore.analyzer_version);
check('luna before has no module fields', !('module_manifests' in lunaBefore) && !('fail_on' in lunaBefore));
check('luna before FFI-SIGNATURE-CONFLICT = 6', lunaBefore.families['FFI-SIGNATURE-CONFLICT'].total === 6);

for (const [field, want] of Object.entries({
  files: 74, functions: 1250, statements: 10465, cfg_functions: 965, cfg_universe: 965,
  unsupported_functions: 193, module_manifests: 5, ffi_cross_module_pairs: 7,
  findings: 347, findings_test_excluded: 54, findings_certain: 4, findings_error: 221,
  findings_warning: 124, findings_info: 2, findings_budget: 56, findings_analysis_state: 56,
  findings_unsupported: 0, findings_actionable: 291, clusters: 34, observations: 13707,
  findings_provenance: 51, tree_digest: '30238c9821a611fe', coverage_complete: false,
  fail_on: 'none', fail_on_violations: 0, exit_code: 0,
})) {
  check(`luna after ${field} = ${want}`, lunaAfter[field] === want && lunaAfterRef[field] === want, JSON.stringify(lunaAfter[field]));
}
check('luna after is the 0.1.55 binary', lunaAfter.analyzer_version === '0.1.55', lunaAfter.analyzer_version);

// The ONE family that moved: the 6 cross-module FFI conflicts.  Every other
// family count is identical, and FFI-SIGNATURE-CONFLICT is absent after.
const famBefore = Object.keys(lunaBefore.families);
const famAfter = Object.keys(lunaAfter.families);
check(
  'luna after families = before families minus FFI-SIGNATURE-CONFLICT',
  sameJson(famAfter.slice().sort(), famBefore.filter((k) => k !== 'FFI-SIGNATURE-CONFLICT').sort()),
  `${famBefore.length} -> ${famAfter.length}`,
);
let sameAll = true;
for (const k of famAfter) {
  if (JSON.stringify(lunaBefore.families[k]) !== JSON.stringify(lunaAfter.families[k])) sameAll = false;
}
check('every surviving family count is unchanged', sameAll);
check('findings delta = -6', lunaBefore.findings - lunaAfter.findings === 6);
check('certain delta = -6', lunaBefore.findings_certain - lunaAfter.findings_certain === 6);
check('error delta = -6', lunaBefore.findings_error - lunaAfter.findings_error === 6);
check('warning unchanged', lunaBefore.findings_warning === lunaAfter.findings_warning);
check('info unchanged', lunaBefore.findings_info === lunaAfter.findings_info);
check('actionable before = 353 - 56 = 297', lunaBefore.findings - lunaBefore.findings_budget === 297);
check('actionable after = 347 - 56 = 291', lunaAfter.findings - lunaAfter.findings_budget === 291);
check('events and steps unchanged', lunaBefore.trace_events === lunaAfter.trace_events && lunaBefore.steps === lunaAfter.steps, `${lunaAfter.trace_events} events, ${lunaAfter.steps} steps`);

// The sidecar: after = before minus EXACTLY the 6 FFI-SIGNATURE-CONFLICT rows.
const key = (r) => JSON.stringify(r);
const beforeKeys = lblist(lunaBeforeRows);
const afterKeys = lblist(lunaAfterRows);
function lblist(rows) {
  return rows.map(key).sort();
}
const removed = beforeKeys.filter((k) => !afterKeys.includes(k));
const added = afterKeys.filter((k) => !beforeKeys.includes(k));
check('sidecar: rows only removed, none added', added.length === 0, `removed ${removed.length}, added ${added.length}`);
check('sidecar: exactly 6 rows removed', removed.length === 6, String(removed.length));
check(
  'sidecar: every removed row is FFI-SIGNATURE-CONFLICT',
  removed.every((k) => JSON.parse(k).rule === 'FFI-SIGNATURE-CONFLICT'),
);
check('sidecar after: 0 FFI-SIGNATURE-CONFLICT rows', lunaAfterRows.filter((r) => r.rule === 'FFI-SIGNATURE-CONFLICT').length === 0);
const beforeSymbols = new Set(
  lunaBeforeRows.filter((r) => r.rule === 'FFI-SIGNATURE-CONFLICT').map((r) => r.evidence.split(' -> ')[1]),
);
check('sidecar before: 3 symbols x 2 rows = 6 conflicts', lunaBeforeRows.filter((r) => r.rule === 'FFI-SIGNATURE-CONFLICT').length === 6 && beforeSymbols.size === 3, [...beforeSymbols].join(','));
const beforeFiles = new Set(lunaBeforeRows.filter((r) => r.rule === 'FFI-SIGNATURE-CONFLICT').map((r) => r.file));
check(
  'sidecar before: the conflicts span runtime/ and the root launcher',
  [...beforeFiles].some((f) => f.startsWith('runtime/')) && [...beforeFiles].some((f) => !f.startsWith('runtime/')),
  [...beforeFiles].sort().join(', '),
);
check('sidecar after: no exact duplicate rows', new Set(afterKeys).size === afterKeys.length);

// The fail-on inputs, re-derived from the sidecar (no CLI needed).
const modAfter = countBy(lunaAfterRows, (r) => r.modality);
check('after says may 343 / proven 3 / witnessed 1', sameJson(modAfter.may, 343) && sameJson(modAfter.proven, 3) && sameJson(modAfter.witnessed, 1), JSON.stringify(modAfter));
const analysisState = lunaAfterRows.filter((r) => r.rule === 'BUDGET-EXCEEDED' || r.rule === 'UNSUPPORTED').length;
check('after analysis-state rows = 56 (BUDGET 56 + UNSUPPORTED 0)', analysisState === 56, String(analysisState));
const certainDefects = lunaAfterRows.filter((r) => r.verdict === 'certain' && r.rule !== 'BUDGET-EXCEEDED' && r.rule !== 'UNSUPPORTED').length;
check('fail-on certain would count 4 rows on the checkout', certainDefects === 4, String(certainDefects));
check('fail-on witnessed would count 1 row on the checkout', lunaAfterRows.filter((r) => r.modality === 'witnessed').length === 1);
check('fail-on actionable would count 291 rows on the checkout', lunaAfterRows.length - analysisState === 291);
check('coverage_complete is false (56 budget rows, 193 unsupported functions)', lunaAfter.coverage_complete === false && lunaAfter.findings_budget === 56 && lunaAfter.unsupported_functions === 193);
check('summary severity == sidecar severity', sameJson(lunaAfter.findings_error, lunaAfterRows.filter((r) => r.severity === 'error').length) && sameJson(lunaAfter.findings_warning, lunaAfterRows.filter((r) => r.severity === 'warning').length) && sameJson(lunaAfter.findings_info, lunaAfterRows.filter((r) => r.severity === 'info').length));

// The report's coverage chapter: present after, absent before.
const lbr = readText('luna_before_report.md');
const lar = readText('luna_after_report.md');
check('after report has the 2.2 coverage block', lar.includes('### 2.2 Coverage and analysis state'));
check('before report has no 2.2 coverage block', !lbr.includes('### 2.2 Coverage and analysis state'));
check('after report states coverage complete no', lar.includes('| Coverage complete | **no** |'));
check('after report names 5 manifests and 7 pairs', lar.includes('| Module manifests (`moon.mod`) seen | 5 |') && lar.includes('| Same-symbol FFI pairs across modules (not compared) | 7 |'));
check('after report analysis-state row = 56', lar.includes('| Analysis-state rows (BUDGET-EXCEEDED + UNSUPPORTED) | 56 (BUDGET-EXCEEDED 56, UNSUPPORTED 0) |'));
check('after report findings after excluding analysis state = 291 of 347', lar.includes('| Findings after excluding analysis state | 291 of 347 |'));
check('LunaPack report names no conflict for CreateProcessW after', !lar.includes("the C symbol 'CreateProcessW' is declared with two different signatures"));

// ------------------------------------------------------- LunaPack staging ----
const sb = readJson('stage_before_summary.json');
const sa = readJson('stage_after_summary.json');
const sbf = readText('stage_before_findings.jsonl');
const saf = readText('stage_after_findings.jsonl');
check('staging before is 0.1.54, after is 0.1.55', sb.analyzer_version === '0.1.54' && sa.analyzer_version === '0.1.55');
check('staging sidecar is byte-identical before/after', sbf === saf, MEASUREMENTS.sha256['stage_before_findings.jsonl'].slice(0, 16));
check('staging findings 353 on both sides', sb.findings === 353 && sa.findings === 353);
check('staging FFI-SIGNATURE-CONFLICT 6 on both sides', sb.families['FFI-SIGNATURE-CONFLICT'].total === 6 && sa.families['FFI-SIGNATURE-CONFLICT'].total === 6);
check('staging module_manifests = 0 (no moon.mod)', sa.module_manifests === 0);
check('staging ffi_cross_module_pairs = 0', sa.ffi_cross_module_pairs === 0);
check('staging coverage_complete false', sa.coverage_complete === false);
check('staging actionable 297 and analysis-state 56', sa.findings_actionable === 297 && sa.findings_analysis_state === 56);
check('staging tree_digest = checkout tree_digest', sa.tree_digest === lunaAfter.tree_digest && sb.tree_digest === sa.tree_digest, sa.tree_digest);
check('staging events and steps unchanged', sb.trace_events === sa.trace_events && sb.steps === sa.steps);
check('staging report states 0 manifests: module boundaries unknown', readText('stage_after_report.md').includes('(none: a single module, module boundaries unknown)'));
check('staging metrics file names module_manifests 0 and cross pairs 0', readText('stage_after_metrics.txt').includes('module_manifests\t0') && readText('stage_after_metrics.txt').includes('ffi_cross_module_pairs\t0'));
check('checkout metrics file names module_manifests 5 and cross pairs 7', readText('luna_after_metrics.txt').includes('module_manifests\t5') && readText('luna_after_metrics.txt').includes('ffi_cross_module_pairs\t7'));
check('checkout metrics file names coverage_complete false and fail_on none', readText('luna_after_metrics.txt').includes('coverage_complete\tfalse') && readText('luna_after_metrics.txt').includes('fail_on\tnone') && readText('luna_after_metrics.txt').includes('fail_on_violations\t0'));

console.log(`\nRESULT: ${failures === 0 ? 'PASS' : 'FAIL'} (${checks} checks, ${failures} failure(s))`);
process.exit(failures === 0 ? 0 : 1);
