// THE MEASUREMENT DRIVER FOR docs/qa/MARKDOWN_REPORT.md.
//
// Every number that report publishes is recomputed here from the ARTEFACTS
// the analyser wrote, with the RULE that produced it printed next to it.
// Nothing in this file is a constant of the report: the report is a
// transcription of this output.
//
// It needs FOUR things, and it says so when one of them is missing:
//
//   1. the corpus checkout    --corpus  <dir>  (default: the markdown tree)
//   2. the BEFORE artefacts   --before  <dir>  (the published 0.1.42 build)
//   3. the AFTER artefacts    --after   <dir>  (this tree's build)
//   4. the VERSION sweep      --versions <dir> (one directory per version)
//
// The BEFORE artefacts are the published 0.1.42, built in a worktree:
//
//   git worktree add _build/qa/markdown_head 9444100
//   (cd _build/qa/markdown_head && moon build src/cli --target native)
//   _build/qa/markdown_head/_build/native/debug/build/src/cli/cli.exe analyze \
//     --dir <corpus> --out _build/qa/markdown_head_run --funnel --quiet
//
// and the AFTER artefacts are the same corpus read by this tree:
//
//   _build/native/debug/build/src/cli/cli.exe analyze \
//     --dir <corpus> --out _build/qa/markdown_fixed_head --funnel --quiet
//
// The VERSION sweep is one scan per published version of this analyzer, run
// by `scripts/qa/markdown_versions.mjs`:
//
//   node _build/qa/md_version_sweep.mjs _build/qa/md_versions \
//     _build/qa/markdown_head <registry cache>
//
// Exit codes: 0 the measurement ran, 1 a corpus or an artefact is missing,
// 2 could not be measured.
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
const CORPUS = argOf('--corpus', 'D:/src/MiniMax/Projects/MoonBit/moonbit_markdown')
const BEFORE = argOf('--before', REPO + '/_build/qa/markdown_head_run')
const AFTER = argOf('--after', REPO + '/_build/qa/markdown_fixed_head')
const WORKTREE = argOf('--worktree', REPO + '/_build/qa/markdown_fixed')
const VERSIONS = argOf('--versions', REPO + '/_build/qa/md_versions')
const PROBE = argOf('--probe', REPO + '/_build/qa/intprobe_out')

let checks = 0
let failures = 0
const check = (name, ok, detail = '') => {
  checks += 1
  if (!ok) failures += 1
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${detail ? ' -- ' + detail : ''}`)
}

// A FIGURE: the number, and the RULE that produced it.  The report quotes
// the number; this is where the number comes from.
const figures = []
function figure(key, value, rule) {
  figures.push({ key, value, rule })
  console.log(`${key}\t${value}\t${rule}`)
}

// ---------------------------------------------------------------------------
// the artefacts
// ---------------------------------------------------------------------------

function artefact(dir) {
  if (!fs.existsSync(dir)) return null
  const names = fs.readdirSync(dir)
  const sName = names.find((n) => n.endsWith('_summary.json'))
  const fName = names.find((n) => n.endsWith('_findings.jsonl'))
  const mName = names.find((n) => n.endsWith('.md') && !n.endsWith('_findings.jsonl'))
  if (!sName) return null
  return {
    dir,
    hasSidecar: Boolean(fName),
    summary: JSON.parse(fs.readFileSync(path.join(dir, sName), 'utf8')),
    rows: fName
      ? fs
          .readFileSync(path.join(dir, fName), 'utf8')
          .split('\n')
          .filter((l) => l.trim())
          .map((l) => JSON.parse(l))
      : [],
    md: mName ? fs.readFileSync(path.join(dir, mName), 'utf8') : '',
  }
}

const before = artefact(BEFORE)
const after = artefact(AFTER)
const probe = artefact(PROBE)

if (!before || !after) {
  console.error('missing artefacts:')
  if (!before) console.error('  BEFORE: ' + BEFORE)
  if (!after) console.error('  AFTER: ' + AFTER)
  process.exit(1)
}

// ---------------------------------------------------------------------------
// the corpus
// ---------------------------------------------------------------------------

function corpusHead() {
  if (!fs.existsSync(CORPUS)) return null
  return fs.existsSync(path.join(CORPUS, '.git')) ? CORPUS : null
}
const corpus = corpusHead()
check('the corpus checkout is there', corpus !== null, CORPUS)
if (!corpus) process.exit(1)

// The files the corpus holds, and the ones the analyzer read.
function corpusFiles() {
  const out = []
  const walk = (dir, rel) => {
    for (const name of fs.readdirSync(dir, { withFileTypes: true })) {
      if (name.name.startsWith('.') || name.name === '_build') continue
      const full = path.join(dir, name.name)
      const r = rel === '' ? name.name : rel + '/' + name.name
      if (name.isDirectory()) walk(full, r)
      else if (name.name.endsWith('.mbt')) out.push(r)
    }
  }
  walk(corpus, '')
  return out.sort()
}
const corpusMbt = corpusFiles()

console.log('\n== the corpus ==')
figure('corpus.mbt_files', corpusMbt.length, 'the .mbt files the corpus checkout holds')
figure('corpus.module', after.summary.module, 'summary.json: module')
figure('corpus.version', after.summary.version, 'summary.json: version')
console.log(`corpus.head\t${after.summary.module}@${after.summary.version}`)

// ---------------------------------------------------------------------------
// the summary counters, one by one
// ---------------------------------------------------------------------------

console.log('\n== the summary counters (after) ==')
const s = after.summary
for (const key of [
  'files',
  'functions',
  'statements',
  'unsupported_statements',
  'trace_events',
  'steps',
  'dead_code',
  'unreachable',
  'infinite_loop',
  'taint_sinks',
  'range_vars',
  'level',
  'abstract_findings',
  'vcs_proved',
  'vcs_failed',
  'vcs_unknown',
  'slices',
  'findings',
  'findings_project',
  'findings_dependency',
]) {
  figure('summary.' + key, s[key], 'summary.json: ' + key)
}

// THE PARSE RATE, and the two numbers it is made of.
const parsed = s.statements
const unsupported = s.unsupported_statements
const rate = parsed + unsupported === 0 ? 0 : parsed / (parsed + unsupported)
figure('parse.stmts', parsed, 'summary.json: statements')
figure('parse.unsupported', unsupported, 'summary.json: unsupported_statements')
figure('parse.rate_pct', (rate * 100).toFixed(1), 'statements / (statements + unsupported_statements)')
figure('parse.files_read', s.files, 'summary.json: files')
figure('parse.files_in_corpus', corpusMbt.length, 'the .mbt files the corpus checkout holds')

// THE STEP BUDGET.  The budget is in the source, not in the artefact, so it
// is read from the tree: `DEFAULT_MAX_TOTAL_STEPS`.
const interpSrc = fs.readFileSync(path.join(REPO, 'src/app/interp.mbt'), 'utf8')
const budgetMatch = /DEFAULT_MAX_TOTAL_STEPS\s*:\s*Int32\s*=\s*(\d+)/.exec(interpSrc)
const budget = budgetMatch ? Number(budgetMatch[1]) : null
check('the step budget is read from the source', budget !== null, budget === null ? 'not found' : String(budget))
figure('budget.max_total_steps', budget, 'src/app/interp.mbt: DEFAULT_MAX_TOTAL_STEPS')
figure('budget.headroom_x', budget ? (budget / s.steps).toFixed(2) : 'UNKNOWN', 'max_total_steps / steps')

// THE FUNCTION-LEVEL BUDGET, the other budget: it is a different one, and
// the report says so.
const cmdSrc = fs.readFileSync(path.join(REPO, 'src/command/command.mbt'), 'utf8')
const fnBudgetMatch = /max_steps\s*:\s*(\d+)/.exec(cmdSrc)
const fnBudget = fnBudgetMatch ? Number(fnBudgetMatch[1]) : null
check('the function step budget is read from the source', fnBudget !== null, fnBudget === null ? 'not found' : String(fnBudget))
figure('budget.function_max_steps', fnBudget, 'src/command/command.mbt: max_steps')

// THE FUNCTIONS ENTERED.  It is in the REPORT, not in the summary, because
// the summary counts the module's functions and this counts the ones a run
// entered.
const entryRow = /\| Entry selection \|[^|]*\|/.exec(after.md)
const enteredMatch = entryRow ? /(\d+) functions were entered/.exec(entryRow[0]) : null
figure(
  'entry.functions_entered',
  enteredMatch ? Number(enteredMatch[1]) : 'UNKNOWN',
  'the report: the Entry selection row',
)

// THE WORKING TREE OF THE CORPUS, which is not the commit.  The corpus
// checkout holds uncommitted modifications, and reading them gives a
// different corpus -- a different number of functions, of statements and of
// steps.  The report says so, so the driver measures it.
const worktree = artefact(WORKTREE)
if (worktree) {
  console.log('\n== the corpus working tree, not the commit ==')
  figure('worktree.functions', worktree.summary.functions, 'summary.json: functions')
  figure('worktree.statements', worktree.summary.statements, 'summary.json: statements')
  figure('worktree.steps', worktree.summary.steps, 'summary.json: steps')
  figure('worktree.findings', worktree.summary.findings, 'summary.json: findings')
  figure('commit.functions', s.functions, 'summary.json: functions, over the commit')
  figure('commit.statements', s.statements, 'summary.json: statements, over the commit')
  figure('commit.steps', s.steps, 'summary.json: steps, over the commit')
}

// ---------------------------------------------------------------------------
// the family table
// ---------------------------------------------------------------------------

console.log('\n== the family table (after) ==')
const families = new Map()
for (const r of after.rows) {
  families.set(r.rule, (families.get(r.rule) || 0) + 1)
}
const familyRows = [...families.entries()].sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0]))
let familySum = 0
for (const [rule, n] of familyRows) {
  familySum += n
  figure('family.' + rule, n, 'the sidecar, counted by rule')
}
figure('family.total', familySum, 'the sum of the family table')
check('the family table sums to the finding count', familySum === s.findings, `${familySum} vs ${s.findings}`)

// THE TAINT FAMILY, the one the feedback counted as one.
const taintIndex = families.get('TAINT-INDEX') || 0
const taintRange = families.get('TAINT-INDEX-RANGE') || 0
figure('taint.index', taintIndex, 'the sidecar, counted by rule')
figure('taint.index_range', taintRange, 'the sidecar, counted by rule')
figure('taint.total', taintIndex + taintRange, 'TAINT-INDEX + TAINT-INDEX-RANGE')

// ---------------------------------------------------------------------------
// before and after: what the fixes removed
// ---------------------------------------------------------------------------

console.log('\n== before and after ==')
const beforeFamilies = new Map()
for (const r of before.rows) {
  beforeFamilies.set(r.rule, (beforeFamilies.get(r.rule) || 0) + 1)
}
figure('before.findings', before.rows.length, 'the sidecar of the published 0.1.42 build')
figure('after.findings', after.rows.length, 'the sidecar of this tree\'s build')
figure('before.steps', before.summary.steps, 'summary.json: steps')
figure('after.steps', after.summary.steps, 'summary.json: steps')
figure('before.abstract_findings', before.summary.abstract_findings, 'summary.json: abstract_findings')
figure('after.abstract_findings', after.summary.abstract_findings, 'summary.json: abstract_findings')

const removed = []
for (const [rule, n] of beforeFamilies) {
  const diff = n - (families.get(rule) || 0)
  if (diff !== 0) removed.push({ rule, diff })
}
for (const r of removed) {
  figure('removed.' + r.rule, r.diff, 'the published build minus this tree, counted by rule')
}
figure('removed.total', before.rows.length - after.rows.length, 'the sidecar, before minus after')

// WHICH files the removed claims were about: the FFI claims are the ones a
// package's `moon.pkg` scopes to another target.
const removedFfi = before.rows.filter(
  (r) => r.rule === 'FFI-TARGET-MISMATCH' && !after.rows.some((a) => a.rule === r.rule && a.file === r.file),
)
const ffiFiles = [...new Set(removedFfi.map((r) => r.file))].sort()
figure('removed.ffi_files', ffiFiles.length, 'the distinct files the removed FFI claims were about')
for (const f of ffiFiles) {
  const n = removedFfi.filter((r) => r.file === f).length
  figure('removed.ffi_in.' + f, n, 'the removed FFI claims in this file')
}

// ---------------------------------------------------------------------------
// the INTEGER-OVERFLOW family: the shape of every claim
// ---------------------------------------------------------------------------

console.log('\n== INTEGER-OVERFLOW: the shape of every claim ==')
const RANGE_RE = /result \[(-?\d+),(-?\d+)\] vs type \[(-?\d+),(-?\d+)\]/
// The WIDTH of the intervals, and the bands the claims fall into.
//
// The width of a result is the width of the two operands added together
// (and the width of the two subtracted), so the width says how wide the
// OPERAND was.  A claim about an operand the analyzer had bounded would
// have a width far below the type's width.  The bands are the type's
// width, the type's NON-NEGATIVE half, and twice the type's width, each to
// within 16 -- the observed deviations from them are at most 9.
const TYPE_WIDTH = 4294967295
const HALF_WIDTH = 2147483647
const TWICE_WIDTH = 8589934590
const BAND = 16
function intWidthClass(evidence) {
  const m = RANGE_RE.exec(evidence || '')
  if (!m) return null
  const w = Number(m[2]) - Number(m[1])
  if (Math.abs(w - TWICE_WIDTH) <= BAND) return 'the_difference_of_two_type_ranges'
  if (Math.abs(w - TYPE_WIDTH) <= BAND) return 'the_operand_range_is_the_type_range'
  if (Math.abs(w - HALF_WIDTH) <= BAND) return 'the_operand_range_is_the_types_non_negative_half'
  return 'another_shape'
}
const intRows = after.rows.filter((r) => r.rule === 'INTEGER-OVERFLOW')
const intShapes = new Map()
const distinctInt = new Set()
let intUnknown = 0
for (const r of intRows) {
  distinctInt.add(r.evidence)
  const s = intWidthClass(r.evidence)
  if (!s) {
    intUnknown += 1
    continue
  }
  intShapes.set(s, (intShapes.get(s) || 0) + 1)
}
figure('int.total', intRows.length, 'the sidecar, counted by rule')
figure('int.distinct_evidence', distinctInt.size, 'the distinct evidence strings in the family')
for (const [shape, n] of [...intShapes.entries()].sort((a, b) => b[1] - a[1])) {
  figure('int.shape.' + shape, n, 'the width of the result interval of every claim')
}
figure('int.unreadable', intUnknown, 'the claims whose evidence the shape reader could not read')

// THE PROBE: the same family, on a corpus that says what the operand is.
if (probe) {
  console.log('\n== the INTEGER-OVERFLOW probe ==')
  const pRows = probe.rows.filter((r) => r.rule === 'INTEGER-OVERFLOW')
  figure('probe.claims', pRows.length, 'the sidecar of the probe')
  const byFn = new Map()
  for (const r of pRows) byFn.set(r.fn, (byFn.get(r.fn) || 0) + 1)
  for (const [fn, n] of byFn) figure('probe.fn.' + fn, n, 'the claims in this function of the probe')
  const probeSrc = path.join(REPO, '_build/qa/intprobe/src/probe.mbt')
  const probeFns = fs.existsSync(probeSrc)
    ? [...fs.readFileSync(probeSrc, 'utf8').matchAll(/^fn\s+(\w+)/gm)].map((m) => m[1])
    : []
  for (const fn of probeFns) {
    figure('probe.function.' + fn, byFn.get(fn) || 0, 'the claims in this function of the probe')
  }
} else {
  console.error('the probe artefacts are missing: ' + PROBE)
  process.exit(1)
}

// ---------------------------------------------------------------------------
// the INDEX-OOB family: how much the claim knows
// ---------------------------------------------------------------------------

console.log('\n== INDEX-OOB: how much the claim knows ==')
const INT32_LO = -2147483648
const INT32_HI = 2147483647
const oobRows = after.rows.filter((r) => r.rule === 'INDEX-OOB')
const OOB_RE = /index \[(-?\d+),(-?\d+)\] vs length \[(-?\d+),(-?\d+)\]/
let oobFull = 0
let oobNarrow = 0
let oobUnreadable = 0
for (const r of oobRows) {
  const m = OOB_RE.exec(r.evidence || '')
  if (!m) {
    oobUnreadable += 1
    continue
  }
  const lo = Number(m[1])
  const hi = Number(m[2])
  if (lo === INT32_LO && hi === INT32_HI) oobFull += 1
  else oobNarrow += 1
}
figure('oob.total', oobRows.length, 'the sidecar, counted by rule')
figure('oob.index_is_the_whole_type', oobFull, 'the index range is the whole Int32 range')
figure('oob.index_is_narrower', oobNarrow, 'the index range is narrower than the type')
figure('oob.unreadable', oobUnreadable, 'the claims whose evidence the shape reader could not read')

// ---------------------------------------------------------------------------
// the taint families: what the evidence says
// ---------------------------------------------------------------------------

console.log('\n== the taint families ==')
for (const rule of ['TAINT-INDEX', 'TAINT-INDEX-RANGE']) {
  const rows = after.rows.filter((r) => r.rule === rule)
  let modelled0 = 0
  let modelledN = 0
  const methods = new Map()
  for (const r of rows) {
    methods.set(r.method, (methods.get(r.method) || 0) + 1)
    const m = /array length (\d+) as modelled/.exec(r.evidence || '')
    if (m) {
      if (Number(m[1]) === 0) modelled0 += 1
      else modelledN += 1
    }
  }
  figure('taint.' + rule + '.total', rows.length, 'the sidecar, counted by rule')
  figure('taint.' + rule + '.array_length_0', modelled0, 'the evidence says the modelled array had length 0')
  figure('taint.' + rule + '.array_length_n', modelledN, 'the evidence says the modelled array had a length')
  for (const [m, n] of [...methods.entries()].sort((a, b) => b[1] - a[1])) {
    figure('taint.' + rule + '.method.' + m, n, 'the sidecar, counted by method')
  }
}

// ---------------------------------------------------------------------------
// the version sweep: where 176 and 124 come from
// ---------------------------------------------------------------------------

console.log('\n== the version sweep ==')
if (fs.existsSync(VERSIONS)) {
  const dirs = fs
    .readdirSync(VERSIONS)
    .filter((d) => d.startsWith('v'))
    .sort((a, b) => {
      const va = versionOf(a)
      const vb = versionOf(b)
      return va[0] - vb[0] || va[1] - vb[1] || va[2] - vb[2]
    })
  const rows = []
  for (const d of dirs) {
    const a = artefact(path.join(VERSIONS, d))
    if (!a) {
      rows.push({ version: d, total: null, taint: null, steps: null })
      continue
    }
    const fam = new Map()
    const taintMethods = new Map()
    for (const r of a.rows) {
      fam.set(r.rule, (fam.get(r.rule) || 0) + 1)
      if (r.rule.startsWith('TAINT')) {
        const k = r.rule + '.' + r.method
        taintMethods.set(k, (taintMethods.get(k) || 0) + 1)
      }
    }
    rows.push({
      version: d,
      sidecar: a.hasSidecar,
      total: a.rows.length,
      taint: (fam.get('TAINT-INDEX') || 0) + (fam.get('TAINT-INDEX-RANGE') || 0),
      steps: a.summary.steps,
      int: fam.get('INTEGER-OVERFLOW') || 0,
      cast: fam.get('INVALID-CAST') || 0,
      taintMethods,
    })
  }
  for (const r of rows) {
    if (r.total === null || !r.sidecar) {
      // No sidecar means the scan did not produce a finding set for this
      // version.  The summary that IS there carries the numbers of a scan
      // that did not finish, so nothing is published for it.
      figure('version.' + r.version + '.status', 'NO FINDINGS ARTEFACT', 'the sweep directory has no sidecar')
      continue
    }
    figure('version.' + r.version + '.total', r.total, 'the sidecar of this version, counted')
    figure('version.' + r.version + '.taint', r.taint, 'TAINT-INDEX + TAINT-INDEX-RANGE in this version')
    if (r.steps !== null && r.steps !== undefined) {
      figure('version.' + r.version + '.steps', r.steps, 'summary.json: steps of this version')
    }
    figure('version.' + r.version + '.integer_overflow', r.int, 'INTEGER-OVERFLOW in this version')
    figure('version.' + r.version + '.invalid_cast', r.cast, 'INVALID-CAST in this version')
    for (const [k, n] of [...r.taintMethods.entries()].sort()) {
      figure('version.' + r.version + '.' + k, n, 'the taint claims of this version, by rule and method')
    }
  }
  // THE RUN THAT PRODUCES 176 AND 124: the versions that agree on both.
  const both = rows.filter((r) => r.total === 176 && r.taint === 124).map((r) => r.version)
  figure('version.176_and_124', both.length, 'the versions whose total is 176 and whose taint is 124')
  for (const v of both) figure('version.176_and_124.' + v, 1, 'this version has total 176 and taint 124')
  const latest = rows[rows.length - 1]
  if (latest) {
    figure('version.latest', latest.version, 'the newest version in the sweep')
    figure('version.latest.total', latest.total, 'the sidecar of the newest version')
    figure('version.latest.taint', latest.taint, 'the taint of the newest version')
  }
} else {
  console.error('the version sweep is missing: ' + VERSIONS)
  process.exit(1)
}

function versionOf(v) {
  const m = /^v(\d+)\.(\d+)\.(\d+)$/.exec(v)
  return m ? [Number(m[1]), Number(m[2]), Number(m[3])] : [0, 0, 0]
}

// ---------------------------------------------------------------------------
// the report's own text: the claims that are about the tool, not the corpus
// ---------------------------------------------------------------------------

console.log('\n== the tool, read from its own source ==')
const absSrc = fs.readFileSync(path.join(REPO, 'src/app/abs.mbt'), 'utf8')
const absGuard = /if may_true\s*&&\s*!may_false\s*&&\s*!has_break_or_return\(body\)\s*&&\s*!has_gap\(body\)/.test(
  absSrc.replace(/\n\s*/g, ' '),
)
figure('tool.abs_gap_guard', absGuard ? 'present' : 'ABSENT', 'src/app/abs.mbt: the L2 infinite-loop guard')
check('the abstract layer applies the gap guard', absGuard)

const ffiSrc = fs.readFileSync(path.join(REPO, 'src/app/ffi.mbt'), 'utf8')
figure(
  'tool.ffi_abi_branches',
  (ffiSrc.match(/d\.abi == "/g) || []).length,
  'src/app/ffi.mbt: the ABI branches of the target rule',
)
const scopeSrc = fs.readFileSync(path.join(REPO, 'src/app/scan.mbt'), 'utf8')
figure(
  'tool.scan_reads_moon_pkg',
  scopeSrc.includes('parse_pkg_targets') ? 'yes' : 'NO',
  'src/app/scan.mbt: the package scope is read',
)
check('the scanner reads the package scope', scopeSrc.includes('parse_pkg_targets'))

// ---------------------------------------------------------------------------
// the summary
// ---------------------------------------------------------------------------

console.log('\n== the summary ==')
console.log(`checks: ${checks}, failures: ${failures}`)
fs.writeFileSync(
  path.join(REPO, '_build/qa/markdown_figures.json'),
  JSON.stringify({ figures, checks, failures }, null, 2) + '\n',
)
process.exit(failures === 0 ? 0 : 1)
