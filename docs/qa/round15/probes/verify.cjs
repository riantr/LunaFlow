#!/usr/bin/env node
// Re-derives the round-15 before/after claims from the pinned tesseract and
// moonbit_openssl files and checks the pinned sha256s against
// MEASUREMENTS.json.  Exit 0 when every check agrees; exit 1 with the failing
// lines.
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
  return Object.fromEntries(Object.entries(m).sort((a, b) => a[0].localeCompare(b[0])));
};
const eq = (a, b) => JSON.stringify(a) === JSON.stringify(b);
const mod = (r) => r.modality;

const meas = JSON.parse(text('MEASUREMENTS.json'));

const corpora = [
  {
    key: 'tesseract',
    prefix: 'tess',
    findings: 124,
    beforeError: 69,
    beforeWarning: 52,
    afterError: 56,
    afterWarning: 65,
    info: 3,
    provenance: 13,
    budget: { function_steps: 44, depth: 8, abstract_steps: 0, steps: 0, package: 0 },
    budgetFunctions: 48,
    observations: 269,
    events: 851579,
    digest: '2b4751bf2c751271',
    modalities: { may: 121, proven: 3, witnessed: 0 },
    header: { distinct: 124, sidecar: 124 },
  },
  {
    key: 'openssl',
    prefix: 'openssl',
    findings: 2813,
    beforeError: 2569,
    beforeWarning: 226,
    afterError: 2206,
    afterWarning: 589,
    info: 18,
    provenance: 363,
    budget: { function_steps: 88, depth: 30, abstract_steps: 0, steps: 0, package: 0 },
    budgetFunctions: 109,
    observations: 23351,
    events: 2806330,
    digest: '1582517736a61db7',
    modalities: { may: 2711, proven: 79, witnessed: 23 },
    header: { distinct: 569, sidecar: 2813 },
  },
];

for (const c of corpora) {
  const o = meas[c.key];
  const bf = rows(`${c.prefix}_before_findings.jsonl`);
  const af = rows(`${c.prefix}_after_findings.jsonl`);
  const before = JSON.parse(text(`${c.prefix}_before_summary.json`));
  const after = JSON.parse(text(`${c.prefix}_after_summary.json`));
  const br = text(`${c.prefix}_before_report.md`);
  const ar = text(`${c.prefix}_after_report.md`);
  const am = text(`${c.prefix}_after_metrics.txt`);
  const amLine = (tag) =>
    am
      .split(/\r?\n/)
      .find((l) => l.startsWith(`METRICS\t${tag}\t`)) || '';
  const mField = (line, key) => {
    const m = line.match(new RegExp(`\\t${key}=(-?\\d+)`));
    return m ? Number(m[1]) : -1;
  };

  // 1. the pinned files are the files the measurement names
  for (const [k, name] of Object.entries({
    before_findings_jsonl: `${c.prefix}_before_findings.jsonl`,
    after_findings_jsonl: `${c.prefix}_after_findings.jsonl`,
    before_summary_json: `${c.prefix}_before_summary.json`,
    after_summary_json: `${c.prefix}_after_summary.json`,
    before_report_md: `${c.prefix}_before_report.md`,
    after_report_md: `${c.prefix}_after_report.md`,
    after_metrics_txt: `${c.prefix}_after_metrics.txt`,
  })) {
    check(`${c.key}: sha256 ${name}`, sha(name) === o.sha256[k], `${sha(name)} vs ${o.sha256[k]}`);
  }

  // 2. the sidecar population and counts
  check(`${c.key}: before sidecar holds ${c.findings} rows`, bf.length === c.findings, String(bf.length));
  check(`${c.key}: after sidecar holds ${c.findings} rows`, af.length === c.findings, String(af.length));
  check(`${c.key}: before summary total matches its sidecar`, before.findings === bf.length, `${before.findings} vs ${bf.length}`);
  check(`${c.key}: after summary total matches its sidecar`, after.findings === af.length, `${after.findings} vs ${af.length}`);
  check(`${c.key}: findings total did not move`, before.findings === after.findings, `${before.findings} -> ${after.findings}`);
  check(
    `${c.key}: before severity was ${c.beforeError}/${c.beforeWarning}/${c.info}`,
    before.findings_error === c.beforeError &&
      before.findings_warning === c.beforeWarning &&
      before.findings_info === c.info &&
      eq(countBy(bf, (r) => r.severity), { error: c.beforeError, info: c.info, warning: c.beforeWarning }),
  );
  check(
    `${c.key}: after severity is ${c.afterError}/${c.afterWarning}/${c.info}`,
    after.findings_error === c.afterError &&
      after.findings_warning === c.afterWarning &&
      after.findings_info === c.info &&
      eq(countBy(af, (r) => r.severity), { error: c.afterError, info: c.info, warning: c.afterWarning }),
  );
  check(
    `${c.key}: severity counts add up to findings`,
    after.findings_error + after.findings_warning + after.findings_info === after.findings,
  );

  // 3. S1: provenance-only rows moved from error to warning; nothing else moved
  const provAfter = af.filter(
    (r) => r.reason === 'TAINT-INDEX.unwitnessed' || String(r.reason).startsWith('TAINT-ALLOC.unwitnessed'),
  );
  check(`${c.key}: after provenance-only rows = ${c.provenance}`, provAfter.length === c.provenance, String(provAfter.length));
  check(
    `${c.key}: every provenance-only row is a warning after`,
    provAfter.length > 0 && provAfter.every((r) => r.severity === 'warning'),
  );
  check(
    `${c.key}: the error drop equals the provenance-only rows`,
    c.beforeError - c.afterError === c.provenance,
    `${c.beforeError} -> ${c.afterError}`,
  );
  check(
    `${c.key}: the warning rise equals the provenance-only rows`,
    c.afterWarning - c.beforeWarning === c.provenance,
    `${c.beforeWarning} -> ${c.afterWarning}`,
  );
  check(`${c.key}: info is unchanged`, before.findings_info === after.findings_info);
  check(
    `${c.key}: before summary has no findings_provenance`,
    before.findings_provenance === undefined,
  );
  check(
    `${c.key}: after summary records findings_provenance = ${c.provenance}`,
    after.findings_provenance === c.provenance,
    String(after.findings_provenance),
  );
  check(
    `${c.key}: a may-parameter claim stays an error after`,
    af.filter((r) => r.reason === 'TAINT-INDEX.may-parameter').every((r) => r.severity === 'error'),
  );

  // 4. S2: modality is one word per row, and maps from the verdict
  check(
    `${c.key}: after sidecar has modality on every row`,
    af.every((r) => ['witnessed', 'proven', 'may'].includes(mod(r))),
  );
  check(
    `${c.key}: every unknown row is may, every certain row is witnessed or proven`,
    af.every((r) =>
      r.verdict === 'unknown'
        ? mod(r) === 'may'
        : mod(r) === 'witnessed' || mod(r) === 'proven',
    ),
  );
  check(
    `${c.key}: after modality counts = ${JSON.stringify(c.modalities)}`,
    ['witnessed', 'proven', 'may'].every(
      (k) =>
        af.filter((r) => mod(r) === k).length === c.modalities[k] &&
        after.modalities[k] === c.modalities[k],
    ),
    JSON.stringify(countBy(af, mod)),
  );
  check(
    `${c.key}: modalities sum to findings`,
    Object.values(after.modalities).reduce((a, b) => a + b, 0) === after.findings,
  );
  check(`${c.key}: before summary has no modalities`, before.modalities === undefined);
  check(
    `${c.key}: before sidecar has no modality field`,
    bf.every((r) => !('modality' in r)),
  );
  check(
    `${c.key}: before summary has no tree_digest`,
    before.tree_digest === undefined,
  );
  check(
    `${c.key}: after every certain dynamic row is witnessed`,
    af.filter((r) => r.verdict === 'certain' && String(r.method).startsWith('dynamic')).every(
      (r) => mod(r) === 'witnessed',
    ) && af.filter((r) => r.verdict === 'certain' && !String(r.method).startsWith('dynamic')).every((r) => mod(r) === 'proven'),
  );

  // 5. S3: precondition label
  check(`${c.key}: after sidecar has precondition on every row`, af.every((r) => typeof r.precondition === 'string'));
  check(
    `${c.key}: standalone synthesized rows state the callers are not modelled`,
    af.filter((r) => r.entry === 'standalone_synthesized').every(
      (r) => r.precondition === 'no precondition stated here; the callers are not modelled',
    ) && af.some((r) => r.entry === 'standalone_synthesized'),
  );
  check(
    `${c.key}: public entry rows state the entry is public`,
    af.filter((r) => r.entry === 'public_entry').every(
      (r) => r.precondition === 'public entry: callers are not modelled',
    ) && af.some((r) => r.entry === 'public_entry'),
  );
  check(
    `${c.key}: test-entry rows carry no precondition`,
    af.filter((r) => r.entry === 'test_entry').every((r) => r.precondition === ''),
  );
  check(`${c.key}: before sidecar has no precondition field`, bf.every((r) => !('precondition' in r)));
  check(
    `${c.key}: after report section 10.1 names precondition, modality and range`,
    ar.includes('`precondition`') && ar.includes('`modality`') && ar.includes('`range`'),
  );

  // 6. S4: range names the modelled value / interval
  const rangeFamilies = ['INDEX-OOB', 'INTEGER-OVERFLOW', 'DIVISION-BY-ZERO', 'RANGE-VIOLATION'];
  check(
    `${c.key}: every ranged family row after carries a range`,
    af.filter((r) => rangeFamilies.includes(r.rule)).every((r) => typeof r.range === 'string' && r.range !== '') &&
      af.some((r) => rangeFamilies.includes(r.rule)),
  );
  check(
    `${c.key}: every TAINT-INDEX row with an observed value carries a range`,
    af.filter((r) => r.rule === 'TAINT-INDEX' && String(r.evidence).includes(' = ')).every(
      (r) => typeof r.range === 'string' && r.range.startsWith('observed index '),
    ),
  );
  check(
    `${c.key}: families without an interval carry an empty range`,
    af.filter((r) => r.rule === 'BUDGET-EXCEEDED').every((r) => r.range === '') &&
      af.filter((r) => r.rule === 'UNREACHABLE').every((r) => r.range === ''),
  );
  check(
    `${c.key}: after range rows = ${o.sidecar_after.range_rows}`,
    af.filter((r) => r.range !== '').length === o.sidecar_after.range_rows,
  );
  check(`${c.key}: before sidecar has no range field`, bf.every((r) => !('range' in r)));
  check(
    `${c.key}: the range is the evidence for INDEX-OOB`,
    af.filter((r) => r.rule === 'INDEX-OOB' && r.range !== '').every(
      (r) => r.range.includes('index [') && r.range.includes('length ['),
    ),
  );

  // 7. S5: the budget attribution
  check(
    `${c.key}: after budget_by_cap = ${JSON.stringify(c.budget)}`,
    Object.keys(c.budget).every((k) => after.budget_by_cap[k] === c.budget[k]) &&
      Object.keys(after.budget_by_cap).length === Object.keys(c.budget).length,
    JSON.stringify(after.budget_by_cap),
  );
  check(
    `${c.key}: the caps add up to findings_budget`,
    c.budget.function_steps + c.budget.depth + c.budget.abstract_steps + c.budget.steps ===
      after.findings_budget,
  );
  check(`${c.key}: before summary has no budget_by_cap`, before.budget_by_cap === undefined);
  check(
    `${c.key}: after summary names the other two budgets (max_depth 6, package 400000)`,
    after.max_steps === 2000 && after.max_depth === 6 && after.package_step_budget === 400000,
  );
  check(
    `${c.key}: before summary has no max_depth/package_step_budget`,
    before.max_depth === undefined && before.package_step_budget === undefined,
  );
  check(
    `${c.key}: after report attributes budget rows to the caps`,
    ar.includes(`per-function step budget \`max_steps=2000\`: ${c.budget.function_steps} row(s)`) &&
      ar.includes(`recursion depth \`max_depth=6\`: ${c.budget.depth} row(s)`) &&
      ar.includes(`the budget rows come from ${c.budgetFunctions} function(s)`) &&
      ar.includes('`findings_actionable` = ' + (after.findings - after.findings_budget)),
    `budget=${after.findings_budget}`,
  );
  check(
    `${c.key}: before report does not attribute budget rows to depth`,
    !br.includes('recursion depth `max_depth=') &&
      !br.includes('package step budget `'),
  );

  // 8. S6: counts labelled, tree digest, budgets in section 1
  check(
    `${c.key}: after section 0.1 labels distinct rows, sidecar rows and observations`,
    ar.includes(
      `The table holds ${c.header.distinct} distinct row(s); the \`_findings.jsonl\` sidecar holds ${c.header.sidecar} row(s) across all scopes; the packages reported ${c.observations} observation(s) before de-duplication.`,
    ),
  );
  check(
    `${c.key}: before section 0.1 does not carry the label line`,
    !br.includes('distinct row(s); the'),
  );
  check(
    `${c.key}: after tree_digest = ${c.digest}`,
    after.tree_digest === c.digest && /^[0-9a-f]{16}$/.test(after.tree_digest),
    String(after.tree_digest),
  );
  check(
    `${c.key}: after report section 1 pins the tree digest and the three budgets`,
    ar.includes(`| Source tree digest | \`${c.digest}\` (poly60 over the parsed paths and lines) |`) &&
      ar.includes('| Per-function step budget | `max_steps=2000` |') &&
      ar.includes('| Recursion depth budget | `max_depth=6` |') &&
      ar.includes('| Per-package step budget | `400000` steps |'),
  );
  check(
    `${c.key}: before report has no tree digest row`,
    !br.includes('| Source tree digest |'),
  );
  check(
    `${c.key}: after summary records observations = ${c.observations}`,
    after.observations === c.observations,
    String(after.observations),
  );
  check(`${c.key}: before summary has no observations`, before.observations === undefined);

  // 9. the metrics block agrees with the summary on every shared quantity
  check(
    `${c.key}: metrics funcs line names max-steps and max-depth`,
    amLine('funcs').includes('max-steps=2000') && amLine('funcs').includes('max-depth=6'),
  );
  check(
    `${c.key}: metrics packages line carries observations, not findings`,
    amLine('packages').includes(`observations=${c.observations}`) &&
      !/\tfindings=\d/.test(amLine('packages')),
  );
  check(
    `${c.key}: metrics events equals summary trace_events (${c.events})`,
    mField(amLine('packages'), 'events') === after.trace_events && after.trace_events === c.events,
    `${mField(amLine('packages'), 'events')} vs ${after.trace_events}`,
  );
  check(
    `${c.key}: metrics findings line equals summary (total/sidecar/severity)`,
    mField(amLine('findings'), 'total') === after.findings &&
      mField(amLine('findings'), 'sidecar-rows') === after.findings &&
      mField(amLine('findings'), 'error') === after.findings_error &&
      mField(amLine('findings'), 'warning') === after.findings_warning &&
      mField(amLine('findings'), 'info') === after.findings_info &&
      mField(amLine('findings'), 'observations') === c.observations,
  );
  check(
    `${c.key}: metrics budget line equals summary budget_by_cap`,
    mField(amLine('budget'), 'function-steps-exhausted') === c.budget.function_steps &&
      mField(amLine('budget'), 'depth-exhausted') === c.budget.depth &&
      mField(amLine('budget'), 'abstract-steps-exhausted') === c.budget.abstract_steps &&
      mField(amLine('budget'), 'packages-exhausted') === c.budget.package &&
      mField(amLine('budget'), 'max-steps') === 2000 &&
      mField(amLine('budget'), 'max-depth') === 6 &&
      mField(amLine('budget'), 'package-budget') === 400000,
  );

  // 10. per-corpus specific readings
  if (c.key === 'tesseract') {
    check(
      'tesseract: the 13 unwitnessed TAINT-INDEX rows are the moved rows',
      provAfter.every((r) => r.reason === 'TAINT-INDEX.unwitnessed') &&
        provAfter.length === 13,
    );
    check(
      'tesseract: TAINT-INDEX.unwitnessed ranges name the modelled index and length',
      provAfter.every((r) =>
        /^observed index \S+ \(modelled\); array length (unknown|\d+ as modelled)$/.test(r.range),
      ) &&
        provAfter.some((r) => r.range === 'observed index -1 (modelled); array length 0 as modelled') &&
        provAfter.some((r) => r.range === 'observed index ? (modelled); array length unknown'),
    );
    check(
      'tesseract: the 52 budget rows are 44 function-steps + 8 depth over 48 functions',
      after.findings_budget === 52 && after.budget_functions === 48,
    );
    check(
      'tesseract: before report used to name only max_steps',
      br.includes('`max_steps=2000`') && !br.includes('recursion depth `max_depth='),
    );
  } else {
    check(
      'openssl: the 363 provenance-only rows are TAINT-INDEX and TAINT-ALLOC unwitnessed',
      provAfter.every(
        (r) => r.reason === 'TAINT-INDEX.unwitnessed' || r.reason.startsWith('TAINT-ALLOC.unwitnessed'),
      ) && provAfter.length === 363,
    );
    check(
      'openssl: the 5 public reader get_u16/get_u24 TAINT-INDEX rows stay, now warnings',
      af.filter(
        (r) =>
          r.fn === 'get_u16' || r.fn === 'get_u24',
      ).filter((r) => r.reason === 'TAINT-INDEX.unwitnessed' && r.entry === 'public_entry').length === 5 &&
        af.filter(
          (r) =>
            (r.fn === 'get_u16' || r.fn === 'get_u24') && r.reason === 'TAINT-INDEX.unwitnessed',
        ).every((r) => r.severity === 'warning' && r.range.startsWith('observed index ')),
    );
    check(
      'openssl: keccak_absorb range reports the modelled index and length',
      af.some(
        (r) =>
          r.fn === 'keccak_absorb' &&
          r.range === 'observed index 0 (modelled); array length 0 as modelled',
      ),
    );
    check(
      'openssl: the 118 budget rows are 88 function-steps + 30 depth over 109 functions',
      after.findings_budget === 118 && after.budget_functions === 109,
    );
    check(
      'openssl: before report used to name only max_steps',
      br.includes('`max_steps=2000`') && !br.includes('recursion depth `max_depth='),
    );
  }
}

console.log(`\nRESULT: ${failures === 0 ? 'PASS' : 'FAIL'} (${checks} checks, ${failures} failure(s))`);
process.exit(failures === 0 ? 0 : 1);
