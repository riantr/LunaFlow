// THE MEASUREMENT DRIVER FOR docs/qa/OPENSSL_REPORT.md.
//
// Every number that report publishes is recomputed here from the ARTEFACTS
// the analyser wrote, with the RULE that produced it printed next to it.
// Nothing in this file is a constant of the report: the report is a
// transcription of this output.
//
// It needs FOUR things, and it says so when one of them is missing:
//
//   1. the corpus checkout      --corpus <dir>   (default: the openssl tree)
//   2. the BEFORE artefacts     --before <dir>   (default: _build/qa/openssl_before)
//   3. the AFTER artefacts      --after  <dir>   (default: _build/qa/openssl_default)
//   4. the BEFORE/AFTER funnel  --before-funnel <dir> --after-funnel <dir>
//
// The BEFORE artefacts are the published 0.1.42, built in a worktree:
//
//   git worktree add _build/qa/old_tree b93dd54
//   (cd _build/qa/old_tree && moon build src/cli --target native)
//   _build/qa/old_tree/_build/native/debug/build/src/cli/cli.exe analyze \
//     --dir <corpus> --out _build/qa/openssl_before --quiet
//
// Exit codes: 0 the measurement ran, 1 a corpus or an artefact is missing,
// 2 could not be measured.
import fs from 'node:fs'
import path from 'node:path'

const REPO = path.resolve(path.dirname(new URL(import.meta.url).pathname).replace(/^\/([A-Za-z]:)/, '$1'), '..', '..')

function argOf(name, fallback) {
  const i = process.argv.indexOf(name)
  return i >= 0 && process.argv[i + 1] ? process.argv[i + 1] : fallback
}
const CORPUS = argOf('--corpus', 'D:/src/MiniMax/Projects/MoonBit/moonbit_openssl')
const BEFORE = argOf('--before', REPO + '/_build/qa/openssl_before')
const AFTER = argOf('--after', REPO + '/_build/qa/openssl_default')
const BEFORE_FUNNEL = argOf('--before-funnel', REPO + '/_build/qa/openssl_before_funnel')
const AFTER_FUNNEL = argOf('--after-funnel', REPO + '/_build/qa/openssl_scope')

const ARTS = {
  'before (default)': BEFORE,
  'after (default)': AFTER,
  'before (funnel)': BEFORE_FUNNEL,
  'after (funnel)': AFTER_FUNNEL,
}

// The scope rule, the one src/app/scope.mbt owns.
const VENDORED = ['.ref', '.mooncakes', '.repos', 'vendor', 'vendored', 'third_party', 'thirdparty', 'deps', '_deps']
const scopeOf = (f) => (VENDORED.includes(f.split('/')[0]) ? 'dependency' : 'project')

// A SUBSCRIPT: a `[` whose name starts lower-case, with `_`, or is a digit;
// it may be a field access (`self.watched[...]`, `self.0[...]`) or the result
// of a call (`self.buf()[...]`).  A TYPE ANNOTATION names a type, and a type
// name starts with a capital.
const SUBSCRIPT = /(?:^|[^\w])([a-z_][A-Za-z0-9_]*|\d+)\s*\[|\)\s*\[/
const hasSubscript = (t) => t !== null && SUBSCRIPT.test(t)

const isSep = (l) => /^\|(\s*-+:?\s*\|)+$/.test(l.replace(/ /g, ''))

function artefact(dir) {
  if (!fs.existsSync(dir)) return null
  const names = fs.readdirSync(dir)
  const sName = names.find((n) => n.endsWith('_summary.json'))
  const fName = names.find((n) => n.endsWith('_findings.jsonl'))
  const mName = names.find((n) => n.endsWith('.md'))
  if (!sName || !mName) return null
  return {
    summary: JSON.parse(fs.readFileSync(path.join(dir, sName), 'utf8')),
    rows: fName
      ? fs.readFileSync(path.join(dir, fName), 'utf8').split('\n').filter((l) => l.trim()).map((l) => JSON.parse(l))
      : [],
    md: fs.readFileSync(path.join(dir, mName), 'utf8'),
  }
}

const srcCache = new Map()
function sourceLine(file, line) {
  if (!srcCache.has(file)) {
    const p = path.join(CORPUS, file)
    srcCache.set(file, fs.existsSync(p) ? fs.readFileSync(p, 'utf8').split('\n') : null)
  }
  const ls = srcCache.get(file)
  return ls && ls[line - 1] !== undefined ? ls[line - 1] : null
}

// A byte literal, with a boundary before the `b` so `rgb'...'` is not one.
const LIT = /(?<![\w$])b'((?:[^'\\\n]|\\.)*)'/g
function byteLiterals(rel) {
  const p = path.join(CORPUS, rel)
  if (!fs.existsSync(p)) return []
  const hits = []
  fs.readFileSync(p, 'utf8').split('\n').forEach((text, i) => {
    LIT.lastIndex = 0
    let m
    while ((m = LIT.exec(text)) !== null) {
      hits.push({ line: i + 1, endsLine: text.slice(m.index + m[0].length).trim() === '' })
    }
  })
  return hits
}

// METRIC 1 (the reporter's): the same table row TEXT, anywhere in the report.
function metricReporter(md) {
  const m = new Map()
  for (const l of md.split('\n')) {
    if (!l.trim().startsWith('|')) continue
    m.set(l.trim(), (m.get(l.trim()) ?? 0) + 1)
  }
  const dups = [...m.values()].filter((v) => v > 1)
  return { groups: dups.length, rows: dups.reduce((a, b) => a + b, 0) }
}

// METRIC 2 (the gate's): the same table row TWICE IN THE SAME SECTION.
function metricGate(md) {
  let section = ''
  const m = new Map()
  for (const l of md.split('\n')) {
    if (l.startsWith('#')) { section = l.trim(); continue }
    if (!l.trim().startsWith('|')) continue
    if (isSep(l)) continue
    const k = section + '||' + l.trim()
    m.set(k, (m.get(k) ?? 0) + 1)
  }
  const dups = [...m.values()].filter((v) => v > 1)
  return { groups: dups.length, rows: dups.reduce((a, b) => a + b, 0) }
}

function deadCodeRows(md) {
  let header = null, count = 0
  for (const line of md.split('\n')) {
    if (!line.startsWith('|')) { header = null; continue }
    const cells = line.split('|').length
    if (header === null) { header = cells; continue }
    if (isSep(line)) continue
    if (line.startsWith('| DEAD-CODE |') && cells === header) count += 1
  }
  return count
}

const out = []
const say = (...a) => { const s = a.join(' '); out.push(s); console.log(s) }

if (!fs.existsSync(CORPUS)) {
  console.log(`cannot measure: the corpus is not at ${CORPUS}`)
  process.exit(2)
}
const arts = {}
for (const [name, dir] of Object.entries(ARTS)) {
  const a = artefact(dir)
  if (!a) {
    console.log(`cannot measure: the artefacts of "${name}" are not at ${dir}`)
    process.exit(2)
  }
  arts[name] = a
}

say('########## 1. THE SUMMARY COUNTERS ##########')
for (const [name, a] of Object.entries(arts)) {
  const s = a.summary
  say(`${name.padEnd(18)} findings=${String(s.findings).padStart(5)}  project=${String(s.findings_project ?? 'n/a').padStart(5)}  dependency=${String(s.findings_dependency ?? 'n/a').padStart(5)}  dead_code=${String(s.dead_code).padStart(3)}  level=${s.level}`)
}

say('')
say('########## 2. THE SCOPE SPLIT AND THE .ref/ BREAKDOWN ##########')
for (const [name, a] of Object.entries(arts)) {
  const p = a.rows.filter((r) => scopeOf(r.file) === 'project').length
  const d = a.rows.filter((r) => scopeOf(r.file) === 'dependency').length
  const seg = new Map()
  for (const r of a.rows) {
    const s = r.file.split('/')
    if (s[0] === '.ref') seg.set(s[1] ?? '(top)', (seg.get(s[1] ?? '(top)') ?? 0) + 1)
  }
  const under = [...seg.values()].reduce((x, y) => x + y, 0)
  say(`${name.padEnd(18)} project=${String(p).padStart(5)}  dependency=${String(d).padStart(5)}  total=${String(a.rows.length).padStart(5)}  |  under .ref/ = ${under}  ${JSON.stringify([...seg.entries()].sort((x, y) => y[1] - x[1]))}`)
}

say('')
say('########## 3. OFF-SITE TAINT-INDEX ##########')
say('off-site = the source line the finding is filed on carries NO SUBSCRIPT')
for (const [name, a] of Object.entries(arts)) {
  for (const scope of ['project', 'dependency']) {
    const all = a.rows.filter((r) => r.rule === 'TAINT-INDEX' && scopeOf(r.file) === scope)
    const off = all.filter((r) => !hasSubscript(sourceLine(r.file, r.line)))
    say(`${name.padEnd(18)} ${scope.padEnd(11)} rows=${String(all.length).padStart(4)}  off-site=${String(off.length).padStart(4)}`)
  }
}

say('')
say('########## 4. THE PER-FAMILY DELTA ##########')
for (const [bName, aName] of [['before (default)', 'after (default)'], ['before (funnel)', 'after (funnel)']]) {
  const cnt = (rows) => { const m = new Map(); for (const r of rows) m.set(r.rule, (m.get(r.rule) ?? 0) + 1); return m }
  const fb = cnt(arts[bName].rows), fa = cnt(arts[aName].rows)
  say(`  ${bName} -> ${aName}`)
  for (const k of [...new Set([...fb.keys(), ...fa.keys()])].sort()) {
    const x = fb.get(k) ?? 0, y = fa.get(k) ?? 0
    say(`    ${k.padEnd(30)} ${String(x).padStart(5)} -> ${String(y).padStart(5)}   ${y - x >= 0 ? '+' : ''}${y - x}`)
  }
}

say('')
say('########## 5. THE DUPLICATE ROWS ##########')
say("METRIC 1 (the reporter's): the same table row TEXT anywhere in the report")
say("METRIC 2 (the gate's):    the same table row TWICE IN THE SAME SECTION")
for (const [name, a] of Object.entries(arts)) {
  const m1 = metricReporter(a.md)
  const m2 = metricGate(a.md)
  say(`${name.padEnd(18)} METRIC 1: ${String(m1.groups).padStart(4)} group(s) / ${String(m1.rows).padStart(4)} row(s)   METRIC 2: ${String(m2.groups).padStart(4)} group(s) / ${String(m2.rows).padStart(4)} row(s)`)
}

say('')
say('########## 6. DEAD-CODE ##########')
for (const [name, a] of Object.entries(arts)) {
  say(`${name.padEnd(18)} summary=${a.summary.dead_code}  sidecar=${a.rows.filter((r) => r.rule === 'DEAD-CODE').length}  report lines that start with DEAD-CODE=${deadCodeRows(a.md)}`)
}

say('')
say('########## 7. THE DRIFT ARITHMETIC ##########')
say('the drift at a line is the number of END-OF-LINE byte literals above it')
for (const [rel, trueLine, reported] of [
  ['rsa/rsa.mbt', 508, 502],
  ['md/blake2.mbt', 113, 112],
  ['md/blake2.mbt', 174, 172],
  ['md/blake2.mbt', 184, 182],
  ['md/digest.mbt', 672, 668],
  ['md/digest.mbt', 681, 677],
  ['md/digest.mbt', 690, 686],
  ['md/digest.mbt', 703, 699],
  ['ssl/handshake.mbt', 587, 576],
]) {
  const ends = byteLiterals(rel).filter((h) => h.endsLine)
  const above = ends.filter((h) => h.line < trueLine).length
  say(`  ${rel.padEnd(18)} ${trueLine} - ${above} = ${trueLine - above}   (the report names ${reported})  ${trueLine - above === reported ? 'OK' : 'MISMATCH'}`)
}

say('')
say('########## 8. THE BYTE LITERALS IN THE CORPUS ##########')
{
  let files = 0, literals = 0, endLine = 0
  const walk = (dir) => {
    for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
      const p = path.join(dir, e.name)
      if (e.isDirectory()) { if (e.name === '.git') continue; walk(p) }
      else if (e.name.endsWith('.mbt')) {
        const h = byteLiterals(path.relative(CORPUS, p).split(path.sep).join('/'))
        if (h.length) { files += 1; literals += h.length; endLine += h.filter((x) => x.endsLine).length }
      }
    }
  }
  walk(CORPUS)
  say(`  ${literals} byte literal(s) in ${files} file(s); ${endLine} of them end their line`)
}

say('')
say('########## 9. THE REPORT SIZE ##########')
for (const [name, a] of Object.entries(arts)) {
  const lines = a.md.split('\n')
  say(`${name.padEnd(18)} lines=${lines.length}  table rows=${lines.filter((l) => l.trim().startsWith('|')).length}`)
}

const target = path.join(REPO, '_build/qa/openssl_measure_output.txt')
try {
  fs.mkdirSync(path.dirname(target), { recursive: true })
  fs.writeFileSync(target, out.join('\n'), 'utf8')
  say('')
  say(`the measurement was also written to ${target}`)
} catch {
  // the measurement itself is the output; not being able to keep a copy is
  // not a failure of the measurement
}
process.exit(0)
