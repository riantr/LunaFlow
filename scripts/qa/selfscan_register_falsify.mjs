#!/usr/bin/env node
// THE REGISTER CHECK, PROVED ABLE TO FAIL.
//
// A check that cannot fail is not a check.  This falsifier MUTATES COPIES --
// never the tracked register, never the analyser's source -- and asserts that
// the same check `scripts/qa/selfscan_register.mjs` goes RED on each
// mutation.
//
// The mutations are the ways the register could be WRONG while still looking
// fine:
//
//   F1  a claim the analyser makes is dropped from the register -- the
//       register stops being the answer to every claim
//   F2  a count in the register is wrong -- the register answers with a
//       number that was not measured
//   F3  the headline count is stale -- the number the register publishes does
//       not match the rows under it
//   F4  a claim that is NOT made is registered -- the register overstates
//   F5  a family that does not exist is named -- the register answers with a
//       family the analyser has never heard of
//
// It also runs a CONTROL: a change the checker must NOT notice (a rewording
// of the guard text in a row, which says nothing about which claims the
// analyser makes).  Without the control, a checker that failed on every
// possible edit would look like a checker that works.
//
// Usage: node scripts/qa/selfscan_register_falsify.mjs
//
// Dependency-free, like the rest of the harness.

import { spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync, copyFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { requireCli } from './cli_bin.mjs';

const ROOT = resolve(new URL('../../', import.meta.url).pathname.replace(/^\/([A-Za-z]:)/, '$1'));
const REGISTER = join(ROOT, 'src', 'app', 'selfscan_guards_wbtest.mbt');
const CHECK = join(ROOT, 'scripts', 'qa', 'selfscan_register.mjs');
const WORK = join(ROOT, '_build', 'qa', 'selfscan_register_falsify');

let checks = 0;
let failures = 0;
const check = (name, ok, detail = '') => {
  checks += 1;
  if (!ok) failures += 1;
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${detail ? '  — ' + detail : ''}`);
};

// The binary is BUILT HERE, not assumed.
{
  const build = spawnSync('moon', ['build', 'src/cli', '--target', 'native'], {
    cwd: ROOT,
    encoding: 'utf8',
    timeout: 900000,
    maxBuffer: 32 * 1024 * 1024,
    shell: true,
  });
  if (build.status !== 0) {
    console.error('the CLI build failed, so there is nothing to falsify:');
    console.error((build.stderr ?? '') + (build.stdout ?? ''));
    process.exit(2);
  }
}

const exe = requireCli(ROOT);
rmSync(WORK, { recursive: true, force: true });
mkdirSync(WORK, { recursive: true });
const source = join(WORK, 'source');
mkdirSync(source, { recursive: true });
{
  const run = spawnSync(
    exe,
    ['analyze', '--dir', '.', '--out', source, '--funnel', '--counterexamples'],
    { cwd: ROOT, encoding: 'utf8', timeout: 600000, maxBuffer: 64 * 1024 * 1024 },
  );
  if (run.status !== 0) {
    console.error('the analyser run failed, so there is nothing to falsify:');
    console.error((run.stderr ?? '').split(/\r?\n/).slice(0, 5).join('\n'));
    process.exit(2);
  }
}

// The artefacts are copied WHOLE: the findings sidecar, the counterexamples
// sidecar AND the report -- the report carries the list of findings no input
// reproduced, and the rule below reads it.
const FILES = readdirSync(source).filter(
  (f) =>
    f.endsWith('_findings.jsonl') ||
    f.endsWith('_counterexamples.jsonl') ||
    f.endsWith('.md'),
);
if (FILES.length === 0) {
  console.error('the analyser wrote no sidecars to falsify');
  process.exit(2);
}

const REGISTER_TEXT = readFileSync(REGISTER, 'utf8');

/// A row of the register's table that stands on ONE line -- so that dropping
/// it drops the whole claim and leaves no half a row behind.
///
/// FOUND AT RUN TIME, not named: the register is rewritten whenever the
/// analyser changes what it claims, and a falsifier that names a row that is
/// no longer there finds that its mutation changed nothing -- which is
/// reported as UNKNOWN, and an UNKNOWN proves nothing.
function tableRow(text) {
  const lines = text.split('\n');
  let inTable = false;
  for (let i = 0; i < lines.length; i += 1) {
    const line = lines[i].replace(/^\/\/\/\s?/, '');
    if (/^\s*site\s+claims\s+the guard\s*$/.test(line)) {
      inTable = true;
      continue;
    }
    if (!inTable) continue;
    if (line.trim() === '') return null;
    if (!/^(\S+\.mbt)\s+(\S+)\s*(.*)$/.test(line.trim())) continue;
    const next = lines[i + 1] === undefined ? '' : lines[i + 1].replace(/^\/\/\/\s?/, '');
    const nextIsRow = /^(\S+\.mbt)\s+(\S+)\s*(.*)$/.test(next.trim());
    if (next.trim() === '' || nextIsRow) return lines[i].trim();
    // The next line is a CONTINUATION of this row, so the row is not a
    // whole row and dropping it would leave half of one behind.
  }
  return null;
}

/// A fresh copy of the artefacts and of the register, so every mutation
/// starts from the truth.
function copyCase(name, mutate) {
  const dir = join(WORK, name);
  rmSync(dir, { recursive: true, force: true });
  mkdirSync(dir, { recursive: true });
  for (const f of FILES) copyFileSync(join(source, f), join(dir, f));
  const text = mutate(REGISTER_TEXT);
  if (text === REGISTER_TEXT) {
    console.error(`the mutation for ${name} changed nothing`);
    process.exit(2);
  }
  const registerFile = join(dir, 'register.mbt');
  writeFileSync(registerFile, text, 'utf8');
  return { dir, registerFile };
}

/// Run the real check against a copy.  It must go RED there.
function mustGoRed(name, dir, registerFile, expect) {
  const r = spawnSync(
    process.execPath,
    [CHECK, '--artefacts', dir, '--register', registerFile],
    { cwd: ROOT, encoding: 'utf8', timeout: 600000, maxBuffer: 32 * 1024 * 1024 },
  );
  const out = (r.stdout ?? '') + (r.stderr ?? '');
  const red = r.status === 1;
  check(`${name}: the check goes red`, red, `exit=${r.status}`);
  if (red && expect) {
    check(`${name}: it fails for the right reason`, out.includes(expect), expect);
  }
  return out;
}

/// Run the real check against a copy.  It must stay GREEN there.
function mustStayGreen(name, dir, registerFile) {
  const r = spawnSync(
    process.execPath,
    [CHECK, '--artefacts', dir, '--register', registerFile],
    { cwd: ROOT, encoding: 'utf8', timeout: 600000, maxBuffer: 32 * 1024 * 1024 },
  );
  const out = (r.stdout ?? '') + (r.stderr ?? '');
  check(`${name}: the check stays green`, r.status === 0, `exit=${r.status}`);
  return out;
}

// F1 -- a claim the analyser makes is not registered.
//
// The row that is dropped is a WHOLE row -- one line, with no continuation
// under it -- so that dropping it does not leave half a row behind.  The row
// is NAMED AT RUN TIME, not hard-coded: the register is rewritten whenever
// the analyser changes what it claims, and a falsifier that mutates a row
// that is no longer there would report "the mutation changed nothing" and
// exit UNKNOWN -- which is not a proof of anything.
{
  const c = copyCase('f1', (t) => {
    const row = tableRow(t);
    if (!row) return t;
    return t
      .split('\n')
      .filter((l) => l.trim() !== row)
      .join('\n');
  });
  mustGoRed('F1 an unregistered claim', c.dir, c.registerFile, 'is not registered');
}

// F2 -- a count in the register is not the count that was measured.
{
  const c = copyCase('f2', (t) => t.replace('3 x INDEX-OOB', '2 x INDEX-OOB'));
  mustGoRed('F2 a count that was not measured', c.dir, c.registerFile, 'disagree about how many claims');
}

// F3 -- the headline count is stale.
{
  const c = copyCase('f3', (t) => t.replace(/reports \d+ findings/, 'reports 26 findings'));
  mustGoRed('F3 a stale headline', c.dir, c.registerFile, 'headline');
}

// F4 -- the register states a claim the analyser does not make.
//
// The row is ADDED, not changed: the function named is one the analyser
// makes no claim about, so the register overstates.  The row is anchored on
// a row that is FOUND AT RUN TIME, for the same reason as F1.
{
  const c = copyCase('f4', (t) => {
    const row = tableRow(t);
    if (!row) return t;
    return t.replace(
      row,
      row + '\n///   abs.mbt srcs_label                    INDEX-OOB             `len == 0`',
    );
  });
  mustGoRed('F4 a claim that is not made', c.dir, c.registerFile, 'does not make');
}

// F5 -- a family that does not exist.
{
  const c = copyCase('f5', (t) => {
    const row = tableRow(t);
    if (!row) return t;
    return t.replace(
      row,
      row + '\n///   abs.mbt srcs_label                    NOT-A-FAMILY         `len == 0`',
    );
  });
  mustGoRed('F5 a family the analyser does not have', c.dir, c.registerFile, 'is not a family the analyser has');
}

// The CONTROL -- a rewording of the guard text says nothing about which
// claims the analyser makes, so the check must NOT notice it.  The rewording
// is AFTER the guard's backtick, which is where the claims column ends.
{
  const c = copyCase('control', (t) =>
    t.replace('`split` yields at least one part', '`split` yields at least one part, MEASURED'),
  );
  mustStayGreen('the control', c.dir, c.registerFile);
}

console.log(`\nRESULT: ${failures === 0 ? 'PASS' : 'FAIL'} (${checks} passed, ${failures} failure(s))`);
process.exit(failures === 0 ? 0 : 1);
