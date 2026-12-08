# THE WORKBUDDY CORPUS, AFTER THE ROUND

The round's record is `docs/qa/WORKBUDDY_REPORT.md`, beside the measurement it
was made from, `docs/qa/WORKBUDDY_MEASUREMENTS.json`. **This is what happened
to the corpus that record measured.**

**THE CORPUS MOVED UNDER THE RECORD -- TWICE.** `moonbit_Acunetix` was created
on **2026-12-06 22:46** -- after the round's sweep, and after 0.1.43 was
published at **2026-12-06 21:56**. `moonbit_BurpSuiteProfessional` was created
on **2026-12-08 20:46** -- two days later, and after this record was first
written. The round's census is therefore a census of the corpus **as it was**,
and a reader who walks the corpus today gets a different number. That is not a
defect in the round; it is what a corpus that is not in the repository does.
This document says what the corpus holds now, what was measured on it, and what
the difference means.

**THE CENSUS BELOW IS A SNAPSHOT, SO IT CARRIES A DATE AND A FINGERPRINT.** It
was taken at **2026-12-08T23:31:10Z**, and its fingerprint is
**c984951b0ce604b70824bdd9df770fdb079846367d8c321d526d8523ef855c95** -- the
SHA-256 over the committed table of `project:.mbt` rows. A reader who walks
their own corpus computes the same hash over the same table and knows, in one
comparison, whether the corpus under the record is still the corpus. The check
makes that comparison on its own when the corpus is present:

```
node scripts/qa/workbuddy_corpus_check.mjs --corpus D:/src/WorkBuddy
```

It answers in the three verdicts used everywhere: the corpus is not there ->
**UNKNOWN** (exit 2); the corpus is there and it has moved -> **FAIL** (exit 1),
listing what arrived, what left and what changed; the corpus is there and it
has not moved -> **pass** (exit 0). The corpus is not in this repository, so
this is a mode of the check and not a gate step.

**AND THE ROUND'S CONCLUSION WAS RE-MEASURED ON THE CORPUS AS IT STANDS, WITH
THE SAME DRIVER AND THE SAME TWO BINARIES -- AND IT HOLDS, TO THE CLAIM.** The
claim-level difference is **17 claims the repairs took back and 1 claim the
repairs made**, which are the round's own numbers, and the claims that changed
are the same ones, at the same places. The two projects that arrived add
**16** claims on both sides and change nothing else.

**AND BOTH PROJECTS THAT ARRIVED WERE ADJUDICATED, CLAIM BY CLAIM, AGAINST THE
SOURCE.** `moonbit_Acunetix` makes **5** claims: **4** `INDEX-OOB` and **1**
`INTEGER-OVERFLOW`. `moonbit_BurpSuiteProfessional` makes **11**: **3**
`INFINITE-LOOP`, **4** `INDEX-OOB`, **2** `TAINT-INDEX`, **1** `UNREACHABLE`
and **1** `INTEGER-OVERFLOW`. **8 of the 16** claims they made are false
positives, and every one of the sixteen was read against its source and
judged: the adjudication is committed as data, in
`docs/qa/WORKBUDDY_ARRIVED_VERDICTS.json`, and the check re-counts it against
the claims the sweep made, so the counts above are re-derived and not typed.
The one family the corpus has never had is `INFINITE-LOOP`, and all three of
its claims are in the project that arrived on 2026-12-08.

**AND THE OPEN ITEM IS BIGGER THAN THE ROUND MEASURED, AND BIGGER THAN THE
FIRST VERSION OF THIS DOCUMENT.** The round counted "**58 of the 201**
`INDEX-OOB` claims" for the one shape its example names, and the first version
of this document counted "**119 of the 205**". MEASURED on the corpus as it
stands, the claims a lower bound on the array's length would take back are
**121 of the 209** -- the ones whose evidence says the length may be **0** while
the index is not negative. **AND THERE ARE NINE MORE THAT THE PREDICATE CANNOT
REACH**: the analyser derives the index's range from the length and then
compares the two ranges independently, so a claim fires that the loop bound
already disproved -- and when the length's lower bound is already above 0,
nothing in the predicate names it. The class is **130**, and the next round's
list should say so.

## 1. THE CORPUS

| what | how many |
| --- | --- |
| projects in the corpus | 69 |
| projects with a module manifest | 67 |
| .mbt files the analyser reads | 1119 |
| projects the round measured | 67 |
| projects that arrived since the round | 2 |
| projects that left since the round | 0 |
| the project that arrived: moonbit_Acunetix .mbt files | 25 |
| the project that arrived: moonbit_Acunetix has a module manifest | yes |
| the project that arrived: moonbit_BurpSuiteProfessional .mbt files | 21 |
| the project that arrived: moonbit_BurpSuiteProfessional has a module manifest | yes |

The census is the driver's own walk, not a count taken by eye, and it is the
walk `scripts/qa/workbuddy_measure.mjs` makes: each project's `.gitignore` is
read the way the analyser reads it, because the corpus is full of projects
whose `_build` tree holds a copy of their own sources. **The measurement this
document is checked against was produced by that driver**, and the check
`scripts/qa/workbuddy_corpus_check.mjs` compares this document with it.

**THE CENSUS IS A SNAPSHOT AND IT IS DATED, BECAUSE A SNAPSHOT WITHOUT A DATE
IS A CLAIM ABOUT THE PRESENT TENSE.** The census was taken at
**2026-12-08T23:31:10Z** and its fingerprint is
**c984951b0ce604b70824bdd9df770fdb079846367d8c321d526d8523ef855c95**. The
measurement carries the whole table -- one row per project, with its file count
-- so a corpus can be compared with the census rather than only asserted about,
and the check re-derives the fingerprint from that table on every run.

## 2. THE SWEEP

The two runs read the SAME corpus, and the driver CHECKS that instead of
assuming it: it walks the corpus itself and refuses to write the comparison
if the two runs did not read the same number of files in the same project.
The two binaries are the ones the round used -- the one at **79d7e65**, before
the repairs, and the one this tree builds now.

| what | before | after | the difference |
| --- | ---: | ---: | ---: |
| steps | 278909 | 278414 | -495 |
| findings | 1353 | 1337 | -16 |
| statements the frontend could not model | 5027 | 5002 | -25 |
| families | 16 | 14 | -2 |
| INDEX-OOB claims | 212 | 209 | -3 |

These are the round's numbers with the two projects that arrived added to them:
**+2,157 steps** and **+11 claims** on each side. The families are the round's
**15 → 13** with one added: **16 → 14**, and the two that are empty are still
empty. **The one that is new is `INFINITE-LOOP`** -- the 68-project census did
not have it, and all **3** of its claims are in `moonbit_BurpSuiteProfessional`.

## 3. THE CLAIM-LEVEL DIFFERENCE

| what | how many |
| --- | --- |
| claims the repairs took back | 17 |
| claims the repairs made | 1 |
| claims the before run made | 1353 |
| claims the after run made | 1337 |

**THE KEY IS THE PLACE, NOT THE EVIDENCE.** A claim that is still made, with a
different evidence, is the same claim. MEASURED: the fine key -- project,
rule, file, line **and evidence** -- says **24 gone and 8 added**, and the key
used here says **17 gone and 1 added**, which are the round's own numbers.
Counting a changed evidence as a gone claim and an added one would report a
change that did not happen.

**AND THE CORPORA AGREE.** The 67-project corpus, the 68-project corpus and
the 69-project corpus give the **same** difference: the same **17** claims gone
and the same **1** claim made, at the same places. **The round's conclusion is
not a statement about a corpus that has since changed -- it reproduces on the
corpus as it stands.**

## 4. THE PROJECTS THAT ARRIVED

They are a LIST and not a single project, because the corpus moved twice under
this record: a record that named one of them would be wrong about the other.

**`moonbit_Acunetix`.** A web scanner: a fetcher, a crawler with a guard, a discovery step for robots
and assets, a rules engine and a report that aggregates and renders findings.
It has a module manifest, and it is **25** `.mbt` files.

| what | how many |
| --- | --- |
| moonbit_Acunetix: .mbt files | 25 |
| moonbit_Acunetix: statements | 1171 |
| moonbit_Acunetix: steps | 1479 |
| moonbit_Acunetix: claims the before run made | 5 |
| moonbit_Acunetix: claims the after run made | 5 |
| moonbit_Acunetix: INDEX-OOB claims | 4 |
| moonbit_Acunetix: INTEGER-OVERFLOW claims | 1 |
| moonbit_Acunetix: claims the verdict calls true | 1 |
| moonbit_Acunetix: claims the verdict calls a false positive | 4 |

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

**SO: FOUR OF THE FIVE ARE FALSE POSITIVES, AND THE ROUND'S VERDICTS HOLD.**
The four `INDEX-OOB` claims are the shape the round's own open item names -- a
`.length()` guard that does not bound the index it guards -- and the one
`INTEGER-OVERFLOW` claim is the shape the round's verdict calls true. **No new
family, and no new repair.**

**`moonbit_BurpSuiteProfessional`.** An interception toolkit: a proxy with a rule set, a repeater, a scanner, an
intruder that generates payloads, a report written as JSON, CSV and HTML, a
scope filter and a history store. It has a module manifest, and it is **21**
`.mbt` files.

| what | how many |
| --- | --- |
| moonbit_BurpSuiteProfessional: .mbt files | 21 |
| moonbit_BurpSuiteProfessional: statements | 792 |
| moonbit_BurpSuiteProfessional: steps | 2157 |
| moonbit_BurpSuiteProfessional: claims the before run made | 11 |
| moonbit_BurpSuiteProfessional: claims the after run made | 11 |
| moonbit_BurpSuiteProfessional: INDEX-OOB claims | 4 |
| moonbit_BurpSuiteProfessional: INFINITE-LOOP claims | 3 |
| moonbit_BurpSuiteProfessional: TAINT-INDEX claims | 2 |
| moonbit_BurpSuiteProfessional: UNREACHABLE claims | 1 |
| moonbit_BurpSuiteProfessional: INTEGER-OVERFLOW claims | 1 |
| moonbit_BurpSuiteProfessional: claims the verdict calls true | 7 |
| moonbit_BurpSuiteProfessional: claims the verdict calls a false positive | 4 |

**THE ELEVEN CLAIMS, AND WHAT THEY ARE.** They sit in four places.

- **`cmd/burp/main.mbt:210` -- `INFINITE-LOOP` x3 and `UNREACHABLE` x1.** The
  evidence is `while true`, `iterations=64` and `true` for the loop, and
  `after-loop` for the unreachable code. The body runs from **211** to **223**
  and holds no `break` and no `return`, and the function ends at **225**. So
  the loop really never ends -- **the `INFINITE-LOOP` verdict is true** -- and
  the code after it really is unreachable -- **the `UNREACHABLE` verdict is
  true**. This is the **14th** family the after sweep reports, and the
  **68**-project census had **13**: `INFINITE-LOOP` is new to this corpus, and
  the before run makes the same **3** claims, so the repairs of this tree did
  not bring it.
- **`cmd/burp/main.mbt:65` and `:66` -- `INDEX-OOB` x2 and `TAINT-INDEX` x2.**
  The function is `flag(args, name)`: `if args.length() < 2 { return None }`,
  then `count = args.length() - 1`, then `for i in 0..<count`. So `i` is at
  most `args.length() - 2`, and `args[i]` and `args[i + 1]` are both inside
  the array. **The two `INDEX-OOB` claims are FALSE POSITIVES** -- the guard
  and the loop bound say what the evidence lost. The two `TAINT-INDEX` claims
  are **true**: `args` comes from the command line, so the index is tainted by
  an untrusted source, which is the shape the round's taint verdict calls true.
- **`message/url.mbt:137` and `:180` -- `INDEX-OOB` x2.** Both are the same
  shape: `count = parts.length()`, `for i in 0..<count`, and then `parts[i]`.
  The index is inside the array by construction. **Both are FALSE
  POSITIVES.**
- **`intruder/intruder.mbt:44` -- `INTEGER-OVERFLOW`.** `n = n + 1` on an
  `Int32` that carries no range, so the sum leaves the type's range. **The
  verdict is true** -- the shape the round's `INTEGER-OVERFLOW` verdict calls
  true.

**SO: FOUR OF THE ELEVEN ARE FALSE POSITIVES, AND THE FAMILY IS NEW BUT THE
VERDICTS HOLD.** Every claim that is true falls in a class the round's verdicts
already judge, and the four that are false are the shape the round's own open
item names.

**AND THE ADJUDICATION IS COMMITTED AS DATA, SO THE COUNTS ARE RE-DERIVED.**
Every one of the sixteen claims is judged in
`docs/qa/WORKBUDDY_ARRIVED_VERDICTS.json` -- one entry per distinct claim, with
the number of claims it covers, the verdict, and the reason that came from
reading the source. A verdict is a **judgement** and not a measurement, so it
is the one thing about this corpus that cannot be re-derived by running
something; but it can be **re-counted** against the claims the sweep actually
made, and that is what makes the counts above numbers somebody checked instead
of numbers somebody typed. The check requires that the adjudication covers
every claim the arrived projects made, one for one; that it adds up; that
every judgement says why; and that this document's table and the README's
prose carry the same numbers.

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
| p6_guarded_length: claims | 2 |
| p7_control_guarded_length: claims | 2 |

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
- **`p2_while_guard`** -- the shape the projects that arrived have: `while i <
  pairs.length()`, `j = i - 1`, and the array read at `j` and at `j + 1`. The
  analyser reports **2** claims.
- **`p3_for_range`** -- the shape the swept corpus has: `for i in
  1..<arr.length()`, the same insertion sort. The analyser reports **4**
  claims.
- **`p4_control_out_of_bounds`** -- the CONTROL: `arr[arr.length()]`, which
  really is out of bounds. The analyser reports **2** claims, so the family
  is not dead.

**AND THE SECOND SHAPE IS LIVE TOO -- THE ONE THE PREDICATE CANNOT REACH.**

- **`p6_guarded_length`** -- `if arr.length() < 2 { return 0 }`, then
  `count = arr.length() - 1`, then `for i in 0..<count`, then `arr[i]`. The
  length's lower bound is **2**, so the predicate -- "the length's lower
  bound is 0" -- does not name this claim, and a repair written to the
  predicate would leave it behind. The index is the loop counter and the
  loop is bounded by the length, so `i <= length - 2` and the read is inside
  the array: the claim is false, and the predicate cannot see that it is
  false. The analyser reports **2** claims, and the check reads the evidence
  back and confirms the length's lower bound is above 0.
- **`p7_control_guarded_length`** -- the CONTROL for that shape: the same
  length whose lower bound is above 0, and `arr[arr.length()]`, which really
  is out of bounds. The analyser reports **2** claims, so a repair that
  silenced the claims in this shape would silence this one too -- and this is
  what says so.

**THE ROUND'S OPEN ITEM NAMES ONE OF THE THREE SHAPES, AND THE OTHER TWO ARE
THE SAME CLASS.** The round's item is "a `.length()` guard does not bound the
index it guards", with the example `if i + 1 < args.length() { args[i + 1] }`.
That example is `p1`. `p2` and `p3` are the same defect with a different
mechanism: the guard bounds an index that is not the one read, and the index
that is read is below it by construction. **THE REPAIR IS THE SAME ONE: the
length's lower bound has to follow the guard.** And the number it would move
is **121 of the 209** `INDEX-OOB` claims in the corpus -- the ones whose
evidence says the length may be **0** while the index is not negative -- plus
the **9** that `p6` stands for, which the predicate cannot reach.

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
| INDEX-OOB claims the after run made | 209 |
| claims a lower bound on the length would take back | 121 |
| claims whose index came from the length, and the predicate misses | 9 |
| claims the open item would take back, predicate and all | 130 |
| claims whose length's lower bound is already above 0 | 21 |
| claims whose index may be negative | 58 |
| claims whose evidence is of another shape | 0 |

**AND EVERY CLAIM IS IN ONE OF THE FIVE BUCKETS.** **209 = 121 + 9 + 21 + 58 +
0.** The **121** are the ones the repair would take back: the evidence says the
length may be **0** while the index may be **0**. The **9** are the ones the
predicate misses, and they are the same defect in another shape -- the index
was **derived from the length** and the length's lower bound is **already**
above 0. The **21** are the ones already bounded: the length's lower bound is
already above 0 and the index did not come from the length, so a lower bound
on the length would not change them. The **58** are the ones where the index
may be **negative**, and a lower bound on the length says nothing about them.
The **0** are the claims whose evidence is of another shape, which means every
`INDEX-OOB` claim the corpus carries was read by the same rule -- there is no
tail of claims this measurement cannot account for.

**AND THE NINE THE PREDICATE MISSES ARE FALSE POSITIVES, ALL NINE.** The
analyser computes the index's range FROM the length -- `for i in 0..<count`,
`count = arr.length()` -- and then compares the index's range against the
length's range INDEPENDENTLY, so the relation is lost and a claim fires that
the loop bound already disproved. The nine are listed in section 9, one by one.

**SO A REPAIR WRITTEN TO THE PREDICATE ALONE WOULD LEAVE NINE FALSE CLAIMS
BEHIND.** The open item the next round implements has to be the **130**, not
the **121** -- and `p6_guarded_length` and `p7_control_guarded_length` are
what say that, because they are re-measured on every run.

**THE PREDICATE IS WRITTEN DOWN, IN THE MEASUREMENT AND IN THE CHECK.** The
evidence shape is `index [lo,hi] vs length [lo,hi]`; the verdict is "the
length's lower bound is 0 and the index's lower bound is not negative". It is
in `refutability.predicate` in the measurement, and it is
`classify()` in the check -- the same function the recorder used, so the two
cannot drift apart. **AND EVERY BUCKET CARRIES ITS OWN RULE**, in
`refutability.bucket_rules`, so the five numbers above can be read without
opening the check: a count without the rule that produced it is a number
nobody can check. **The check also asserts that every `INDEX-OOB` claim the
projects that arrived made is in the open item's class**, and the class is
**both** buckets -- the predicate's and the one it misses -- because a record
that required only the first would say that the arrived project's claims were
outside the class, and they are not.

## 9. THE NINE THE PREDICATE MISSES

Each of the nine was read against its source, and each is a false positive:
the loop bound already says the index is inside the array, and the evidence
lost that relation.

| the claim | why it is false |
| --- | --- |
| `INDEX-OOB` `moonbit_BurpSuiteProfessional/cmd/burp/main.mbt:65` | `count = args.length() - 1` and `i < count`, so `args[i]` is inside the array |
| `INDEX-OOB` `moonbit_BurpSuiteProfessional/cmd/burp/main.mbt:66` | the same `count`, so `args[i + 1]` is inside the array |
| `INDEX-OOB` `moonbit_QiAnXin/store/store.mbt:268` | `xs.length() < 2` returns early and `j = i - 1`, so `xs[j]` is inside the array |
| `INDEX-OOB` `moonbit_QiAnXin/store/store.mbt:269` | the same `j`, so `xs[j + 1]` is inside the array |
| `INDEX-OOB` `moonbit_Themida/themida.mbt:200` | `out.length() - 1 - i` is the loop bound, so `out[j]` is inside the array |
| `INDEX-OOB` `moonbit_Themida/themida.mbt:201` | the same loop, so `out[j + 1]` is inside the array |
| `INDEX-OOB` `moonbit_Themida/themida.mbt:203` | the same loop, so `out[j]` is inside the array |
| `INDEX-OOB` `moonbit_Themida/themida.mbt:204` | the same loop, so `out[j + 1]` is inside the array |
| `INDEX-OOB` `moonbit_Tracee/collector.mbt:37` | `parts.length() == 0` returns early and `i < parts.length() - 1`, so `parts[i]` is inside the array |

**THE NINE ARE FOUR SHAPES, AND EVERY ONE OF THEM IS THE SAME DEFECT.** Four
of the nine are a bubble sort (`moonbit_Themida`), two are an insertion sort
(`moonbit_QiAnXin`), two are a flag reader (`moonbit_BurpSuiteProfessional`)
and one is a line splitter (`moonbit_Tracee`). Every one of them reads the
index out of a bound that was derived from the very length it is compared
against -- and every one of them is false.
