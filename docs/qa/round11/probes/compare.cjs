// Round-11 before/after comparison over the openssl findings JSONL.
const fs = require('fs');
const load = (p) => fs.readFileSync(p, 'utf8').trim().split('\n').map((l) => JSON.parse(l));
const before = load('docs/qa/round11/openssl_before_findings.jsonl');
const after = load('docs/qa/round11/openssl_after_findings.jsonl');
const isTest = (f) => /_test\.mbt$|_wbtest\.mbt$/.test(String(f || ''));
function norm(r) {
  if (r.scope === 'project' && isTest(r.file)) return 'test';
  return r.scope;
}
function counts(rows) {
  const byScope = new Map();
  const byRuleScope = new Map();
  const byRule = new Map();
  for (const r of rows) {
    const s = norm(r);
    byScope.set(s, (byScope.get(s) || 0) + 1);
    byRule.set(r.rule, (byRule.get(r.rule) || 0) + 1);
    const k = r.rule + '|' + s;
    byRuleScope.set(k, (byRuleScope.get(k) || 0) + 1);
  }
  return { byScope, byRuleScope, byRule };
}
const b = counts(before), a = counts(after);
console.log('total before', before.length, 'after', after.length, 'delta', after.length - before.length);
console.log('scope before', JSON.stringify([...b.byScope.entries()].sort()));
console.log('scope after ', JSON.stringify([...a.byScope.entries()].sort()));
console.log('\n== rule x scope: before -> after (delta) ==');
const keys = new Set([...b.byRuleScope.keys(), ...a.byRuleScope.keys()]);
const rows = [];
for (const k of keys) {
  const bv = b.byRuleScope.get(k) || 0, av = a.byRuleScope.get(k) || 0;
  if (bv !== av) rows.push({ k, bv, av, d: av - bv });
}
for (const r of rows.sort((x, y) => Math.abs(y.d) - Math.abs(x.d) || x.k.localeCompare(y.k))) {
  console.log(String(r.bv).padStart(5), '->', String(r.av).padStart(5), `(${r.d >= 0 ? '+' : ''}${r.d})`, r.k);
}
console.log('\n== rule totals unchanged/changed ==');
for (const k of [...new Set([...b.byRule.keys(), ...a.byRule.keys()])].sort()) {
  const bv = b.byRule.get(k) || 0, av = a.byRule.get(k) || 0;
  console.log(String(bv).padStart(5), '->', String(av).padStart(5), `(${av - bv >= 0 ? '+' : ''}${av - bv})`, k);
}
// message-shape families for before (shape key = rule+message normalized) vs after
function shapes(rows) {
  const m = new Map();
  for (const r of rows) {
    const s = r.rule + ' | ' + r.message.replace(/`[^`]+`/g, '`X`').replace(/\d+/g, 'N');
    m.set(s, (m.get(s) || 0) + 1);
  }
  return m;
}
const bs = shapes(before), as = shapes(after);
console.log('\n== distinct message shapes before', bs.size, 'after', as.size, '==');
console.log('\n== new shapes after ==');
for (const [k, v] of [...as.entries()].sort((x, y) => y[1] - x[1])) if (!bs.has(k)) console.log(v, k);
console.log('\n== vanished shapes (before only) ==');
for (const [k, v] of [...bs.entries()].sort((x, y) => y[1] - x[1])) if (!as.has(k)) console.log(v, k);
// certain hedge check after
const hedge = after.filter((r) => r.verdict === 'certain' && /witnessed|If that slot|may control an allocation size; no/.test(r.message));
console.log('\nafter certain rows whose message says "witnessed"/"no ... witnessed":', hedge.length);
for (const r of hedge.slice(0, 5)) console.log('  ', r.rule, r.reason, r.file, r.line, r.message);
// declared fields
const missing = after.filter((r) => !('reason' in r) || !('assumption' in r) || !('witnessed' in r) || !('model_state' in r));
console.log('after rows missing reason/assumption/witnessed/model_state:', missing.length);
const reasons = new Map();
for (const r of after) reasons.set(r.rule + ' | ' + r.reason, (reasons.get(r.rule + ' | ' + r.reason) || 0) + 1);
console.log('\n== reason codes after ==');
for (const [k, v] of [...reasons.entries()].sort((x, y) => y[1] - x[1])) console.log(String(v).padStart(5), k);
