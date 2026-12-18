# Round 16 (LunaPack QA) -- pinned before/after corpora

Measured 2026-12-18 on the LunaPack QA note (written against 0.1.50 and
0.1.28), with two trees:

- the LunaPack checkout at `D:/src/MiniMax/Projects/LunaPack`, git HEAD
  `04335f4` plus 11 modified files from the QA pass, 74 `.mbt` files, with
  its five `moon.mod` manifests (`runtime/` is a module of its own);
- the flattened staging directory LunaPack's
  `scripts/verify_static_analysis.ps1` copies into: the same 74 `.mbt` files
  with no `moon.mod` and no `moon.pkg`, so module boundaries are unknown.

Command, run once per side with the released **0.1.54** binary as the before
side and the tree preparing **0.1.55** as the after side:

```sh
analyze --dir D:/src/MiniMax/Projects/LunaPack --out <dir> --funnel --metrics --max-functions 5000 --max-cfg-functions 5000
analyze --dir <staging> --out <dir> --funnel --metrics --max-functions 5000 --max-cfg-functions 5000
```

- `luna_before_{findings.jsonl,summary.json,report.md}` -- the 0.1.54 run on
  the checkout (353 rows: project 353, test excluded 54).
- `luna_after_{findings.jsonl,summary.json,report.md,metrics.txt}` -- the
  0.1.55 run on the checkout (347 rows).
- `stage_before_{findings.jsonl,summary.json,report.md}` -- the 0.1.54 run on
  the staging directory (353 rows).
- `stage_after_{findings.jsonl,summary.json,report.md,metrics.txt}` -- the
  0.1.55 run on the staging directory (353 rows).
- `MEASUREMENTS.json` -- the pinned sha256s, the before/after summaries and
  the sidecar tallies (rule, severity, verdict, modality, reason, entry,
  range rows, precondition rows).
- `probes/verify.cjs` -- re-checks the pinned sha256s and re-derives the
  before/after claims from the pinned files (121 checks).

Run from the repository root:

```sh
node docs/qa/round16/probes/verify.cjs
```

These files are a reading corpus, not a gate step: `docs/qa/STATUS_2026-12-13.md`
section 27 and the README's "What changed in 0.1.55" quote the numbers here.

The advice items and where each is answered:

1. **Process-level abort as a function-level failure (LunaPack item 1)**: the
   partial report written on a crash (0.1.50) is unchanged, and neither run
   here crashed or printed a wasm function index. Whether a scan is complete
   is now a first-class value: the report's section 2.2 "Coverage and analysis
   state" states `Coverage complete | **yes** / **no**`, `summary.json`
   carries `coverage_complete`, and the console / `--metrics` print it. A
   per-function trap capture that continues the scan is NOT implemented and is
   named as a limit; the scan-incomplete state is reported, not recovered.
2. **Cap semantics and coverage visibility (item 2)**: `--max-cfg-functions 0`
   means every function since 0.1.50; the console and summary print
   `cfg_functions` and `cfg_universe`, and the report's section 2.2 repeats
   `CFG functions covered | <covered> / <universe>`. The gate control is
   `--fail-on coverage` (or `strict`): when `coverage_complete` is false the
   process exits 1. MEASURED on the checkout: `cfg_functions` 965 / 965, but
   `coverage_complete` is **false** because 56 budget rows and 193 unsupported
   functions leave the four coverage conditions short, so `--fail-on
   coverage` would refuse the gate; the default `--fail-on none` keeps exit 0.
3. **`#borrow(a, b, c)` reads the whole list (item 3)**: the parser reads the
   full borrow list; `src/app/qa_round16_wbtest.mbt` pins a three-name
   `#borrow(in_buf, out_buf, scratch)` (0 unannotated ownership rows) beside a
   two-name control that still reports the third parameter. The 0.1.54
   before/after runs on LunaPack do not carry an
   `FFI-UNANNOTATED-OWNERSHIP` row, so this is a regression pin, not a count
   that moved.
4. **Module boundaries (item 4)**: the walk reads `moon.mod` as the module
   boundary and the FFI signature check compares two declarations only when
   they are in the same module. On the checkout the walk sees **5**
   `moon.mod` manifests; the root launcher and `runtime/` are two modules, so
   the **6** `FFI-SIGNATURE-CONFLICT` rows (three symbols: `CreateProcessW`,
   `WriteFile`, `CloseHandle`) are gone — findings **353 -> 347**, certain
   **10 -> 4**, error **227 -> 221**, clusters **40 -> 34** — and every other
   family count, events (1,997,678) and steps (233,973) are identical. The
   same-symbol FFI pairs that span two modules and are NOT compared are
   counted and published: `ffi_cross_module_pairs` = **7** on the checkout
   (`CreateProcessW`, `WriteFile`, `GetModuleFileNameW`, `GetCurrentProcessId`,
   `WaitForSingleObject`, `CloseHandle` x 2). On the staging directory (no
   manifest) `module_manifests` = **0**, `ffi_cross_module_pairs` = **0**, the
   **6** conflicts stay and the sidecar is byte-identical before/after; the
   report says `(none: a single module, module boundaries unknown)`. NOT
   implemented: `moon.pkg` boundaries and per-module aggregation.
5. **Analysis state is not a defect (item 5)**: the coverage chapter is
   section 2.2 of the report (`### 2.2 Coverage and analysis state`), and
   `summary.json` splits the rows: `findings_analysis_state` = **56**
   (`BUDGET-EXCEEDED` 56 + `UNSUPPORTED` 0), `findings_unsupported` = **0**,
   `findings_actionable` = **291** = 347 - 56. `--fail-on <mode>` is the gate
   policy: `none` (default, exit 0) | `witnessed` | `certain` | `actionable`
   | `coverage` | `strict`; analysis-state rows are never counted in a defect
   mode, and an unknown mode exits **2** with an ERROR line. `summary.json`
   carries `fail_on`, `fail_on_violations` and `exit_code`; the console prints
   `findings_analysis_state`, `findings_actionable`, `coverage_complete`,
   `fail_on` and `fail_on_violations`.
6. **No-witness high severity (item 6)**: NOT changed this round. Severity
   stays fail-closed at the family's policy severity; a `may` row at `error`
   is controlled at the gate with `--fail-on witnessed` or `--fail-on
   certain`, not re-filed. BigInt/UInt32 precision (the 32-bit signed interval
   domain) and loop-guard bounds for loop counters are still not modelled:
   `INDEX-OOB` 52 and `INTEGER-OVERFLOW` 89 rows remain unchanged on the
   checkout. Named as limits.
7. **Anchors and de-duplication (item 7)**: exact-fingerprint de-duplication
   is already in place (0.1.54): the 0.1.55 sidecar on the checkout has **347**
   rows and no exact duplicate row. A row repeated with the same
   rule + function + message + evidence is a different program point on a
   different line (re-derived on this sidecar: 48 such groups, 0 with two rows
   on the same line). A statement id
   and a cross-entry/trial/layer dedup key are NOT added; the `DEAD-CODE`
   anchor shape is unchanged. Named as limits.
8. **TAINT-ALLOC amplification (item 8)**: NOT implemented. The 50
   `TAINT-ALLOC` rows stay (1 witnessed `certain`, 49 `may`); an amplification
   factor (allocation size / input length) or an uncross-checked-size premise
   is named as a limit in `docs/design.md` section 11.
9. **Keep and promote the parts that work (item 9)**: the lossless sidecar,
   the partial report on a crash, `--explain` / `--explain-all`, `--families`
   filtering, the per-package step budget and the `--metrics` block are kept;
   the metrics block now also carries `module_manifests`,
   `ffi_cross_module_pairs`, `findings_analysis_state`, `findings_actionable`,
   `coverage_complete`, `fail_on` and `fail_on_violations`.

The before/after pair is the regression record: `probes/verify.cjs` pins
both sides (the checkout loses exactly the 6 cross-module conflict rows and
nothing else; the staging sidecar is byte-identical), so a future change that
moves either side without a recorded reason is visible.
