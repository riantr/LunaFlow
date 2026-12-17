# Round 11 (openssl QA) -- pinned before/after corpus

Measured 2026-12-17 on `riantr/moonbit_openssl@0.1.0` with
`analyze --dir D:/src/MiniMax/Projects/MoonBit/moonbit_openssl --level 2 --funnel --counterexamples --per-package`
while the working tree was preparing **0.1.50**; the before side was the
released **0.1.49** binary (commit `32fde03`).

- `openssl_before_findings.jsonl` -- the 0.1.49 findings sidecar (3,185 rows,
  sha256 `e3fc2953698b186d0330b9da30d8e83b17e396f3a8d28e8b06436bf4a3f62819`).
- `openssl_after_findings.jsonl` -- the 0.1.50 findings sidecar (2,868 rows,
  sha256 `0e7d956a9bcd73656810065025e1418d44f2c120f5a3171b27dfd36a550773fa`); a second run with the final binary
  produced the same sidecar.
- `MEASUREMENTS.json` -- the measured summaries, family x scope counts,
  reason codes, message-shape delta and the three-bucket triage.
- `probes/compare.cjs` -- re-derives the before/after comparison from the two
  pinned sidecars.
- `probes/buckets.cjs` -- re-checks the pinned sha256s and re-derives the
  three-bucket triage (model artifact / coverage gap / needs source reading).
- `OPENSSL_FOUR_DEFECTS.md` -- the follow-up that resolves STATUS 22.7: the
  four real defects recorded by the `moonbit_openssl` round-7 ledger
  (`evidence/qa/round-7-lunaflow-qa.md` section 3), each checked on the
  current source with the 0.1.50 sidecar; `probes/defect_sites.cjs`
  re-derives the rows at those functions (20/20 checked).

Run from the repository root:

```sh
node docs/qa/round11/probes/compare.cjs
node docs/qa/round11/probes/buckets.cjs
node docs/qa/round11/probes/defect_sites.cjs
```

These files are a reading corpus, not a gate step: `docs/qa/STATUS_2026-12-13.md`
section 22 and the README's "What changed in 0.1.50" quote the numbers here.
