# THE WORKBUDDY CORPUS, AFTER THE ROUND

The round's record is `docs/qa/WORKBUDDY_REPORT.md`, beside the measurement it
was made from, `docs/qa/WORKBUDDY_MEASUREMENTS.json`. **This is what happened
to the corpus that record measured -- and to the analyser that read it.**

**THE CORPUS MOVED UNDER THE RECORD -- THREE TIMES.** `moonbit_Acunetix` was
created on **2026-12-06 22:46** -- after the round's sweep, and after 0.1.43 was
published at **2026-12-06 21:56**. `moonbit_BurpSuiteProfessional` was created
on **2026-12-08 20:46** -- two days later, and after this record was first
written. `moonbit_Checkmarx` arrived after that, and it is still growing: it
had **10** `.mbt` files when the record was first measured against it, **11**
when the last version of this document was measured, and **14** in the
snapshot. The round's census is therefore a census of the corpus **as it
was**, and a reader who walks the corpus today gets a different number. That is
not a defect in the round; it is what a corpus that is not in the repository
does. This document says what the corpus holds now, what was measured on it,
and what the difference means.

**AND THE CORPUS MOVED WHILE THE COMPARISON WAS BEING MEASURED, SO THE
COMPARISON WAS MEASURED ON A SNAPSHOT OF IT.** `moonbit_Checkmarx` gained
files in the middle of the sweep -- the before run read 13 of them and the
after run read 14 -- and the driver REFUSED the comparison, which is what it is
for: two runs that read different corpora measure different programs. The two
runs were then measured over a SNAPSHOT of the corpus, taken at one moment, so
that they read the same tree by construction. The census below is that
snapshot's census -- **70** projects, **1,133** `.mbt` files, **68** module
manifests -- and the corpus on this machine already holds **1,136** `.mbt`
files, and it will hold a different number tomorrow. The fingerprint is what
tells a reader whether the corpus they walk is the corpus this record
describes.

**THE CENSUS BELOW IS A SNAPSHOT, SO IT CARRIES A DATE AND A FINGERPRINT.** It
was taken at **2026-12-10T11:21:25Z**, and its fingerprint is
**7661ec52cf7d1c1be9ff98f1ed3b56b434fac8d617339037a76f55d36e6f32af** -- the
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

**AND THE REPAIR IS DONE, AND IT WAS MEASURED ON THE SAME CORPUS WITH THE SAME
WALK AND TWO BINARIES.** The two runs read the **same** corpus -- the driver
walks the corpus itself and refuses to write the comparison if the two runs
did not read the same number of files in the same project -- and the only
thing that differs between them is the analyser: the binary at **24127f9**,
before the repair, and the binary this tree builds now, with it. **The repair
took back 54 of the 1363 claims the before run made** -- **42 INDEX-OOB** and
**12 TAINT-INDEX** -- and made **none**. The steps are **280375** on both
sides: the repair changes what the analyser says, not what it reads.

**AND THE ADJUDICATION IS RE-COUNTED, AND IT NOW NAMES FOURTEEN FALSE
POSITIVES.** The adjudication is committed as data, in
`docs/qa/WORKBUDDY_ARRIVED_VERDICTS.json`, and the check re-counts it against
the claims the sweep made, so the counts are re-derived and not typed. The
projects that arrived now make **33** claims between them, and **14 of the 33**
are false positives. Two groups of them:

* **THE ONES THE REPAIR TOOK BACK.** Nine of them are gone from the file,
  because the repair silenced them -- and one of the nine was adjudicated TRUE
  (`TAINT-INDEX` at `cmd/burp/main.mbt:65`) and was adjudicated WRONG: the
  index there is the loop counter of `for i in 0..<count`, not something the
  caller chooses, so the claim was a false positive. The file follows the
  analyser.
* **THE ONES THE CORPUS'S OWN GROWTH BROUGHT.** `moonbit_Checkmarx` grew
  from 11 `.mbt` files to 14, and the seventeen claims the new files make
  are adjudicated here. **Fourteen of them are false positives, and they are
  one shape**: `body_end` in `interproc.mbt` is a PRIVATE function whose only
  call passes the loop counter, and the analyser cannot see that -- it seeds
  the parameter with the whole range of its type, and the whole range of
  `Int32` holds indices the program never passes. The read cannot leave the
  array, the sum cannot leave the type, and the index is the counter's and not
  untrusted input's. The four assertions in `taint_wbtest.mbt` are TRUE: their
  truth depends on what the scan found.

**AND THE CLASS THE OPEN ITEM NAMED IS NOT EMPTY, AND THAT IS NOT A FAILURE OF
THE REPAIR.** The round counted "**58 of the 201** `INDEX-OOB` claims" for the
one shape its example names, and the first version of this document counted
"**119 of the 205**", and the second counted "**121 of the 209**" -- the claims
whose evidence says the length may be **0** while the index is not negative.
**93 of the 172** `INDEX-OOB` claims the corpus still carries are in that
class, and the repair did not take them back: **a claim with no guard is not a
false positive, it is a claim about an array that really may be empty.** The
repair follows a **guard**, so it silences a claim when a guard proves the
index is inside the array -- not when a class of claims happens to look alike.

## 1. THE CORPUS

| what | how many |
| --- | ---: |
| projects in the corpus | 70 |
| projects with a module manifest | 68 |
| .mbt files the analyser reads | 1133 |
| projects the round measured | 67 |
| projects that arrived since the round | 3 |
| projects that left since the round | 0 |
| the project that arrived: moonbit_Acunetix .mbt files | 25 |
| the project that arrived: moonbit_Acunetix has a module manifest | yes |
| the project that arrived: moonbit_BurpSuiteProfessional .mbt files | 21 |
| the project that arrived: moonbit_BurpSuiteProfessional has a module manifest | yes |
| the project that arrived: moonbit_Checkmarx .mbt files | 14 |
| the project that arrived: moonbit_Checkmarx has a module manifest | yes |

The census is the driver's own walk, not a count taken by eye, and it is the
walk `scripts/qa/workbuddy_measure.mjs` makes: each project's `.gitignore` is
read the way the analyser reads it, because the corpus is full of projects
whose `_build` tree holds a copy of their own sources. **The measurement this
document is checked against was produced by that driver**, and the check
`scripts/qa/workbuddy_corpus_check.mjs` compares this document with it.

**THE CENSUS IS A SNAPSHOT AND IT IS DATED, BECAUSE A SNAPSHOT WITHOUT A DATE
IS A CLAIM ABOUT THE PRESENT TENSE.** The census was taken at
**2026-12-10T11:21:25Z** and its fingerprint is
**7661ec52cf7d1c1be9ff98f1ed3b56b434fac8d617339037a76f55d36e6f32af**. The
measurement carries the whole table -- one row per project, with its file count
-- so a corpus can be compared with the census rather than only asserted about,
and the check re-derives the fingerprint from that table on every run.

## 2. THE SWEEP

The two runs read the SAME corpus, and the driver CHECKS that instead of
assuming it: it walks the corpus itself and refuses to write the comparison
if the two runs did not read the same number of files in the same project.
The two binaries are the one at **24127f9**, before the repair, and the one
this tree builds now, with it.

| what | before | after | the difference |
| --- | ---: | ---: | ---: |
| steps | 280375 | 280375 | 0 |
| findings | 1363 | 1309 | -54 |
| statements the frontend could not model | 5043 | 5043 | 0 |
| families | 14 | 14 | 0 |
| INDEX-OOB claims | 214 | 172 | -42 |

**THE STEPS ARE THE SAME ON BOTH SIDES, AND THAT IS THE POINT.** The repair
changes what the analyser SAYS about a program, not how many steps it takes to
read one: **280375** steps before and **280375** after. The statements the
frontend could not model are **5043** on both sides too. Every claim that
moved is a claim about a program the analyser read the same way both times.

## 3. THE CLAIM-LEVEL DIFFERENCE

| what | how many |
| --- | ---: |
| claims the repairs took back | 54 |
| claims the repairs made | 0 |
| claims the before run made | 1363 |
| claims the after run made | 1309 |

**THE KEY IS THE PLACE, NOT THE EVIDENCE.** A claim that is still made, with a
different evidence, is the same claim: counting a changed evidence as a gone
claim and an added one would report a change that did not happen. The repair
made **none**: every claim it silenced was a claim it could prove was wrong.

## 4. THE PROJECTS THAT ARRIVED

They are a LIST and not a single project, because the corpus moved three times
under this record: a record that named one of them would be wrong about the
others.

**`moonbit_Acunetix`.** A web scanner: a fetcher, a crawler with a guard, a
discovery step for robots and assets, a rules engine and a report that
aggregates and renders findings. It has a module manifest, and it is **25**
`.mbt` files.

| what | how many |
| --- | ---: |
| moonbit_Acunetix: .mbt files | 25 |
| moonbit_Acunetix: statements | 1171 |
| moonbit_Acunetix: steps | 1479 |
| moonbit_Acunetix: claims the before run made | 5 |
| moonbit_Acunetix: claims the after run made | 1 |
| moonbit_Acunetix: INTEGER-OVERFLOW claims | 1 |
| moonbit_Acunetix: claims the verdict calls true | 1 |
| moonbit_Acunetix: claims the verdict calls a false positive | 0 |

**`moonbit_BurpSuiteProfessional`.** A web scanner with an intruder engine. It
has a module manifest, and it is **21** `.mbt` files.

| what | how many |
| --- | ---: |
| moonbit_BurpSuiteProfessional: .mbt files | 21 |
| moonbit_BurpSuiteProfessional: statements | 801 |
| moonbit_BurpSuiteProfessional: steps | 2159 |
| moonbit_BurpSuiteProfessional: claims the before run made | 11 |
| moonbit_BurpSuiteProfessional: claims the after run made | 6 |
| moonbit_BurpSuiteProfessional: INFINITE-LOOP claims | 3 |
| moonbit_BurpSuiteProfessional: UNREACHABLE claims | 1 |
| moonbit_BurpSuiteProfessional: TAINT-INDEX claims | 1 |
| moonbit_BurpSuiteProfessional: INTEGER-OVERFLOW claims | 1 |
| moonbit_BurpSuiteProfessional: claims the verdict calls true | 6 |
| moonbit_BurpSuiteProfessional: claims the verdict calls a false positive | 0 |

**`moonbit_Checkmarx`.** A self-contained SAST subset with a rule engine, a
task store and a command line. It has a module manifest, and it is **14**
`.mbt` files -- and it is the project that grew: it had **10** when the
previous version of this document was measured, and **11** when the one before
that was.

| what | how many |
| --- | ---: |
| moonbit_Checkmarx: .mbt files | 14 |
| moonbit_Checkmarx: statements | 777 |
| moonbit_Checkmarx: steps | 1959 |
| moonbit_Checkmarx: claims the before run made | 26 |
| moonbit_Checkmarx: claims the after run made | 26 |
| moonbit_Checkmarx: RANGE-VIOLATION claims | 9 |
| moonbit_Checkmarx: TAINT-INDEX claims | 7 |
| moonbit_Checkmarx: INDEX-OOB claims | 5 |
| moonbit_Checkmarx: INTEGER-OVERFLOW claims | 5 |
| moonbit_Checkmarx: claims the verdict calls true | 12 |
| moonbit_Checkmarx: claims the verdict calls a false positive | 14 |
| moonbit_Checkmarx: claims the verdict calls a false positive | 0 |

**AND ALL THREE WERE ADJUDICATED, CLAIM BY CLAIM, AGAINST THE SOURCE.** The
adjudication is committed as data, in
`docs/qa/WORKBUDDY_ARRIVED_VERDICTS.json`, and the check re-counts it against
the claims the sweep made, so the counts above are re-derived and not typed.
**14 of the 33** claims they make now are false positives, and every one of the
thirty-three was read against its source and judged: a verdict is a judgement
and not a measurement, so it is committed as data, one entry per DISTINCT claim,
with the number of claims that entry covers and the reason that came from
reading the source.

**AND THE ONE CLAIM OF THE ARRIVED PROJECTS THE REPAIR DID NOT TAKE BACK IS
RIGHT TO KEEP.** `moonbit_Checkmarx`'s `INDEX-OOB` at `cli.mbt:41` reads
`args[index]`, where `index` is an `Int32` **parameter** that carries no
lower bound: the guard `index < args.length()` bounds it from above only, so
the read may be negative and the claim is true. Its evidence says
`index [-2147483648,2147483647] vs length [0,2147483647]` -- the index's lower
bound is below zero, which is the bucket whose index **may be negative** -- and
the repair does not touch that bucket, because a bound on the length says
nothing about the lower side of an index. It is still there, and it is right.

## 5. THE PROBES

| what | how many |
| --- | ---: |
| p1_expr_guard: claims | 0 |
| p2_while_guard: claims | 0 |
| p3_for_range: claims | 0 |
| p4_control_out_of_bounds: claims | 2 |
| p5_int32_operand: claims | 5 |
| p6_guarded_length: claims | 0 |
| p7_control_guarded_length: claims | 2 |

**THE FOUR DERIVED SHAPES MAKE NO CLAIM ANY MORE, AND THE THREE CONTROLS STILL
DO.** The probes are written out and analysed again on every run, and the
record says what they make: `p1_expr_guard`, `p2_while_guard`, `p3_for_range`
and `p6_guarded_length` are the four shapes whose index a guard bounds, and
they make **0** claims; `p4_control_out_of_bounds` (an index that really is
out of bounds), `p5_int32_operand` (the `INTEGER-OVERFLOW` shape) and
`p7_control_guarded_length` (the same length whose lower bound is above 0,
with an index that really is out of bounds) still make **2**, **5** and **2**.

## 6. THE CLAIMS THAT CHANGED

| the claim | what happened to it |
| --- | --- |
| INDEX-OOB moonbit_Acunetix/base/url.mbt:253 | the repair took it back |
| INDEX-OOB moonbit_Acunetix/base/url.mbt:254 | the repair took it back |
| INDEX-OOB moonbit_Acunetix/report/aggregate.mbt:66 | the repair took it back |
| INDEX-OOB moonbit_Acunetix/report/aggregate.mbt:67 | the repair took it back |
| TAINT-INDEX moonbit_ASLR/sim.mbt:247 | the repair took it back |
| TAINT-INDEX moonbit_ASLR/sim.mbt:255 | the repair took it back |
| TAINT-INDEX moonbit_ASLR/placer.mbt:88 | the repair took it back |
| TAINT-INDEX moonbit_ASLR/placer.mbt:90 | the repair took it back |
| TAINT-INDEX moonbit_ASLR/placer.mbt:91 | the repair took it back |
| INDEX-OOB moonbit_ASLR/cmd/main/main.mbt:24 | the repair took it back |
| INDEX-OOB moonbit_ASLR/sim.mbt:247 | the repair took it back |
| INDEX-OOB moonbit_ASLR/sim.mbt:255 | the repair took it back |
| INDEX-OOB moonbit_ASLR/placer.mbt:88 | the repair took it back |
| INDEX-OOB moonbit_ASLR/placer.mbt:90 | the repair took it back |
| INDEX-OOB moonbit_ASLR/placer.mbt:91 | the repair took it back |
| TAINT-INDEX moonbit_BurpSuiteProfessional/cmd/burp/main.mbt:65 | the repair took it back |
| INDEX-OOB moonbit_BurpSuiteProfessional/cmd/burp/main.mbt:65 | the repair took it back |
| INDEX-OOB moonbit_BurpSuiteProfessional/cmd/burp/main.mbt:66 | the repair took it back |
| INDEX-OOB moonbit_BurpSuiteProfessional/message/url.mbt:141 | the repair took it back |
| INDEX-OOB moonbit_BurpSuiteProfessional/message/url.mbt:188 | the repair took it back |
| TAINT-INDEX moonbit_CFFExplorer/pe/edit.mbt:109 | the repair took it back |
| INDEX-OOB moonbit_CFFExplorer/pe/edit.mbt:109 | the repair took it back |
| INDEX-OOB moonbit_CFFExplorer/cmd/main/main.mbt:319 | the repair took it back |
| INDEX-OOB moonbit_DependencyWalker/cmd/cli/cli.mbt:267 | the repair took it back |
| TAINT-INDEX moonbit_dmalloc/heap.mbt:529 | the repair took it back |
| INDEX-OOB moonbit_dmalloc/heap.mbt:529 | the repair took it back |
| INDEX-OOB moonbit_EDR/cmd/edrctl/main.mbt:32 | the repair took it back |
| INDEX-OOB moonbit_Ghidra/src/analysis/cfg.mbt:23 | the repair took it back |
| INDEX-OOB moonbit_Ghidra/src/analysis/cfg.mbt:42 | the repair took it back |
| INDEX-OOB moonbit_Ghidra/src/analysis/cfg.mbt:36 | the repair took it back |
| INDEX-OOB moonbit_Ghidra/src/analysis/cfg.mbt:44 | the repair took it back |
| INDEX-OOB moonbit_Ghidra/src/analysis/cfg.mbt:33 | the repair took it back |
| INDEX-OOB moonbit_Ghidra/src/analysis/dataflow.mbt:53 | the repair took it back |
| INDEX-OOB moonbit_Ghidra/src/analysis/functions.mbt:94 | the repair took it back |
| INDEX-OOB moonbit_Ghidra/src/analysis/functions.mbt:95 | the repair took it back |
| TAINT-INDEX moonbit_KuiwanCodeSecurity/sast-mbt/grammars/mcil/src/cil/cfg.mbt:182 | the repair took it back |
| INDEX-OOB moonbit_KuiwanCodeSecurity/sast-mbt/libs/dataflow/cfg.mbt:119 | the repair took it back |
| INDEX-OOB moonbit_KuiwanCodeSecurity/sast-mbt/grammars/mcil/src/cil/cfg.mbt:182 | the repair took it back |
| INDEX-OOB moonbit_PE-bear/cmd/main/main.mbt:15 | the repair took it back |
| INDEX-OOB moonbit_PE-bear/cmd/main/main.mbt:16 | the repair took it back |
| TAINT-INDEX moonbit_QiAnXin/store/store.mbt:268 | the repair took it back |
| TAINT-INDEX moonbit_QiAnXin/store/store.mbt:269 | the repair took it back |
| INDEX-OOB moonbit_QiAnXin/stats/stats.mbt:118 | the repair took it back |
| INDEX-OOB moonbit_QiAnXin/stats/stats.mbt:119 | the repair took it back |
| INDEX-OOB moonbit_QiAnXin/store/store.mbt:268 | the repair took it back |
| INDEX-OOB moonbit_QiAnXin/store/store.mbt:269 | the repair took it back |
| TAINT-INDEX moonbit_Sandboxie/sb_vfs/vfs.mbt:69 | the repair took it back |
| INDEX-OOB moonbit_Sandboxie/sb_vfs/vfs.mbt:69 | the repair took it back |
| INDEX-OOB moonbit_TCPDump/src/engine/demo.mbt:70 | the repair took it back |
| INDEX-OOB moonbit_Themida/themida.mbt:200 | the repair took it back |
| INDEX-OOB moonbit_Themida/themida.mbt:201 | the repair took it back |
| INDEX-OOB moonbit_Themida/themida.mbt:203 | the repair took it back |
| INDEX-OOB moonbit_Themida/themida.mbt:204 | the repair took it back |
| INDEX-OOB moonbit_Tracee/collector.mbt:37 | the repair took it back |

**EVERY CLAIM THE REPAIR TOOK BACK IS NAMED HERE, AND THE REPAIR MADE NONE.**
The table is the difference between the two sweeps, claim by claim, and the
check requires that it names every claim the measurement has and no claim it
does not.

## 7. WHAT THE PROBES MEASURE

Each probe is a shape the analyser has to get right, written out as a source
and analysed again on every run. The **controls** are the ones that say the
family is not dead: a repair that silenced the family would silence them too,
and they still fire.

| the probe | the shape | what it says |
| --- | --- | --- |
| `p1_expr_guard` | an EXPRESSION compared with a length | the guard bounds the index, so the read is inside the array: **0** claims |
| `p2_while_guard` | a WHILE guard over the length | `while i < pairs.length()` with `j = i - 1`: **0** claims |
| `p3_for_range` | a FOR over a range that ends at the length | `1..<arr.length()` with `j = i - 1`: **0** claims |
| `p4_control_out_of_bounds` | the CONTROL: an index that really is out of bounds | `arr[arr.length()]` is one past the last element, always: **2** claims |
| `p5_int32_operand` | an unbounded `Int32` operand | `i + 1` on a parameter that carries no range: **5** claims |
| `p6_guarded_length` | a length whose lower bound is ALREADY above 0 | the shape the old predicate could not name: **0** claims |
| `p7_control_guarded_length` | the CONTROL for that shape | the same length, and an index that really is out of bounds: **2** claims |

**AND THE PROBES ARE THE PROOF THAT THE REPAIR IS NOT A SILENCER.** The four
derived shapes make no claim and the three controls still do: the family is
alive, and what it says about a guarded index is what it always said about an
unguarded one.

## 8. THE REPAIR

| what | how many |
| --- | ---: |
| claims the repair took back | 54 |
| claims the repair made | 0 |
| INDEX-OOB claims the repair took back | 42 |
| TAINT-INDEX claims the repair took back | 12 |
| INDEX-OOB claims the before run made | 214 |
| INDEX-OOB claims the after run made | 172 |
| INDEX-OOB claims the repair took back from the open item's class | 28 |
| INDEX-OOB claims the repair took back from the shape the predicate could not reach | 9 |
| INDEX-OOB claims the repair took back whose length lower bound was already above 0 | 5 |
| INDEX-OOB claims the repair took back whose index may be negative | 0 |
| claims that remain a lower bound on the length would take back | 93 |
| claims that remain whose index came from the length | 0 |
| claims that remain whose length's lower bound is already above 0 | 16 |
| claims that remain whose index may be negative | 63 |
| claims that remain whose evidence is of another shape | 0 |
| steps the before run took | 280375 |
| steps the after run took | 280375 |

**WHAT THE REPAIR IS.** The index is **provably below the length**: the relation
carries the MARGIN -- how far below the length the value is at most -- and a
margin of one already puts the index inside the array. So when the analyser
reads `i < a.length()`, the index it guards is inside the array, and the claim
that it may not be is wrong. The repair carries the margin along the chain that
produces the value -- `n = xs.length()` says `n` is at most `len(xs)`, margin
zero; `for i in 0..<n` says `i` is at most `len(xs) - 1`, margin one; `j = i - 1`
says `j` is at most `len(xs) - 2`, margin two.

**WHAT IT TOOK BACK: 54 CLAIMS, 42 INDEX-OOB AND 12 TAINT-INDEX, AND NONE IT
MADE.** The `TAINT-INDEX` claims are the same shape seen from the taint side:
an index that untrusted input cannot choose, because a guard chose it.

**AND WHERE THE 42 INDEX-OOB CLAIMS IT TOOK BACK SAT: 28 from the class the
open item named, 9 from the shape the predicate could not reach, and 5 whose
length lower bound was already above 0 -- and NONE whose index may be
negative.** The repair is NOT a rise in the length's lower bound: it is the
index being provably below the length, so it reaches FURTHER than the class
the open item named. The bucket whose length's lower bound was already above 0
is reachable, and the bucket whose index may be negative is not: a bound on
the length says nothing about the lower side of an index, and the analyser's
own rule refuses to silence that one. This is the invariant the check asserts,
re-derived from the committed evidence.

**AND WHAT REMAINS IN THE CLASS IS NOT A FALSE POSITIVE.** **93 of the 172**
`INDEX-OOB` claims the corpus still carries are in the class the open item
named -- the length may be 0 and the index is not negative -- and the repair
left them alone, because a claim with no guard is not a claim about a program
that cannot reach the read: it is a claim about an array that really may be
empty. **16** are in the bucket whose length's lower bound is already above 0,
and **63** are claims whose index may be negative -- a bound on the length says
nothing about those, and the repair does not touch them.

**AND NOT ONE CLAIM THE REPAIR TOOK BACK WAS ONE WHOSE INDEX MAY BE NEGATIVE.**
That is the invariant the check asserts, and it is the one that matters: the
repair silences a claim when it can PROVE the read is inside the array, and
never on the strength of a class of claims that looks alike.
