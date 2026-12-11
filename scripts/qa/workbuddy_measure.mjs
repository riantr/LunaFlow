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
  cpSync,
  existsSync,
  mkdirSync,
  readFileSync,
  readdirSync,
  statSync,
  writeFileSync,
} from 'node:fs'
import { basename, join, resolve, dirname } from 'node:path'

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
// The coverage is a measurement of the CORPUS, not of the analyser, so it
// writes its own file and never the measurement artefact.
const COVERAGE_OUT = resolve(argOf('--coverage-out', join(REPO, '_build', 'qa', 'corpus-coverage.json')))
const COVERAGE_ONLY = process.argv.includes('--coverage-only')
// The snapshot is a COPY of the corpus, taken with the walk's own rules, so
// that the two runs of a sweep read the same tree by construction.
const SNAPSHOT_OUT = resolve(argOf('--snapshot-out', join(REPO, '_build', 'qa', 'corpus-snapshot')))
const SNAPSHOT_ONLY = process.argv.includes('--snapshot')

// The census-only mode needs the CORPUS and nothing else: no binary, no
// sweep.  So the binary check belongs to the sweep, not to the mode.  The
// coverage and the snapshot are the same: they walk the corpus and need no
// binary.
if (
  !process.argv.includes('--census-only') &&
  !COVERAGE_ONLY &&
  !SNAPSHOT_ONLY &&
  (!existsSync(CLI_BEFORE) || !existsSync(CLI_AFTER))
) {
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

function walk(dir, skip, out = [], refused = []) {
  for (const name of readdirSync(dir)) {
    const p = join(dir, name)
    let st
    try {
      st = statSync(p)
    } catch {
      continue
    }
    if (st.isDirectory()) {
      if (BUILTIN.has(name) || skip.includes(name)) {
        // THE REFUSAL IS RECORDED, NOT JUST TAKEN.  A directory the walk
        // skips is either a generated one -- and then it holds no source --
        // or a real module the corpus does not cover, and a reader cannot
        // tell the two apart without being told which is which.
        refused.push({
          dir: p,
          name,
          reason: BUILTIN.has(name) ? 'generated' : 'gitignore',
        })
        continue
      }
      walk(p, skip, out, refused)
    } else if (name.endsWith('.mbt')) {
      out.push(p)
    }
  }
  return out
}

///|
/// The `.mbt` files under a directory, with NO rule applied.
///
/// This is not a second walk with different rules: it is the SAME walk with
/// no rule at all, and that is what makes the coverage's arithmetic close.
/// Every `.mbt` file in a project is either read by the walk or sits under
/// one of the directories the walk refused, and the refused directories are
/// pairwise disjoint -- the walk stops at the first one -- so the three
/// numbers add up.
function countUnfiltered(dir) {
  let mbt = 0
  let files = 0
  const stack = [dir]
  while (stack.length) {
    const d = stack.pop()
    let names = []
    try {
      names = readdirSync(d)
    } catch {
      continue
    }
    for (const name of names) {
      const p = join(d, name)
      let st
      try {
        st = statSync(p)
      } catch {
        continue
      }
      if (st.isDirectory()) {
        stack.push(p)
        continue
      }
      files += 1
      if (name.endsWith('.mbt')) mbt += 1
    }
  }
  return { mbt, files }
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
function censusOf(list, root = CORPUS) {
  const rows = []
  let files = 0
  let mods = 0
  for (const p of list) {
    const dir = join(root, p)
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

// --- the coverage: what the corpus holds, and what the walk reads -----------
//
// THE CENSUS COUNTS WHAT THE WALK READS.  It says nothing about the files the
// walk SKIPS, and the corpus on this machine holds far more `.mbt` files than
// the census counts -- the difference is `_build`, `.mooncakes` and `target`.
//
// A reader who has not MEASURED that cannot say whether the analyser is blind
// or whether it reads the source and leaves the artefacts alone.  So the
// coverage walks the corpus twice -- once with the walk's rules and once with
// no rule at all -- and says what the difference is and WHY:
//
//   - a skipped directory that is a generated one is RIGHT: it holds no
//     source, and the analyser has no reason to read it;
//   - a skipped directory that holds a `moon.mod` of its own is a real
//     MoonBit module OUTSIDE the analysed corpus -- a hole, not a rule.
//
// The mode writes its own file and never the measurement artefact: the
// coverage measures the CORPUS, the artefact measures the ANALYSER, and the
// two must not be confused.
//
// Usage:
//   node scripts/qa/workbuddy_measure.mjs \
//     --coverage-only --corpus D:/src/WorkBuddy \
//     --coverage-out _build/qa/corpus-coverage.json
//
// Exit codes: 0 the coverage was written, 2 an input is missing.
if (COVERAGE_ONLY) {
  const rows = []
  const skipped = []
  let onDiskMbt = 0
  let readMbt = 0
  for (const p of projects) {
    const dir = join(CORPUS, p)
    let ig = []
    try {
      ig = gitignoreDirs(readFileSync(join(dir, '.gitignore'), 'utf8'))
    } catch {
      ig = []
    }
    const skip = [...BUILTIN, ...ig]
    const all = countUnfiltered(dir)
    const refused = []
    const read = walk(dir, skip, [], refused)
    onDiskMbt += all.mbt
    readMbt += read.length
    for (const r of refused) {
      const c = countUnfiltered(r.dir)
      skipped.push({
        project: p,
        dir: r.dir.slice(CORPUS.length + 1).replace(/\\/g, '/'),
        name: r.name,
        reason: r.reason,
        mbt: c.mbt,
        files: c.files,
        module: existsSync(join(r.dir, 'moon.mod')),
      })
    }
    rows.push({
      project: p,
      onDiskMbt: all.mbt,
      readMbt: read.length,
      skippedMbt: all.mbt - read.length,
    })
  }
  const byReason = {}
  for (const s of skipped) {
    const key = `${s.reason}:${s.name}`
    byReason[key] = byReason[key] ?? { mbt: 0, dirs: 0, modules: 0 }
    byReason[key].mbt += s.mbt
    byReason[key].dirs += 1
    if (s.module) byReason[key].modules += 1
  }
  const modules = skipped.filter((s) => s.module)
  const skippedMbt = skipped.reduce((a, s) => a + s.mbt, 0)
  const artefact = {
    corpus: CORPUS,
    coverage: {
      projects: projects.length,
      mbtOnDisk: onDiskMbt,
      mbtRead: readMbt,
      mbtSkipped: skippedMbt,
      readShare: onDiskMbt === 0 ? 0 : readMbt / onDiskMbt,
      // The share as a whole percent, so a reader that counts in integers can
      // read it without a rounding of its own.
      readSharePercent: onDiskMbt === 0 ? 0 : Math.floor((readMbt / onDiskMbt) * 100),
      // THE ARITHMETIC MUST CLOSE: every `.mbt` file is either read or under
      // one refused directory, and the refused directories are pairwise
      // disjoint -- the walk stops at the first one.  A number that does not
      // close is a number nobody can check.
      closes: readMbt + skippedMbt === onDiskMbt,
      skippedBy: byReason,
      modulesOutsideTheCorpus: modules,
      rows: rows.sort((a, b) => b.skippedMbt - a.skippedMbt),
    },
  }
  mkdirSync(dirname(COVERAGE_OUT), { recursive: true })
  writeFileSync(COVERAGE_OUT, JSON.stringify(artefact, null, 1) + '\n')
  console.log(`the coverage: ${readMbt} of ${onDiskMbt} .mbt file(s) read, ${skippedMbt} skipped`)
  for (const [k, v] of Object.entries(byReason).sort((a, b) => b[1].mbt - a[1].mbt)) {
    console.log(
      `  ${k}: ${v.mbt} file(s) in ${v.dirs} director(ies), ${v.modules} holding a module of their own`,
    )
  }
  console.log(`written to ${COVERAGE_OUT}`)
  process.exit(0)
}

// --- the snapshot: a copy of the corpus, taken with the walk's rules -------
//
// THE CORPUS GROWS WHILE IT IS BEING READ, and two runs that read different
// corpora measure different programs -- so a comparison is measured over a
// SNAPSHOT of the corpus, taken at one moment.
//
// THE SNAPSHOT IS TAKEN WITH THE WALK'S OWN RULES, so the copy holds exactly
// the files the analyser reads: the snapshot's census IS the live census, by
// construction, and the mode CHECKS that rather than assuming it.  A snapshot
// whose census differs from the corpus's is a snapshot of something else.
//
// The copy keeps the rest of each project's files -- `moon.mod`, the
// `.gitignore` the walk reads -- because a project without them is not the
// project.
//
// The target directory is NOT cleaned: the mode adds to it, and a directory
// left over from an earlier round keeps its projects.  A fresh directory per
// round is the clean way to take one.
//
// Usage:
//   node scripts/qa/workbuddy_measure.mjs \
//     --snapshot --corpus D:/src/WorkBuddy \
//     --snapshot-out <directory>
//
// Exit codes: 0 the snapshot was taken and it matches the corpus, 1 the copy
// does not match, 2 an input is missing.
if (SNAPSHOT_ONLY) {
  mkdirSync(SNAPSHOT_OUT, { recursive: true })
  for (const p of projects) {
    const dir = join(CORPUS, p)
    let ig = []
    try {
      ig = gitignoreDirs(readFileSync(join(dir, '.gitignore'), 'utf8'))
    } catch {
      ig = []
    }
    const skip = new Set([...BUILTIN, ...ig])
    cpSync(dir, join(SNAPSHOT_OUT, p), {
      recursive: true,
      force: true,
      // THE LINKS ARE COPIED AS THE FILES THEY POINT AT.  A snapshot is a
      // copy of the SOURCE, and a link is not source -- it is a way of
      // naming a file that is already there.  The corpus has three of them
      // (`README.md` pointing at `README.mbt.md`), and copying the content
      // keeps the snapshot's census the corpus's census: a link the copy
      // cannot create would take the file out of the copy, and the census
      // would then count fewer files than the corpus has.
      dereference: true,
      filter: (src) => !skip.has(basename(src)),
    })
  }
  const source = censusOf(projects, CORPUS)
  const copy = censusOf(projects, SNAPSHOT_OUT)
  const same =
    source.files === copy.files &&
    source.mods === copy.mods &&
    JSON.stringify(source.rows) === JSON.stringify(copy.rows)
  writeFileSync(
    join(SNAPSHOT_OUT, 'census.json'),
    JSON.stringify(
      {
        corpus: CORPUS,
        snapshot: SNAPSHOT_OUT,
        census: {
          projects: projects.length,
          modules: copy.mods,
          mbtFiles: copy.files,
          rows: copy.rows,
        },
      },
      null,
      1,
    ) + '\n',
  )
  console.log(`the snapshot: ${projects.length} project(s), ${copy.files} .mbt file(s)`)
  console.log(`written to ${SNAPSHOT_OUT}`)
  if (!same) {
    console.error('the snapshot does not match the corpus:')
    console.error(`  the corpus counts ${source.files} .mbt file(s) in ${source.mods} module(s)`)
    console.error(`  the snapshot counts ${copy.files} .mbt file(s) in ${copy.mods} module(s)`)
    process.exit(1)
  }
  console.log('the snapshot counts what the corpus counts')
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
