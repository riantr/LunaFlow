// Re-derive the three-bucket triage and the pinned hashes from docs/qa/round11/.
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const root = path.resolve(__dirname, '..', '..', '..', '..');
const load = (p) => fs.readFileSync(path.join(root, p), 'utf8').trim().split('\n').map((l) => JSON.parse(l));
const sha = (p) => crypto.createHash('sha256').update(fs.readFileSync(path.join(root, p))).digest('hex');
const m = JSON.parse(fs.readFileSync(path.join(root, 'docs/qa/round11/MEASUREMENTS.json'), 'utf8'));
const before = load(m.pinned.before_findings);
const after = load(m.pinned.after_findings);
const hb = sha(m.pinned.before_findings);
const ha = sha(m.pinned.after_findings);
const isTest = (f) => /_test\.mbt$|_wbtest\.mbt$/.test(String(f || ''));
const norm = (r) => (r.scope === 'project' && isTest(r.file) ? 'test' : r.scope);
const COVERAGE = new Set(['BUDGET-EXCEEDED.function-steps', 'BUDGET-EXCEEDED.depth', 'BUDGET-EXCEEDED.abstract-steps', 'BUDGET-EXCEEDED.steps', 'INFINITE-LOOP.cap-reached', 'UNSUPPORTED.unknown']);
const MODEL = new Set([
  'TAINT-ALLOC.may-parameter', 'TAINT-ALLOC.unwitnessed.size-negative', 'TAINT-ALLOC.unwitnessed.size-not-computed', 'TAINT-ALLOC.unwitnessed.size-out-of-model', 'TAINT-ALLOC.unwitnessed',
  'TAINT-INDEX.may-parameter', 'TAINT-INDEX.unwitnessed',
  'TAINT-INDEX-RANGE.parameter-assumed-in-bounds', 'TAINT-INDEX-RANGE.may-in-range', 'TAINT-INDEX-RANGE.unwitnessed',
  'FFI-UNANNOTATED-OWNERSHIP.certain', 'FFI-SIGNATURE-CONFLICT.certain', 'FFI-TARGET-MISMATCH.certain', 'FFI-ADDRESS-UNKNOWN.constant-elsewhere', 'FFI-ADDRESS-CONFLICT.multi-symbol',
  'NONE-DEREF.certain', 'RANGE-VIOLATION.assertion-may-fail', 'FFI-USE-AFTER-MOVE.certain',
]);
const bucketOf = (r) => {
  const k = r.rule + '.' + r.reason.split('.')[1];
  if (COVERAGE.has(k) || r.rule + '.' + r.reason === k) return 'coverage_gap';
  if (MODEL.has(r.reason)) return 'model_artifact';
  return 'needs_source_reading';
};
const got = { model_artifact: 0, coverage_gap: 0, needs_source_reading: 0 };
for (const r of after) got[bucketOf(r)] += 1;
const want = m.openssl.triage_buckets_after;
const ok = ['model_artifact', 'coverage_gap', 'needs_source_reading'].every((k) => got[k] === want[k]);
console.log('pinned before rows', before.length, 'sha256', hb === m.pinned.before_sha256 ? 'ok' : 'MISMATCH');
console.log('pinned after rows', after.length, 'sha256', ha === m.pinned.after_sha256 ? 'ok' : 'MISMATCH');
console.log('triage buckets', JSON.stringify(got), ok ? 'ok' : 'MISMATCH ' + JSON.stringify(want));
process.exit(hb === m.pinned.before_sha256 && ha === m.pinned.after_sha256 && ok ? 0 : 1);
