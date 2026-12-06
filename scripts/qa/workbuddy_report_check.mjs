// THE CHECK ON docs/qa/WORKBUDDY_REPORT.md.
//
// The report publishes numbers.  `scripts/qa/workbuddy_measure.mjs` measures
// them and writes `docs/qa/WORKBUDDY_MEASUREMENTS.json`.  This compares the
// two: every number the report publishes has to be the number that was
// measured, and every row the measurement has has to be a row the report
// publishes -- a number with no measurement is as bad as a measurement with
// no number.
//
// It needs NOTHING but the two tracked files, so it runs in the gate.
//
// The VERDICTS are checked too, and they are not measurements: a verdict is
// the analyst's judgement about a family, so the check cannot verify that it
// is TRUE.  What it CAN verify is that the verdict is about a family that
// was measured, that it appears once, and that it names a file and a line.
// A verdict about a family nobody measured is a verdict about nothing.
//
// Usage: node scripts/qa/workbuddy_report_check.mjs [--report <md>] [--artefact <json>]
//
// Exit codes: 0 the report and the measurement agree, 1 they do not, 2 one of
// them is not there.
import fs from 'node:fs'
import path from 'node:path'

const REPO = path.resolve(
  path.dirname(new URL(import.meta.url).pathname).replace(/^\/([A-Za-z]:)/, '$1'),
  '..',
  '..',
)

function argOf(name, fallback) {
  const i = process.argv.indexOf(name)
  return i >= 0 && process.argv[i + 1] ? process.argv[i + 1] : fallback
}
const REPORT = argOf('--report', path.join(REPO, 'docs/qa/WORKBUDDY_REPORT.md'))
const ARTEFACT = argOf('--artefact', path.join(REPO, 'docs/qa/WORKBUDDY_MEASUREMENTS.json'))

if (!fs.existsSync(REPORT)) {
  console.error(`cannot check: the report is not at ${REPORT}`)
  process.exit(2)
}
if (!fs.existsSync(ARTEFACT)) {
  console.error(`cannot check: the measurement is not at ${ARTEFACT}`)
  process.exit(2)
}

const artefact = JSON.parse(fs.readFileSync(ARTEFACT, 'utf8'))
const md = fs.readFileSync(REPORT, 'utf8')

// The report's tables, by section: section -> label -> cells.
const tables = new Map()
let section = ''
const lines = md.split(/\r?\n/)
const isSep = (cells) => cells.every((c) => /^:?-{2,}:?$/.test(c) || /^-+$/.test(c))
for (let i = 0; i < lines.length; i += 1) {
  const line = lines[i]
  if (/^#{1,6}\s/.test(line)) {
    section = line.replace(/^#{1,6}\s+/, '').trim()
    continue
  }
  if (!line.trim().startsWith('|')) continue
  const cells = line
    .trim()
    .replace(/^\|/, '')
    .replace(/\|$/, '')
    .split('|')
    .map((c) => c.trim())
  if (cells.length < 2) continue
  if (isSep(cells)) continue
  // The row ABOVE a separator is the table's header, not a published row.
  const next = lines[i + 1]
  if (next && next.trim().startsWith('|')) {
    const nextCells = next
      .trim()
      .replace(/^\|/, '')
      .replace(/\|$/, '')
      .split('|')
      .map((c) => c.trim())
    if (isSep(nextCells)) continue
  }
  const label = cells[0].replace(/[`*]/g, '').trim()
  const values = cells.slice(1).map((c) => c.replace(/[`*]/g, '').trim())
  if (!tables.has(section)) tables.set(section, new Map())
  const t = tables.get(section)
  if (!t.has(label)) t.set(label, values)
}

let checks = 0
let failures = 0
const check = (name, ok, detail = '') => {
  checks += 1
  if (!ok) failures += 1
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${detail ? ' -- ' + detail : ''}`)
}

const rows = artefact.rows ?? []
check('the measurement has rows', rows.length > 0, `${rows.length} row(s)`)

for (const row of rows) {
  const t = tables.get(row.section)
  if (!t) {
    check(`${row.section} / ${row.label}`, false, 'the report has no such section')
    continue
  }
  const label = row.label.replace(/[`*]/g, '').trim()
  const got = t.get(label)
  if (!got) {
    check(`${row.section} / ${row.label}`, false, 'the report does not publish it')
    continue
  }
  const want = row.cells.map((c) => String(c).replace(/[`*]/g, '').trim())
  const same = got.length === want.length && got.every((g, i) => g === want[i])
  check(
    `${row.section} / ${row.label}`,
    same,
    same ? '' : `the report says [${got}], the measurement says [${want}]`,
  )
}

// A row the report publishes that the measurement does not have is a number
// with no measurement behind it.
for (const [sec, t] of tables) {
  if (!rows.some((r) => r.section === sec)) continue
  for (const [label, values] of t) {
    if (rows.some((r) => r.section === sec && r.label.replace(/[`*]/g, '').trim() === label)) continue
    check(`${sec} / ${label}`, false, 'the report publishes it and the measurement does not have it')
  }
}

// --- the verdicts ------------------------------------------------------------
//
// A verdict is a judgement, so the check cannot say whether it is TRUE.  It
// can say that it is about a family that was measured, that it appears once,
// and that it cites a file and a line.
const measured = new Set(rows.filter((r) => r.section === '3. THE FAMILIES').map((r) => r.label))
const verdicts = tables.get('5. THE VERDICTS') ?? new Map()
check('the report has a verdict for every measured family', verdicts.size === measured.size, `${verdicts.size} verdict(s) for ${measured.size} family/families`)
for (const family of measured) {
  const v = verdicts.get(family)
  if (!v) {
    check(`5. THE VERDICTS / ${family}`, false, 'the report does not judge it')
    continue
  }
  check(`5. THE VERDICTS / ${family}`, v.length >= 2 && v[0] !== '', `the verdict is "${v[0]}"`)
  const evidence = v[1] ?? ''
  check(
    `5. THE VERDICTS / ${family} / the evidence`,
    /\S+\.(mbt|md|json):\d+/.test(evidence),
    `the evidence is "${evidence}"`,
  )
}
for (const [label] of verdicts) {
  const ok = measured.has(label)
  check(`5. THE VERDICTS / ${label}`, ok, ok ? '' : 'the family was not measured')
}

console.log(`${checks - failures}/${checks} checked`)
process.exit(failures === 0 ? 0 : 1)
