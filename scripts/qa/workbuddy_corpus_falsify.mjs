// THE FALSIFICATION OF scripts/qa/workbuddy_corpus_check.mjs.
//
// A check that cannot fail is not a check.  This breaks the document and the
// measurement on a COPY -- never the tracked ones -- and requires the check
// to go red AND to name the right thing, plus a control it must not notice.
//
// The six breaks:
//
//   1. a published number is changed;
//   2. a row the document publishes is dropped from the measurement;
//   3. the document publishes a row the measurement does not have;
//   4. a claim is dropped from the document's list of the claims that changed;
//   5. the document lists a claim the measurement does not have;
//   6. a probe's recorded count is changed, so the re-measurement disagrees.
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
const CHECK = path.join(REPO, 'scripts/qa/workbuddy_corpus_check.mjs')

if (!fs.existsSync(DOCUMENT) || !fs.existsSync(ARTEFACT)) {
  console.error('cannot falsify: the document or the measurement is missing')
  process.exit(2)
}
fs.rmSync(SCRATCH, { recursive: true, force: true })
fs.mkdirSync(SCRATCH, { recursive: true })

const documentText = fs.readFileSync(DOCUMENT, 'utf8')
const artefactText = fs.readFileSync(ARTEFACT, 'utf8')
const artefact = JSON.parse(artefactText)

function run(documentPath, artefactPath) {
  const r = spawnSync(
    process.execPath,
    [CHECK, '--document', documentPath, '--out', artefactPath],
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

const dp = path.join(SCRATCH, 'document.md')
const ap = path.join(SCRATCH, 'artefact.json')

// --- the control -------------------------------------------------------------
fs.writeFileSync(dp, documentText, 'utf8')
fs.writeFileSync(ap, artefactText, 'utf8')
const control = run(dp, ap)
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
  const r = run(dp, ap)
  check('a changed number is caught', r.code !== 0, `exit=${r.code}`)
  check('the change is named', r.out.includes(target.label), target.label)
}

// --- 2. a row is dropped from the measurement ---------------------------------
{
  const broken = { ...artefact, rows: artefact.rows.slice(1) }
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
  const r = run(dp, ap)
  check('a dropped measurement row is caught', r.code !== 0, `exit=${r.code}`)
  check('the dropped row is named', r.out.includes(artefact.rows[0].label), artefact.rows[0].label)
}

// --- 3. the document publishes a row the measurement does not have ------------
{
  const broken = documentText.replace(
    /(\n## 1\. THE CORPUS\n)/,
    '$1\n| a number nobody measured | 1 | 2 |\n',
  )
  fs.writeFileSync(dp, broken, 'utf8')
  fs.writeFileSync(ap, artefactText, 'utf8')
  const r = run(dp, ap)
  check('an unmeasured published row is caught', r.code !== 0, `exit=${r.code}`)
  check('the unmeasured row is named', r.out.includes('a number nobody measured'))
}

// --- 4. a claim is dropped from the document's list ---------------------------
{
  const gone = artefact.claim_difference.gone[0]
  const key = `${gone.rule} ${gone.project}/${gone.file}:${gone.line}`
  const broken = documentText
    .split(/\r?\n/)
    .filter((l) => !(l.includes(gone.file) && l.includes(gone.rule) && l.includes('taken back')))
    .join('\n')
  fs.writeFileSync(dp, broken, 'utf8')
  fs.writeFileSync(ap, artefactText, 'utf8')
  const r = run(dp, ap)
  check('a dropped claim is caught', r.code !== 0, `exit=${r.code}`)
  check('the dropped claim is named', r.out.includes(key), key)
}

// --- 5. the document lists a claim the measurement does not have --------------
{
  const broken = documentText.replace(
    /(\n## 6\. THE CLAIMS THAT CHANGED\n)/,
    '$1\n| `INDEX-OOB` `moonbit_Nowhere/nowhere.mbt:1` | taken back |\n',
  )
  fs.writeFileSync(dp, broken, 'utf8')
  fs.writeFileSync(ap, artefactText, 'utf8')
  const r = run(dp, ap)
  check('an unmeasured claim in the list is caught', r.code !== 0, `exit=${r.code}`)
  check('the unmeasured claim is named', r.out.includes('moonbit_Nowhere/nowhere.mbt:1'))
}

// --- 6. a probe's recorded count is changed -----------------------------------
{
  const probes = artefact.probes.map((p) =>
    p.name === 'p2_while_guard' ? { ...p, claims: p.claims + 1 } : p,
  )
  const broken = { ...artefact, probes }
  fs.writeFileSync(dp, documentText, 'utf8')
  fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
  const r = run(dp, ap)
  check('a changed probe count is caught', r.code !== 0, `exit=${r.code}`)
  check('the probe is named', r.out.includes('p2_while_guard'), 'p2_while_guard')
}

console.log(`${checks - failures}/${checks} checked`)
process.exit(failures === 0 ? 0 : 1)
