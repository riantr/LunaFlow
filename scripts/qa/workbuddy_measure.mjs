// THE MEASUREMENT OF A CORPUS, BEFORE AND AFTER A REPAIR.
//
// ONE script, ONE corpus, TWO binaries -- the binary at the commit BEFORE
// the repair and the binary with it -- and the same walk on both sides. The
// point of the comparison is that the only thing that differs between the
// two runs is the analyser, so every difference in the numbers is the
// repair's doing and not the corpus's.
//
// THE PRECONDITION IS CHECKED, NOT ASSUMED: the driver walks the corpus
// itself and counts the `.mbt` files in every project, and it requires the
// two runs to have read the SAME number of files in the SAME project. Two
// different file sets would make the comparison a comparison of two
// different programs.
//
// The corpus is NOT part of this repository, so the measurement is produced
// out of band and the gate checks the REPORT against the ARTEFACT it
// produced. The gate never needs the corpus.
//
// Usage:
//   node scripts/qa/workbuddy_measure.mjs \
//     --corpus D:/src/WorkBuddy \
//     --cli-before <path to the old cli.exe> \
//     --cli-after <path to the new cli.exe> \
//     --out docs/qa/WORKBUDDY_MEASUREMENTS.json \
//     --scratch _build/qa
//
// Exit codes: 0 the measurement was written, 1 the two sides did not read
// the same corpus, 2 an input is missing.
import { spawnSync } from 'node:child_process'
import {
  existsSync,
  mkdirSync,
  readFileSync,
  readdirSync,
  statSync,
  writeFileSync,
} from 'node:fs'
import { join, resolve } from 'node:path'

function argOf(name, fallback) {
  const i = process.argv.indexOf(name)
  return i >= 0 && process.argv[i + 1] ? process.argv[i + 1] : fallback
}

const REPO = resolve(
  join(new URL(import.meta.url).pathname.replace(/^\/([A-Za-z]:)/, '$1'), '..', '..'),
)
const CORPUS = resolve(argOf('--corpus', 'D:/src/WorkBuddy'))
const CLI_BEFORE = resolve(argOf('--cli-before', ''))
const CLI_AFTER = resolve(argOf('--cli-after', ''))
const OUT = resolve(argOf('--out', join(REPO, 'docs/qa/WORKBUDDY_MEASUREMENTS.json')))
const SCRATCH = resolve(argOf('--scratch', join(REPO, '_build/qa')))

// The census-only mode needs the CORPUS and nothing else: no binary, no
// sweep.  So the binary check belongs to the sweep, not to the mode.
if (!process.argv.includes('--census-only') && (!existsSync(CLI_BEFORE) || !existsSync(CLI_AFTER))) {
  console.error('cannot measure: the before or the after CLI is missing')
  process.exit(2)
}
if (!existsSync(CORPUS)) {
  console.error(`cannot measure: the corpus is not at ${CORPUS}`)
  process.exit(2)
}

// --- the census: the driver's own walk of the corpus ------------------------
//
// The analyser reads a project's source and NOT the tree the project itself
// says is not its source, so the walk has to read the project's `.gitignore`
// the same way. The rule is the bare directory names: one slash or none, no
// glob characters.
const BUILTIN = new Set(['_build', '.git', '.mooncakes', '.repos', 'target', 'node_modules'])

function gitignoreDirs(text) {
  const out = []
  for (const raw of text.split(/\r?\n/)) {
    const line = raw.trim()
    if (!line || line.startsWith('#') || line.startsWith('!')) continue
    const slashes = (line.match(/\//g) ?? []).length
    if (slashes > 1) continue
    if (slashes === 1 && !line.endsWith('/')) continue
    const name = line.replace(/\//g, '')
    if (!name) continue
    if (/[*?[\]]/.test(name)) continue
    if (!out.includes(name)) out.push(name)
  }
  return out
}

function walk(dir, skip, out = []) {
  for (const name of readdirSync(dir)) {
    const p = join(dir, name)
    let st
    try {
      st = statSync(p)
    } catch {
      continue
    }
    if (st.isDirectory()) {
      if (BUILTIN.has(name) || skip.includes(name)) continue
      walk(p, skip, out)
    } else if (name.endsWith('.mbt')) {
      out.push(p)
    }
  }
  return out
}

const projects = readdirSync(CORPUS)
  .filter((n) => statSync(join(CORPUS, n)).isDirectory())
  .sort()

// --- the CENSUS, ONCE --------------------------------------------------------
//
// The census on its own, without the sweep.  It is what the corpus drift
// check needs: "has the corpus moved since the record was made" is a
// question about the CENSUS, and answering it must not cost a sweep of
// every project twice.
//
// THE CENSUS IS WRITTEN ONCE, HERE, AND BOTH PATHS CALL IT.  The census is
// the driver's own walk -- the same walk, the same rules, the same code --
// and a second copy of it is a second thing to forget to update.  The
// census-only mode and the sweep's own census are the SAME function, so a
// change to the walk changes both or neither.
function censusOf(list) {
  const rows = []
  let files = 0
  let mods = 0
  for (const p of list) {
    const dir = join(CORPUS, p)
    let ig = []
    try {
      ig = gitignoreDirs(readFileSync(join(dir, '.gitignore'), 'utf8'))
    } catch {
      ig = []
    }
    const n = walk(dir, ig).length
    const mod = existsSync(join(dir, 'moon.mod'))
    files += n
    if (mod) mods += 1
    rows.push({ project: p, mbt: n, hasMoonMod: mod })
  }
  return { rows, files, mods }
}

if (process.argv.includes('--census-only')) {
  const { rows, files, mods } = censusOf(projects)
  writeFileSync(OUT, JSON.stringify({ corpus: CORPUS, census: { projects: projects.length, modules: mods, mbtFiles: files, rows } }, null, 1) + '\n')
  console.log(`the census: ${projects.length} project(s), ${mods} module(s), ${files} .mbt file(s)`)
  console.log(`written to ${OUT}`)
  process.exit(0)
}

const { rows: censusRows, files: mbtFiles, mods: modules } = censusOf(projects)

// --- the sweep: one binary over the whole corpus ----------------------------
function sweep(cli, outRoot) {
  mkdirSync(outRoot, { recursive: true })
  const rows = []
  let files = 0
  let steps = 0
  let findings = 0
  let unsupported = 0
  const families = {}
  const layers = {}
  for (const p of projects) {
    const out = join(outRoot, p)
    mkdirSync(out, { recursive: true })
    const r = spawnSync(
      cli,
      ['analyze', '--dir', join(CORPUS, p), '--out', out, '--funnel', '--quiet'],
      { cwd: REPO, encoding: 'utf8', timeout: 1800000, maxBuffer: 256 * 1024 * 1024 },
    )
    const summaryFile = readdirSync(out).find((f) => f.endsWith('_summary.json'))
    if (!summaryFile) {
      rows.push({ project: p, error: `exit ${r.status}` })
      continue
    }
    const s = JSON.parse(readFileSync(join(out, summaryFile), 'utf8'))
    const findingsFile = readdirSync(out).find((f) => f.endsWith('_findings.jsonl'))
    const lines = findingsFile
      ? readFileSync(join(out, findingsFile), 'utf8').split(/\r?\n/).filter((l) => l.trim())
      : []
    for (const line of lines) {
      let f
      try {
        f = JSON.parse(line)
      } catch {
        continue
      }
      families[f.rule] = (families[f.rule] ?? 0) + 1
      const layer = f.layer ?? f.method ?? 'unknown'
      layers[layer] = (layers[layer] ?? 0) + 1
    }
    files += s.files
    steps += s.steps
    findings += lines.length
    unsupported += s.unsupported_statements ?? 0
    rows.push({
      project: p,
      files: s.files,
      statements: s.statements,
      steps: s.steps,
      findings: lines.length,
      unsupported: s.unsupported_statements ?? 0,
    })
    console.log(`${p}: files=${s.files} findings=${lines.length}`)
  }
  return {
    cli,
    projects: projects.length,
    scanned: rows.filter((r) => !r.error).length,
    files,
    steps,
    findings,
    unsupported,
    families,
    layers,
    rows,
  }
}

console.log('=== the BEFORE binary ===')
const before = sweep(CLI_BEFORE, join(SCRATCH, 'wb_before'))
console.log('=== the AFTER binary ===')
const after = sweep(CLI_AFTER, join(SCRATCH, 'wb_after'))

// --- the precondition: both sides read the SAME corpus ----------------------
const mismatches = []
for (const b of before.rows) {
  const a = after.rows.find((r) => r.project === b.project)
  if (!a) {
    mismatches.push(`${b.project}: the after run has no row`)
    continue
  }
  if (a.files !== b.files) {
    mismatches.push(`${b.project}: before read ${b.files} file(s), after read ${a.files}`)
  }
}
if (mismatches.length > 0) {
  console.error('the two runs did not read the same corpus:')
  for (const m of mismatches) console.error('  ' + m)
  process.exit(1)
}

// --- the rows the report publishes -----------------------------------------
const allFamilies = [...new Set([...Object.keys(before.families), ...Object.keys(after.families)])]
  .sort((a, b) => (after.families[b] ?? 0) - (after.families[a] ?? 0) || a.localeCompare(b))
const rows = []
const row = (section, label, cells) => rows.push({ section, label, cells: cells.map(String) })

row('1. THE CORPUS', 'projects in the corpus', [projects.length])
row('1. THE CORPUS', 'projects with a module manifest', [modules])
row('1. THE CORPUS', '.mbt files the analyser reads', [mbtFiles])
row('1. THE CORPUS', 'files the before run read', [before.files])
row('1. THE CORPUS', 'files the after run read', [after.files])
row('1. THE CORPUS', 'projects the before run scanned', [before.scanned])
row('1. THE CORPUS', 'projects the after run scanned', [after.scanned])

row('2. THE SWEEP', 'steps', [before.steps, after.steps, after.steps - before.steps])
row('2. THE SWEEP', 'findings', [before.findings, after.findings, after.findings - before.findings])
row('2. THE SWEEP', 'statements the frontend could not model', [
  before.unsupported,
  after.unsupported,
  after.unsupported - before.unsupported,
])
row('2. THE SWEEP', 'families', [
  Object.keys(before.families).length,
  Object.keys(after.families).length,
  Object.keys(after.families).length - Object.keys(before.families).length,
])

for (const f of allFamilies) {
  const b = before.families[f] ?? 0
  const a = after.families[f] ?? 0
  row('3. THE FAMILIES', f, [b, a, a - b])
}

const artefact = {
  corpus: CORPUS,
  before: { cli: before.cli, ...before },
  after: { cli: after.cli, ...after },
  census: { projects: projects.length, modules, mbtFiles, rows: censusRows },
  rows,
}
writeFileSync(OUT, JSON.stringify(artefact, null, 1) + '\n')

console.log('')
console.log('=== THE COMPARISON ===')
console.log(`findings: ${before.findings} -> ${after.findings}`)
console.log(`steps:    ${before.steps} -> ${after.steps}`)
console.log(`artefact: ${OUT}`)
