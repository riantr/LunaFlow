// Re-derive the findings LunaFlow 0.1.50 reports in the functions that hold
// the four real defects recorded by the moonbit_openssl round-7 ledger
// (moonbit_openssl/evidence/qa/round-7-lunaflow-qa.md section 3).
//
// The defects and their fixes are in the moonbit_openssl source tree; this
// probe only re-reads the pinned 0.1.50 sidecar in docs/qa/round11/ so the
// counts quoted in docs/qa/round11/OPENSSL_FOUR_DEFECTS.md are not typed.
//
// Usage: node docs/qa/round11/probes/defect_sites.cjs
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

const root = path.resolve(__dirname, '..', '..', '..', '..');
const SIDECAR = 'docs/qa/round11/openssl_after_findings.jsonl';
const EXPECTED_SHA =
  '0e7d956a9bcd73656810065025e1418d44f2c120f5a3171b27dfd36a550773fa';

const rows = fs
  .readFileSync(path.join(root, SIDECAR), 'utf8')
  .trim()
  .split('\n')
  .map((l) => JSON.parse(l));
const sha = crypto
  .createHash('sha256')
  .update(fs.readFileSync(path.join(root, SIDECAR)))
  .digest('hex');

let checks = 0;
let failures = 0;
const check = (name, ok, detail = '') => {
  checks += 1;
  if (!ok) failures += 1;
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${detail ? ' -- ' + detail : ''}`);
};

const group = (file, fn) => rows.filter((r) => r.file === file && r.fn === fn);
const counts = (file, fn) => {
  const by = {};
  for (const r of group(file, fn)) by[r.rule + '/' + r.verdict] = (by[r.rule + '/' + r.verdict] || 0) + 1;
  return by;
};
const lines = (file, fn) => group(file, fn).map((r) => r.line);
const sameJson = (a, b) => JSON.stringify(a) === JSON.stringify(b);
const sorted = (o) => Object.fromEntries(Object.keys(o).sort().map((k) => [k, o[k]]));

check('pinned 0.1.50 after sidecar sha256', sha === EXPECTED_SHA, sha.slice(0, 12));

// --- Defect 1: asn1/asn1.mbt asn1_read (length guard wraps) ----------------
// The fixed guard is line 132.  The rows left are the cursor increments.
{
  const c = sorted(counts('asn1/asn1.mbt', 'asn1_read'));
  check(
    'D1 asn1_read: 1 TAINT-INDEX unknown + 4 INTEGER-OVERFLOW certain',
    sameJson(c, { 'INTEGER-OVERFLOW/certain': 4, 'TAINT-INDEX/unknown': 1 }),
    JSON.stringify(c),
  );
  check(
    'D1 asn1_read: rows at 80, 89, 99, 108, 125 and none on the fixed guard at 132',
    sameJson(lines('asn1/asn1.mbt', 'asn1_read').sort((a, b) => a - b), [80, 89, 99, 108, 125]),
    lines('asn1/asn1.mbt', 'asn1_read').join(','),
  );
}

// --- Defect 2: ssl/tls.mbt tls_read_record, handshake_read (negative offset)
// Fixed guards at 142 and 178; the access lines are 150 and 185.
// 0.1.50 reports INTEGER-OVERFLOW at the guard lines themselves: the guard
// still adds `offset + 5` / `offset + 4` and can wrap for a large positive
// offset (the residual recorded in the document).
{
  const c1 = sorted(counts('ssl/tls.mbt', 'tls_read_record'));
  check('D2 tls_read_record: 4 INTEGER-OVERFLOW certain', sameJson(c1, { 'INTEGER-OVERFLOW/certain': 4 }), JSON.stringify(c1));
  check(
    'D2 tls_read_record: rows at 142, 145, 146, 154; none on the access line 150',
    sameJson(lines('ssl/tls.mbt', 'tls_read_record').sort((a, b) => a - b), [142, 145, 146, 154]),
    lines('ssl/tls.mbt', 'tls_read_record').join(','),
  );
  const c2 = sorted(counts('ssl/tls.mbt', 'handshake_read'));
  check('D2 handshake_read: 4 INTEGER-OVERFLOW certain', sameJson(c2, { 'INTEGER-OVERFLOW/certain': 4 }), JSON.stringify(c2));
  check(
    'D2 handshake_read: rows at 178, 181, 182, 196; none on the access line 185',
    sameJson(lines('ssl/tls.mbt', 'handshake_read').sort((a, b) => a - b), [178, 181, 182, 196]),
    lines('ssl/tls.mbt', 'handshake_read').join(','),
  );
  check(
    'D2 residual: INTEGER-OVERFLOW is reported on the fixed guard lines 142 and 178',
    lines('ssl/tls.mbt', 'tls_read_record').includes(142) && lines('ssl/tls.mbt', 'handshake_read').includes(178),
  );
}

// --- Defect 3: rsa/rsa.mbt rsa_sign_pss, rsa_verify_pss (bound check wraps)
// Fixed guards at 495 and 574.  No row lands on either guard.
{
  const c1 = sorted(counts('rsa/rsa.mbt', 'rsa_sign_pss'));
  check(
    'D3 rsa_sign_pss: 14 rows -- 5 TAINT-ALLOC unknown, 4 TAINT-INDEX unknown, 5 INDEX-OOB certain',
    sameJson(c1, { 'INDEX-OOB/certain': 5, 'TAINT-ALLOC/unknown': 5, 'TAINT-INDEX/unknown': 4 }),
    JSON.stringify(c1),
  );
  check('D3 rsa_sign_pss: no row on the fixed guard at 495', !lines('rsa/rsa.mbt', 'rsa_sign_pss').includes(495));
  const c2 = sorted(counts('rsa/rsa.mbt', 'rsa_verify_pss'));
  check(
    'D3 rsa_verify_pss: 12 rows -- 3 TAINT-ALLOC unknown, 2 TAINT-INDEX unknown, 6 INDEX-OOB certain, 1 INTEGER-OVERFLOW certain',
    sameJson(c2, { 'INDEX-OOB/certain': 6, 'INTEGER-OVERFLOW/certain': 1, 'TAINT-ALLOC/unknown': 3, 'TAINT-INDEX/unknown': 2 }),
    JSON.stringify(c2),
  );
  check('D3 rsa_verify_pss: no row on the fixed guard at 574', !lines('rsa/rsa.mbt', 'rsa_verify_pss').includes(574));
}

// --- Defect 4: kdf/kdf.mbt + kdf/scrypt.mbt (no parameter validation) ------
// Validation guards: kdf.mbt 31-36 (pbkdf2), 107-109 (hkdf_expand),
// 167-169 (tls12_prf), 219-224 (hkdf_expand_label), scrypt.mbt 152-169.
{
  const c = {
    pbkdf2: sorted(counts('kdf/kdf.mbt', 'pbkdf2')),
    hkdf_expand: sorted(counts('kdf/kdf.mbt', 'hkdf_expand')),
    hkdf: sorted(counts('kdf/kdf.mbt', 'hkdf')),
    tls12_prf: sorted(counts('kdf/kdf.mbt', 'tls12_prf')),
    hkdf_expand_label: sorted(counts('kdf/kdf.mbt', 'hkdf_expand_label')),
    scrypt: sorted(counts('kdf/scrypt.mbt', 'scrypt')),
  };
  const want = {
    pbkdf2: { 'TAINT-ALLOC/unknown': 3 },
    hkdf_expand: { 'TAINT-ALLOC/unknown': 5 },
    hkdf: {},
    tls12_prf: { 'TAINT-ALLOC/certain': 1, 'TAINT-ALLOC/unknown': 3 },
    hkdf_expand_label: { 'TAINT-ALLOC/unknown': 1 },
    scrypt: { 'INTEGER-OVERFLOW/certain': 3, 'TAINT-ALLOC/unknown': 1 },
  };
  for (const k of Object.keys(want)) {
    check(`D4 ${k}: ${JSON.stringify(want[k])}`, sameJson(c[k], want[k]), JSON.stringify(c[k]));
  }
  const guardLines = {
    pbkdf2: [31, 32, 34, 35],
    hkdf_expand: [107, 108],
    tls12_prf: [167, 168],
    hkdf_expand_label: [219, 220, 222, 223],
  };
  const hit = [];
  for (const fn of Object.keys(guardLines)) {
    for (const l of lines('kdf/kdf.mbt', fn)) if (guardLines[fn].includes(l)) hit.push(`kdf.mbt:${fn}:${l}`);
  }
  for (const l of lines('kdf/scrypt.mbt', 'scrypt')) if (l >= 152 && l <= 169) hit.push(`scrypt.mbt:scrypt:${l}`);
  check('D4 no row on any validation guard line', hit.length === 0, hit.join(' '));
  check(
    'D4 scrypt rows at 170, 171, 171, 176 (one TAINT-ALLOC and one INTEGER-OVERFLOW at 171)',
    sameJson(lines('kdf/scrypt.mbt', 'scrypt').sort((a, b) => a - b), [170, 171, 171, 176]),
    lines('kdf/scrypt.mbt', 'scrypt').join(','),
  );
}

console.log(`${checks - failures}/${checks} checked`);
process.exit(failures === 0 ? 0 : 1);
