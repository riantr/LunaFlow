# Round 17 (WorkBuddy QA) -- pinned before/after corpora

Measured 2026-12-19 on two WorkBuddy projects under `D:/src/WorkBuddy`,
directly (no QA note was written for these two):

- `moonbit_Semgrep`: 12 `.mbt` files, 93 functions, 923 statements,
  1 `moon.mod` manifest, tree digest `1025faa326d88684`.
- `moonbit_Checkmarx`: 19 `.mbt` files, 200 functions, 1,731 statements,
  1 `moon.mod` manifest, tree digest `19599e9b25f6fa0c`.

Command, run once per project with the released **0.1.55** binary as the
before side and the tree preparing **0.1.56** as the after side:

```sh
analyze --dir D:/src/WorkBuddy/moonbit_Semgrep --out <dir> --funnel --metrics
analyze --dir D:/src/WorkBuddy/moonbit_Checkmarx --out <dir> --funnel --metrics
```

- `semgrep_before_{report.md,summary.json,findings.jsonl}` -- the 0.1.55 run
  on `moonbit_Semgrep` (24 rows).
- `semgrep_after_{report.md,summary.json,findings.jsonl,metrics.txt}` -- the
  0.1.56 run on `moonbit_Semgrep` (23 rows).
- `checkmarx_before_{report.md,summary.json,findings.jsonl}` -- the 0.1.55
  run on `moonbit_Checkmarx` (46 rows, test excluded 3).
- `checkmarx_after_{report.md,summary.json,findings.jsonl,metrics.txt}` -- the
  0.1.56 run on `moonbit_Checkmarx` (45 rows).
- `MEASUREMENTS.json` -- the pinned sha256s, the before/after summaries and
  the sidecar tallies (rule, severity, verdict, modality, reason, entry,
  range rows, precondition rows).
- `probes/verify.cjs` -- re-checks the pinned sha256s and re-derives the
  before/after claims from the pinned files (233 checks).

Run from the repository root:

```sh
node docs/qa/round17/probes/verify.cjs
```

These files are a reading corpus, not a gate step: `docs/qa/STATUS_2026-12-13.md`
section 28 and the README's "What changed in 0.1.56" quote the numbers here.

The defect and the repair:

1. **An `is_empty()` guard is a length comparison.** Both projects guard an
   index with `Array::is_empty()`:
   `moonbit-semgrep/taint.mbt:82-85` reads
   `if nodes.is_empty() { return [] }` then `let root = nodes[0]`, and
   `cli.mbt:66-69` reads `if args.is_empty() { return Help }` then
   `match args[0]`. The 0.1.55 binary reported `INDEX-OOB.may-out-of-bounds`
   at both sites, with evidence `index [0,0] vs length [0,2147483647]`: the
   fall-through branch kept the whole length interval because `is_empty()`
   was never read as a length fact.
2. **The repair** is in `refine_into` (`src/app/abs.mbt`): a condition that is
   `EMethod(recv, "is_empty", [])` on a named array receiver narrows the
   array's length through `refine_array_length` -- `length == 0` on the true
   branch, `length != 0` on the false branch, so the branch that falls through
   has length at least 1. The negated form (`!xs.is_empty()`) comes through
   the existing `EUn(UnNot)` arm, the conjunct form through `OpAnd`, and the
   `while !xs.is_empty()` header through `refine_cond`.
3. **The `OpEq` case of `refine_array_length` now intersects** the interval
   instead of overwriting it. The first version of the repair widened a
   literal array's known length `[2, 2]` to `[0, 0]` under a contradictory
   `is_empty()` guard, which invented a definite `INDEX-OOB` (0.95) inside a
   branch that cannot run. Intersecting yields bottom there, and the pair of
   literal-array tests pins both directions.
4. **Regression tests**: `src/app/qa_round17_wbtest.mbt` adds nine tests --
   four safe shapes (early return, `!is_empty()` branch, `&&` short-circuit,
   `while !is_empty()`) and five controls (unguarded index, index inside the
   `is_empty()` branch at confidence 0.95, the `length() == 0` spelling, a
   non-empty literal under `is_empty()`, an empty literal under `is_empty()`).
   `moon test src/app` reads **629 -> 638 passed, 0 failed**.

Measured, before -> after:

- **`moonbit_Semgrep`**: findings **24 -> 23** (project 24 -> 23), error
  **18 -> 17**, warning 6, certain 0, unknown **24 -> 23**, abstract findings
  **18 -> 17**, actionable **24 -> 23**, clusters 8 -> 8 (the removed row was
  one of two members of a size-2 `INDEX-OOB` cluster, so that cluster shrinks
  to a singleton `ast.mbt:317` and the cluster ids are renumbered), families
  `INDEX-OOB` **7 -> 6**, `TAINT-INDEX` 12, `INTEGER-OVERFLOW` 5, events
  30,182 and steps 6,826 identical, tree digest `1025faa326d88684` identical,
  coverage complete false. Sidecar: exactly **one** content row removed
  (`INDEX-OOB.may-out-of-bounds`, `moonbit-semgrep/taint.mbt:85`, fn
  `scan_taint`, entry `standalone_synthesized`, method `L2-EVA`, confidence
  0.6, evidence `index [0,0] vs length [0,2147483647]`) and none added; the
  six `moonbit-semgrep/ast.mbt` `INDEX-OOB` parameter rows (307, 315, 317,
  321, 323, 351) stay.
- **`moonbit_Checkmarx`**: findings **46 -> 45** (project 46 -> 45, test
  excluded 3), error **36 -> 35**, warning 10, certain 2, unknown
  **44 -> 43**, budget 6, analysis state 6, abstract findings **34 -> 33**,
  actionable **40 -> 39**, clusters **8 -> 7** (the removed row was a
  singleton cluster), families `INDEX-OOB` **12 -> 11**, `TAINT-INDEX` 17,
  `BUDGET-EXCEEDED` 6, `INTEGER-OVERFLOW` 11, events 138,754 and steps 19,365
  identical, tree digest `19599e9b25f6fa0c` identical, coverage complete
  false. Sidecar: exactly **one** content row removed
  (`INDEX-OOB.may-out-of-bounds`, `cli.mbt:69`, fn `parse_args`, entry
  `public_entry`, method `L2-EVA`, confidence 0.6, evidence
  `index [0,0] vs length [0,2147483647]`) and none added; the `flow.mbt`
  (7 rows) and `interproc.mbt` (4 rows) `INDEX-OOB` rows stay.

The before/after pair is the regression record: `probes/verify.cjs` pins
both sides (each project loses exactly the one `is_empty()`-guarded row and
nothing else; the remaining rows, events and steps are identical), so a
future change that moves either side without a recorded reason is visible.

What this round does not change (named as a limit in `docs/design.md`
section 11, gap 25):

- Only a plain `is_empty()` method call on a **named array variable** is read
  as a length fact. `self.items.is_empty()`, `f().is_empty()` and
  user-defined emptiness helpers are not narrowed.
- The `is_empty()` condition's own boolean value is still `ATop` in
  `abs_eval`, so branch reachability (`UNREACHABLE`) is not inferred from it;
  the refinement only narrows the array's length in the two branch states.
