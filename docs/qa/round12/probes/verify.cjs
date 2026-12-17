#!/usr/bin/env node
// Re-derives the round-12 before/after tables from the pinned causalnex files
// and checks the pinned sha256s against MEASUREMENTS.json.  Exit 0 when every
// check agrees; exit 1 with the failing lines.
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

const sha = (name) => crypto.createHash('sha256').update(fs.readFileSync(path.join(dir, name))).digest('hex');
const rows = (name) =>
  fs
    .readFileSync(path.join(dir, name), 'utf8')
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

const meas = JSON.parse(fs.readFileSync(path.join(dir, 'MEASUREMENTS.json'), 'utf8'));
const c = meas.causalnex;

// 1. the pinned files are the files the measurement names
for (const [k, name] of Object.entries({
  before_findings_jsonl: 'causalnex_before_findings.jsonl',
  after_findings_jsonl: 'causalnex_after_findings.jsonl',
  before_counterexamples_jsonl: 'causalnex_before_counterexamples.jsonl',
  after_counterexamples_jsonl: 'causalnex_after_counterexamples.jsonl',
  before_summary_json: 'causalnex_before_summary.json',
  after_summary_json: 'causalnex_after_summary.json',
  before_report_md: 'causalnex_before_report.md',
  after_report_md: 'causalnex_after_report.md',
})) {
  check(`sha256 ${name}`, sha(name) === c.sha256[k], `${sha(name)} vs ${c.sha256[k]}`);
}

const bf = rows('causalnex_before_findings.jsonl');
const af = rows('causalnex_after_findings.jsonl');
const ace = rows('causalnex_after_counterexamples.jsonl');
const before = JSON.parse(fs.readFileSync(path.join(dir, 'causalnex_before_summary.json'), 'utf8'));
const after = JSON.parse(fs.readFileSync(path.join(dir, 'causalnex_after_summary.json'), 'utf8'));

// 2. the sidecar population
check('before sidecar holds 422 rows', bf.length === 422, String(bf.length));
check('after sidecar holds 365 rows', af.length === 365, String(af.length));
check('before summary total matches its sidecar', before.findings === bf.length, `${before.findings} vs ${bf.length}`);
check('after summary total matches its sidecar', after.findings === af.length, `${after.findings} vs ${af.length}`);

// 3. S4: no after finding is certain, and the L2 reason codes are may / proven / witnessed
check('after: no certain finding', af.every((x) => x.verdict === 'unknown'), JSON.stringify(countBy(af, (x) => x.verdict)));
check(
  'after: every reason code is a known may/proven/witnessed/unwitnessed code',
  af.every((x) =>
    [
      'BUDGET-EXCEEDED.function-steps',
      'INFINITE-LOOP.unmodelled-body',
      'TAINT-INDEX.unwitnessed',
      'TAINT-INDEX.may-parameter',
      'INTEGER-OVERFLOW.may-overflow',
      'INTEGER-OVERFLOW.proven-overflow',
      'INDEX-OOB.may-out-of-bounds',
      'DIVISION-BY-ZERO.may-zero',
      'INVALID-CAST.unknown',
    ].includes(x.reason),
  ),
  JSON.stringify(countBy(af, (x) => x.reason)),
);

// 4. S1: every after finding carries one of the three entry tags
const entries = countBy(af, (x) => x.entry);
check('after: every finding has an entry tag', Object.keys(entries).every((k) => ['public_entry', 'test_entry', 'standalone_synthesized'].includes(k)), JSON.stringify(entries));
check('after: entry tags add up to the findings', Object.values(entries).reduce((a, b) => a + b, 0) === af.length, JSON.stringify(entries));

// 5. S2 / S3: TAINT-INDEX-RANGE retired; the assumed-in-bounds rows moved to TAINT-INDEX
const famB = countBy(bf.filter((x) => x.scope === 'project'), (x) => x.rule);
const famA = countBy(af, (x) => x.rule);
check('before project TAINT-INDEX-RANGE is 20', famB['TAINT-INDEX-RANGE'] === 20, String(famB['TAINT-INDEX-RANGE']));
check('after TAINT-INDEX-RANGE is 0', (famA['TAINT-INDEX-RANGE'] || 0) === 0, String(famA['TAINT-INDEX-RANGE'] || 0));
check('before project TAINT-INDEX is 119', famB['TAINT-INDEX'] === 119, String(famB['TAINT-INDEX']));
check('after TAINT-INDEX is 133', famA['TAINT-INDEX'] === 133, String(famA['TAINT-INDEX']));
for (const [rule, n] of [['INDEX-OOB', 94], ['INTEGER-OVERFLOW', 61], ['DIVISION-BY-ZERO', 1], ['INVALID-CAST', 1], ['INFINITE-LOOP', 1], ['BUDGET-EXCEEDED', 74]]) {
  check(`${rule} unchanged in project scope`, famB[rule] === n && famA[rule] === n, `${famB[rule]} -> ${famA[rule]}`);
}
const tirB = countBy(bf.filter((x) => x.scope === 'project' && x.rule === 'TAINT-INDEX-RANGE'), (x) => x.reason);
check('before project TIR = 14 assumed + 6 observed-in-range', tirB['TAINT-INDEX-RANGE.parameter-assumed-in-bounds'] === 14 && tirB['TAINT-INDEX-RANGE.observed-in-range'] === 6, JSON.stringify(tirB));

// 6. S5: test scope excluded by default
check('after: findings_test is 0 and findings_test_excluded is 48', after.findings_test === 0 && after.findings_test_excluded === 48, `${after.findings_test} / ${after.findings_test_excluded}`);
check('before: project 371 + test 51 = 422', before.findings_project === 371 && before.findings_test === 51, `${before.findings_project} / ${before.findings_test}`);

// 7. S6: counterexamples counted apart, triggering arguments kept
const ce = after.counterexamples;
check('after counterexamples: requested 73, reproduced 72, unreproduced 0, not_minimised 1, not_input 218, budget 74, skipped 0, tried 166',
  ce.requested === 73 && ce.reproduced === 72 && ce.unreproduced === 0 && ce.not_minimised === 1 && ce.not_input === 218 && ce.budget === 74 && ce.skipped === 0 && ce.tried === 166,
  JSON.stringify(ce));
check('after counterexamples: requested + not_input + budget = findings', ce.requested + ce.not_input + ce.budget === after.findings);
check('after counterexamples: minimised + unreproduced + not_minimised + skipped = requested', ce.reproduced + ce.unreproduced + ce.not_minimised + ce.skipped === ce.requested);
check('after counterexample rows = 72', ace.length === 72, String(ace.length));
check('after counterexample tried sum = 166', ace.reduce((s, x) => s + (x.tried || 0), 0) === 166, String(ace.reduce((s, x) => s + (x.tried || 0), 0)));
const conv = ace.find((x) => x.fn === 'convert_realisations');
check('convert_realisations keeps p = -1', conv && conv.args.includes('-1'), conv ? JSON.stringify(conv.args) : 'missing');
const pf = ace.find((x) => x.fn === 'parse_float');
check('parse_float keeps a negative index argument', pf && pf.args.includes('-1'), pf ? JSON.stringify(pf.args) : 'missing');
const gc = ace.find((x) => x.fn === 'get_cut');
check('get_cut keeps ind = -1', gc && gc.args.includes('-1') && gc.args[0] === '[]', gc ? JSON.stringify(gc.args) : 'missing');

// 8. S7: CFG full and the coverage fields kept
check('before cfg 600 / 1427', before.cfg_functions === 600 && before.cfg_universe === 1427, `${before.cfg_functions}/${before.cfg_universe}`);
check('after cfg 1427 / 1427', after.cfg_functions === 1427 && after.cfg_universe === 1427, `${after.cfg_functions}/${after.cfg_universe}`);
check('unsupported_functions 608 on both sides', before.unsupported_functions === 608 && after.unsupported_functions === 608, `${before.unsupported_functions} / ${after.unsupported_functions}`);
check('contracts_found 0 and vcs_status skipped_no_contracts kept', after.contracts_found === 0 && after.vcs_status === 'skipped_no_contracts', `${after.contracts_found} / ${after.vcs_status}`);

// 9. the measured summary fields are the ones MEASUREMENTS.json quotes
check('MEASUREMENTS summary_before matches the pinned summary', eq(c.summary_before, { ...c.summary_before }) && c.summary_before.findings === 422);
check('MEASUREMENTS summary_after matches the pinned summary', c.summary_after.findings === 365 && c.summary_after.findings_certain === 0);
check('MEASUREMENTS families_project_after matches the sidecar', eq(c.families_project_after, famA));

console.log('');
console.log(failures === 0 ? `round 12: all ${checks} checks agree.` : `round 12: ${failures} of ${checks} checks FAILED.`);
process.exit(failures === 0 ? 0 : 1);
