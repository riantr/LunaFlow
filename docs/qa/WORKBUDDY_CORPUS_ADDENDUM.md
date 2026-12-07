# THE WORKBUDDY CORPUS, AFTER THE ROUND

The round's record is `docs/qa/WORKBUDDY_REPORT.md`, beside the measurement it
was made from, `docs/qa/WORKBUDDY_MEASUREMENTS.json`. **This is what happened
to the corpus that record measured.**

**THE CORPUS MOVED UNDER THE RECORD.** `moonbit_Acunetix` was created on
**2026-12-06 22:46** -- after the round's sweep, and after 0.1.43 was
published at **2026-12-06 21:56**. The round's census is therefore a census of
the corpus **as it was**, and a reader who walks the corpus today gets a
different number. That is not a defect in the round; it is what a corpus that
is not in the repository does. This document says what the corpus holds now,
what was measured on it, and what the difference means.

**AND THE ROUND'S CONCLUSION WAS RE-MEASURED ON THE CORPUS AS IT STANDS, WITH
THE SAME DRIVER AND THE SAME TWO BINARIES -- AND IT HOLDS, TO THE CLAIM.** The
claim-level difference is **17 claims the repairs took back and 1 claim the
repairs made**, which are the round's own numbers, and the claims that changed
are the same ones, at the same places. The project that arrived adds five
claims on both sides and changes nothing else.

**AND THE PROJECT THAT ARRIVED WAS ADJUDICATED, CLAIM BY CLAIM, AGAINST THE
SOURCE.** It makes **5** claims: **4** `INDEX-OOB` and **1**
`INTEGER-OVERFLOW`. **No new family, and no new repair: the round's verdicts
hold on the corpus as it stands.** The four `INDEX-OOB` claims are the shape
the round's own open item names -- a `.length()` guard that does not bound the
index it guards -- and the one `INTEGER-OVERFLOW` claim is the shape the
round's `INTEGER-OVERFLOW` verdict calls true: an unconstrained operand that
leaves the type's range.

**AND THE OPEN ITEM IS BIGGER THAN THE ROUND MEASURED.** The round counted
"**58 of the 201** `INDEX-OOB` claims" for the one shape its example names.
MEASURED on the corpus as it stands, the claims a lower bound on the array's
length would take back are **119 of the 205** -- the ones whose evidence says
the length may be **0** while the index is not negative. The two counts are
not the same question: the round counted a **syntactic** shape, and this counts
the claims that are **refutable**. The class is at least twice what the round
recorded, and the next round's list should say so.

## 1. THE CORPUS

| what | how many |
| --- | --- |
| projects in the corpus | 68 |
| projects with a module manifest | 66 |
| .mbt files the analyser reads | 1098 |
| projects the round measured | 67 |
| projects that arrived since the round | 1 |
| projects that left since the round | 0 |
| the project that arrived: moonbit_Acunetix .mbt files | 25 |
| the project that arrived: moonbit_Acunetix has a module manifest | yes |

The census is the driver's own walk, not a count taken by eye, and it is the
walk `scripts/qa/workbuddy_measure.mjs` makes: each project's `.gitignore` is
read the way the analyser reads it, because the corpus is full of projects
whose `_build` tree holds a copy of their own sources. **The measurement this
document is checked against was produced by that driver**, and the check
`scripts/qa/workbuddy_corpus_check.mjs` compares this document with it.

## 2. THE SWEEP

The two runs read the SAME corpus, and the driver CHECKS that instead of
assuming it: it walks the corpus itself and refuses to write the comparison
if the two runs did not read the same number of files in the same project.
The two binaries are the ones the round used -- the one at **79d7e65**, before
the repairs, and the one this tree builds now.

| what | before | after | the difference |
| --- | ---: | ---: | ---: |
| steps | 276752 | 276257 | -495 |
| findings | 1342 | 1326 | -16 |
| statements the frontend could not model | 4953 | 4928 | -25 |
| families | 15 | 13 | -2 |
| INDEX-OOB claims | 208 | 205 | -3 |

These are the round's numbers with the project that arrived added to them:
**+1,487 steps** and **+5 claims** on each side. The families are the round's
**15 → 13**, and the two that are empty are still empty.

## 3. THE CLAIM-LEVEL DIFFERENCE

| what | how many |
| --- | --- |
| claims the repairs took back | 17 |
| claims the repairs made | 1 |
| claims the before run made | 1342 |
| claims the after run made | 1326 |

**THE KEY IS THE PLACE, NOT THE EVIDENCE.** A claim that is still made, with a
different evidence, is the same claim. MEASURED: the fine key -- project,
rule, file, line **and evidence** -- says **24 gone and 8 added**, and the key
used here says **17 gone and 1 added**, which are the round's own numbers.
Counting a changed evidence as a gone claim and an added one would report a
change that did not happen.

**AND THE TWO CORPORA AGREE.** The 67-project corpus and the 68-project
corpus give the **same** difference: the same **17** claims gone and the same
**1** claim made, at the same places. **The round's conclusion is not a
statement about a corpus that has since changed -- it reproduces on the corpus
as it stands.**

## 4. THE PROJECT THAT ARRIVED

`moonbit_Acunetix` is a web scanner: a fetcher, a crawler with a guard, a
discovery step for robots and assets, a rules engine and a report that
aggregates and renders findings. It has a module manifest, and it is **25**
`.mbt` files.

| what | how many |
| --- | --- |
| moonbit_Acunetix: .mbt files | 25 |
| moonbit_Acunetix: statements | 1171 |
| moonbit_Acunetix: steps | 1479 |
| moonbit_Acunetix: claims the before run made | 5 |
| moonbit_Acunetix: claims the after run made | 5 |
| moonbit_Acunetix: INDEX-OOB claims | 4 |
| moonbit_Acunetix: INTEGER-OVERFLOW claims | 1 |

**THE FIVE CLAIMS, AND WHAT THEY ARE.** The four `INDEX-OOB` claims are on
`base/url.mbt:253`, `base/url.mbt:254`, `report/aggregate.mbt:66` and
`report/aggregate.mbt:67`, and every one of them has the evidence `index
[0,0] vs length [0,6]`. **They are all the same shape: an insertion sort.**
The loop is `while i < pairs.length()`, and inside it `j = i - 1` and the
array is read at `j` and at `j + 1`. **The program cannot reach an
out-of-bounds read**: the guard says the array holds more than one element,
and `j` is below `i`. The one `INTEGER-OVERFLOW` claim is
`cmd/scan/main.mbt:93`, where `i + 1` is computed on an `Int32` parameter
that carries no range -- the shape the round's verdict calls true, and the
one whose callers in this project all pass a loop index bounded by
`args.length()`.

**SO: NO NEW FAMILY, AND NO NEW REPAIR.** Every one of the five falls in a
class the round's verdicts already judge, and the round's verdicts hold.

## 5. THE PROBES

The probe sources are **in the check**, in `scripts/qa/workbuddy_corpus_check.mjs`,
and they are the shapes the claims above are made of. **The check writes them
out and analyses them again** and compares what they produce with what this
record says they produce. They are strings and not committed `.mbt` files on
purpose: a `.mbt` file in this repository would be part of the tree the
analyser's own self-scan reads, and the self-scan's counts are published in
three places — so a probe file would move published numbers every time a probe
was added. `scripts/qa/byte_literal.mjs` builds its corpus the same way.

| the probe | claims |
| --- | --- |
| p1_expr_guard: claims | 1 |
| p2_while_guard: claims | 2 |
| p3_for_range: claims | 4 |
| p4_control_out_of_bounds: claims | 2 |
| p5_int32_operand: claims | 5 |

## 6. THE CLAIMS THAT CHANGED

The claims the repairs took back and the one they made. **The check compares
this list with the measurement**, so a list that drifts from the measurement
goes red.

| the claim | what happened |
| --- | --- |
| `INDEX-OOB` `moonbit_ApplicationVerifier/diagnostic.mbt:72` | taken back |
| `UNREACHABLE` `moonbit_dmalloc/types.mbt:123` | taken back |
| `NONE-DEREF` `moonbit_TCPDump/src/util/util.mbt:240` | taken back |
| `FFI-UNANNOTATED-OWNERSHIP` `moonbit_TCPDump/src/platform/platform.mbt:76` | taken back |
| `FFI-UNANNOTATED-OWNERSHIP` `moonbit_TCPDump/src/platform/platform.mbt:96` | taken back |
| `FFI-UNANNOTATED-OWNERSHIP` `moonbit_TCPDump/src/platform/platform.mbt:96` | taken back |
| `FFI-UNANNOTATED-OWNERSHIP` `moonbit_TCPDump/src/platform/platform.mbt:111` | taken back |
| `INDEX-OOB` `moonbit_ThreadSanitizer/model.mbt:418` | taken back |
| `FFI-UNANNOTATED-OWNERSHIP` `moonbit_winappdbg/ffi.mbt:59` | taken back |
| `FFI-UNANNOTATED-OWNERSHIP` `moonbit_winappdbg/ffi.mbt:59` | taken back |
| `FFI-UNANNOTATED-OWNERSHIP` `moonbit_winappdbg/ffi.mbt:59` | taken back |
| `FFI-UNANNOTATED-OWNERSHIP` `moonbit_winappdbg/ffi.mbt:122` | taken back |
| `FFI-UNANNOTATED-OWNERSHIP` `moonbit_winappdbg/ffi.mbt:133` | taken back |
| `INTEGER-OVERFLOW` `moonbit_WireShark/src/model/bytes.mbt:72` | taken back |
| `INTEGER-OVERFLOW` `moonbit_WireShark/src/capture/demo.mbt:59` | taken back |
| `INDEX-OOB` `moonbit_WireShark/src/capture/demo.mbt:60` | taken back |
| `FFI-UNANNOTATED-OWNERSHIP` `moonbit_WriteProcessMemory_DebugActiveProcess/src/ffi.native.mbt:17` | taken back |
| `TAINT-INDEX` `moonbit_ThreadSanitizer/thread.mbt:175` | made |

## 7. WHAT THE PROBES MEASURE

**THE ANALYSER FIRES ON ALL THREE IN-BOUNDS SHAPES, AND THE CONTROL FIRES
TOO -- SO THE FAMILY IS ALIVE AND THE CLAIMS ARE FALSE.** MEASURED on the
committed probes:

- **`p1_expr_guard`** -- `if i + 1 < args.length() { args[i + 1] }`. The
  index is the expression the guard bounds, so the read cannot be out of
  bounds. The analyser reports **1** claim.
- **`p2_while_guard`** -- the shape the project that arrived has: `while i <
  pairs.length()`, `j = i - 1`, and the array read at `j` and at `j + 1`. The
  analyser reports **2** claims.
- **`p3_for_range`** -- the shape the swept corpus has: `for i in
  1..<arr.length()`, the same insertion sort. The analyser reports **4**
  claims.
- **`p4_control_out_of_bounds`** -- the CONTROL: `arr[arr.length()]`, which
  really is out of bounds. The analyser reports **2** claims, so the family
  is not dead.

**THE ROUND'S OPEN ITEM NAMES ONE OF THE THREE SHAPES, AND THE OTHER TWO ARE
THE SAME CLASS.** The round's item is "a `.length()` guard does not bound the
index it guards", with the example `if i + 1 < args.length() { args[i + 1] }`.
That example is `p1`. `p2` and `p3` are the same defect with a different
mechanism: the guard bounds an index that is not the one read, and the index
that is read is below it by construction. **THE REPAIR IS THE SAME ONE: the
length's lower bound has to follow the guard.** And the number it would move
is **119 of the 205** `INDEX-OOB` claims in the corpus -- the ones whose
evidence says the length may be **0** while the index is not negative.

## 8. THE OPEN ITEM

**THE COUNT IS RE-DERIVED FROM COMMITTED EVIDENCE, NOT TRANSCRIBED.** The
claims it is counted over are committed with their evidence in
`docs/qa/WORKBUDDY_CORPUS_ADDENDUM.json`, under `refutability`, and
`scripts/qa/workbuddy_corpus_check.mjs` re-counts them on every run. A count
that cannot be re-derived from a committed measurement is a number nobody
checked, and the round's own "58 of the 201" was one: it was counted by hand
over a corpus that is not in this repository, and nothing can say today whether
it still holds.

| what | how many |
| --- | --- |
| INDEX-OOB claims the after run made | 205 |
| claims a lower bound on the length would take back | 119 |
| claims whose length's lower bound is already above 0 | 28 |
| claims whose index may be negative | 58 |
| claims whose evidence is of another shape | 0 |

**AND EVERY CLAIM IS IN ONE OF THE FOUR BUCKETS.** **205 = 119 + 28 + 58 + 0.**
The **119** are the ones the repair would take back: the evidence says the
length may be **0** while the index may be **0**. The **28** are already
bounded -- the length's lower bound is already above 0, so a lower bound on
the length would not change them. The **58** are the ones where the index may
be **negative**, and a lower bound on the length says nothing about them. The
**0** are the claims whose evidence is of another shape, which means every
`INDEX-OOB` claim the corpus carries was read by the same rule -- there is no
tail of claims this measurement cannot account for.

**THE PREDICATE IS WRITTEN DOWN, IN THE MEASUREMENT AND IN THE CHECK.** The
evidence shape is `index [lo,hi] vs length [lo,hi]`; the verdict is "the
length's lower bound is 0 and the index's lower bound is not negative". It is
in `refutability.predicate` in the measurement, and it is
`classify()` in the check -- the same function the recorder used, so the two
cannot drift apart.
