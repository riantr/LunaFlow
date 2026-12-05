// THE MEASUREMENT DRIVER FOR SECTION 9 OF docs/qa/OPENSSH_REPORT.md.
//
// Every number that section publishes is recomputed here from the ARTEFACTS
// the analyser wrote, with the RULE that produced it printed next to it.
// Nothing in this file is a constant of the report: the report is a
// transcription of this output.
//
// It needs SIX things, and it says so when one of them is missing:
//
//   1. the corpus checkout   --corpus    <dir>
//   2. the published 0.1.42   --published <dir>   (run by moonx)
//   3. the pre-repair build  --prerepair <dir>   (b93dd54, native)
//   4. the lexer-only build  --lexfix    <dir>   (b93dd54 + src/app/lexer.mbt)
//   5. the repaired build    --repaired  <dir>   (this tree)
//   6. the section 8 tree    --section8  <dir>   (the reading of 2026-12-05)
//
// The three builds are the same corpus, so the difference between them is
// the TOOL and nothing else.  The published artefact is here to say what the
// released tool reads; it is the pre-repair build in WASM form.
//
// Exit codes: 0 the measurement ran, 2 could not be measured.
import fs from 'node:fs'
import path from 'node:path'
import crypto from 'node:crypto'

const REPO = path.resolve(path.dirname(new URL(import.meta.url).pathname).replace(/^\/([A-Za-z]:)/, '$1'), '..', '..')

function argOf(name, fallback) {
  const i = process.argv.indexOf(name)
  return i >= 0 && process.argv[i + 1] ? process.argv[i + 1] : fallback
}
const CORPUS = argOf('--corpus', 'D:/src/MiniMax/Projects/MoonBit/moonbit_openssh')
const SECTION8 = argOf('--section8', REPO + '/_build/qa/openssh_042_local')
const RUNS = {
  'published 0.1.42': argOf('--published', REPO + '/_build/qa/openssh_042_published_recheck'),
  'pre-repair build': argOf('--prerepair', REPO + '/_build/qa/openssh_oldtool_samecorpus'),
  'lexer fix only': argOf('--lexfix', REPO + '/_build/qa/openssh_lexfix_only'),
  'repaired build': argOf('--repaired', REPO + '/_build/qa/openssh_after_fix'),
}

// A separator that cannot occur in a name, so two keys can never collide.
const SEP = String.fromCharCode(31)

function artefact(dir) {
  if (!fs.existsSync(dir)) return null
  const names = fs.readdirSync(dir)
  const sName = names.find((n) => n.endsWith('_summary.json'))
  const fName = names.find((n) => n.endsWith('_findings.jsonl'))
  if (!sName || !fName) return null
  return {
    summary: JSON.parse(fs.readFileSync(path.join(dir, sName), 'utf8')),
    rows: fs.readFileSync(path.join(dir, fName), 'utf8').split('\n').filter((l) => l.trim()).map((l) => JSON.parse(l)),
  }
}

const out = []
const say = (...a) => { const s = a.join(' '); out.push(s); console.log(s) }

if (!fs.existsSync(CORPUS)) {
  console.log(`cannot measure: the corpus is not at ${CORPUS}`)
  process.exit(2)
}
const arts = {}
for (const [name, dir] of Object.entries(RUNS)) {
  const a = artefact(dir)
  if (!a) {
    console.log(`cannot measure: the artefacts of "${name}" are not at ${dir}`)
    process.exit(2)
  }
  arts[name] = a
}
if (!artefact(SECTION8)) {
  console.log(`cannot measure: the section 8 artefacts are not at ${SECTION8}`)
  process.exit(2)
}

const FIELDS = Object.keys(arts['pre-repair build'].summary).filter(
  (k) => !['report', 'findings_jsonl', 'elapsed_ms'].includes(k),
)

say('########## 1. THE SUMMARY, FIELD BY FIELD ##########')
say('the corpus is the same for every run; the difference is the TOOL')
say(`  ${'field'.padEnd(24)}${Object.keys(RUNS).map((n) => n.padEnd(20)).join('')}`)
for (const k of FIELDS) {
  const cells = Object.keys(RUNS).map((n) => String(arts[n].summary[k]).padEnd(20))
  say(`  ${k.padEnd(24)}${cells.join('')}`)
}

say('')
say('########## 2. WHAT THE LEXER ALONE ACCOUNTED FOR ##########')
say('the lexer-fix-only build is the pre-repair build plus src/app/lexer.mbt')
for (const k of FIELDS) {
  const pre = arts['pre-repair build'].summary[k]
  const lex = arts['lexer fix only'].summary[k]
  const rep = arts['repaired build'].summary[k]
  let v = 'nothing moved'
  if (pre !== lex && lex === rep) v = 'ALL of it'
  else if (pre !== lex) v = `part (repaired=${rep})`
  else if (lex !== rep) v = 'NONE (something else moved it)'
  say(`  ${k.padEnd(24)}${v}`)
}
say('  and the sizes of the gaps the repair closed:')
for (const k of FIELDS) {
  const pre = arts['pre-repair build'].summary[k]
  const rep = arts['repaired build'].summary[k]
  if (typeof pre !== 'number' || typeof rep !== 'number' || pre === rep) continue
  say(`    ${k.padEnd(24)}${pre} -> ${rep}   (${rep - pre >= 0 ? '+' : ''}${rep - pre})`)
}

const byRule = (rows) => { const m = new Map(); for (const r of rows) m.set(r.rule, (m.get(r.rule) ?? 0) + 1); return m }
const byMethod = (rows) => { const m = new Map(); for (const r of rows) m.set(r.method, (m.get(r.method) ?? 0) + 1); return m }

say('')
say('########## 3. FINDINGS PER RULE ##########')
const rPre = byRule(arts['pre-repair build'].rows)
const rLex = byRule(arts['lexer fix only'].rows)
const rRep = byRule(arts['repaired build'].rows)
say(`  ${'rule'.padEnd(24)}${Object.keys(RUNS).map((n) => n.padEnd(20)).join('')}`)
for (const r of [...new Set([...rPre.keys(), ...rLex.keys(), ...rRep.keys()])].sort()) {
  const cells = Object.keys(RUNS).map((n) => String((byRule(arts[n].rows)).get(r) ?? 0).padEnd(20))
  say(`  ${r.padEnd(24)}${cells.join('')}`)
}

say('')
say('########## 4. FINDINGS PER METHOD ##########')
say(`  ${'method'.padEnd(24)}${Object.keys(RUNS).map((n) => n.padEnd(20)).join('')}`)
for (const m of [...new Set([...byMethod(arts['pre-repair build'].rows).keys(), ...byMethod(arts['repaired build'].rows).keys()])].sort()) {
  const cells = Object.keys(RUNS).map((n) => String((byMethod(arts[n].rows)).get(m) ?? 0).padEnd(20))
  say(`  ${m.padEnd(24)}${cells.join('')}`)
}

// A finding is identified by (rule, fn, file): the LINE is what the repair
// moved, so it must not be part of the identity, and the evidence text is
// what the repair re-worded, so it must not be part of it either.
const keyOf = (f) => `${f.rule}${SEP}${f.fn}${SEP}${f.file}`
function keyCounts(rows) {
  const m = new Map()
  for (const f of rows) m.set(keyOf(f), (m.get(keyOf(f)) ?? 0) + 1)
  return m
}
function keyDiff(a, b) {
  const ka = keyCounts(a)
  const kb = keyCounts(b)
  const all = new Set([...ka.keys(), ...kb.keys()])
  const added = new Map()
  const lost = new Map()
  const rowsAddedByRule = new Map()
  const rowsLostByRule = new Map()
  let same = 0, grew = 0, shrank = 0
  let rowsAdded = 0, rowsLost = 0
  for (const k of all) {
    const x = ka.get(k) ?? 0
    const y = kb.get(k) ?? 0
    const rule = k.split(SEP)[0]
    if (x === y) { same++; continue }
    if (x === 0) {
      added.set(rule, (added.get(rule) ?? 0) + 1)
      rowsAddedByRule.set(rule, (rowsAddedByRule.get(rule) ?? 0) + y)
      rowsAdded += y
    } else if (y === 0) {
      lost.set(rule, (lost.get(rule) ?? 0) + 1)
      rowsLostByRule.set(rule, (rowsLostByRule.get(rule) ?? 0) + x)
      rowsLost += x
    } else if (y > x) grew++
    else shrank++
  }
  return { same, added, lost, grew, shrank, rowsAdded, rowsLost, rowsAddedByRule, rowsLostByRule }
}

say('')
say('########## 5. THE FINDING KEYS THAT CAME AND WENT ##########')
say('a key is (rule, fn, file): the line moved and the evidence was re-worded')
for (const [x, y] of [
  ['pre-repair build', 'lexer fix only'],
  ['lexer fix only', 'repaired build'],
  ['pre-repair build', 'repaired build'],
]) {
  const d = keyDiff(arts[x].rows, arts[y].rows)
  say(`  ${x} -> ${y}`)
  say(`    unchanged=${d.same}  added=${[...d.added.values()].reduce((a, b) => a + b, 0)}  lost=${[...d.lost.values()].reduce((a, b) => a + b, 0)}  grew=${d.grew}  shrank=${d.shrank}`)
  say(`    rows: ${arts[x].rows.length} -> ${arts[y].rows.length}`)
  say(`    a key can hold several rows, so the rows behind the keys:`)
  say(`      rows whose key the other reading has none of: ${d.rowsAdded} added, ${d.rowsLost} lost`)
  for (const [r, n] of [...d.added.entries()].sort()) say(`      added ${r}: ${n} key(s), ${d.rowsAddedByRule.get(r) ?? 0} row(s)`)
  for (const [r, n] of [...d.lost.entries()].sort()) say(`      lost  ${r}: ${n} key(s), ${d.rowsLostByRule.get(r) ?? 0} row(s)`)
}

say('')
say('########## 5b. THE LEXER-FIX-ONLY BUILD AND THE REPAIRED BUILD, ROW BY ROW ##########')
say('every field of a row, so the claim "they agree" can be checked against')
say('the rows themselves and not against a key that leaves fields out')
{
  const ALL = ['rule', 'severity', 'verdict', 'fn', 'file', 'line', 'message', 'method', 'confidence', 'evidence']
  const tuple = (r) => ALL.map((f) => JSON.stringify(r[f] ?? null)).join(SEP)
  const lex = arts['lexer fix only'].rows
  const rep = arts['repaired build'].rows
  const byTuple = (rows) => {
    const m = new Map()
    for (const r of rows) {
      const t = tuple(r)
      if (!m.has(t)) m.set(t, [])
      m.get(t).push(r)
    }
    return m
  }
  const a = byTuple(lex)
  const b = byTuple(rep)
  let onlyLex = 0
  let onlyRep = 0
  for (const [t, rows] of a) if (!b.has(t)) onlyLex += rows.length
  for (const [t, rows] of b) if (!a.has(t)) onlyRep += rows.length
  say(`  rows: ${lex.length} and ${rep.length}`)
  say(`  rows that agree on every field: ${lex.length - onlyLex}`)
  say(`  rows that differ in at least one field: ${onlyLex} (and ${onlyRep} the other way)`)
  const diffFields = new Map()
  for (const [t, rows] of a) {
    if (b.has(t)) continue
    for (const r of rows) {
      const twin = b.get(tuple(r))
      if (twin) continue
      for (const f of ALL) {
        const other = rep.find((x) => x.rule === r.rule && x.fn === r.fn && x.file === r.file && x.line === r.line)
        if (other && JSON.stringify(other[f] ?? null) !== JSON.stringify(r[f] ?? null)) {
          diffFields.set(f, (diffFields.get(f) ?? 0) + 1)
        }
      }
    }
  }
  say(`  the fields those rows differ in:`)
  for (const [f, n] of [...diffFields.entries()].sort()) say(`    ${f}: ${n}`)
  say(`  and the fields the sidecar of the repaired build carries that the other does not:`)
  const lexKeys = new Set(Object.keys(lex[0] ?? {}))
  const repKeys = new Set(Object.keys(rep[0] ?? {}))
  for (const k of [...repKeys].filter((k) => !lexKeys.has(k)).sort()) say(`    ${k}`)
}

const srcCache = new Map()
function sourceLines(rel) {
  if (!srcCache.has(rel)) {
    const p = path.join(CORPUS, rel)
    srcCache.set(rel, fs.existsSync(p) ? fs.readFileSync(p, 'utf8').split(/\r?\n/) : null)
  }
  return srcCache.get(rel)
}

// A byte literal, with a boundary before the `b` so `rgb'...'` is not one.
const LIT = /(?<![\w$])b'((?:[^'\\\n]|\\.)*)'/g
function byteLiterals(rel) {
  const p = path.join(CORPUS, rel)
  if (!fs.existsSync(p)) return []
  const hits = []
  fs.readFileSync(p, 'utf8').split(/\r?\n/).forEach((text, i) => {
    LIT.lastIndex = 0
    let m
    while ((m = LIT.exec(text)) !== null) {
      const after = text.slice(m.index + m[0].length)
      hits.push({
        line: i + 1,
        text: m[0],
        endsLine: after.trim() === '',
        next: after.trimStart()[0] ?? '',
      })
    }
  })
  return hits
}

say('')
say('########## 6. THE INFINITE-LOOP ROWS THE REPAIR REMOVES ##########')
say('each one is adjudicated against the source: the line it was filed on,')
say('and the line the loop is really on')
const ilPre = arts['pre-repair build'].rows.filter((f) => f.rule === 'INFINITE-LOOP')
const ilRep = arts['repaired build'].rows.filter((f) => f.rule === 'INFINITE-LOOP')
const ilKey = (f) => `${f.fn}${SEP}${f.file}${SEP}${f.evidence}`
const ilRepKeys = new Set(ilRep.map(ilKey))
say(`  pre-repair: ${ilPre.length}   repaired: ${ilRep.length}`)
for (const f of ilPre) {
  if (ilRepKeys.has(ilKey(f))) continue
  const ls = sourceLines(f.file)
  const filed = ls ? (ls[f.line - 1] ?? '').trim() : '(file not in the corpus)'
  const cond = f.evidence.replace(/^\(|\)$/g, '')
  let real = 0
  if (ls) {
    for (let i = f.line - 1; i < Math.min(ls.length, f.line + 20); i++) {
      if (ls[i].includes(cond)) { real = i + 1; break }
    }
  }
  const realText = real && ls ? ls[real - 1].trim() : '(not found)'
  say(`    ${f.file}:${f.line}  fn=${f.fn}  ev=${f.evidence}`)
  say(`      the filed line reads:      ${filed}`)
  say(`      the condition is on line:  ${real || '(not found)'}   ${realText}`)
}

say('')
say('########## 7. A WORKED EXAMPLE ##########')
say('a file whose byte literal is above the finding')
{
  const ex = 'cmd/main/main.mbt'
  const ls = sourceLines(ex)
  const literalLines = byteLiterals(ex)
  say(`  ${ex}: byte literal(s) on line(s) ${literalLines.map((l) => l.line).join(', ')}`)
  for (const n of Object.keys(RUNS)) {
    const rows = arts[n].rows.filter((f) => f.file === ex)
    say(`  ${n}: ${rows.length} finding(s)`)
    for (const f of rows) say(`    ${f.rule} line=${f.line} method=${f.method} ev=${f.evidence}`)
  }
  if (ls) {
    for (const row of literalLines.map((l) => l.line).concat([94, 95])) {
      say(`    line ${row}: ${(ls[row - 1] ?? '').trim()}`)
    }
  }
}

say('')
say('########## 8. THE FINDINGS WHOSE LINE MOVED ##########')
say('a group is (rule, fn, file); the sorted line lists of the group are')
say('compared, so no two rows are ever paired by their order in the file')
{
  const pre = arts['pre-repair build'].rows
  const rep = arts['repaired build'].rows
  // A GROUP is (rule, fn, file).  A group can hold several findings and the
  // sidecar promises no order, so two rows are never paired one by one:
  // the SORTED line lists of the group are compared, and a group drifted
  // when the repaired list is the pre-repair list shifted by one constant.
  const groupKey = (f) => `${f.rule}${SEP}${f.fn}${SEP}${f.file}`
  const groupsOf = (rows) => {
    const m = new Map()
    for (const f of rows) {
      const k = groupKey(f)
      if (!m.has(k)) m.set(k, [])
      m.get(k).push(f)
    }
    return m
  }
  const gPre = groupsOf(pre)
  const gRep = groupsOf(rep)
  let sameGroups = 0
  let unpairable = 0
  const drifted = []
  for (const [k, list] of gPre) {
    const other = gRep.get(k)
    if (!other || other.length !== list.length) { unpairable++; continue }
    const a = list.map((f) => f.line).sort((x, y) => x - y)
    const b = other.map((f) => f.line).sort((x, y) => x - y)
    const d = b[0] - a[0]
    if (d === 0) sameGroups++
    else if (b.every((v, i) => v - a[i] === d)) drifted.push({ k, a, b, d })
    else unpairable++
  }
  for (const k of gRep.keys()) if (!gPre.has(k)) unpairable++
  const driftedFindings = drifted.reduce((n, g) => n + g.a.length, 0)
  say(`  groups in the pre-repair reading: ${gPre.size}`)
  say(`  groups whose lines did not move: ${sameGroups}`)
  say(`  groups that moved: ${drifted.length}, holding ${driftedFindings} finding(s)`)
  say(`  groups that cannot be paired (the repair added or removed findings): ${unpairable}`)
  const perFile = new Map()
  for (const g of drifted) {
    const file = g.k.split(SEP)[2]
    if (!perFile.has(file)) perFile.set(file, [])
    perFile.get(file).push(g)
  }
  say(`  files affected: ${perFile.size}`)
  say('  the rule the openssl round established: a finding moves DOWN by one')
  say('  line for every byte literal that ENDS ITS LINE above it')
  let held = 0
  const broke = []
  for (const g of drifted) {
    const file = g.k.split(SEP)[2]
    const above = byteLiterals(file).filter((l) => l.line < g.a[0])
    const ends = above.filter((l) => l.endsLine).length
    if (ends === g.d) held++
    else broke.push({ g, file, ends, above: above.length })
  }
  say(`  the rule explained ${held} of the ${drifted.length} moved groups`)
  say(`  it did NOT explain ${broke.length}:`)
  for (const b of broke) {
    say(`    ${b.file}  fn=${b.g.k.split(SEP)[1]}  rule=${b.g.k.split(SEP)[0]}  ${b.g.a.join(',')} -> ${b.g.b.join(',')}  (drift ${b.g.d}; end-of-line literals above ${b.ends}; literals above ${b.above})`)
  }
  for (const [file, gs] of [...perFile.entries()].sort()) {
    const ds = [...new Set(gs.map((g) => g.d))].sort((x, y) => x - y)
    const n = gs.reduce((a, g) => a + g.a.length, 0)
    say(`    ${file}: ${gs.length} group(s), ${n} finding(s), drift {${ds.join(', ')}}`)
  }
}
say('')
say('########## 9. THE CORPUS MOVED TOO ##########')
say('the corpus is not a git checkout, so it cannot be diffed against itself;')
say('the package table of each reading is on disk, and the trace of each')
say('package names the files it read')
{
  const pkgTable = (dir) => {
    if (!fs.existsSync(dir)) return null
    const names = fs.readdirSync(dir)
    const mdName = names.find((n) => n.endsWith('.md'))
    if (!mdName) return null
    const lines = fs.readFileSync(path.join(dir, mdName), 'utf8').split(/\r?\n/)
    const rows = new Map()
    let inTable = false
    for (const l of lines) {
      if (/^###\s+2\.1/.test(l)) { inTable = true; continue }
      if (inTable && /^##\s/.test(l)) break
      if (!inTable) continue
      const m = l.match(/^\|\s*`([^`]+)`\s*\|\s*(\d+)\s*\|\s*(\d+)\s*\|\s*(\d+)\s*\|\s*(\d+)\s*\|\s*(\d+)\s*\|/)
      if (m) rows.set(m[1], Number(m[2]))
    }
    return rows
  }
  const filesRead = (dir) => {
    if (!fs.existsSync(dir)) return null
    const set = new Set()
    for (const name of fs.readdirSync(dir)) {
      if (!name.endsWith('_trace.jsonl')) continue
      const text = fs.readFileSync(path.join(dir, name), 'utf8')
      for (const line of text.split('\n')) {
        const at = line.indexOf('"file":"')
        if (at < 0) continue
        const rest = line.slice(at + 8)
        set.add(rest.slice(0, rest.indexOf('"')))
      }
    }
    return set
  }
  const a = pkgTable(SECTION8)
  const b = pkgTable(RUNS['repaired build'])
  const sumA = artefact(SECTION8)
  const sumB = artefact(RUNS['repaired build'])
  if (sumA && sumB) {
    say(`  files the analyser counted: ${sumA.summary.files} (the section 8 tree) -> ${sumB.summary.files} (the tree now)`)
  }
  if (a && b) {
    const moved = [...b.keys()].filter((k) => a.has(k) && a.get(k) !== b.get(k))
    say(`  packages whose FUNCTION COUNT differs between the section 8 tree and the tree now: ${moved.length}`)
    for (const k of moved.sort()) say(`    ${k}: ${a.get(k)} -> ${b.get(k)}`)
    say(`  packages in the section 8 tree: ${a.size}, in the tree now: ${b.size}`)
  }
  const fa = filesRead(SECTION8)
  const fb = filesRead(RUNS['repaired build'])
  if (fa && fb) {
    const added = [...fb].filter((f) => !fa.has(f)).sort()
    const gone = [...fa].filter((f) => !fb.has(f)).sort()
    say(`  files the section 8 tree read: ${fa.size}, the tree now reads: ${fb.size}`)
    say(`  files that appeared: ${added.length ? added.join(', ') : '(none)'}`)
    say(`  files that went away: ${gone.length ? gone.join(', ') : '(none)'}`)
  }
}

say('')
say('########## 10. THE SIDECAR HASHES ##########')
for (const [name, dir] of Object.entries(RUNS)) {
  const names = fs.readdirSync(dir)
  const fName = names.find((n) => n.endsWith('_findings.jsonl'))
  if (!fName) continue
  const buf = fs.readFileSync(path.join(dir, fName))
  say(`  ${name.padEnd(22)} ${crypto.createHash('sha256').update(buf).digest('hex')}`)
}

const target = path.join(REPO, '_build/qa/openssh_measure_output.txt')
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
