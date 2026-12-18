# Round 15 (tesseract + moonbit_openssl QA) -- pinned before/after corpora

Measured 2026-12-18 on two QA notes against **0.1.53**:

- tesseract (`riantr/tesseract@0.1.22`, git HEAD
  `ca2ce35cdfe6012fa77ed2bfb055905b1ba6474e`, 80 files) -- the note recorded
  in `QA.md` section "The LunaFlow sweep" (written against 0.1.50);
- moonbit_openssl (`D:/src/MiniMax/Projects/MoonBit/moonbit_openssl`,
  `moon.mod` version 0.1.0, 1,591 files including the 1,548-file
  `moonbitlang/core` copy under `.ref/`) -- the note recorded in
  `evidence/qa/round-8-lunaflow-0.1.50-qa.md` and
  `round-7-advice-to-qa-tool-agents.md` (written against 0.1.50).

Command, run once per side with the released **0.1.53** binary as the before
side and the tree preparing **0.1.54** as the after side:

```sh
analyze --dir D:/src/MiniMax/Projects/tesseract/tesseract --out <dir> --funnel --metrics
analyze --dir D:/src/MiniMax/Projects/MoonBit/moonbit_openssl --out <dir> --funnel --metrics
```

- `tess_before_{findings.jsonl,summary.json,report.md}` -- the 0.1.53 run on
  tesseract (124 rows).
- `tess_after_{findings.jsonl,summary.json,report.md,metrics.txt}` -- the
  0.1.54 run on tesseract (124 rows).
- `openssl_before_{findings.jsonl,summary.json,report.md}` -- the 0.1.53 run
  on moonbit_openssl (2,813 rows across all scopes: project 569, dependency
  2,244, test excluded 21).
- `openssl_after_{findings.jsonl,summary.json,report.md,metrics.txt}` -- the
  0.1.54 run on moonbit_openssl (2,813 rows).
- `MEASUREMENTS.json` -- the pinned sha256s, the before/after summaries and
  the sidecar tallies (severity, verdict, entry, reason, modality,
  precondition, range rows).
- `probes/verify.cjs` -- re-checks the pinned sha256s and re-derives the
  before/after claims from the pinned files (133 checks).

Run from the repository root:

```sh
node docs/qa/round15/probes/verify.cjs
```

These files are a reading corpus, not a gate step: `docs/qa/STATUS_2026-12-13.md`
section 26 and the README's "What changed in 0.1.54" quote the numbers here.

The advice items and where each is answered:

1. **One claim modality per row (tesseract)**: `_findings.jsonl` carries
   `modality` (`witnessed` / `proven` / `may`), and `summary.json` carries
   `modalities` (a count per word). The word is a function of the verdict and
   the method only: `unknown` -> `may`; `certain` with `dynamic*` ->
   `witnessed`; `certain` otherwise -> `proven`. Severity stays a separate
   axis. MEASURED on tesseract: may 121, proven 3, witnessed 0; on openssl:
   may 2,711, proven 79, witnessed 23 (certain 102 = 79 + 23).
2. **Severity in line with the message (both)**: a PROVENANCE-ONLY reason
   (`TAINT-INDEX.unwitnessed`, `TAINT-ALLOC.unwitnessed*`) is a warning, not
   an error; `may-parameter` / `may-source` / `TAINT-ABORT` claims keep the
   fail-closed error. MEASURED: tesseract error 69 -> 56, warning 52 -> 65
   (the 13 provenance-only rows); openssl error 2,569 -> 2,206, warning
   226 -> 589 (the 363 provenance-only rows); findings totals unchanged
   (124 and 2,813) and `findings_provenance` (13 / 363) is reported beside
   `findings`.
3. **Print the budget that actually ran out, by cap (tesseract, openssl R2)**:
   `summary.json` carries `max_depth` (6) and `package_step_budget` (400000)
   beside `max_steps` (2000), and `budget_by_cap` with `function_steps`,
   `depth`, `abstract_steps`, `steps`, `package`. The report opens with each
   cap's row count; `METRICS budget` carries the same numbers; the report's
   section 1 table names all three budgets. MEASURED: tesseract 44
   function-steps + 8 depth = 52 over 48 functions (vs 0.1.53, which said
   only `max_steps=2000` ran out in 48 functions); openssl 88 + 30 = 118
   over 109 functions.
4. **One number per quantity, labelled (tesseract)**: `METRICS packages` and
   `METRICS findings` now label the pre-deduplication count `observations`
   (not `findings`); `METRICS findings` carries `total=` and
   `sidecar-rows=` and uses the same `uniq` set and policy severity as the
   summary; the report's section 0.1 header says "The table holds 124
   distinct row(s); the `_findings.jsonl` sidecar holds 124 row(s) across all
   scopes; the packages reported 269 observation(s) before de-duplication."
   (openssl: 569 distinct project+test rows, 2,813 sidecar rows, 23,351
   observations). `summary.json` carries `observations` when the scan ran per
   package.
5. **Machine-checkable evidence (both)**: `range` on every sidecar row names
   the modelled interval or observed value, or is empty when the family
   carries none: tesseract 58 ranged rows (INDEX-OOB 14, INTEGER-OVERFLOW 31,
   TAINT-INDEX 13); openssl 1,743 (INDEX-OOB 560, INTEGER-OVERFLOW 830,
   TAINT-INDEX 276, RANGE-VIOLATION 57, DIVISION-BY-ZERO 20). Examples:
   `index [0,1000000] vs length [12,12]` (openssl INDEX-OOB), `observed index
   0 (modelled); array length unknown` (openssl `get_u16` TAINT-INDEX),
   `observed index 0 (modelled); array length 0 as modelled` (openssl
   `keccak_absorb`). `assumption` remains the "why this may happen" field.
6. **Same run, two prints (tesseract)**: the global-initializer events were
   attributed to the empty file, so `METRICS packages events` was eight short
   of the summary on tesseract (851,571 vs 851,579) and eleven short on
   openssl (2,806,319 vs 2,806,330). The events now carry the global's own
   file (`eval_globals`); both sides read 851,579 and 2,806,330 in both the
   metrics line and the summary.
7. **Tree digest (tesseract)**: `summary.json` carries `tree_digest` and the
   report's section 1 carries a "Source tree digest" row (16 hex chars, a
   60-bit polynomial digest over the sorted relative paths and parsed lines
   of every file read -- CRLF/LF and root independent, not cryptographic):
   tesseract `2b4751bf2c751271`, openssl `1582517736a61db7`. A `--baseline`
   structural diff is NOT implemented (see item 10).
8. **Precondition label (tesseract, openssl)**: `_findings.jsonl` carries
   `precondition`: "no precondition stated here; the callers are not
   modelled" for `standalone_synthesized`, "public entry: callers are not
   modelled" for `public_entry`, empty otherwise. MEASURED on openssl:
   1,867 standalone rows, 453 public rows, 493 test rows.
9. **Public reader TAINT-INDEX.unwitnessed stays (openssl)**: the 5
   `get_u16` / `get_u24` rows remain, now warnings with a `range` naming the
   modelled index and `array length unknown`; they are not folded into the
   parameter-array warning.
10. **What is NOT implemented this round, named as a limit**:
    - the guard-shape falsifier matrix (a planted case per family at scan
      time) -- not built; the per-family falsifiers that already exist stay
      in `scripts/qa/`;
    - a `--baseline` structural diff between two runs -- `tree_digest` is
      the pin a diff would compare; the diff itself is deferred;
    - interprocedural caller-constraint propagation for private helpers
      (openssl M2; the 13 private-helper rows the note names) -- the
      `precondition` label names the caveat; the analysis is unchanged;
    - scaling the per-function budget by loop bounds / moving
      `BUDGET-EXCEEDED` into a coverage chapter -- attributed by cap here,
      not re-designed;
    - re-filing every `standalone_synthesized` may-claim at `warning`
      instead of `error` -- only the provenance-only reasons are downgraded;
      the rest keep fail-closed severity until callers are modelled.
11. **Regression corpus (openssl item 6)**: the before/after pairs above are
    the two-version regression record for each corpus; `probes/verify.cjs`
    pins the claims both ways (the 0.1.53 side had 124 / 2,813 findings and
    the 0.1.54 side has the same totals with the moved severities).
    Note for readers of the 0.1.50 openssl note: that run reported 603
    findings because 0.1.51 made the CFG full (600 -> 7,546 of 7,546) and
    retired `TAINT-INDEX-RANGE`; the 0.1.53 -> 0.1.54 comparison is the
    like-for-like one.

The advice items that were already satisfied before this round (kept): the
lossless sidecar, stable reason codes, silence on loop-bounded / range-checked
/ equal-length shapes, deterministic ordering, and a run on tesseract that
finishes in seconds. The summary's `elapsed_ms` (the analysis clock, not the
full command's wall clock) read 1,447 before and 2,205 after on tesseract,
58,798 before and 28,821 after on openssl -- a machine observation, not a
claim about the change.
