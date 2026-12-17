// THE FALSIFICATION OF THE ROUND'S REPAIRS.
//
// A test that cannot go red proves nothing.  Each repair is put BACK into a
// COPY of the tree and the whole package is run there: the copy must go red
// on the tests that cover the repair, and the control -- the same copy with
// every repair in place -- must be green.
//
// The COPY is a git worktree, so the tracked tree is never touched, and the
// working tree's own source files are copied over it: the repairs are not
// committed when this runs, and the copy has to be the tree under test.
//
// The CONTROL tests are the other half of every pair: the shape next to the
// repair that it must NOT silence.  They have to stay green in EVERY run,
// including the runs where the repair is put back.
//
// Usage: node scripts/qa/workbuddy_falsify.mjs
//
// Exit codes: 0 every repair was caught and every control held, 1 one of
// them was not.
import { spawnSync } from 'node:child_process'
import fs from 'node:fs'
import path from 'node:path'

const REPO = path.resolve(
  path.dirname(new URL(import.meta.url).pathname).replace(/^\/([A-Za-z]:)/, '$1'),
  '..',
  '..',
)
const SCRATCH = path.join(REPO, '_build/qa/workbuddy_fake')
const APP = 'src/app'

let checks = 0
let failures = 0
const check = (name, ok, detail = '') => {
  checks += 1
  if (!ok) failures += 1
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${detail ? ' -- ' + detail : ''}`)
}

function git(args, cwd = REPO) {
  const r = spawnSync('git', args, { cwd, encoding: 'utf8', timeout: 300000 })
  return { code: r.status ?? 1, out: (r.stdout ?? '') + (r.stderr ?? '') }
}

// --- the copy -----------------------------------------------------------------
git(['worktree', 'prune'])
if (fs.existsSync(SCRATCH)) {
  git(['worktree', 'remove', '--force', SCRATCH])
  fs.rmSync(SCRATCH, { recursive: true, force: true })
}
const added = git(['worktree', 'add', '--detach', SCRATCH, 'HEAD'])
if (added.code !== 0) {
  console.error('cannot falsify: the copy could not be made')
  console.error(added.out)
  process.exit(2)
}

// The repairs are in the WORKING TREE, and they are not committed yet.
const live = fs.readdirSync(path.join(REPO, APP)).filter((f) => f.endsWith('.mbt'))
for (const f of live) {
  fs.copyFileSync(path.join(REPO, APP, f), path.join(SCRATCH, APP, f))
}

function restore() {
  for (const f of live) {
    fs.copyFileSync(path.join(REPO, APP, f), path.join(SCRATCH, APP, f))
  }
}

function runTests() {
  const r = spawnSync('moon', ['test', 'src/app', '--target', 'native'], {
    cwd: SCRATCH,
    encoding: 'utf8',
    timeout: 1800000,
    maxBuffer: 64 * 1024 * 1024,
  })
  const out = (r.stdout ?? '') + (r.stderr ?? '')
  const names = []
  for (const m of out.matchAll(/\(\"(.+?)\"\) failed/g)) names.push(m[1])
  const total = (out.match(/Total tests:.*/) ?? [''])[0].trim()
  return { code: r.status ?? 1, names, total, out }
}

// --- the repairs, each with the test that must go red and the control that
// --- must not.
const REPAIRS = [
  {
    id: 'R1',
    what: 'the pattern test is not an operator again',
    file: 'parser.mbt',
    from: 't.kind == TIdent && t.text == "is"',
    to: 't.kind == TIdent && t.text == "is_NOT"',
    red: [
      'the pattern test is parsed as an operator, not swallowed as a tail',
      'the `is None` guard removes the None dereference it guards',
      'the `is Some` test says the then branch holds a Some',
    ],
  },
  {
    id: 'R2',
    what: 'the facts are joined with a branch that returned',
    file: 'abs.mbt',
    // The FROM TEXT FOLLOWS THE TREE, and the tree moved: the `branch_returns`
    // of the old shape became `branch_diverges` when the `raise` divergence
    // landed, and the aborting branch became a case of its own. A mutation
    // whose text no longer matches does NOTHING and then reports "the repair
    // is not where the script expects it" -- which is the failure this row
    // produced. The MUTATION is still the same one: the facts of the branch
    // that left the function joined back into the state that reaches the code
    // after the `if`.
    from: [
      '      if branch_diverges(a) || branch_aborts(a) {',
      '        eva_assign(eva, after_b)',
      '      } else if branch_diverges(b) || branch_aborts(b) {',
      '        eva_assign(eva, after_a)',
      '      } else {',
      '        eva_assign(eva, eva_join(after_a, after_b))',
      '      }',
    ].join('\n'),
    to: '      eva_assign(eva, eva_join(after_a, after_b))',
    red: ['the `is None` guard removes the None dereference it guards'],
  },
  {
    id: 'R3',
    what: 'the remainder is bounded by the dividend again',
    file: 'abs.mbt',
    // The FROM TEXT FOLLOWS THE TREE, and the tree moved: the OpMod arm
    // gained the `unsigned_op` branch when typed/unsigned intervals landed,
    // so the old shape was no longer there for the mutation to replace. The
    // MUTATION is still the same one: bound the remainder by the LARGER of
    // the two magnitudes (the dividend) instead of the divisor.
    from: [
      '          let mag_a = abs_magnitude(al, ah)',
      '          let mag_b = abs_magnitude(bl, bh)',
      '          if mag_b == 0L {',
      '            // The divisor is zero: the modulo traps, and there is no value.',
      '            AbsCell::new(ATop, t)',
      '          } else {',
      '            let mut m = mag_b - 1L',
      '            if mag_a < m {',
      '              m = mag_a',
      '            }',
      '            if m < 0L {',
      '              m = 0L',
      '            }',
      '            // The sign of the remainder is the sign of the dividend.  For',
      '            // an UNSIGNED operation the dividend cannot be negative, so the',
      '            // remainder is in [0, m]: `x % 256U` is in [0, 255].',
      '            let (lo, hi) = if unsigned_op {',
      '              (0L, m)',
      '            } else if al >= 0 && ah <= 0 {',
      '              (0L, 0L)',
      '            } else if al >= 0 {',
      '              (0L, m)',
      '            } else if ah <= 0 {',
      '              (-m, 0L)',
      '            } else {',
      '              (-m, m)',
      '            }',
      '            let (clo, chi) = eva_clamp32(lo, hi)',
      '            AbsCell::new(AInt(clo, chi), t)',
      '          }',
    ].join('\n'),
    to: [
      '          let ah64 = ah.to_int64().abs()',
      '          let bh64 = bh.to_int64().abs()',
      '          let m = if ah64 > bh64 { ah64 - 1 } else { bh64 - 1 }',
      '          let (lo, hi) = eva_clamp32(0L, if m < 0L { 0L } else { m })',
      '          AbsCell::new(AInt(lo, hi), t)',
    ].join('\n'),
    red: ['the remainder of a positive value is inside the array it indexes'],
  },
  {
    id: 'R4',
    what: 'an ownership annotation names one parameter again',
    file: 'parser.mbt',
    from: 'if (name_tok.text == "borrow" || name_tok.text == "owned") && arg != "" {',
    to: 'if false && (name_tok.text == "borrow" || name_tok.text == "owned") && arg != "" {',
    red: ['an ownership annotation that names several parameters annotates all of them'],
  },
]

const CONTROLS = [
  'the control: without the guard the unwrap is reported',
  'the control: a remainder can leave a sixteen-element array',
  'the control: a pointer parameter the annotation does not name is reported',
]

// --- the control run ----------------------------------------------------------
restore()
const control = runTests()
check('the control: the copy with every repair in place is green', control.code === 0, control.total)
for (const c of CONTROLS) {
  check(`the control holds: ${c}`, !control.names.includes(c), control.total)
}

// --- each repair, put back ----------------------------------------------------
for (const r of REPAIRS) {
  restore()
  const p = path.join(SCRATCH, APP, r.file)
  const text = fs.readFileSync(p, 'utf8')
  if (!text.includes(r.from)) {
    check(`${r.id}: ${r.what}`, false, 'the repair is not where the script expects it')
    continue
  }
  fs.writeFileSync(p, text.replace(r.from, r.to), 'utf8')
  const run = runTests()
  check(`${r.id}: ${r.what} -- the copy goes red`, run.code !== 0, run.total)
  for (const name of r.red) {
    check(`${r.id}: ${name} -- fails without the repair`, run.names.includes(name), run.total)
  }
  for (const c of CONTROLS) {
    check(`${r.id}: the control still holds: ${c}`, !run.names.includes(c), run.total)
  }
}
restore()

git(['worktree', 'remove', '--force', SCRATCH])
fs.rmSync(SCRATCH, { recursive: true, force: true })

console.log(`${checks - failures}/${checks} checked`)
process.exit(failures === 0 ? 0 : 1)
