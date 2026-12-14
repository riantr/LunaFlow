// THE BYTE-LITERAL REPAIR CAN FAIL.
//
// The repair this file falsifies is the one in `src/app/lexer.mbt`,
// `src/app/interp.mbt` and `src/app/scope.mbt`: the lexer reads a BYTE
// literal (`b'\x00'`) as one token, a literal never crosses a newline, the
// escapes are the ones MoonBit writes, the evidence of an index finding
// names the SOURCE's index expression and marks the value as the analyser's,
// and every finding says which side of the tree it is about.
//
// The pins for it live in `src/app/lexer_test.mbt` and `src/app/scope_test.mbt`.
// A pin that cannot go red is not a pin, so each mutation below puts the OLD
// behaviour back and REQUIRES the pin that polices it to fail:
//
//   M1  the byte-literal branch is gone -- `b'\x00'` is the identifier `b`
//       and then a character
//       -> "a byte literal is one token", "a byte literal is not an
//           identifier, a character and an integer" and "a byte literal does
//           not eat the bracket that closes the call" must go RED
//   M2  the literal reader is the OLD one -- a literal is ONE character, the
//       escape resolves to the letter, and the newline after the closing
//       quote may be eaten
//       -> the eight pins that read a literal must go RED, and the evidence
//           pin with them: the old reader loses the FINDING, so there is no
//           evidence left for that pin to look at
//   M3  the evidence is the OLD one -- the model's value where the source's
//       index expression belongs, and the model's array length presented as
//       a fact about the code
//       -> "the evidence after a byte literal names the source's index
//           expression and says the value is the model's" must go RED
//   M5  the scope rule stops recognising the vendored tree -- `.ref` is no
//       longer a name that means "somebody else's code"
//       -> "a file under a vendored tree is a dependency's" must go RED
//   M4  the lexer is the FILE AS IT WAS BEFORE THE REPAIR -- taken from git,
//       not retyped
//       -> every pin that M1 or M2 made red must be red here too, and no
//           other pin may be red
//       -> AND the pins on the LATER TWO-MARKER REPAIR (`$|` versus `#|`)
//           must be red as well: that file predates both repairs, so it is
//           the historical truth for both. This is the only mutation here
//           that checks the marker pins, because no minimal mutation in this
//           file touches the marker branch.
//
// M4 IS THE POINT OF THE OTHER THREE. M1 and M2 are minimal mutations, and
// a minimal mutation can be a smaller change than the thing it stands for.
// M4 is the historical truth, so M1 and M2 are only credible if together
// they reproduce it EXACTLY: the same pins red, no others.
//
// THE MUTATIONS ARE MARKED, NOT QUOTED. The first version of this file
// carried the text it replaces, verbatim -- and `moon fmt` reformatted the
// lexer, so the text no longer matched and the mutation silently did
// NOTHING. A mutation that stops matching is worse than one that fails: it
// says "the pin stayed green" about a change that was never applied. So a
// mutation says WHERE it starts and WHERE it ends, and the text between the
// two markers is whatever the file says today.
//
// IT RUNS ON A COPY, NEVER ON A TRACKED FILE. The tree is copied into a
// scratch directory outside the repository, the mutation is applied to the
// COPY, and `moon test` runs there -- so a killed run cannot leave the tree
// mutated, and the step does not refuse to run while the tree carries
// uncommitted work.
//
// THE CONTROL. The unmodified copy must be GREEN: the same command, no
// mutation. Without it, "the pin went red" could be the truth of the tree
// rather than the effect of the mutation.
//
// Usage: node scripts/qa/byte_literal_falsify.mjs
//
// Exit codes: 0 pass, 1 fail, 2 could not decide.
//
// Dependency-free, like the rest of the harness.

import { spawnSync } from 'node:child_process';
import {
  cpSync, existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync,
} from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';

const ROOT = resolve(new URL('../../', import.meta.url).pathname.replace(/^\/([A-Za-z]:)/, '$1'));

// The commit the byte-literal repair was made on top of: M4 takes the lexer
// file from there, so "the lexer as it was before the repair" is a COMMIT and
// not a retyping of it.
const PRE_REPAIR_REV = 'b93dd54';

// The files the copy needs: the sources, the fixtures, the manifest and the
// root package. Copied whole, so the copy is a tree `moon test` can run in.
const COPIED = ['src', 'fixtures', 'moon.mod', 'moon.pkg', 'main.mbt', 'README.md'];

let checks = 0;
let failures = 0;
let undecided = 0;
const check = (name, ok, detail = '') => {
  checks += 1;
  if (!ok) failures += 1;
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${detail ? '  -- ' + detail : ''}`);
};
const note = (s) => console.log('note  ' + s);

// --- the copy -----------------------------------------------------------------

const scratch = mkdtempSync(join(tmpdir(), 'lunaflow-byte-falsify-'));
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

const LEXER = join(TREE, 'src', 'app', 'lexer.mbt');
const INTERP = join(TREE, 'src', 'app', 'interp.mbt');
const SCOPE = join(TREE, 'src', 'app', 'scope.mbt');

// --- the pins -----------------------------------------------------------------

// The pin on the evidence format. M3 breaks it by putting the old evidence
// back, and M2 breaks it TOO, because the old reader loses the finding the
// evidence would have described.
const EVIDENCE_PIN =
  "the evidence after a byte literal names the source's index expression and says the value is the model's";

// The pins this file polices, by NAME. A pin that is not on this list is not
// policed here, and a pin that IS on it has to answer: red under the
// mutation that breaks it, green under every other mutation.
const PINS = [
  'the byte-literal fixtures are the escape and not a NUL byte',
  'a byte literal is one token',
  'a byte literal is not an identifier, a character and an integer',
  'the tokens after a byte literal keep their lines',
  'a byte literal does not eat the bracket that closes the call',
  'the name b is still a name, and b~ is still one name',
  'the escapes are the ones MoonBit writes',
  'a hex escape in a byte literal is the byte it names',
  'a char literal never crosses a newline',
  'a tainted index after a byte literal is reported on the line the index is on',
  EVIDENCE_PIN,
  "a file under a vendored tree is a dependency's",
  "a file of the analysed module is the project's",
  'the rule is the FIRST segment of the path',
  'the scope and the boolean agree',
  'the exact dedup keeps two findings that are only at the same site',
];

// The pins that read a literal. M2 breaks the reader, so it breaks all of
// them; M1 removes only the BYTE branch and leaves the CHAR reader alone.
const LITERAL_PINS = [
  'a byte literal is one token',
  'a byte literal is not an identifier, a character and an integer',
  'the tokens after a byte literal keep their lines',
  'a byte literal does not eat the bracket that closes the call',
  'the escapes are the ones MoonBit writes',
  'a hex escape in a byte literal is the byte it names',
  'a char literal never crosses a newline',
  'a tainted index after a byte literal is reported on the line the index is on',
];

// The pins on the TWO-MARKER repair: `$|` interpolates and `#|` is raw, and
// only the `$|` chunks declare holes. They are on no minimal mutation in this
// file -- the marker branch is not what M1/M2/M3/M5 change -- so the only
// thing that can make them go red is the HISTORICAL LEXER in M4, which predates
// this repair as well. That is checked below, and these three are the ones it
// must redden.
//
// The fourth marker pin, "the markers: a `#|` chunk is raw, so the same text
// declares nothing", is deliberately NOT here: the old lexer already read `#|`
// correctly, so it stays GREEN under M4 -- and a pin that cannot go red under
// the mutation that is supposed to break it is exactly what this file exists to
// expose. It is kept as the control that shows the mutation is about the `$|`
// half and not about multiline literals in general.
const MARKER_PINS = [
  'the markers: a `$|` chunk interpolates, and its hole is declared',
  'the markers: a literal that mixes them declares only the `$|` holes',
  'the markers: a `$|` chunk is unescaped the way a quoted literal is',
];

// The marker pin the historical lexer must leave GREEN -- see above.
const RAW_MARKER_PIN =
  'the markers: a `#|` chunk is raw, so the same text declares nothing';

// --- the test run -------------------------------------------------------------

// The tests that failed, by NAME. `moon test` prints:
//
//   [riantr/LunaFlow] test src/app/lexer_test.mbt:31
//   ("a byte literal is one token") failed
//
// so the name is in `("...")` on a `failed` line.
function failedTests() {
  const r = spawnSync(
    'moon',
    ['test', 'src/app', '--target', 'native'],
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
  // A run that did not COMPILE is not a run in which a pin stayed green: it
  // is a run that says nothing. The compiler's own errors are the tell.
  const built = !/error\[|Error: \[|failed to build|unexpected error/i.test(out);
  return { names, out, status: r.status, built };
}

function pinStates(red) {
  const map = new Map();
  for (const p of PINS) map.set(p, red.includes(p));
  return map;
}

// --- the mutations ------------------------------------------------------------

/// Replace the text BETWEEN two markers, `end` INCLUSIVE of its own text.
///
/// The markers are the parts of the source that are STABLE: the start of a
/// branch and the line that closes it. The text between them is whatever
/// the file says today, so a formatter that re-lays the branch out does not
/// turn the mutation into a no-op.
function replaceBetween(text, start, end, replacement) {
  const at = text.indexOf(start);
  if (at < 0) return null;
  const to = text.indexOf(end, at + start.length);
  if (to < 0) return null;
  return text.slice(0, at) + replacement + text.slice(to + end.length);
}

/// Replace a span of text, `end` EXCLUSIVE of its own text.
function replaceUntil(text, start, end, replacement) {
  const at = text.indexOf(start);
  if (at < 0) return null;
  const to = text.indexOf(end, at + start.length);
  if (to < 0) return null;
  return text.slice(0, at) + replacement + text.slice(to);
}

/// Replace the first match of a PATTERN. Used where the formatter may lay
/// the text out differently from one run to the next -- a list of names is
/// wrapped or not, depending on how long it is.
function replaceFirst(text, pattern, replacement) {
  if (!pattern.test(text)) return null;
  return text.replace(pattern, replacement);
}

// M1: the byte-literal branch is gone. The lexer reads `b'\x00'` as the
// identifier `b` and then a character -- which is what it did before the
// repair.
const M1_START = '      if i - start == 1 &&';
const M1_END = '\n      }\n';

// M2: the literal reader is the OLD one. A literal is ONE character, the
// escape resolves to the letter, and a newline may be eaten -- which is
// what took the line count off every line after the literal.
//
// This is the old reader's SEMANTICS, and M4 below checks that claim
// against the old FILE.
const M2_START = 'fn lex_quoted(';
const M2_END = '\n}\n';

const M2_REPLACEMENT = `fn lex_quoted(
  src : String,
  start : Int32,
  start_col : Int32,
) -> (Int32, Int32, String) {
  let n = src.length()
  let mut i = start + 1
  let mut ch = ' '
  if i < n {
    ch = src.get_char(i).unwrap_or(' ')
    if ch == '\\\\' && i + 1 < n {
      i = i + 1
      let e = src.get_char(i).unwrap_or(' ')
      ch = if e == 'n' { '\\n' } else if e == 't' { '\\t' } else { e }
    }
    i = i + 1
  }
  if i < n && src.get_char(i) == Some('\\'') {
    i = i + 1
  }
  (i, start_col + (i - start), ch.to_string())
}`;

// M3: the evidence is the OLD one. The model's value where the source's
// index expression belongs, and the model's array length presented as a
// fact about the code.
//
// The END marker is the line that follows the evidence block, and it MOVED
// when the tree did: the `if witnessed_in_range {` of the old tree became
// the `match witnessed {` of the current one, because the unwitnessed case
// became a case of its own -- and a marker that names a line the tree no
// longer has makes the mutation a NO-OP that reports "the pin stayed green"
// about a change that was never applied.  The mutation is still the same
// one: the OLD evidence, between the same two markers.
const M3_START = '        let evidence = base.render() +';
const M3_END = '        match witnessed {';

const M3_REPLACEMENT = `        let evidence = base.render() +
          "[" +
          iv.v.repr() +
          "]" +
          (match len {
            Some(n) => " of length " + n.to_string()
            None => ""
          })
`;

// M5: the scope rule stops recognising the vendored tree the QA round
// measured. `.ref` is the directory `riantr/moonbit_openssl` keeps
// `moonbitlang/core` in -- a directory with its own `moon.mod`, and 2,041 of
// the tree's 2,754 findings are in it.
//
// The name is removed with a PATTERN and not with a quoted line: the
// formatter wraps a list of names or does not, and a mutation that quotes
// the wrapped form stops matching the day the list is re-wrapped.
const M5_PATTERN = /\s*"\.ref",/;

const CASES = [
  {
    id: 'M1',
    name: 'the byte-literal branch is gone',
    file: LEXER,
    apply: (t) => replaceBetween(t, M1_START, M1_END, ''),
    mustBreak: [
      'a byte literal is one token',
      'a byte literal is not an identifier, a character and an integer',
      'a byte literal does not eat the bracket that closes the call',
    ],
  },
  {
    id: 'M2',
    name: 'the literal reader is the old one',
    file: LEXER,
    apply: (t) => replaceBetween(t, M2_START, M2_END, M2_REPLACEMENT),
    mustBreak: [...LITERAL_PINS, EVIDENCE_PIN],
  },
  {
    id: 'M3',
    name: 'the evidence is the old one',
    file: INTERP,
    apply: (t) => replaceUntil(t, M3_START, M3_END, M3_REPLACEMENT),
    mustBreak: [EVIDENCE_PIN],
  },
  {
    id: 'M5',
    name: 'the vendored tree is not recognised any more',
    file: SCOPE,
    apply: (t) => replaceFirst(t, M5_PATTERN, ''),
    // Two pins read the rule: the one that names the scopes, and the one
    // that says the boolean and the scope agree. Both go red when the
    // vendored tree is not recognised.
    mustBreak: [
      "a file under a vendored tree is a dependency's",
      'the scope and the boolean agree',
    ],
  },
];

// --- the run ------------------------------------------------------------------

try {
  // --- the copy, and the CONTROL ---------------------------------------------

  copyTree();
  if (!existsSync(LEXER) || !existsSync(INTERP) || !existsSync(SCOPE)) {
    check('the copy holds the files the mutations need', false, `${LEXER} / ${INTERP} / ${SCOPE}`);
    process.exit(2);
  }

  const ctl = failedTests();
  const ctlPins = pinStates(ctl.names);
  const ctlRed = PINS.filter((p) => ctlPins.get(p));
  check(
    'the control: the unmodified copy is green',
    ctlRed.length === 0 && ctl.built && ctl.status === 0,
    ctlRed.length
      ? `red in the control: ${ctlRed.join(' | ')}`
      : ctl.built
        ? `exit=${ctl.status}`
        : 'the copy did not BUILD -- the control says nothing',
  );
  if (!ctl.built || ctl.status !== 0) {
    note('the control run did not pass; the mutations would say nothing either');
    const tail = ctl.out.split(/\r?\n/).slice(-25).join('\n');
    note(tail);
    process.exit(2);
  }

  // --- the cases --------------------------------------------------------------

  const redByCase = new Map();

  for (const c of CASES) {
    const pristine = readFileSync(c.file, 'utf8');
    const mutated = c.apply(pristine);
    if (mutated === null) {
      check(`${c.id} -- ${c.name}`, false, 'the markers this mutation needs are not in the file any more');
      redByCase.set(c.id, null);
      continue;
    }
    if (mutated === pristine) {
      check(`${c.id} -- ${c.name}`, false, 'the mutation changed nothing');
      redByCase.set(c.id, null);
      continue;
    }
    writeFileSync(c.file, mutated, 'utf8');
    let red;
    try {
      red = failedTests();
    } finally {
      writeFileSync(c.file, pristine, 'utf8');
    }
    redByCase.set(c.id, red);
    if (!red.built) {
      check(`${c.id} -- ${c.name}: the mutation compiles`, false, 'the copy did not BUILD');
      note(red.out.split(/\r?\n/).slice(-20).join('\n'));
      continue;
    }
    const states = pinStates(red.names);
    const missing = c.mustBreak.filter((n) => !states.get(n));
    check(
      `${c.id} -- ${c.name}: the pins that police it go red`,
      missing.length === 0,
      missing.length ? `still green: ${missing.join(' | ')}` : `${c.mustBreak.length} pin(s) red`,
    );
    // A mutation is TARGETED: every pin that does not police it has to stay
    // green. A mutation that breaks more than it claims is not a smaller
    // version of the old behaviour -- it is a different change.
    const collateral = PINS.filter((p) => !c.mustBreak.includes(p) && states.get(p));
    check(
      `${c.id} -- ${c.name}: the pins that do not police it stay green`,
      collateral.length === 0,
      collateral.length ? `they went red: ${collateral.join(' | ')}` : '',
    );
    const outside = red.names.filter((n) => !PINS.includes(n));
    if (outside.length) {
      note(`${c.id}: ${outside.length} test(s) outside this file's pins also went red: ${outside.slice(0, 6).join(' | ')}`);
    }
  }

  // --- M4: the lexer as it was BEFORE the repair ------------------------------

  ///|
  /// THE HISTORICAL LEXER, GIVEN THE TWO FIELDS `Tok` GAINED SINCE.
  ///
  /// `Tok` carries `holes` and `hole_bodies` now: the `$|`/`#|` repair moved
  /// the interpolation count from the parser (which split joined text) to
  /// the lexer (which knows which chunk a `\{` sat in), and the next round
  /// gave the token the BODY of each hole so the parser can read it as an
  /// expression site. A MoonBit record literal must name every field, so the
  /// lexer from before either repair does not compile against this tree as it
  /// stands -- and M4 is the step that swaps it in.
  ///
  /// The adaptation is MINIMAL AND NAMED: the historical `Tok` gains the two
  /// fields the struct requires and every record it builds gains `holes: 0,
  /// hole_bodies: []`. Nothing else is touched, and if the historical file
  /// ever names `holes` itself the adaptation is skipped and said so -- so
  /// this cannot silently become a second repair. What M4 measures is that
  /// lexer's BEHAVIOUR, which tokens it produces; the fields are bookkeeping
  /// the old code had no opinion about, and none of M1/M2/M3/M5 touches them.
  const withHoleField = (text) => {
    if (text.includes('holes')) return { text, adapted: false };
    const struct = text.replace(
      /(\n[ \t]*col : Int32\n)(\})/,
      '$1  holes : Int32\n  hole_bodies : Array[(String, Int32)]\n$2',
    );
    if (struct === text) return { text, adapted: false };
    const records = struct.replace(
      /(\bcol(?:: [^,\n}]+)?,)(\s*\})/g,
      '$1 holes: 0, hole_bodies: [],$2',
    );
    return { text: records, adapted: records !== struct };
  };

  // The historical truth, taken from git rather than retyped. If M1 and M2
  // are credible, together they must reproduce it EXACTLY.
  const git = spawnSync('git', ['show', `${PRE_REPAIR_REV}:src/app/lexer.mbt`], {
    cwd: ROOT,
    encoding: 'utf8',
    maxBuffer: 16 * 1024 * 1024,
    shell: true,
  });
  const oldLexer = (git.stdout || '').trim();
  if (git.status !== 0 || !oldLexer.includes('fn lex_at')) {
    undecided += 1;
    note(`UNKNOWN  the lexer as it was before the repair could not be read (git show ${PRE_REPAIR_REV}:src/app/lexer.mbt)`);
    note('the composition of M1 and M2 could not be checked against the historical file');
  } else {
    const pristine = readFileSync(LEXER, 'utf8');
    const patched = withHoleField(oldLexer);
    if (patched.adapted) {
      note('note  the historical lexer was given the field `Tok` gained after it: `holes`, zero');
    } else {
      note('note  the historical lexer needed no adaptation for `holes` -- check that it is the right file');
    }
    // The tokens the historical lexer builds have no hole bodies, so the
    // holes it counts stay DECLARED (never read as expression sites) -- which
    // is the behaviour the marker pins measure.
    writeFileSync(LEXER, patched.text + '\n', 'utf8');
    let red;
    try {
      red = failedTests();
    } finally {
      writeFileSync(LEXER, pristine, 'utf8');
    }
    if (!red.built) {
      undecided += 1;
      note(`UNKNOWN  the pre-repair lexer did not compile against this tree`);
      note(red.out.split(/\r?\n/).slice(-20).join('\n'));
    } else {
      const states = pinStates(red.names);
      const redHere = PINS.filter((p) => states.get(p));
      const m1 = redByCase.get('M1');
      const m2 = redByCase.get('M2');
      const union = new Set();
      if (m1) for (const p of PINS) if (m1.names.includes(p)) union.add(p);
      if (m2) for (const p of PINS) if (m2.names.includes(p)) union.add(p);
      const expected = [...union].sort();
      const got = redHere.slice().sort();
      check(
        'M4 -- the lexer as it was before the repair: the pins that broke then break now',
        expected.every((p) => got.includes(p)),
        expected.filter((p) => !got.includes(p)).length
          ? `green here but red under M1/M2: ${expected.filter((p) => !got.includes(p)).join(' | ')}`
          : `${got.length} pin(s) red`,
      );
      check(
        'M4 -- the lexer as it was before the repair: no other pin is red',
        got.every((p) => expected.includes(p)),
        got.filter((p) => !expected.includes(p)).length
          ? `red here but green under M1/M2: ${got.filter((p) => !expected.includes(p)).join(' | ')}`
          : '',
      );
      // The same historical file is the truth for the LATER repair too, so it
      // is the one mutation that can speak for the marker pins. No minimal
      // mutation above touches the marker branch, which is why this check lives
      // here and not in the loop.
      const markerRed = MARKER_PINS.filter((p) => red.names.includes(p));
      check(
        'M4 -- the same file predates the two-marker repair: its `$|` pins go red',
        markerRed.length === MARKER_PINS.length,
        markerRed.length === MARKER_PINS.length
          ? `${markerRed.length} pin(s) red`
          : `green here but this file predates them: ${MARKER_PINS.filter((p) => !markerRed.includes(p)).join(' | ')}`,
      );
      note(`M4 marker red: ${markerRed.join(' | ') || '(none)'}`);
      // The control for the check above: `#|` was already right, so this pin
      // must stay GREEN. If it went red the mutation would be about multiline
      // literals in general, not about the marker the repair added -- and then
      // "the `$|` pins went red" would not say what it claims to say.
      check(
        'M4 -- and the raw `#|` marker pin stays green, because it was already right',
        !red.names.includes(RAW_MARKER_PIN),
        red.names.includes(RAW_MARKER_PIN) ? 'it went red too' : '',
      );
      note(`M4 red: ${got.join(' | ') || '(none)'}`);
      note(`M1+M2 red: ${expected.join(' | ') || '(none)'}`);
    }
  }
} finally {
  rmSync(scratch, { recursive: true, force: true });
}

console.log(
  `\nRESULT: ${failures === 0 ? (undecided === 0 ? 'PASS' : 'UNKNOWN') : 'FAIL'} (${checks} passed, ${failures} failure(s), ${undecided} undecided)`,
);
process.exit(failures === 0 ? (undecided === 0 ? 0 : 2) : 1);
