#!/usr/bin/env node
// Re-derives the round-14 before/after tables from the pinned doWhy files and
// checks the pinned sha256s against MEASUREMENTS.json.  Exit 0 when every check
// agrees; exit 1 with the failing lines.
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

const dir = path.resolve(__dirname, '..');
let checks = 0;
let failures = 0;
const check = (name, ok, detail = '') => {
  checks += 1;
  if (!ok) failures += 1;
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${detail ? ' -- ' + detail : ''}`);
};

const sha = (name) =>
  crypto.createHash('sha256').update(fs.readFileSync(path.join(dir, name))).digest('hex');
const text = (name) => fs.readFileSync(path.join(dir, name), 'utf8');
const rows = (name) =>
  text(name)
    .trim()
    .split(/\r?\n/)
    .filter(Boolean)
    .map((l) => JSON.parse(l));
const countBy = (rs, f) => {
  const m = {};
  for (const r of rs) {
    const k = f(r);
    m[k] = (m[k] || 0) + 1;
  }
  return m;
};
const eq = (a, b) => JSON.stringify(a) === JSON.stringify(b);
const sorted = (o) =>
  Object.fromEntries(Object.entries(o).sort((a, b) => a[0].localeCompare(b[0])));

const meas = JSON.parse(fs.readFileSync(path.join(dir, 'MEASUREMENTS.json'), 'utf8'));
const c = meas.dowhy;

// 1. the pinned files are the files the measurement names
for (const [k, name] of Object.entries({
  before_findings_jsonl: 'dowhy_before_findings.jsonl',
  after_findings_jsonl: 'dowhy_after_findings.jsonl',
  before_summary_json: 'dowhy_before_summary.json',
  after_summary_json: 'dowhy_after_summary.json',
  before_report_md: 'dowhy_before_report.md',
  after_report_md: 'dowhy_after_report.md',
})) {
  check(`sha256 ${name}`, sha(name) === c.sha256[k], `${sha(name)} vs ${c.sha256[k]}`);
}

const bf = rows('dowhy_before_findings.jsonl');
const af = rows('dowhy_after_findings.jsonl');
const before = JSON.parse(text('dowhy_before_summary.json'));
const after = JSON.parse(text('dowhy_after_summary.json'));
const br = text('dowhy_before_report.md');
const ar = text('dowhy_after_report.md');

// 2. the sidecar population
check('before sidecar holds 1293 rows', bf.length === 1293, String(bf.length));
check('after sidecar holds 1293 rows', af.length === 1293, String(af.length));
check('before summary total matches its sidecar', before.findings === bf.length, `${before.findings} vs ${bf.length}`);
check('after summary total matches its sidecar', after.findings === af.length, `${after.findings} vs ${af.length}`);

// 3. S1: the analyzer identifies itself
check('after summary names the analyzer LunaFlow 0.1.53', after.analyzer === 'LunaFlow' && after.analyzer_version === '0.1.53', `${after.analyzer} ${after.analyzer_version}`);
check(
  'after summary records the argv that produced it',
  typeof after.command === 'string' && after.command.includes('analyze') && after.command.includes('--funnel') && after.command.includes('--metrics'),
  after.command ? after.command.slice(0, 60) : '(absent)',
);
check('before summary has no analyzer version', before.analyzer_version === undefined && before.analyzer === undefined);
check(
  'after report section 1 names the analyzer and its command',
  ar.includes('| Analyzer | LunaFlow 0.1.53 |') && ar.includes('| Analyzer command | `'),
);
check('before report has no analyzer row', !br.includes('| Analyzer |'));

// 4. S4: actionable findings and the step budget
check('after summary records max_steps 2000', after.max_steps === 2000, String(after.max_steps));
check('before summary has no max_steps', before.max_steps === undefined);
check(
  'after findings_actionable = findings - findings_budget = 1109',
  after.findings_actionable === 1109 && after.findings_actionable === after.findings - after.findings_budget,
  `${after.findings_actionable}`,
);
check('before summary has no findings_actionable', before.findings_actionable === undefined);
check(
  'after report opens with the coverage-limit sentence',
  ar.includes('**Coverage limit, not defects:** 184 of the 1293 findings') &&
    ar.includes('max_steps=2000') &&
    ar.includes('`findings_actionable` = 1109'),
);
check('before report has no coverage-limit sentence', !br.includes('Coverage limit, not defects'));

// 5. S3: TAINT-ABORT replaces UNSUPPORTED as the abort-sink family
const unsupportedB = bf.filter((x) => x.rule === 'UNSUPPORTED');
const abortA = af.filter((x) => x.rule === 'TAINT-ABORT');
check('before UNSUPPORTED is 111 rows, all UNSUPPORTED.unknown warning',
  unsupportedB.length === 111 &&
    unsupportedB.every((x) => x.reason === 'UNSUPPORTED.unknown' && x.severity === 'warning'),
  String(unsupportedB.length));
check('after UNSUPPORTED is 0 and TAINT-ABORT is 111',
  af.filter((x) => x.rule === 'UNSUPPORTED').length === 0 && abortA.length === 111,
  `${af.filter((x) => x.rule === 'UNSUPPORTED').length} / ${abortA.length}`);
check('after TAINT-ABORT rows are TAINT-ABORT.may-parameter, error',
  abortA.every((x) => x.reason === 'TAINT-ABORT.may-parameter' && x.severity === 'error'));
check(
  'after TAINT-ABORT spans 89 functions in 41 files',
  new Set(abortA.map((x) => x.fn)).size === 89 &&
    new Set(abortA.map((x) => x.file)).size === 41,
  `${new Set(abortA.map((x) => x.fn)).size} functions / ${new Set(abortA.map((x) => x.file)).size} files`,
);
check('TAINT-ABORT carries the abort sink assumption',
  abortA.every((x) => x.assumption.includes('abort or panic sink') || x.assumption.includes('abort/panic') || x.assumption.includes('abort')));
check('after families: TAINT-ABORT 111 project, no UNSUPPORTED key',
  after.families['TAINT-ABORT'].total === 111 &&
    after.families['TAINT-ABORT'].project === 111 &&
    after.families['TAINT-ABORT'].test === 0 &&
    after.families['TAINT-ABORT'].dependency === 0 &&
    after.families['UNSUPPORTED'] === undefined);
check('before families: UNSUPPORTED 111, no TAINT-ABORT key',
  before.families['UNSUPPORTED'].total === 111 && before.families['TAINT-ABORT'] === undefined);

// 6. S5: families carry the project / test / dependency split
const afterFams = Object.values(after.families);
check(
  'after: every family has a project/test/dependency split that adds up',
  afterFams.length > 0 &&
    afterFams.every(
      (f) =>
        typeof f.project === 'number' &&
        typeof f.test === 'number' &&
        typeof f.dependency === 'number' &&
        f.project + f.test + f.dependency === f.total,
    ),
);
check('after: every family is project scope on this run',
  afterFams.every((f) => f.project === f.total && f.test === 0 && f.dependency === 0));
check('after: family totals add up to findings', afterFams.reduce((s, f) => s + f.total, 0) === 1293);
check('before: families carry no scope split',
  Object.values(before.families).every((f) => f.project === undefined && f.test === undefined && f.dependency === undefined));

// 7. the measured summary fields are the ones MEASUREMENTS.json quotes
const beforeKeys = Object.keys(c.summary_before);
const afterKeys = Object.keys(c.summary_after);
check('MEASUREMENTS summary_before matches the pinned summary on every quoted numeric field',
  beforeKeys.every((k) => !(k in before) || eq(c.summary_before[k], before[k])),
);
check('MEASUREMENTS summary_after matches the pinned summary on every quoted field',
  afterKeys.every((k) => !(k in after) || eq(c.summary_after[k], after[k])),
);
check('MEASUREMENTS families_before matches the sidecar',
  eq(sorted(c.families_before), sorted(countBy(bf, (x) => x.rule))),
);
check('MEASUREMENTS families_after matches the sidecar',
  eq(sorted(c.families_after), sorted(countBy(af, (x) => x.rule))),
);

// 8. the numeric difference is the severity shift and the clock only
const changedNumeric = [];
for (const k of Object.keys(after)) {
  if (typeof after[k] !== 'number' || typeof before[k] !== 'number') continue;
  if (after[k] !== before[k]) changedNumeric.push(k);
}
check(
  'only findings_error, findings_warning and elapsed_ms move between the two runs',
  eq(sorted(Object.fromEntries(changedNumeric.map((k) => [k, 0]))),
    sorted({ findings_error: 0, findings_warning: 0, elapsed_ms: 0 })),
  changedNumeric.join(', '),
);
check('findings_error 995 -> 1106 and findings_warning 296 -> 185',
  before.findings_error === 995 && after.findings_error === 1106 &&
    before.findings_warning === 296 && after.findings_warning === 185,
  `${before.findings_error}/${before.findings_warning} -> ${after.findings_error}/${after.findings_warning}`);

// 9. S6: the sidecar carries the cluster key, and it joins the section 0 table
const clusterKey = (r) => JSON.stringify([r.rule, r.reason, r.cluster_message, r.cluster_evidence]);
const groups = new Map();
for (const r of af) {
  const k = clusterKey(r);
  if (!groups.has(k)) groups.set(k, 0);
  groups.set(k, groups.get(k) + 1);
}
check('before sidecar has no cluster_id field', bf.every((x) => !('cluster_id' in x)));
check(
  'after sidecar: every row carries cluster_id, cluster_message, cluster_evidence, cluster_size',
  af.every(
    (x) =>
      typeof x.cluster_id === 'string' &&
      /^C\d+$/.test(x.cluster_id) &&
      typeof x.cluster_message === 'string' &&
      typeof x.cluster_evidence === 'string' &&
      typeof x.cluster_size === 'number',
  ),
);
check('after sidecar: cluster_size equals the rows sharing the cluster key',
  af.every((x) => x.cluster_size === groups.get(clusterKey(x))));
check('after sidecar: distinct cluster ids = 172 and distinct clusters = 172',
  new Set(af.map((x) => x.cluster_id)).size === 172 && groups.size === 172,
  `${new Set(af.map((x) => x.cluster_id)).size} / ${groups.size}`);
check('after summary clusters 172 = project 172, test 0, dependency 0',
  after.clusters === 172 && after.clusters_project === 172 && after.clusters_test === 0 && after.clusters_dependency === 0);

const section0 = (md) => {
  const lines = md.split(/\r?\n/);
  const start = lines.findIndex((l) => l.startsWith('### 0.1 '));
  const end = lines.findIndex((l) => l.startsWith('### 0.2 '));
  const out = [];
  for (let i = start; i < end; i++) {
    const l = lines[i];
    if (!l.startsWith('| ') || l.startsWith('| ---')) continue;
    if (l.startsWith('| Rule |') || l.startsWith('| Cluster |')) continue;
    out.push(l.split('|').map((x) => x.trim()).slice(1, -1));
  }
  return out;
};
const bRows = section0(br);
const aRows = section0(ar);
check('before section 0.1 has 171 rows', bRows.length === 171, String(bRows.length));
check('after section 0.1 has 172 rows', aRows.length === 172, String(aRows.length));
check('after section 0.1 header has the Cluster column and before has not',
  ar.includes('| Cluster | Rule | Reason code | Message shape | Evidence shape | Project | Test | Total |') &&
    !br.includes('| Cluster |'));
check('section 0.1 table rows add up to the findings on both sides',
  bRows.reduce((s, r) => s + Number(r[6]), 0) === 1293 &&
    aRows.reduce((s, r) => s + Number(r[7]), 0) === 1293,
  `${bRows.reduce((s, r) => s + Number(r[6]), 0)} / ${aRows.reduce((s, r) => s + Number(r[7]), 0)}`);
check('after section 0.1 cluster ids equal the summary cluster count',
  new Set(aRows.map((r) => r[0])).size === 172);
check('after section 0.1 cluster ids are the sidecar cluster ids',
  aRows.every((r) => af.some((x) => x.cluster_id === r[0])));
check('MEASUREMENTS cluster rows by rule before matches the report',
  eq(sorted(c.cluster_rows_by_rule_before), sorted(countBy(bRows, (r) => r[0]))));
check('MEASUREMENTS cluster rows by rule after matches the report',
  eq(sorted(c.cluster_rows_by_rule_after), sorted(countBy(aRows, (r) => r[1]))));
check('cluster rows: UNSUPPORTED 3 -> TAINT-ABORT 3 and TAINT-INDEX 153 -> 154',
  c.cluster_rows_by_rule_before['UNSUPPORTED'] === 3 &&
    c.cluster_rows_by_rule_before['TAINT-INDEX'] === 153 &&
    c.cluster_rows_by_rule_after['TAINT-ABORT'] === 3 &&
    c.cluster_rows_by_rule_after['TAINT-INDEX'] === 154);

// 10. S2: the parameter-array cluster evidence no longer says assumed in bounds
const bAssumed = bRows.filter((r) => r[3].includes('assumed in bounds'));
const aParam = aRows.filter((r) => r[4].includes('parameter array (length as modelled'));
check('before section 0.1: 2 assumed-in-bounds rows (31 + 10 findings)',
  bAssumed.length === 2 && bAssumed.reduce((s, r) => s + Number(r[6]), 0) === 41,
  bAssumed.map((r) => r[6]).join(' + '));
check('after section 0.1: 3 parameter-array rows (30 + 10 + 1 findings)',
  aParam.length === 3 && aParam.reduce((s, r) => s + Number(r[7]), 0) === 41,
  aParam.map((r) => r[7]).join(' + '));
check('after parameter-array evidence names the observed index, never assumed in bounds',
  aParam.every((r) => !r[4].includes('assumed in bounds')) &&
    aParam.some((r) => r[4].includes('observed index negative')) &&
    aParam.some((r) => r[4].includes('observed index past the modelled length')) &&
    aParam.some((r) => r[4] === 'synthesized input; parameter array (length as modelled)'));
check('the report says assumed in bounds twice before and zero times after',
  (br.match(/assumed in bounds/g) || []).length === 2 &&
    (ar.match(/assumed in bounds/g) || []).length === 0);
check('the sidecars never carry the phrase assumed in bounds on either side',
  !bf.some((x) => JSON.stringify(x).includes('assumed in bounds')) &&
    !af.some((x) => JSON.stringify(x).includes('assumed in bounds')));
check('MEASUREMENTS parameter-array totals are 31+10 -> 30+10+1',
  c.parameter_array_evidence_before[0].count === 31 &&
    c.parameter_array_evidence_before[1].count === 10 &&
    c.parameter_array_evidence_after[0].count === 30 &&
    c.parameter_array_evidence_after[1].count === 10 &&
    c.parameter_array_evidence_after[2].count === 1);

// 11. the unchanged counts stayed unchanged
const unchanged = [
  'files', 'functions', 'statements', 'unsupported_statements', 'unsupported_expressions',
  'cfg_functions', 'cfg_universe', 'unsupported_functions', 'trace_events', 'steps',
  'dead_code', 'unreachable', 'infinite_loop', 'taint_sinks', 'range_vars', 'level',
  'abstract_findings', 'findings', 'findings_project', 'findings_test', 'findings_dependency',
  'findings_test_excluded', 'include_tests', 'findings_info', 'findings_certain',
  'findings_unknown', 'findings_dynamic', 'findings_abstract', 'findings_budget',
  'budget_functions',
];
check('every non-severity numeric field is unchanged between the two runs',
  unchanged.every((k) => eq(before[k], after[k])),
  unchanged.filter((k) => !eq(before[k], after[k])).join(', '));

console.log('');
console.log(failures === 0 ? `round 14: all ${checks} checks agree.` : `round 14: ${failures} of ${checks} checks FAILED.`);
process.exit(failures === 0 ? 0 : 1);
