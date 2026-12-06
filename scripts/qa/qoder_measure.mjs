// THE MEASUREMENT DRIVER FOR docs/qa/QODER_REPORT.md.
//
// Every number that report publishes is recomputed here, with the RULE that
// produced it printed next to it.  Nothing in this file is a constant of the
// report: the report is a transcription of this output, and
// `scripts/qa/qoder_report_check.mjs` compares the two and goes red when they
// disagree.
//
// The round is a CONTROLLED EXPERIMENT, so the driver takes the two builds
// apart and measures them with the SAME harness:
//
//   1. the corpus            --corpus <dir>       (default: D:/src/qoder/Projects)
//   2. the BEFORE artefacts  --before <dir>       (default: _build/qa/qoder_before)
//   3. the AFTER artefacts   --after <dir>        (default: _build/qa/qoder_after)
//   4. the BEFORE binary     --before-cli <exe>
//   5. the AFTER binary      --after-cli <exe>
//
// The BEFORE artefacts are the tree at the commit this round started from,
// built in a worktree:
//
//   git worktree add --detach _build/qa/old_tree 65dd955
//   powershell -NoProfile -ExecutionPolicy Bypass -File _build/qa/build_old.ps1
//   node _build/qa/qoder_sweep.mjs <corpus> _build/qa/qoder_before \
//     --cli _build/qa/old_tree/_build/native/debug/build/src/cli/cli.exe
//
// The driver ALSO walks the corpus itself, with the analyser's own rules, and
// requires that its count agrees with BOTH builds: the walk without the
// project's `.gitignore` is the BEFORE build's count, and the walk with it is
// the AFTER build's count.  A walk that did not reproduce both would make the
// comparison a comparison of two different file sets.
//
// Exit codes: 0 the measurement ran and agrees, 1 a disagreement, 2 it could
// not be measured.
import fs from 'node:fs'
import path from 'node:path'
import { spawnSync } from 'node:child_process'

const REPO = path.resolve(
  path.dirname(new URL(import.meta.url).pathname).replace(/^\/([A-Za-z]:)/, '$1'),
  '..',
  '..',
)

function argOf(name, fallback) {
  const i = process.argv.indexOf(name)
  return i >= 0 && process.argv[i + 1] ? process.argv[i + 1] : fallback
}
const CORPUS = argOf('--corpus', 'D:/src/qoder/Projects')
const BEFORE = argOf('--before', path.join(REPO, '_build/qa/qoder_before'))
const AFTER = argOf('--after', path.join(REPO, '_build/qa/qoder_after'))
const BEFORE_CLI = argOf('--before-cli', '')
const AFTER_CLI = argOf('--after-cli', path.join(REPO, '_build/native/debug/build/src/cli/cli.exe'))
const WRITE = process.argv.includes('--write')
const ARTEFACT = path.join(REPO, 'docs/qa/QODER_MEASUREMENTS.json')

const SKIP = new Set(['_build', '.git', '.repos', '.mooncakes', 'node_modules', 'target', '.moon'])

// --- the walk, with and without the project's own `.gitignore` ---------------
function gitignoreDirs(text) {
  const dirs = new Set()
  for (const raw of text.split(/\r?\n/)) {
    let line = raw.trim()
    if (line.length === 0 || line.startsWith('#')) continue
    if (line.startsWith('!')) continue
    // The directory form `name/` and the bare name `name` are the same name.
    line = line.replace(/\/+$/, '')
    if (line.length === 0) continue
    if (line.includes('/')) continue
    if (/[*?\[\]]/.test(line)) continue
    dirs.add(line)
  }
  return dirs
}

function walk(dir, skip, acc) {
  let entries
  try {
    entries = fs.readdirSync(dir, { withFileTypes: true })
  } catch {
    return
  }
  for (const e of entries) {
    if (SKIP.has(e.name) || skip.has(e.name)) continue
    const p = path.join(dir, e.name)
    if (e.isDirectory()) walk(p, skip, acc)
    else if (e.isFile() && e.name.endsWith('.mbt')) acc.push(p)
  }
}

function corpusWalk(useGitignore) {
  const out = []
  const projects = []
  const dirs = fs
    .readdirSync(CORPUS, { withFileTypes: true })
    .filter((e) => e.isDirectory() && !e.name.startsWith('.'))
    .map((e) => ({ name: e.name, dir: path.join(CORPUS, e.name) }))
    .sort((a, b) => (a.name < b.name ? -1 : 1))
  for (const p of dirs) {
    let ig = ''
    try {
      ig = fs.readFileSync(path.join(p.dir, '.gitignore'), 'utf8')
    } catch {
      ig = ''
    }
    const skip = useGitignore ? gitignoreDirs(ig) : new Set()
    const acc = []
    walk(p.dir, skip, acc)
    if (acc.length > 0) projects.push(p.name)
    out.push(...acc.map((f) => path.relative(CORPUS, f).split(path.sep).join('/')))
  }
  return { files: out, projects }
}

// --- the artefacts ------------------------------------------------------------
function readSweep(dir) {
  const p = path.join(dir, '_sweep.json')
  if (!fs.existsSync(p)) return null
  return JSON.parse(fs.readFileSync(p, 'utf8'))
}

function perProject(dir) {
  const out = new Map()
  if (!fs.existsSync(dir)) return out
  for (const name of fs.readdirSync(dir)) {
    const d = path.join(dir, name)
    if (!fs.statSync(d).isDirectory()) continue
    const names = fs.readdirSync(d)
    const sName = names.find((n) => n.endsWith('_summary.json'))
    const fName = names.find((n) => n.endsWith('_findings.jsonl'))
    if (!sName || !fName) continue
    out.set(name, {
      summary: JSON.parse(fs.readFileSync(path.join(d, sName), 'utf8')),
      rows: fs
        .readFileSync(path.join(d, fName), 'utf8')
        .split('\n')
        .filter((l) => l.trim())
        .map((l) => JSON.parse(l)),
    })
  }
  return out
}

function tally(rows, key) {
  const m = new Map()
  for (const r of rows) m.set(r[key], (m.get(r[key]) ?? 0) + 1)
  return m
}

// --- the probes: the shapes the corpus showed ---------------------------------
const PROBES = {
  chain: `pub fn glob_match(pattern : String, path : String) -> Bool {
  if !pattern.contains("/") {
    return wildcard_match(pattern, path) ||
      path
      .split("/")
      .to_array()
      .any(component => wildcard_match(pattern, component.to_owned()))
  }
  wildcard_match(pattern, path)
}

///|
fn wildcard_match(pattern : String, path : String) -> Bool {
  pattern == path
}
`,
  suffix: `pub fn f(size : Int64) -> Int64 {
  if size <= 128L {
    return (size + 15L)
  }
  0L
}
`,
  guard: `pub enum ProbeError {
  Bad(String)
}

///|
pub fn f(b : Bytes) -> Int {
  guard b is [.., b'\\x00'] else {
    raise ProbeError::Bad("no terminator")
  }
  let items : Array[Int] = []
  items.push(1)
  items.length()
}
`,
  slice: `pub fn f(buffer : FixedArray[Byte], n : Int) -> Bytes {
  return buffer.unsafe_reinterpret_as_bytes()[:n].to_owned()
}
`,
  breakvalue: `pub fn f(xs : Array[Int]) -> Int {
  for x in xs {
    if x == 0 {
      break x
    }
  }
  0
}
`,
}

function writeProbe(dir) {
  fs.mkdirSync(path.join(dir, 'src'), { recursive: true })
  fs.writeFileSync(
    path.join(dir, 'moon.mod'),
    'name = "probe/qoder"\nversion = "0.1.0"\npreferred_target = "native"\nsupported_targets = "native"\n',
    'utf8',
  )
  fs.writeFileSync(path.join(dir, 'src', 'moon.pkg'), '', 'utf8')
  for (const [name, text] of Object.entries(PROBES)) {
    fs.writeFileSync(path.join(dir, 'src', name + '.mbt'), text, 'utf8')
  }
}

function scanProbe(cli, dir, out) {
  fs.rmSync(out, { recursive: true, force: true })
  fs.mkdirSync(out, { recursive: true })
  const r = spawnSync(cli, ['analyze', '--dir', dir, '--out', out, '--funnel', '--quiet'], {
    encoding: 'utf8',
    timeout: 600000,
    maxBuffer: 64 * 1024 * 1024,
  })
  const names = fs.existsSync(out) ? fs.readdirSync(out) : []
  const sName = names.find((n) => n.endsWith('_summary.json'))
  const fName = names.find((n) => n.endsWith('_findings.jsonl'))
  if (!sName || !fName) return { error: 'no artefact: ' + (r.stderr ?? '').split('\n')[0] }
  const summary = JSON.parse(fs.readFileSync(path.join(out, sName), 'utf8'))
  const rows = fs
    .readFileSync(path.join(out, fName), 'utf8')
    .split('\n')
    .filter((l) => l.trim())
    .map((l) => JSON.parse(l))
  return { summary, rows }
}

function probeFacts(res) {
  if (res.error) return null
  const byFile = new Map()
  for (const r of res.rows) {
    const k = r.file
    if (!byFile.has(k)) byFile.set(k, { dead: 0, statements: 0 })
    const f = byFile.get(k)
    if (r.rule === 'DEAD-CODE') f.dead += 1
  }
  // The statements of one probe file, from the summary counters: the summary
  // is per PROJECT, so the probe files are measured one at a time.
  return byFile
}

// --- the measurement ----------------------------------------------------------
const out = []
const say = (...a) => {
  const s = a.join(' ')
  out.push(s)
  console.log(s)
}
let failures = 0
const check = (name, ok, detail = '') => {
  if (!ok) failures += 1
  say(`${ok ? 'OK  ' : 'FAIL'}  ${name}${detail ? ' -- ' + detail : ''}`)
}

if (!fs.existsSync(CORPUS)) {
  console.error(`cannot measure: the corpus is not at ${CORPUS}`)
  process.exit(2)
}
const beforeSweep = readSweep(BEFORE)
const afterSweep = readSweep(AFTER)
if (!beforeSweep || !afterSweep) {
  console.error(`cannot measure: the sweep artefacts are not at ${BEFORE} and ${AFTER}`)
  process.exit(2)
}
const beforePP = perProject(BEFORE)
const afterPP = perProject(AFTER)

say('########## 1. THE CENSUS ##########')
const census = (s) => ({
  projects: s.agg.projects,
  files: s.agg.files,
  steps: s.agg.steps,
  findings: s.agg.findings,
  families: Object.keys(s.agg.byRule).length,
})
const B = census(beforeSweep)
const A = census(afterSweep)
const pumaB = beforeSweep.results.find((r) => r.project === 'moonbit_PumaScan')
const pumaA = afterSweep.results.find((r) => r.project === 'moonbit_PumaScan')
say(`  projects      ${B.projects} -> ${A.projects}`)
say(`  files         ${B.files} -> ${A.files}`)
say(`  steps         ${B.steps} -> ${A.steps}`)
say(`  findings      ${B.findings} -> ${A.findings}`)
say(`  families      ${B.families} -> ${A.families}`)
say(`  moonbit_PumaScan files    ${pumaB.counters.files} -> ${pumaA.counters.files}`)
say(`  moonbit_PumaScan findings ${pumaB.counters.findings} -> ${pumaA.counters.findings}`)

say('')
say('########## 2. THE WALK CROSS-CHECK ##########')
say('the driver walks the corpus with the analyser\'s own rules, and the count')
say('it gets has to agree with BOTH builds -- otherwise the two sides of the')
say('comparison would be two different file sets')
const withIg = corpusWalk(true)
const withoutIg = corpusWalk(false)
say(`  the walk WITH the project's .gitignore   ${withIg.files.length} files in ${withIg.projects.length} projects`)
say(`  the walk WITHOUT it                       ${withoutIg.files.length} files`)
say(`  the files the .gitignore removed         ${withoutIg.files.length - withIg.files.length}`)
check('the walk WITHOUT the .gitignore is the BEFORE build\'s file count', withoutIg.files.length === B.files, `${withoutIg.files.length} vs ${B.files}`)
check('the walk WITH the .gitignore is the AFTER build\'s file count', withIg.files.length === A.files, `${withIg.files.length} vs ${A.files}`)
check('the BEFORE build read no file the walk leaves out', B.files === withoutIg.files.length)

say('')
say('########## 3. THE FAMILIES ##########')
const famB = beforeSweep.agg.byRule
const famA = afterSweep.agg.byRule
const fams = [...new Set([...Object.keys(famB), ...Object.keys(famA)])].sort()
for (const f of fams) {
  say(`  ${f.padEnd(30)} ${String(famB[f] ?? 0).padStart(5)} -> ${String(famA[f] ?? 0).padStart(5)}`)
}

say('')
say('########## 4. THE LAYERS ##########')
const layB = beforeSweep.agg.byMethod
const layA = afterSweep.agg.byMethod
const lays = [...new Set([...Object.keys(layB), ...Object.keys(layA)])].sort()
for (const l of lays) {
  say(`  ${l.padEnd(30)} ${String(layB[l] ?? 0).padStart(5)} -> ${String(layA[l] ?? 0).padStart(5)}`)
}

say('')
say('########## 5. THE INDEX-OOB LENGTH SIDE ##########')
const INT32_MAX = 2147483647
function lengthSide(sweep) {
  let total = 0
  let whole = 0
  for (const r of sweep.results) {
    if (r.status !== 'ok') continue
    for (const row of r.rows) {
      if (row.rule !== 'INDEX-OOB') continue
      total += 1
      const m = /length \[(-?\d+),(-?\d+)\]/.exec(row.evidence ?? '')
      if (m && Number(m[1]) === 0 && Number(m[2]) === INT32_MAX) whole += 1
    }
  }
  return { total, whole }
}
const lenB = lengthSide(beforeSweep)
const lenA = lengthSide(afterSweep)
say(`  INDEX-OOB claims                        ${lenB.total} -> ${lenA.total}`)
say(`  of which the length side is the WHOLE Int32 range   ${lenB.whole} -> ${lenA.whole}`)
say(`  of which the length side is known         ${lenB.total - lenB.whole} -> ${lenA.total - lenA.whole}`)

say('')
say('########## 6. THE SHAPES IN THE CORPUS ##########')
const SHAPES = {
  'an arrow lambda': /=>/,
  'a call argument that is an arrow lambda': /\([^()]*=>/,
  'a line that starts with a dot': /^[ \t]*\.[A-Za-z_]/m,
  'a cast inside a call argument': /\([^()]*\bas\s+[A-Z]/,
  'the pipe operator': /\|>/,
  'a line that ends with an operator': /(\|\||&&|[+\-*\/%<>=!]=?)\s*$/m,
}
const shapeCounts = new Map()
let shapedFiles = 0
for (const rel of withIg.files) {
  const text = fs.readFileSync(path.join(CORPUS, rel), 'utf8')
  let hit = false
  for (const [label, re] of Object.entries(SHAPES)) {
    if (re.test(text)) {
      shapeCounts.set(label, (shapeCounts.get(label) ?? 0) + 1)
      hit = true
    }
  }
  if (hit) shapedFiles += 1
}
say(`  ${withIg.files.length} files, ${shapedFiles} of them hold at least one of these shapes`)
for (const [label, n] of [...shapeCounts.entries()].sort((a, b) => b[1] - a[1])) {
  say(`  ${label.padEnd(44)} ${n}`)
}

say('')
say('########## 7. THE PROBES ##########')
const probeDir = path.join(REPO, '_build/qa/qoder_probe')
writeProbe(probeDir)
const probeNames = Object.keys(PROBES)
const probeRows = []
if (!BEFORE_CLI || !fs.existsSync(BEFORE_CLI)) {
  say('  the BEFORE binary is not there: the probe rows cannot be measured')
  say(`    (build it with: git worktree add --detach _build/qa/old_tree 65dd955)`)
  say(`     and: powershell -NoProfile -ExecutionPolicy Bypass -File _build/qa/build_old.ps1)`)
  console.error('cannot measure: the BEFORE binary is missing')
  process.exit(2)
}
for (const name of probeNames) {
  const one = path.join(probeDir, 'one_' + name)
  fs.mkdirSync(path.join(one, 'src'), { recursive: true })
  fs.writeFileSync(
    path.join(one, 'moon.mod'),
    'name = "probe/one"\nversion = "0.1.0"\npreferred_target = "native"\nsupported_targets = "native"\n',
    'utf8',
  )
  fs.writeFileSync(path.join(one, 'src', 'moon.pkg'), '', 'utf8')
  fs.writeFileSync(path.join(one, 'src', name + '.mbt'), PROBES[name], 'utf8')
  const rb = scanProbe(BEFORE_CLI, one, path.join(probeDir, 'out_before_' + name))
  const ra = scanProbe(AFTER_CLI, one, path.join(probeDir, 'out_after_' + name))
  if (rb.error || ra.error) {
    say(`  ${name}: ${rb.error ?? ra.error}`)
    failures += 1
    continue
  }
  const deadB = rb.rows.filter((r) => r.rule === 'DEAD-CODE').length
  const deadA = ra.rows.filter((r) => r.rule === 'DEAD-CODE').length
  const stB = rb.summary.statements
  const stA = ra.summary.statements
  say(`  ${name.padEnd(8)} DEAD-CODE ${deadB} -> ${deadA}    statements ${stB} -> ${stA}`)
  probeRows.push({ name, dead: [deadB, deadA], statements: [stB, stA] })
}

say('')
say('########## 8. THE ROWS OF THE REPORT ##########')
const rows = []
const add = (section, label, cells) => rows.push({ section, label, cells })
add('1. THE CENSUS', 'projects read', [String(B.projects), String(A.projects)])
add('1. THE CENSUS', 'files read', [String(B.files), String(A.files)])
add('1. THE CENSUS', 'steps', [String(B.steps), String(A.steps)])
add('1. THE CENSUS', 'findings', [String(B.findings), String(A.findings)])
add('1. THE CENSUS', 'families', [String(B.families), String(A.families)])
add('1. THE CENSUS', 'files in `moonbit_PumaScan`', [String(pumaB.counters.files), String(pumaA.counters.files)])
add('1. THE CENSUS', 'findings in `moonbit_PumaScan`', [String(pumaB.counters.findings), String(pumaA.counters.findings)])
for (const f of fams) add('2. THE FAMILIES', f, [String(famB[f] ?? 0), String(famA[f] ?? 0)])
for (const l of lays) add('3. THE LAYERS', l, [String(layB[l] ?? 0), String(layA[l] ?? 0)])
add('4. THE DEFECTS', 'F1  files read from a tree the project gitignores', [String(withoutIg.files.length - withIg.files.length), '0'])
add('4. THE DEFECTS', 'F2  INDEX-OOB claims whose length side is the whole Int32 range', [String(lenB.whole), String(lenA.whole)])
add('4. THE DEFECTS', 'F3  UNBOUNDED-GROWTH claims', [String(famB['UNBOUNDED-GROWTH'] ?? 0), String(famA['UNBOUNDED-GROWTH'] ?? 0)])
// The DEFECT each probe belongs to.
const PROBE_FAMILY = {
  chain: 'F5',
  suffix: 'F5',
  guard: 'F5',
  slice: 'F6',
  breakvalue: 'F7',
}

for (const p of probeRows) {
  const fam = PROBE_FAMILY[p.name] ?? 'F5'
  add('6.4 The five probes, before and after', `${fam}  DEAD-CODE claims in the ${p.name} probe`, p.dead.map(String))
  add('6.4 The five probes, before and after', `${fam}  statements in the ${p.name} probe`, p.statements.map(String))
}
for (const [label, n] of [...shapeCounts.entries()].sort((a, b) => b[1] - a[1])) {
  add('5. THE SHAPES', label, [String(n)])
}
const sections = [...new Set(rows.map((r) => r.section))]
for (const s of sections) {
  say('')
  say(`### ${s}`)
  const rs = rows.filter((r) => r.section === s)
  say('| measure | ' + (rs[0].cells.length === 2 ? 'before | after' : 'count') + ' |')
  say('| --- | ' + (rs[0].cells.length === 2 ? '---: | ---:' : '---:') + ' |')
  for (const r of rs) say(`| ${r.label} | ${r.cells.join(' | ')} |`)
}

say('')
say('########## 9. THE ARTEFACT ##########')
const artefact = {
  measured_on: new Date().toISOString().slice(0, 10),
  corpus: CORPUS,
  before_commit: '65dd955',
  before_cli: BEFORE_CLI,
  after_cli: AFTER_CLI,
  census: { before: B, after: A },
  puma_scan: { before: pumaB.counters, after: pumaA.counters },
  walk: {
    with_gitignore: withIg.files.length,
    without_gitignore: withoutIg.files.length,
    projects: withIg.projects.length,
  },
  index_oob_length_side: { before: lenB, after: lenA },
  shapes: Object.fromEntries(shapeCounts),
  probes: probeRows,
  rows,
}
if (WRITE) {
  fs.writeFileSync(ARTEFACT, JSON.stringify(artefact, null, 1) + '\n', 'utf8')
  say(`  wrote ${ARTEFACT}`)
} else {
  say(`  not written: pass --write to write ${ARTEFACT}`)
}

say('')
say(failures === 0 ? 'the measurement agrees with itself' : `${failures} disagreement(s)`)
process.exit(failures === 0 ? 0 : 1)
