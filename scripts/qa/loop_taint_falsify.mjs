// THE LOOP-TAINT REPAIR CAN FAIL.
//
// The repair this file falsifies is the one in `src/app/interp.mbt` and
// `src/app/ffi.mbt`: the dynamic layer's blanket loop rule is gone, a
// container's LENGTH is its SIZE, and the FFI length check compares the
// LENGTHS of the objects rather than their names.
//
// The pins for it live in `src/app/loop_taint_wbtest.mbt` and
// `src/app/ipc_test.mbt`. A pin that cannot go red is not a pin, so each
// mutation below puts the OLD behaviour back and REQUIRES the pin that
// polices it to fail:
//
//   M1  the blanket loop rule returns
//       -> "the loop counter is not tainted by the bound it is compared
//           against" and "a tainted string's length in a loop bound does not
//           taint the counter" must go RED
//   M2  an array's length inherits its contents' taint again
//       -> "an array's length does not carry its contents' taint" must go RED
//   M3  the FFI check stops following the bindings, so it compares NAMES
//       -> "a length of an object the call is given through a copy is not
//           reported" and "a length of an object the call is given through an
//           allocation is not reported" must go RED
//       -> and "a length of an object the call is not given is still
//           reported" must stay GREEN: the repair may not silence the family
//
// IT RUNS ON A COPY, NEVER ON A TRACKED FILE. The tree is copied into a
// scratch directory outside the repository, the mutation is applied to the
// COPY, and `moon test` runs there. That is what lets this be a GATE STEP:
// the version that rewrote the tracked files had to refuse to run while
// they carried uncommitted work -- and the files it polices are uncommitted
// by definition until the release is made, so the step was UNKNOWN (exit 2)
// exactly when it was most needed. A copy has no such problem, and it has
// the further virtue that a killed run cannot leave the tree mutated.
//
// THE CONTROL. The unmodified copy must be GREEN: the same filter, the same
// command, no mutation. Without it, "the pin went red" could be the truth
// of the tree rather than the effect of the mutation -- and a falsifier that
// cannot tell those two apart proves nothing.
//
// Usage: node scripts/qa/loop_taint_falsify.mjs
//
// Exit codes: 0 pass, 1 fail, 2 could not decide.
//
// Dependency-free, like the rest of the harness.

import { spawnSync } from 'node:child_process';
import {
  cpSync, existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync,
} from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';

const ROOT = resolve(new URL('../../', import.meta.url).pathname.replace(/^\/([A-Za-z]:)/, '$1'));

// The files the copy needs: the sources, the fixtures, the manifest and the
// root package. Copied whole, so the copy is a tree `moon test` can run in.
const COPIED = ['src', 'fixtures', 'moon.mod', 'moon.pkg', 'main.mbt', 'README.md'];

let checks = 0;
let failures = 0;
const check = (name, ok, detail = '') => {
  checks += 1;
  if (!ok) failures += 1;
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${detail ? '  — ' + detail : ''}`);
};

// --- the copy -----------------------------------------------------------------

const scratch = mkdtempSync(join(tmpdir(), 'lunaflow-loop-taint-'));
const TREE = join(scratch, 'tree');

function copyTree() {
  rmSync(TREE, { recursive: true, force: true });
  mkdirSync(TREE, { recursive: true });
  for (const item of COPIED) {
    const from = join(ROOT, item);
    if (!existsSync(from)) continue;
    cpSync(from, join(TREE, item), { recursive: true });
  }
  return TREE;
}

const INTERP = join(TREE, 'src', 'app', 'interp.mbt');
const FFI = join(TREE, 'src', 'app', 'ffi.mbt');

// The tests that failed, by NAME. `moon test` prints:
//
//   [riantr/LunaFlow] test src/app/loop_taint_wbtest.mbt:79
//   ("the loop counter is not tainted by the bound it is compared against") failed
//
// so the name is in `("...")` on a `failed` line. The parser splits on
// /\r?\n/ because Windows writes CRLF and `.` does not match `\r`.
function failedTests(filter) {
  const r = spawnSync(
    'moon',
    ['test', 'src/app', '--target', 'native', '-f', filter],
    {
      cwd: TREE,
      encoding: 'utf8',
      maxBuffer: 64 * 1024 * 1024,
      shell: true,
      timeout: 1800000,
    },
  );
  const out = (r.stdout || '') + (r.stderr || '');
  const names = [];
  for (const line of out.split(/\r?\n/)) {
    if (!/failed\s*$/.test(line)) continue;
    const q = /\("([^"]+)"\)/.exec(line);
    if (q) names.push(q[1]);
  }
  // A run that did not COMPILE is not a run in which the pin stayed green: it
  // is a run that says nothing. The caller has to be able to tell them apart,
  // because "the mutation broke the build" is a different failure from "the
  // mutation did not take".
  const built = !/error\[|\bError:\s|failed to build|unexpected error/i.test(out) ||
    /failed\s*$/m.test(out);
  return { names, out, status: r.status, built };
}

// --- the mutations ------------------------------------------------------------

// M1: the blanket rule, back in the tree. The rule taints every NUMBER the
// tainted condition read, which is what made the counter tainted.
const M1_FIND = "        // The loop's TRIP COUNT may depend on untrusted data.";
const M1_REPLACE = `        if cv.tainted {
  for nm in p.reads.copy() {
    match env.get(nm) {
      Some(v) => if v.v.numeric() != None { env[nm] = Val::new(v.v, true) }
      None => ()
    }
  }
}
${M1_FIND}`;

// M2: an array's length inherits its contents' taint again -- the shape the
// size/contents split removed.
const M2_FIND = `      _ =>
        match rv.v.len_of() {
          Some(n) => clean(VInt(n))
          None => clean(VUnknown)
        }`;
const M2_REPLACE = `      _ =>
        match rv.v.len_of() {
          Some(n) => Val::new(VInt(n), rv.tainted)
          None => Val::new(VUnknown, rv.tainted)
        }`;

// M3: the FFI check stops following the bindings, so the length is compared
// with the NAMES the call spells -- the behaviour before the repair.
const M3_FIND = 'ffi_binding_of(f.body, name)';
const M3_REPLACE = 'ffi_binding_of(f.body, "")';

const CASES = [
  {
    id: 'M1',
    name: 'the blanket loop rule returns',
    file: 'interp',
    find: M1_FIND,
    replace: M1_REPLACE,
    all: true,
    filter: '*taint*',
    mustBreak: [
      'the loop counter is not tainted by the bound it is compared against',
      "a tainted string's length in a loop bound does not taint the counter",
    ],
  },
  {
    id: 'M2',
    name: "an array's length inherits its contents' taint again",
    file: 'interp',
    find: M2_FIND,
    replace: M2_REPLACE,
    all: false,
    filter: '*taint*',
    mustBreak: ["an array's length does not carry its contents' taint"],
  },
  {
    id: 'M3',
    name: 'the FFI check compares names instead of lengths',
    file: 'ffi',
    find: M3_FIND,
    replace: M3_REPLACE,
    all: true,
    filter: '*length*',
    mustBreak: [
      'a length of an object the call is given through a copy is not reported',
      'a length of an object the call is given through an allocation is not reported',
    ],
    mustStayGreen: ['a length of an object the call is not given is still reported'],
  },
];

const pathOf = (which) => (which === 'interp' ? INTERP : FFI);

try {
  // --- the copy, and the CONTROL ---------------------------------------------

  copyTree();
  for (const file of [INTERP, FFI]) {
    if (!existsSync(file)) {
      check('the copy holds the files the mutations need', false, `${file} is not there`);
      process.exit(2);
    }
  }

  for (const filter of ['*taint*', '*length*']) {
    const ctl = failedTests(filter);
    check(
      `the control: the unmodified copy is green for ${filter}`,
      ctl.names.length === 0,
      ctl.names.length ? ctl.names.join(' | ') : `exit=${ctl.status}`,
    );
  }

  // --- the cases --------------------------------------------------------------

  for (const c of CASES) {
    const file = pathOf(c.file);
    const pristine = readFileSync(file, 'utf8');
    if (!pristine.includes(c.find)) {
      check(`${c.id} — ${c.name}`, false, 'the text this mutation needs is not in the file any more');
      continue;
    }
    const mutated = c.all ? pristine.split(c.find).join(c.replace) : pristine.replace(c.find, c.replace);
    if (mutated === pristine) {
      check(`${c.id} — ${c.name}`, false, 'the mutation changed nothing');
      continue;
    }
    writeFileSync(file, mutated, 'utf8');
    let red;
    try {
      red = failedTests(c.filter);
    } finally {
      writeFileSync(file, pristine, 'utf8');
    }
    const missing = c.mustBreak.filter((n) => !red.names.includes(n));
    check(
      `${c.id} — ${c.name}: the pin goes red`,
      missing.length === 0,
      missing.length
        ? `still green: ${missing.join(' | ')}` +
          (red.built ? '' : ' (the copy did not BUILD — the mutation does not compile)')
        : `${red.names.length} pin(s) red`,
    );
    for (const n of c.mustStayGreen || []) {
      check(
        `${c.id} — ${c.name}: the pin that must stay green stayed green`,
        !red.names.includes(n),
        red.names.includes(n) ? `it went red: ${n}` : n,
      );
    }
  }
} finally {
  rmSync(scratch, { recursive: true, force: true });
}

console.log(`\nRESULT: ${failures === 0 ? 'PASS' : 'FAIL'} (${checks} passed, ${failures} failure(s))`);
process.exit(failures === 0 ? 0 : 1);
