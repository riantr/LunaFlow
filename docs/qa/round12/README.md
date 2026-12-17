# Round 12 (causalnex QA, second pass) -- pinned before/after corpus

Measured 2026-12-18 on `riantr/moonbit_causalnex@0.1.1` with
`analyze --dir D:/src/MiniMax/Projects/MoonBit/moonbit_causalnex --level 2 --funnel --counterexamples --per-package`
while the working tree was preparing **0.1.51**; the before side was the
released **0.1.50** binary (commit `5452dbc`).

- `causalnex_before_findings.jsonl` -- the 0.1.50 findings sidecar (422 rows,
  sha256 `bd3f01994d92e80f84c9b84b0059658be609a784202d683da854238fe8b2840c`).
- `causalnex_after_findings.jsonl` -- the 0.1.51 findings sidecar (365 rows,
  sha256 `2cede568731b06856893ad127f4bfe370e70de45e08cf88bfca9b79db9f51cec`).
- `causalnex_before_summary.json` / `causalnex_after_summary.json` -- the
  measured summaries (`summary_before` / `summary_after` in `MEASUREMENTS.json`).
- `causalnex_before_counterexamples.jsonl` (8 rows: the 8 minimised findings of
  the 0.1.50 run) / `causalnex_after_counterexamples.jsonl` (72 rows: the
  minimal input, its arguments, the candidates and the tried count for each
  minimised finding).
- `causalnex_before_report.md` / `causalnex_after_report.md` -- the rendered
  reports (section 5.12 and its reconciliation table are the readable form of
  the counterexample partition).
- `MEASUREMENTS.json` -- the measured summaries, project-scope family counts,
  entry tags, reason codes, counterexample partition and the triggering-argument
  examples, with the sha256 of every pinned file.
- `probes/verify.cjs` -- re-checks the pinned sha256s and re-derives the
  before/after claims from the pinned files (44 checks).

Run from the repository root:

```sh
node docs/qa/round12/probes/verify.cjs
```

These files are a reading corpus, not a gate step: `docs/qa/STATUS_2026-12-13.md`
section 23 and the README's "What changed in 0.1.51" quote the numbers here.

The seven suggestions and where each is answered:

1. S1 entry source (`standalone_synthesized` / `public_entry` / `test_entry`):
   `Finding::entry_source_tag`; after run `public_entry` 185,
   `standalone_synthesized` 180.
2. S2 observed-in-range is not a finding: `TAINT-INDEX-RANGE` project 20 -> 0
   (6 observed-in-range retired).
3. S3 synthesized out-of-range index is a `TAINT-INDEX` out-of-bounds claim:
   `TAINT-INDEX` project 119 -> 133 (+14).
4. S4 L2 may-claims are undecided: after certain 0 / unknown 365; project
   certain 164 -> 0; reason codes `may-*` / `proven-*`.
5. S5 test scope excluded by default: findings 365 (project 365, test 0),
   `findings_test_excluded` 48; `--include-tests` gives 413.
6. S6 counterexample coverage: requested 172 -> 73, reproduced 8 -> 72,
   unreproduced 3 -> 0, not_minimised 161 -> 1, budget 74 counted apart,
   tried 92 -> 166; `convert_realisations` keeps `p = -1`.
7. S7 CFG full by default: `cfg_functions` 600 -> 1,427 of 1,427;
   `unsupported_functions` 608 still printed; `contracts_found` 0 /
   `vcs_status` `skipped_no_contracts` kept.
