// THE FALSIFICATION OF scripts/qa/workbuddy_report_check.mjs.
//
// A check that cannot fail is not a check.  This breaks the report and the
// measurement on a COPY -- never the tracked ones -- and requires the check
// to go red AND to name the right thing, plus a control it must not notice.
//
// The five breaks:
//
//   1. a published number is changed;
//   2. a row the report publishes is dropped from the measurement;
//   3. the report publishes a row the measurement does not have;
//   4. a cell is dropped from a row;
//   5. a verdict is published about a family nobody measured.
//
// and the control: an unmodified copy must stay GREEN.
//
// Usage: node scripts/qa/workbuddy_report_falsify.mjs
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
const SCRATCH = path.join(REPO, '_build/qa/workbuddy_report_falsify')
const REPORT = path.join(REPO, 'docs/qa/WORKBUDDY_REPORT.md')
const ARTEFACT = path.join(REPO, 'docs/qa/WORKBUDDY_MEASUREMENTS.json')
const CHECK = path.join(REPO, 'scripts/qa/workbuddy_report_check.mjs')

if (!fs.existsSync(REPORT) || !fs.existsSync(ARTEFACT)) {
  console.error('cannot falsify: the report or the measurement is missing')
  process.exit(2)
}
fs.rmSync(SCRATCH, { recursive: true, force: true })
fs.mkdirSync(SCRATCH, { recursive: true })

const reportText = fs.readFileSync(REPORT, 'utf8')
const artefactText = fs.readFileSync(ARTEFACT, 'utf8')
const artefact = JSON.parse(artefactText)

function run(reportPath, artefactPath) {
  const r = spawnSync(
    process.execPath,
    [CHECK, '--report', reportPath, '--artefact', artefactPath],
    { encoding: 'utf8', timeout: 120000 },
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

const rp = path.join(SCRATCH, 'report.md')
const ap = path.join(SCRATCH, 'artefact.json')

// --- the control -------------------------------------------------------------
fs.writeFileSync(rp, reportText, 'utf8')
fs.writeFileSync(ap, artefactText, 'utf8')
const control = run(rp, ap)
check('the control: an unmodified copy is green', control.code === 0, control.out.split('\n').slice(-1)[0])

// --- 1. a published number is changed ---------------------------------------
{
  const target = artefact.rows[0]
  const label = target.label
  const broken = reportText
    .split(/\r?\n/)
    .map((l) => {
      if (!l.includes('| ' + label + ' |')) return l
      const cells = l.split('|')
      const idx = cells.findIndex((c) => c.trim().replace(/[`*]/g, '') === target.cells[0])
      if (idx < 0) return l
      cells[idx] = ' 999999 '
      return cells.join('|')
    })
    .join('\n')
  fs.writeFileSync(rp, broken, 'utf8')
  fs.writeFileSync(ap, artefactText, 'utf8')
  const r = run(rp, ap)
  check('a changed number is caught', r.code !== 0, `exit=${r.code}`)
  check('the change is named', r.out.includes(label), label)
}

// --- 2. a row is dropped from the measurement --------------------------------
{
  const broken = { ...artefact, rows: artefact.rows.slice(1) }
  fs.writeFileSync(rp, reportText, 'utf8')
  fs.writeFileSync(ap, JSON.stringify(broken, null, 1), 'utf8')
  const r = run(rp, ap)
  check('a dropped measurement row is caught', r.code !== 0, `exit=${r.code}`)
  check('the dropped row is named', r.out.includes(artefact.rows[0].label), artefact.rows[0].label)
}

// --- 3. the report publishes a row the measurement does not have ------------
{
  const broken = reportText.replace(
    /(\n## 1\. THE CORPUS\n)/,
    '$1\n| a number nobody measured | 1 | 2 |\n',
  )
  fs.writeFileSync(rp, broken, 'utf8')
  fs.writeFileSync(ap, artefactText, 'utf8')
  const r = run(rp, ap)
  check('an unmeasured published row is caught', r.code !== 0, `exit=${r.code}`)
  check('the unmeasured row is named', r.out.includes('a number nobody measured'))
}

// --- 4. a cell is dropped from a row ----------------------------------------
{
  const target = artefact.rows.find((r) => r.cells.length >= 2) ?? artefact.rows[0]
  const broken = reportText
    .split(/\r?\n/)
    .map((l) => {
      if (!l.includes('| ' + target.label + ' |')) return l
      const cells = l.trim().replace(/^\|/, '').replace(/\|$/, '').split('|')
      if (cells.length < 3) return l
      cells.pop()
      return '| ' + cells.join(' | ') + ' |'
    })
    .join('\n')
  fs.writeFileSync(rp, broken, 'utf8')
  fs.writeFileSync(ap, artefactText, 'utf8')
  const r = run(rp, ap)
  check('a dropped cell is caught', r.code !== 0, `exit=${r.code}`)
  check('the row with the dropped cell is named', r.out.includes(target.label), target.label)
}

// --- 5. a verdict about a family nobody measured ----------------------------
{
  const broken = reportText.replace(
    /(\n## 5\. THE VERDICTS\n)/,
    '$1\n| A FAMILY NOBODY MEASURED | true | somewhere.mbt:1 |\n',
  )
  fs.writeFileSync(rp, broken, 'utf8')
  fs.writeFileSync(ap, artefactText, 'utf8')
  const r = run(rp, ap)
  check('a verdict about an unmeasured family is caught', r.code !== 0, `exit=${r.code}`)
  check('the unmeasured family is named', r.out.includes('A FAMILY NOBODY MEASURED'))
}

console.log(`${checks - failures}/${checks} checked`)
process.exit(failures === 0 ? 0 : 1)
