// Round 17 (WorkBuddy QA) -- re-derive every pinned claim from the pinned files.
//
// Run from the repository root:
//   node docs/qa/round17/probes/verify.cjs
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
function sameCounts(a, b) {
  const ka = Object.keys(a).sort();
  const kb = Object.keys(b).sort();
  return sameJson(ka, kb) && ka.every((k) => a[k] === b[k]);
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

// ------------------------------------------------------ moonbit_Semgrep ----
const sb = readJson('semgrep_before_summary.json');
const sa = readJson('semgrep_after_summary.json');
const sbf = readJsonl('semgrep_before_findings.jsonl');
const saf = readJsonl('semgrep_after_findings.jsonl');
const sbRef = MEASUREMENTS.projects.moonbit_Semgrep.before;
const saRef = MEASUREMENTS.projects.moonbit_Semgrep.after;

for (const [field, want] of Object.entries({
  files: 12, functions: 93, statements: 923, cfg_functions: 78, cfg_universe: 78,
  unsupported_functions: 24, module_manifests: 1, ffi_cross_module_pairs: 0,
  trace_events: 30182, steps: 6826, dead_code: 0, unreachable: 0, infinite_loop: 0,
  taint_sinks: 6, range_vars: 38, abstract_findings: 18,
  findings: 24, findings_project: 24, findings_test_excluded: 0,
  findings_error: 18, findings_warning: 6, findings_info: 0,
  findings_certain: 0, findings_unknown: 24,
  findings_budget: 0, findings_analysis_state: 0, findings_actionable: 24,
  findings_provenance: 6, clusters: 8, observations: 776,
  tree_digest: '1025faa326d88684',
})) {
  check(`semgrep before ${field} = ${want}`, sb[field] === want && sbRef[field] === want, JSON.stringify(sb[field]));
}
check('semgrep before is the 0.1.55 binary', sb.analyzer_version === '0.1.55', sb.analyzer_version);
check('semgrep before families = INDEX-OOB 7, TAINT-INDEX 12, INTEGER-OVERFLOW 5',
  sb.families['INDEX-OOB'].total === 7 && sb.families['TAINT-INDEX'].total === 12 && sb.families['INTEGER-OVERFLOW'].total === 5);

for (const [field, want] of Object.entries({
  files: 12, functions: 93, statements: 923, cfg_functions: 78, cfg_universe: 78,
  unsupported_functions: 24, module_manifests: 1, ffi_cross_module_pairs: 0,
  trace_events: 30182, steps: 6826, dead_code: 0, unreachable: 0, infinite_loop: 0,
  taint_sinks: 6, range_vars: 38, abstract_findings: 17,
  findings: 23, findings_project: 23, findings_test_excluded: 0,
  findings_error: 17, findings_warning: 6, findings_info: 0,
  findings_certain: 0, findings_unknown: 23,
  findings_budget: 0, findings_analysis_state: 0, findings_actionable: 23,
  findings_provenance: 6, clusters: 8, observations: 776,
  tree_digest: '1025faa326d88684', coverage_complete: false,
})) {
  check(`semgrep after ${field} = ${want}`, sa[field] === want && saRef[field] === want, JSON.stringify(sa[field]));
}
check('semgrep after is the 0.1.56 binary', sa.analyzer_version === '0.1.56', sa.analyzer_version);
check('semgrep after families = INDEX-OOB 6, TAINT-INDEX 12, INTEGER-OVERFLOW 5',
  sa.families['INDEX-OOB'].total === 6 && sa.families['TAINT-INDEX'].total === 12 && sa.families['INTEGER-OVERFLOW'].total === 5);
check('semgrep findings delta = -1', sb.findings - sa.findings === 1);
check('semgrep error delta = -1, warning unchanged', sb.findings_error - sa.findings_error === 1 && sb.findings_warning === sa.findings_warning);
check('semgrep abstract_findings delta = -1', sb.abstract_findings - sa.abstract_findings === 1);
check('semgrep clusters unchanged at 8', sb.clusters === 8 && sa.clusters === 8);
check('semgrep events and steps unchanged', sb.trace_events === sa.trace_events && sb.steps === sa.steps, `${sa.trace_events} events, ${sa.steps} steps`);
check('semgrep every surviving family count is unchanged',
  sameJson(sa.families['TAINT-INDEX'], sb.families['TAINT-INDEX']) &&
  sameJson(sa.families['INTEGER-OVERFLOW'], sb.families['INTEGER-OVERFLOW']));
check('semgrep only INDEX-OOB moved (6 = 7 - 1)', sa.families['INDEX-OOB'].total === sb.families['INDEX-OOB'].total - 1);
check('semgrep modalities: may 24 -> 23', sameJson(sb.modalities, { may: 24, proven: 0, witnessed: 0 }) && sameJson(sa.modalities, { may: 23, proven: 0, witnessed: 0 }));
check('semgrep coverage_complete false on both', sb.coverage_complete === false && sa.coverage_complete === false);

// Semgrep sidecar: before -> after removes exactly ONE row and adds none.
// `cluster_id` and `cluster_size` are DERIVED labels: removing one member of
// a cluster renumbers the cluster ids and shrinks its size, so the row
// comparison keeps every content field and drops those two.
const key = (r) => {
  const { cluster_id, cluster_size, ...rest } = r;
  return JSON.stringify(rest);
};
const fullKey = (r) => JSON.stringify(r);
const sbKeys = sbf.map(key).sort();
const saKeys = saf.map(key).sort();
const sRemoved = sbKeys.filter((k) => !saKeys.includes(k));
const sAdded = saKeys.filter((k) => !sbKeys.includes(k));
const clusterIds = (rows) => new Set(rows.map((r) => r.cluster_id)).size;
const clusterSizeHist = (rows) => {
  const m = {};
  for (const r of rows) m[r.cluster_size] = (m[r.cluster_size] || 0) + 1;
  return m;
};
check('semgrep sidecar: rows only removed, none added', sAdded.length === 0, `removed ${sRemoved.length}, added ${sAdded.length}`);
check('semgrep sidecar: exactly 1 row removed', sRemoved.length === 1, String(sRemoved.length));
check('semgrep sidecar: 24 -> 23 rows', sbf.length === 24 && saf.length === 23);
const sRem = sRemoved.length === 1 ? JSON.parse(sRemoved[0]) : {};
check('semgrep removed row is INDEX-OOB at taint.mbt:85 in scan_taint',
  sRem.rule === 'INDEX-OOB' && sRem.file === 'moonbit-semgrep/taint.mbt' && sRem.line === 85 && sRem.fn === 'scan_taint');
check('semgrep removed row: reason INDEX-OOB.may-out-of-bounds, method L2-EVA',
  sRem.reason === 'INDEX-OOB.may-out-of-bounds' && sRem.method === 'L2-EVA' && sRem.confidence === 0.6);
check('semgrep removed row: evidence index [0,0] vs length [0,2147483647]',
  sRem.evidence === 'index [0,0] vs length [0,2147483647]');
check('semgrep removed row: entry standalone_synthesized, modality may, verdict unknown, severity error',
  sRem.entry === 'standalone_synthesized' && sRem.modality === 'may' && sRem.verdict === 'unknown' && sRem.severity === 'error');
check('semgrep after sidecar has no row at taint.mbt:85', saf.filter((r) => r.file === 'moonbit-semgrep/taint.mbt' && r.line === 85).length === 0);
check('semgrep after sidecar rules = INDEX-OOB 6, TAINT-INDEX 12, INTEGER-OVERFLOW 5',
  sameCounts(countBy(saf, (r) => r.rule), { 'INDEX-OOB': 6, 'TAINT-INDEX': 12, 'INTEGER-OVERFLOW': 5 }));
check('semgrep after sidecar reasons', sameCounts(countBy(saf, (r) => r.reason), {
  'TAINT-INDEX.unwitnessed': 6, 'TAINT-INDEX.may-parameter': 6,
  'INDEX-OOB.may-out-of-bounds': 6, 'INTEGER-OVERFLOW.may-overflow': 5,
}));
check('semgrep after sidecar entries: all 23 standalone_synthesized',
  sameCounts(countBy(saf, (r) => r.entry), { standalone_synthesized: 23 }));
check('semgrep after sidecar severity: error 17, warning 6',
  sameCounts(countBy(saf, (r) => r.severity), { error: 17, warning: 6 }));
check('semgrep after sidecar: no exact duplicate rows', new Set(saf.map(fullKey)).size === saf.length);
check('semgrep cluster labels: 8 clusters on both sides', clusterIds(sbf) === 8 && clusterIds(saf) === 8);
check('semgrep cluster sizes: one size-2 cluster becomes a singleton (ast.mbt:317 cluster_size 2 -> 1)',
  sameCounts(clusterSizeHist(sbf), { 4: 8, 5: 10, 2: 4, 1: 2 }) &&
  sameCounts(clusterSizeHist(saf), { 4: 8, 5: 10, 2: 2, 1: 3 }) &&
  saf.find((r) => r.file === 'moonbit-semgrep/ast.mbt' && r.line === 317).cluster_size === 1);
check('semgrep after keeps the six ast.mbt INDEX-OOB rows',
  saf.filter((r) => r.rule === 'INDEX-OOB').every((r) => r.file === 'moonbit-semgrep/ast.mbt') &&
  sameJson(saf.filter((r) => r.rule === 'INDEX-OOB').map((r) => r.line).sort((a, b) => a - b), [307, 315, 317, 321, 323, 351]));
check('semgrep summary severity == sidecar severity',
  sa.findings_error === saf.filter((r) => r.severity === 'error').length &&
  sa.findings_warning === saf.filter((r) => r.severity === 'warning').length);
check('semgrep actionable == sidecar non-analysis rows',
  sa.findings_actionable === saf.filter((r) => r.rule !== 'BUDGET-EXCEEDED' && r.rule !== 'UNSUPPORTED').length);

// Semgrep reports: the removed site is gone from the after report, still in before.
const sbr = readText('semgrep_before_report.md');
const sar = readText('semgrep_after_report.md');
check('semgrep before report names taint.mbt:85', sbr.includes('moonbit-semgrep/taint.mbt:85'));
check('semgrep after report does not name taint.mbt:85', !sar.includes('moonbit-semgrep/taint.mbt:85'));
check('semgrep before report says LunaFlow 0.1.55', sbr.includes('LunaFlow 0.1.55'));
check('semgrep after report says LunaFlow 0.1.56', sar.includes('LunaFlow 0.1.56'));
check('semgrep after report keeps the ast.mbt INDEX-OOB rows', sar.includes('moonbit-semgrep/ast.mbt:307') && sar.includes('moonbit-semgrep/ast.mbt:351'));
const sMetrics = readText('semgrep_after_metrics.txt');
check('semgrep metrics: module_manifests 1, cross pairs 0',
  sMetrics.includes('module_manifests\t1') && sMetrics.includes('ffi_cross_module_pairs\t0'));
check('semgrep metrics: analysis_state 0, actionable 23, coverage false, fail_on none, violations 0',
  sMetrics.includes('findings_analysis_state\t0') && sMetrics.includes('findings_actionable\t23') &&
  sMetrics.includes('coverage_complete\tfalse') && sMetrics.includes('fail_on\tnone') && sMetrics.includes('fail_on_violations\t0'));

// ------------------------------------------------------ moonbit_Checkmarx ----
const cb = readJson('checkmarx_before_summary.json');
const ca = readJson('checkmarx_after_summary.json');
const cbf = readJsonl('checkmarx_before_findings.jsonl');
const checkmarxAfterRows = readJsonl('checkmarx_after_findings.jsonl');
const cbRef = MEASUREMENTS.projects.moonbit_Checkmarx.before;
const caRef = MEASUREMENTS.projects.moonbit_Checkmarx.after;

for (const [field, want] of Object.entries({
  files: 19, functions: 200, statements: 1731, cfg_functions: 174, cfg_universe: 174,
  unsupported_functions: 47, module_manifests: 1, ffi_cross_module_pairs: 0,
  trace_events: 138754, steps: 19365, dead_code: 0, unreachable: 0, infinite_loop: 0,
  taint_sinks: 6, range_vars: 101, abstract_findings: 34,
  findings: 46, findings_project: 46, findings_test_excluded: 3,
  findings_error: 36, findings_warning: 10, findings_info: 0,
  findings_certain: 2, findings_unknown: 44,
  findings_budget: 6, findings_analysis_state: 6, findings_actionable: 40,
  findings_provenance: 4, clusters: 8, observations: 66,
  tree_digest: '19599e9b25f6fa0c',
})) {
  check(`checkmarx before ${field} = ${want}`, cb[field] === want && cbRef[field] === want, JSON.stringify(cb[field]));
}
check('checkmarx before is the 0.1.55 binary', cb.analyzer_version === '0.1.55', cb.analyzer_version);
check('checkmarx before families = INDEX-OOB 12, TAINT-INDEX 17, BUDGET-EXCEEDED 6, INTEGER-OVERFLOW 11',
  cb.families['INDEX-OOB'].total === 12 && cb.families['TAINT-INDEX'].total === 17 &&
  cb.families['BUDGET-EXCEEDED'].total === 6 && cb.families['INTEGER-OVERFLOW'].total === 11);

for (const [field, want] of Object.entries({
  files: 19, functions: 200, statements: 1731, cfg_functions: 174, cfg_universe: 174,
  unsupported_functions: 47, module_manifests: 1, ffi_cross_module_pairs: 0,
  trace_events: 138754, steps: 19365, dead_code: 0, unreachable: 0, infinite_loop: 0,
  taint_sinks: 6, range_vars: 101, abstract_findings: 33,
  findings: 45, findings_project: 45, findings_test_excluded: 3,
  findings_error: 35, findings_warning: 10, findings_info: 0,
  findings_certain: 2, findings_unknown: 43,
  findings_budget: 6, findings_analysis_state: 6, findings_actionable: 39,
  findings_provenance: 4, clusters: 7, observations: 66,
  tree_digest: '19599e9b25f6fa0c', coverage_complete: false,
})) {
  check(`checkmarx after ${field} = ${want}`, ca[field] === want && caRef[field] === want, JSON.stringify(ca[field]));
}
check('checkmarx after is the 0.1.56 binary', ca.analyzer_version === '0.1.56', ca.analyzer_version);
check('checkmarx after families = INDEX-OOB 11, TAINT-INDEX 17, BUDGET-EXCEEDED 6, INTEGER-OVERFLOW 11',
  ca.families['INDEX-OOB'].total === 11 && ca.families['TAINT-INDEX'].total === 17 &&
  ca.families['BUDGET-EXCEEDED'].total === 6 && ca.families['INTEGER-OVERFLOW'].total === 11);
check('checkmarx findings delta = -1', cb.findings - ca.findings === 1);
check('checkmarx error delta = -1, warning unchanged', cb.findings_error - ca.findings_error === 1 && cb.findings_warning === ca.findings_warning);
check('checkmarx certain unchanged at 2, unknown 44 -> 43',
  cb.findings_certain === 2 && ca.findings_certain === 2 && cb.findings_unknown - ca.findings_unknown === 1);
check('checkmarx actionable 40 -> 39, analysis state unchanged at 6',
  cb.findings_actionable === 40 && ca.findings_actionable === 39 && cb.findings_analysis_state === 6 && ca.findings_analysis_state === 6);
check('checkmarx clusters 8 -> 7', cb.clusters === 8 && ca.clusters === 7);
check('checkmarx abstract_findings delta = -1', cb.abstract_findings - ca.abstract_findings === 1);
check('checkmarx events and steps unchanged', cb.trace_events === ca.trace_events && cb.steps === ca.steps, `${ca.trace_events} events, ${ca.steps} steps`);
check('checkmarx every surviving family count is unchanged',
  sameJson(ca.families['TAINT-INDEX'], cb.families['TAINT-INDEX']) &&
  sameJson(ca.families['BUDGET-EXCEEDED'], cb.families['BUDGET-EXCEEDED']) &&
  sameJson(ca.families['INTEGER-OVERFLOW'], cb.families['INTEGER-OVERFLOW']));
check('checkmarx modalities: may 44 -> 43, witnessed 2 on both',
  sameJson(cb.modalities, { may: 44, proven: 0, witnessed: 2 }) &&
  sameJson(ca.modalities, { may: 43, proven: 0, witnessed: 2 }));
check('checkmarx coverage_complete false on both', cb.coverage_complete === false && ca.coverage_complete === false);

// Checkmarx sidecar: before -> after removes exactly ONE row and adds none.
const cbKeys = cbf.map(key).sort();
const caKeys = checkmarxAfterRows.map(key).sort();
const cRemoved = cbKeys.filter((k) => !caKeys.includes(k));
const cAdded = caKeys.filter((k) => !cbKeys.includes(k));
check('checkmarx sidecar: rows only removed, none added', cAdded.length === 0, `removed ${cRemoved.length}, added ${cAdded.length}`);
check('checkmarx sidecar: exactly 1 row removed', cRemoved.length === 1, String(cRemoved.length));
check('checkmarx sidecar: 46 -> 45 rows', cbf.length === 46 && checkmarxAfterRows.length === 45);
const cRem = cRemoved.length === 1 ? JSON.parse(cRemoved[0]) : {};
check('checkmarx removed row is INDEX-OOB at cli.mbt:69 in parse_args',
  cRem.rule === 'INDEX-OOB' && cRem.file === 'cli.mbt' && cRem.line === 69 && cRem.fn === 'parse_args');
check('checkmarx removed row: reason INDEX-OOB.may-out-of-bounds, method L2-EVA',
  cRem.reason === 'INDEX-OOB.may-out-of-bounds' && cRem.method === 'L2-EVA' && cRem.confidence === 0.6);
check('checkmarx removed row: evidence index [0,0] vs length [0,2147483647]',
  cRem.evidence === 'index [0,0] vs length [0,2147483647]');
check('checkmarx removed row: entry public_entry, modality may, verdict unknown, severity error',
  cRem.entry === 'public_entry' && cRem.modality === 'may' && cRem.verdict === 'unknown' && cRem.severity === 'error');
check('checkmarx after sidecar has no row at cli.mbt:69', checkmarxAfterRows.filter((r) => r.file === 'cli.mbt' && r.line === 69).length === 0);
check('checkmarx after sidecar rules = INDEX-OOB 11, TAINT-INDEX 17, BUDGET-EXCEEDED 6, INTEGER-OVERFLOW 11',
  sameCounts(countBy(checkmarxAfterRows, (r) => r.rule), { 'INDEX-OOB': 11, 'TAINT-INDEX': 17, 'BUDGET-EXCEEDED': 6, 'INTEGER-OVERFLOW': 11 }));
check('checkmarx after sidecar reasons', sameCounts(countBy(checkmarxAfterRows, (r) => r.reason), {
  'BUDGET-EXCEEDED.function-steps': 5, 'BUDGET-EXCEEDED.depth': 1,
  'TAINT-INDEX.unwitnessed': 4, 'TAINT-INDEX.witnessed': 2, 'TAINT-INDEX.may-parameter': 11,
  'INDEX-OOB.may-out-of-bounds': 11, 'INTEGER-OVERFLOW.may-overflow': 11,
}));
check('checkmarx after sidecar entries: public_entry 13, standalone_synthesized 32',
  sameCounts(countBy(checkmarxAfterRows, (r) => r.entry), { public_entry: 13, standalone_synthesized: 32 }));
check('checkmarx after sidecar severity: error 35, warning 10',
  sameCounts(countBy(checkmarxAfterRows, (r) => r.severity), { error: 35, warning: 10 }));
check('checkmarx after sidecar: no exact duplicate rows', new Set(checkmarxAfterRows.map(fullKey)).size === checkmarxAfterRows.length);
check('checkmarx cluster labels: 8 -> 7 clusters (the removed row was a singleton cluster)',
  clusterIds(cbf) === 8 && clusterIds(checkmarxAfterRows) === 7);
check('checkmarx cluster sizes: one singleton cluster disappears, the rest unchanged',
  sameCounts(clusterSizeHist(cbf), { 5: 5, 4: 4, 2: 2, 1: 2, 11: 33 }) &&
  sameCounts(clusterSizeHist(checkmarxAfterRows), { 5: 5, 4: 4, 2: 2, 1: 1, 11: 33 }));
check('checkmarx after INDEX-OOB rows: flow.mbt 7, interproc.mbt 4, none on cli.mbt',
  sameCounts(countBy(checkmarxAfterRows.filter((r) => r.rule === 'INDEX-OOB'), (r) => r.file), { 'flow.mbt': 7, 'interproc.mbt': 4 }));
check('checkmarx summary severity == sidecar severity',
  ca.findings_error === checkmarxAfterRows.filter((r) => r.severity === 'error').length &&
  ca.findings_warning === checkmarxAfterRows.filter((r) => r.severity === 'warning').length);
check('checkmarx actionable == sidecar non-analysis rows',
  ca.findings_actionable === checkmarxAfterRows.filter((r) => r.rule !== 'BUDGET-EXCEEDED' && r.rule !== 'UNSUPPORTED').length);
check('checkmarx analysis_state == sidecar BUDGET + UNSUPPORTED rows',
  ca.findings_analysis_state === checkmarxAfterRows.filter((r) => r.rule === 'BUDGET-EXCEEDED' || r.rule === 'UNSUPPORTED').length);

// Checkmarx reports: the removed site is gone from the after report, still in before.
const cbr = readText('checkmarx_before_report.md');
const car = readText('checkmarx_after_report.md');
check('checkmarx before report names cli.mbt:69', cbr.includes('cli.mbt:69'));
check('checkmarx after report does not name cli.mbt:69', !car.includes('cli.mbt:69'));
check('checkmarx before report says LunaFlow 0.1.55', cbr.includes('LunaFlow 0.1.55'));
check('checkmarx after report says LunaFlow 0.1.56', car.includes('LunaFlow 0.1.56'));
check('checkmarx after report keeps flow.mbt and interproc.mbt INDEX-OOB rows',
  car.includes('flow.mbt:315') && car.includes('interproc.mbt:114'));
const cMetrics = readText('checkmarx_after_metrics.txt');
check('checkmarx metrics: module_manifests 1, cross pairs 0',
  cMetrics.includes('module_manifests\t1') && cMetrics.includes('ffi_cross_module_pairs\t0'));
check('checkmarx metrics: analysis_state 6, actionable 39, coverage false, fail_on none, violations 0',
  cMetrics.includes('findings_analysis_state\t6') && cMetrics.includes('findings_actionable\t39') &&
  cMetrics.includes('coverage_complete\tfalse') && cMetrics.includes('fail_on\tnone') && cMetrics.includes('fail_on_violations\t0'));

console.log(`\nRESULT: ${failures === 0 ? 'PASS' : 'FAIL'} (${checks} checks, ${failures} failure(s))`);
process.exit(failures === 0 ? 0 : 1);
