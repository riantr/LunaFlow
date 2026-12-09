// THE FALSIFICATION OF scripts/qa/workbuddy_corpus_check.mjs.
//
// A check that cannot fail is not a check.  This breaks the document and the
// measurement on a COPY -- never the tracked ones -- and requires the check
// to go red AND to name the right thing, plus a control it must not notice.
//
// The twenty-seven breaks:
//
//   1. a published number is changed;
//   2. a row the document publishes is dropped from the measurement;
//   3. the document publishes a row the measurement does not have;
//   4. a claim is dropped from the document's list of the claims that changed;
//   5. the document lists a claim the measurement does not have;
//   6. a probe's recorded count is changed, so the re-measurement disagrees;
//   7. a committed EVIDENCE is changed, so the open item no longer re-derives;
//   8. the document's PROSE carries a number the measurement does not have;
//   9. the README's PROSE carries a number the measurement does not have;
//  10. a probe's recorded LINE is changed: the count is the same, the verdict
//      moved, and a count-only comparison would not see it;
//  11. an ARRIVED claim is neither one the repair took back nor one whose
//      index may be negative, so the two lists the record measured apart do
//      not account for it;
//  12. the census's FINGERPRINT is changed, so it is not the hash of the
//      committed table any more;
//  13. a CENSUS ROW is changed, so the table no longer hashes to the
//      fingerprint;
//  14. the census loses its DATE, so the snapshot becomes a present tense;
//  15. a BUCKET COUNT is changed, so the open item no longer re-derives --
//      including the second bucket, the one the predicate cannot reach;
//  16. the SECOND SHAPE's probe count is changed, so the record no longer
//      says what the analyser does about the shape the predicate misses;
//  17. the second shape's CONTROL is silenced in the record;
//  18. a BUCKET loses its RULE, so the count cannot be read without the
//      check;
//  19. a VERDICT is dropped, so a claim nobody judged;
//  20. a VERDICT's COUNT is changed, so the adjudication does not match the
//      claims the sweep made;
//  21. a JUDGEMENT loses its REASON, so it is an opinion and not an
//      adjudication;
//  22. a VERDICT for a claim the sweep never made;
//  23. a claim the repair took back is given an index that MAY BE NEGATIVE,
//      so the repair's own invariant -- it never silences a claim whose index
//      may be negative -- is broken;
//  24. the record's account of WHERE the repair's claims sat is changed, so
//      the bucket breakdown no longer re-derives from the evidence;
//  25. the record's account of the repair's COUNTS is changed, so it no
//      longer agrees with the claim difference it was measured from;
//  26. the document's PROSE loses where the repair's claims sat;
//  27. the README's PROSE loses where the repair's claims sat.
//
// and the control: an unmodified copy must stay GREEN.
//
// Usage: node scripts/qa/workbuddy_corpus_falsify.mjs
//
// Exit codes: 0 every break was caught, 1 one of them was not.
import fs from 'node:fs'
import path from 'node:path'
import { spawnSync } from 'node:child_process'

const REPO = path.resolve(
  path.dirname(new URL(import.meta.url).pathname).replace(/^\/([A-Za-z]:)/, '$1'),
  '..',
  '..',
)
const SCRATCH = path.join(REPO, '_build/qa/workbuddy_corpus_falsify')
const DOCUMENT = path.join(REPO, 'docs/qa/WORKBUDDY_CORPUS_ADDENDUM.md')
const ARTEFACT = path.join(REPO, 'docs/qa/WORKBUDDY_CORPUS_ADDENDUM.json')
const README = path.join(REPO, 'README.md')
const CHECK = path.join(REPO, 'scripts/qa/workbuddy_corpus_check.mjs')

if (!fs.existsSync(DOCUMENT) || !fs.existsSync(ARTEFACT) || !fs.existsSync(README)) {
  console.error('cannot falsify: the document, the measurement or the README is missing')
  process.exit(2)
}
fs.rmSync(SCRATCH, { recursive: true, force: true })
fs.mkdirSync(SCRATCH, { recursive: true })

const documentText = fs.readFileSync(DOCUMENT, 'utf8')
const artefactText = fs.readFileSync(ARTEFACT, 'utf8')
const readmeText = fs.readFileSync(README, 'utf8')
const artefact = JSON.parse(artefactText)

function run(documentPath, artefactPath, readmePath) {
  const r = spawnSync(
    process.execPath,
    [CHECK, '--document', documentPath, '--out', artefactPath, '--readme', readmePath],
    { encoding: 'utf8', timeout: 600000 },
  )
  return { code: r.status ?? 1, out: (r.stdout ?? '') + (r.stderr ?? '') }
}

let checks = 0
let failures = 0
const check = (name, ok, detail = '') => {
  checks += 1
  if (!ok) failures += 1
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${detail ? ' -- ' + detail : ''}`)
}

// A BREAK MUST GO RED FOR THE REASON IT CLAIMS.  A check that goes red for
// some other reason is not a proof that THIS one can fail -- and the name
// printed in a PASS line would satisfy a plain substring search, which is
// how a break can look caught while the check it was aimed at never went
// red.  So the name is looked for in a FAIL line and nowhere else.
const failed = (out, name) =>
  String(out ?? '')
    .split('\n')
    .some((l) => l.startsWith('FAIL') && l.includes(name));

// A PHRASE IN A WRAPPED DOCUMENT MAY STRADDLE TWO LINES.  A break that looks
// for the phrase as one string finds nothing in a document that wraps it,
// and a break that finds nothing is a break that proves nothing -- so the
// phrase is matched with its words separated by any run of spaces or
// newlines.
//
// EVERY OCCURRENCE IS REPLACED, not the first one: a document that carries
// the same number in two places has to lose it in both, or the check still
// finds the phrase in the one that was left and the break proves nothing
// while it looks like it worked.
function breakPhrase(text, phrase, replacement) {
  const escaped = phrase
    .split(/\s+/)
    .map((w) => w.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'))
    .join('\\s+');
  return text.replace(new RegExp(escaped, 'g'), replacement);
}

const dp = path.join(SCRATCH, 'document.md')
const ap = path.join(SCRATCH, 'artefact.json')
const rp = path.join(SCRATCH, 'README.md')

// --- the control -------------------------------------------------------------
fs.writeFileSync(dp, documentText, 'utf8')
fs.writeFileSync(ap, artefactText, 'utf8')
fs.writeFileSync(rp, readmeText, 'utf8')
const control = run(dp, ap, rp)
check('the control: an unmodified copy is green', control.code === 0, control.out.split('\n').slice(-1)[0])

// --- 1. a published number is changed ----------------------------------------
{
  const target = artefact.rows.find((r) => r.section === '1. THE CORPUS') ?? artefact.rows[0]
  const broken = documentText
    .split(/\r?\n/)
    .map((l) => {
      if (!l.includes('| ' + target.label + ' |')) return l
      const cells = l.split('|')
      const idx = cells.findIndex((c) => c.trim().replace(/[`*]/g, '') === target.cells[0])
      if (idx < 0) return l
      cells[idx] = ' 999999 '
      return cells.join('|')
    })
    .join('\n')
  fs.writeFileSync(dp, broken, 'utf8')
  fs.writeFileSync(ap, artefactText, 'utf8')
  const r = run(dp, ap, rp)
  check('a changed number is caught', r.code !== 0, `exit=${r.code}`)
  check('the change is named', failed(r.out, target.label), target.label)
}

// --- 2. a row is dropped from the measurement ---------------------------------
{
  const broken = { ...artefact, rows: artefact.rows.slice(1) }
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
  const r = run(dp, ap, rp)
  check('a dropped measurement row is caught', r.code !== 0, `exit=${r.code}`)
  check('the dropped row is named', failed(r.out, artefact.rows[0].label), artefact.rows[0].label)
}

// --- 3. the document publishes a row the measurement does not have ------------
{
  const broken = documentText.replace(
    /(\n## 1\. THE CORPUS\n)/,
    '$1\n| a number nobody measured | 1 | 2 |\n',
  )
  fs.writeFileSync(dp, broken, 'utf8')
  fs.writeFileSync(ap, artefactText, 'utf8')
  const r = run(dp, ap, rp)
  check('an unmeasured published row is caught', r.code !== 0, `exit=${r.code}`)
  check('the unmeasured row is named', failed(r.out, 'a number nobody measured'))
}

// --- 4. a claim is dropped from the document's list ---------------------------
//
// The row is found by its CELL -- the claim's key -- and not by the wording
// of the second column: a break that looks for a phrase in the wording stops
// working the day the wording changes, and a break that stops working proves
// nothing while it still counts.
{
  const gone = artefact.claim_difference.gone[0]
  const key = `${gone.rule} ${gone.project}/${gone.file}:${gone.line}`
  const broken = documentText
    .split(/\r?\n/)
    .filter((l) => {
      const cell = l.trim().startsWith('|') ? l.split('|')[1]?.trim() : null
      return cell !== key
    })
    .join('\n')
  fs.writeFileSync(dp, broken, 'utf8')
  fs.writeFileSync(ap, artefactText, 'utf8')
  const r = run(dp, ap, rp)
  check('a dropped claim is caught', r.code !== 0, `exit=${r.code}`)
  check('the dropped claim is named', failed(r.out, key), key)
}

// --- 5. the document lists a claim the measurement does not have --------------
{
  const broken = documentText.replace(
    /(\n## 6\. THE CLAIMS THAT CHANGED\n)/,
    '$1\n| `INDEX-OOB` `moonbit_Nowhere/nowhere.mbt:1` | taken back |\n',
  )
  fs.writeFileSync(dp, broken, 'utf8')
  fs.writeFileSync(ap, artefactText, 'utf8')
  const r = run(dp, ap, rp)
  check('an unmeasured claim in the list is caught', r.code !== 0, `exit=${r.code}`)
  check('the unmeasured claim is named', failed(r.out, 'moonbit_Nowhere/nowhere.mbt:1'))
}

// --- 6. a probe's recorded count is changed -----------------------------------
{
  const probes = artefact.probes.map((p) =>
    p.name === 'p2_while_guard' ? { ...p, claims: p.claims + 1 } : p,
  )
  const broken = { ...artefact, probes }
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
  const r = run(dp, ap, rp)
  check('a changed probe count is caught', r.code !== 0, `exit=${r.code}`)
  check('the probe is named', failed(r.out, 'p2_while_guard'), 'p2_while_guard')
}

// --- 7. a committed EVIDENCE is changed ---------------------------------------
//
// The open item is re-derived from the committed evidence, so an evidence that
// no longer says what it said makes the count disagree with the record.
{
  const claims = artefact.refutability.claims.map((c) => ({ ...c }))
  const idx = claims.findIndex(
    (c) => /length \[0,/.test(c.evidence ?? '') && !/index \[-/.test(c.evidence ?? ''),
  )
  if (idx < 0) {
    check('a changed evidence is caught', false, 'no refutable evidence to change')
  } else {
    claims[idx] = {
      ...claims[idx],
      evidence: claims[idx].evidence.replace(/length \[0,/, 'length [7,'),
    }
    const broken = {
      ...artefact,
      refutability: { ...artefact.refutability, claims },
    }
    fs.writeFileSync(dp, documentText, 'utf8')
    fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
    const r = run(dp, ap, rp)
    check('a changed evidence is caught', r.code !== 0, `exit=${r.code}`)
    check('the derivation is named', failed(r.out, 're-derived from the committed evidence'))
  }
}

// --- 8. the document's PROSE carries a number the measurement does not have ----
{
  const pair = `${artefact.refutability.buckets.refutable} of the ${artefact.refutability.after}`
  const broken = breakPhrase(documentText, pair, '999 of the ' + artefact.refutability.after)
  fs.writeFileSync(dp, broken, 'utf8')
  fs.writeFileSync(ap, artefactText, 'utf8')
  const r = run(dp, ap, rp)
  check('a prose number the measurement does not have is caught', r.code !== 0, `exit=${r.code}`)
  check('the prose check is named', failed(r.out, 'publishes the open item in prose'))
}

// --- 9. the README's PROSE carries a number the measurement does not have -----
{
  const pair = `${artefact.refutability.buckets.refutable} of the ${artefact.refutability.after}`
  const broken = breakPhrase(readmeText, pair, '999 of the ' + artefact.refutability.after)
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, artefactText, 'utf8')
  fs.writeFileSync(rp, broken, 'utf8')
  const r = run(dp, ap, rp)
  check('a README prose number the measurement does not have is caught', r.code !== 0, `exit=${r.code}`)
  check('the README check is named', failed(r.out, 'README publishes the open item in prose'))
  fs.writeFileSync(rp, readmeText, 'utf8')
}

// --- 10. a probe's recorded LINE is changed -----------------------------------
//
// The count is the same and the verdict MOVED.  A count-only comparison cannot
// see this, and the tree had exactly this: the recorded lines of
// p2_while_guard were [11,12] while its own committed source produces [12,13].
//
// THE PROBE IS CHOSEN BY ITS LINES, NOT BY ITS NAME.  A probe the repair
// silenced records NO lines, and moving a line in a list of no lines changes
// nothing -- a break that changes nothing proves nothing, and it would still
// be counted as a case.  So the break picks the first probe that still makes
// claims.
{
  const withLines = artefact.probes.find((p) => (p.lines ?? []).length > 0)
  if (!withLines) {
    check('a moved probe verdict is caught', false, 'no probe records any line')
  } else {
    const probes = artefact.probes.map((p) =>
      p.name === withLines.name ? { ...p, lines: p.lines.map((l) => l + 1) } : p,
    )
    const broken = { ...artefact, probes }
    fs.writeFileSync(dp, documentText, 'utf8')
    fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
    const r = run(dp, ap, rp)
    check('a moved probe verdict is caught', r.code !== 0, `exit=${r.code}`)
    check('the probe is named', failed(r.out, withLines.name), withLines.name)
  }
}

// --- 11. an ARRIVED claim is neither taken back nor negative ------------------
//
// The record lists the claims the projects that arrived made, and separately
// the claims the repair took back.  The two were measured apart, so they can
// drift apart -- and a claim that is in NEITHER list is a claim the record
// does not account for: the repair did not take it back, and its index is not
// one that may be negative, so nothing says why it is still there.
{
  const claims = artefact.arrived_claims_before.map((c) =>
    /index \[-\d/.test(c.evidence ?? '')
      ? { ...c, evidence: c.evidence.replace(/index \[-?\d+/, 'index [0') }
      : c,
  )
  const broken = { ...artefact, arrived_claims_before: claims }
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
  fs.writeFileSync(rp, readmeText, 'utf8')
  const r = run(dp, ap, rp)
  check('an arrived claim in neither list is caught', r.code !== 0, `exit=${r.code}`)
  check(
    'the partition is named',
    failed(r.out, 
      'every INDEX-OOB claim the projects that arrived made is either one the repair took back, or one whose index may be negative',
    ),
  )
}

// --- 12. the census's FINGERPRINT is changed ---------------------------------
//
// The fingerprint is what makes a snapshot comparable: a reader computes the
// same hash over the same table and knows, in one comparison, whether the
// corpus under the record is still the corpus.  A fingerprint that is not the
// hash of the committed table is a number nobody checked, and the check
// RE-DERIVES it on every run.
{
  const broken = {
    ...artefact,
    now: { ...artefact.now, fingerprint: 'f'.repeat(64) },
  }
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
  fs.writeFileSync(rp, readmeText, 'utf8')
  const r = run(dp, ap, rp)
  check('a changed fingerprint is caught', r.code !== 0, `exit=${r.code}`)
  check(
    'the fingerprint check is named',
    failed(r.out, "the census's fingerprint is the hash of the census the record carries"),
  )
}

// --- 13. a CENSUS ROW is changed ---------------------------------------------
//
// The fingerprint is derived from the committed table, so a table that no
// longer hashes to the recorded fingerprint is caught -- and so is a census
// that counts rows it does not carry.  The break is on the TABLE, not on the
// hash, because the table is what a reader compares with their own corpus.
{
  const rows = artefact.now.census.rows.map((r, i) => (i === 0 ? { ...r, mbt: r.mbt + 1 } : r))
  const broken = {
    ...artefact,
    now: { ...artefact.now, census: { ...artefact.now.census, rows } },
  }
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
  fs.writeFileSync(rp, readmeText, 'utf8')
  const r = run(dp, ap, rp)
  check('a changed census row is caught', r.code !== 0, `exit=${r.code}`)
  check(
    'the census row is named',
    failed(r.out, "the census's fingerprint is the hash of the census the record carries"),
  )
}

// --- 14. the census loses its DATE -------------------------------------------
//
// A snapshot without a date is a claim about the present tense.  The date is
// what says "this is what the corpus held THEN", and the check requires one.
{
  const broken = { ...artefact, now: { ...artefact.now, measured_at: '' } }
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
  fs.writeFileSync(rp, readmeText, 'utf8')
  const r = run(dp, ap, rp)
  check('an undated census is caught', r.code !== 0, `exit=${r.code}`)
  check('the date check is named', failed(r.out, 'the census is dated'))
}

// --- 15. a BUCKET COUNT is changed --------------------------------------------
//
// The open item is counted in FIVE buckets, and the second one -- the claims
// whose index came from the length and that the predicate misses -- is the
// one the first version of the record did not have.  A bucket count that the
// committed evidence does not yield is a count nobody checked.
{
  const buckets = {
    ...artefact.refutability.buckets,
    derivedFromLength: artefact.refutability.buckets.derivedFromLength + 1,
  }
  const broken = {
    ...artefact,
    refutability: { ...artefact.refutability, buckets },
  }
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
  fs.writeFileSync(rp, readmeText, 'utf8')
  const r = run(dp, ap, rp)
  check('a changed bucket count is caught', r.code !== 0, `exit=${r.code}`)
  check('the derivation is named', failed(r.out, 're-derived from the committed evidence'))
}

// --- 16. the SECOND SHAPE's probe count is changed ----------------------------
//
// p6_guarded_length is the shape the open item's predicate cannot reach.  Its
// recorded count is compared with what the analyser makes today, by count, by
// rule and by line -- so a record that says the shape makes a different
// number of claims goes red.
{
  const probes = artefact.probes.map((p) =>
    p.name === 'p6_guarded_length' ? { ...p, claims: p.claims + 1 } : p,
  )
  const broken = { ...artefact, probes }
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
  fs.writeFileSync(rp, readmeText, 'utf8')
  const r = run(dp, ap, rp)
  check('a changed second-shape probe count is caught', r.code !== 0, `exit=${r.code}`)
  check('the second shape is named', failed(r.out, 'p6_guarded_length'), 'p6_guarded_length')
}

// --- 17. the second shape's CONTROL is silenced in the record -----------------
//
// p7_control_guarded_length is the CONTROL for the shape the predicate misses:
// the same length whose lower bound is above 0, and an index that really is out
// of bounds.  A record that says the control makes no claims is a record that
// no longer says what the analyser does.
{
  const probes = artefact.probes.map((p) =>
    p.name === 'p7_control_guarded_length' ? { ...p, claims: 0, rules: [], lines: [] } : p,
  )
  const broken = { ...artefact, probes }
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
  fs.writeFileSync(rp, readmeText, 'utf8')
  const r = run(dp, ap, rp)
  check('a silenced second-shape control is caught', r.code !== 0, `exit=${r.code}`)
  check(
    'the second control is named',
    failed(r.out, 'the probe p7_control_guarded_length still makes the claims the record says it makes'),
  )
}

// --- 18. a BUCKET LOSES ITS RULE ---------------------------------------------
//
// The rules travel with the counts, so a bucket without one is a count the
// reader cannot read without opening the check.  The check requires a rule
// for every bucket, and this proves it can fail.
{
  const bucketRules = { ...artefact.refutability.bucket_rules };
  delete bucketRules.derivedFromLength;
  const broken = {
    ...artefact,
    refutability: { ...artefact.refutability, bucket_rules: bucketRules },
  }
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
  fs.writeFileSync(rp, readmeText, 'utf8')
  const r = run(dp, ap, rp)
  check('a bucket without its rule is caught', r.code !== 0, `exit=${r.code}`)
  check('the bucket rule check is named', failed(r.out, 'every bucket says what it is'))
}

// --- 19. a VERDICT is dropped ------------------------------------------------
//
// The adjudication is committed as data, so a claim that nobody judged is a
// gap the check can see.
{
  const broken = { ...artefact, arrived_verdicts: artefact.arrived_verdicts.slice(1) }
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
  fs.writeFileSync(rp, readmeText, 'utf8')
  const r = run(dp, ap, rp)
  check('a dropped verdict is caught', r.code !== 0, `exit=${r.code}`)
  check('the coverage check is named', failed(r.out, 'the adjudication covers every claim'))
}

// --- 20. a VERDICT's COUNT is changed ----------------------------------------
//
// One verdict covers several claims, so the count it carries is part of the
// adjudication and has to match what the sweep made.
{
  const verdicts = artefact.arrived_verdicts.map((v, i) =>
    i === 0 ? { ...v, claims: v.claims + 1 } : v,
  )
  const broken = { ...artefact, arrived_verdicts: verdicts }
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
  fs.writeFileSync(rp, readmeText, 'utf8')
  const r = run(dp, ap, rp)
  check('a changed verdict count is caught', r.code !== 0, `exit=${r.code}`)
  check('the coverage check is named', failed(r.out, 'the adjudication covers every claim'))
}

// --- 21. a JUDGEMENT loses its REASON ----------------------------------------
//
// A verdict without a reason is an opinion, not an adjudication.
{
  const verdicts = artefact.arrived_verdicts.map((v, i) =>
    i === 0 ? { ...v, reason: '   ' } : v,
  )
  const broken = { ...artefact, arrived_verdicts: verdicts }
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
  fs.writeFileSync(rp, readmeText, 'utf8')
  const r = run(dp, ap, rp)
  check('a judgement without a reason is caught', r.code !== 0, `exit=${r.code}`)
  check('the adding-up check is named', failed(r.out, 'the adjudication adds up'))
}

// --- 22. a VERDICT for a claim that was NOT made ------------------------------
{
  const verdicts = [
    ...artefact.arrived_verdicts,
    {
      project: 'moonbit_Nowhere',
      rule: 'INDEX-OOB',
      file: 'nowhere.mbt',
      line: 1,
      claims: 1,
      verdict: 'true',
      reason: 'a claim that the sweep never made',
    },
  ]
  const broken = { ...artefact, arrived_verdicts: verdicts }
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
  fs.writeFileSync(rp, readmeText, 'utf8')
  const r = run(dp, ap, rp)
  check('a verdict for a claim that was not made is caught', r.code !== 0, `exit=${r.code}`)
  check('the coverage check is named', failed(r.out, 'the adjudication covers every claim'))
}

// --- 23. a claim the repair took back is given a NEGATIVE index ---------------
//
// The repair's own rule is that it never silences a claim whose index may be
// negative: a bound on the length says nothing about the lower side of an
// index.  So a claim the repair took back whose evidence says the index may
// be negative is the analyser breaking its own rule, and the check re-derives
// that from the committed evidence.
{
  const gone = artefact.claim_difference.gone.map((c, i) =>
    i === 0 && c.rule === 'INDEX-OOB'
      ? { ...c, evidence: c.evidence.replace(/index \[(-?\d+),/, 'index [-1,') }
      : c,
  )
  const broken = {
    ...artefact,
    claim_difference: { ...artefact.claim_difference, gone },
  }
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
  fs.writeFileSync(rp, readmeText, 'utf8')
  const r = run(dp, ap, rp)
  check('a taken-back claim with a negative index is caught', r.code !== 0, `exit=${r.code}`)
  check(
    'the invariant is named',
    failed(r.out, 'not one claim the repair took back is one whose index may be negative'),
  )
}

// --- 24. the record's account of WHERE the repair's claims sat is changed ------
//
// The repair reached further than the class the open item named, and the
// numbers that say so -- 28 from the class the open item named, 9 from the
// shape the predicate could not reach, 5 whose length lower bound was already
// above 0 -- are re-derived from the committed evidence, so a breakdown that
// does not match it is caught.
{
  const byBucket = { ...artefact.repair.by_bucket, refutable: 999 }
  const broken = { ...artefact, repair: { ...artefact.repair, by_bucket: byBucket } }
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
  fs.writeFileSync(rp, readmeText, 'utf8')
  const r = run(dp, ap, rp)
  check('a changed bucket breakdown is caught', r.code !== 0, `exit=${r.code}`)
  check(
    'the breakdown is named',
    failed(r.out, 
      "the record's account of where the claims the repair took back sat is re-derived from the committed evidence",
    ),
  )
}

// --- 25. the record's account of the repair's COUNTS is changed ----------------
{
  const broken = { ...artefact, repair: { ...artefact.repair, taken_back: 999 } }
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
  fs.writeFileSync(rp, readmeText, 'utf8')
  const r = run(dp, ap, rp)
  check('a changed repair count is caught', r.code !== 0, `exit=${r.code}`)
  check(
    'the repair account is named',
    failed(r.out, 
      "the record's account of the repair agrees with the claim difference it was measured from",
    ),
  )
}

// --- 26. the document's PROSE loses where the repair's claims sat -------------
{
  const phrase = `${artefact.repair.by_bucket.refutable} from the class the open item named`
  const broken = breakPhrase(
    documentText,
    phrase,
    '999 from the class the open item named',
  )
  fs.writeFileSync(dp, broken, 'utf8')
  fs.writeFileSync(ap, artefactText, 'utf8')
  fs.writeFileSync(rp, readmeText, 'utf8')
  const r = run(dp, ap, rp)
  check('a document without the bucket prose is caught', r.code !== 0, `exit=${r.code}`)
  check(
    'the bucket prose check is named',
    failed(r.out, 'the document publishes where the claims the repair took back sat'),
  )
}

// --- 27. the README's PROSE loses where the repair's claims sat ---------------
{
  const phrase = `${artefact.repair.by_bucket.refutable} from the class the open item named`
  const broken = breakPhrase(
    readmeText,
    phrase,
    '999 from the class the open item named',
  )
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, artefactText, 'utf8')
  fs.writeFileSync(rp, broken, 'utf8')
  const r = run(dp, ap, rp)
  check('a README without the bucket prose is caught', r.code !== 0, `exit=${r.code}`)
  check(
    'the README bucket prose check is named',
    failed(r.out, 'the README publishes where the claims the repair took back sat'),
  )
}

console.log(`${checks - failures}/${checks} checked`)
process.exit(failures === 0 ? 0 : 1)
