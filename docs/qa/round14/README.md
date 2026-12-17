# Round 14 (moonbit_doWhy QA) -- pinned before/after corpus

Measured 2026-12-18 on `riantr/moonbit_dowhy@0.0.125` with
`analyze --dir D:/src/MiniMax/Projects/MoonBit/moonbit_doWhy --funnel --metrics`
while the working tree was preparing **0.1.53**; the before side was the
released **0.1.52** binary (commit `197a3cd`).

- `dowhy_before_findings.jsonl` -- the 0.1.52 findings sidecar (1,293 rows,
  sha256 `d6e4c734ffa6e1a71692483529fce65c0a3b5dd8d37e77cf89160d2e0e9c1f50`).
- `dowhy_after_findings.jsonl` -- the 0.1.53 findings sidecar (1,293 rows,
  sha256 `5855048a4ced54c60a7358b81c73e5c0d456e7695d357f601e59d84e9e5b71bd`).
- `dowhy_before_summary.json` / `dowhy_after_summary.json` -- the measured
  summaries.
- `dowhy_before_report.md` / `dowhy_after_report.md` -- the rendered reports
  (the section 0 cluster tables are the readable form of the cluster key).
- `MEASUREMENTS.json` -- the measured summaries, family counts, cluster rows,
  parameter-array cluster evidence, numeric diff and pinned sha256s.
- `probes/verify.cjs` -- re-checks the pinned sha256s and re-derives the
  before/after claims from the pinned files (59 checks).

Run from the repository root:

```sh
node docs/qa/round14/probes/verify.cjs
```

These files are a reading corpus, not a gate step: `docs/qa/STATUS_2026-12-13.md`
section 25 and the README's "What changed in 0.1.53" quote the numbers here.

The advice items and where each is answered:

1. **Analyzer identity (advice 3.1)**: `summary.json` carries `analyzer`
   (`"LunaFlow"`), `analyzer_version` (`"0.1.53"`) and `command` (the argv
   line); the report section 1 table carries `Analyzer` and `Analyzer command`
   rows. `analyzer_sha256` is NOT recorded: a binary cannot hash itself
   portably across native, wasm and js targets; the file name already carries
   the tool tag and the summary carries the compiled version and the argv.
2. **Observed-in-range / parameter-array wording (advice 3.2, 3.4)**: the
   0.1.51 S2 rule still retires observed-in-range findings; round 14 fixes
   `cluster_evidence()` so the report no longer prints "assumed in bounds":
   before the report said it twice (2 cluster rows: 31 + 10 findings), after
   zero -- the 41 findings stay, split into 3 rows: 30 `observed index
   negative`, 10 plain parameter array, 1 `observed index past the modelled
   length`. The sidecar carries `cluster_evidence` on every row.
3. **UNSUPPORTED split (advice 3.3)**: a tainted value reaching abort/panic is
   now the `TAINT-ABORT` family (111 rows, 89 functions, 41 files, all
   `TAINT-ABORT.may-parameter`, `error`); `UNSUPPORTED` stays in the roster as
   the reserved generic family. This is a COUNT-ACCOUNTING change, not a
   coverage change: `findings` stays 1,293; `findings_error` 995 -> 1,106 and
   `findings_warning` 296 -> 185 are the 111 rows moving severity because a
   may-reach-abort claim fails closed.
4. **Modelling suggestions (advice 3.4)**: the parameter-array evidence fix is
   done; the Int32 product overflow and the observed-in-range rule were
   already done in 0.1.52. The deeper modelling items are documented, not
   implemented in 0.1.53: loop-push length tracking, Option equality-guard
   (`NONE-DEREF`), `k >= 1` constructor domain, match-arm mutable assignment
   and optional-array length differences. They are limits of the abstract
   interpreter's model, not report wording.
5. **BUDGET-EXCEEDED (advice 3.5)**: `summary.json` carries `max_steps`
   (2000) and `findings_actionable` (1,109 = 1,293 - 184); the report section
   0 opens with "**Coverage limit, not defects:** 184 of the 1293 findings
   are `BUDGET-EXCEEDED` coverage reports (the per-function step budget
   `max_steps=2000` ran out in 181 function(s)); `findings_actionable` =
   1109."
6. **families scope split (advice 3.6)**: every entry of `families` carries
   `project`, `test` and `dependency` beside `total` / `certain` / `unknown`
   (all project on this run: 1,293 / 0 / 0).
7. **clusters in the sidecar (advice 3.7)**: every sidecar row carries
   `cluster_message`, `cluster_evidence`, `cluster_id` (`C1`..`C172`) and
   `cluster_size` (the cluster's total, which equals the rows sharing the
   key); `summary.json` carries `clusters` 172 and `clusters_project` 172,
   `clusters_test` 0, `clusters_dependency` 0; the report section 0 table has
   a `Cluster` column. The table has 172 rows after (171 before: UNSUPPORTED
   3 -> TAINT-ABORT 3 and TAINT-INDEX 153 -> 154 from the 31-finding row
   splitting into 30 + 1).
8. **Retained improvements**: the section 0 cluster table stays at the top,
   the reason codes stay stable, `witnessed` / `assumption` / `model_state`
   stay in the sidecar, test scope stays excluded by default and parsing
   coverage stays published. The ecosystem baseline was rewritten for the new
   family and severity: `moonbitlang/x@0.5.9` 307 findings (error 266 -> 267,
   warning 33 -> 32, TAINT-ABORT 1), `moonbitlang/async@0.22.11` 165 (error
   107 -> 110, warning 57 -> 54, TAINT-ABORT 3), `moonbitlang/lexer@0.4.5` 3
   (unchanged); the finding totals did not move.
