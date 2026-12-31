# IFDS Phase 1 — the labelled, kill-exact taint engine

**Subject:** what changes in the analyser when the abstract layer's taint
becomes a *labelled* may-taint computed by a flow-sensitive fixpoint, and the
layer's blanket loop rule goes.

**Status:** Phase 1, SHIPPED in the source tree and PUBLISHED in 0.1.30. The
findings families, the report's sections and the CLI's flags are unchanged;
the taint's *meaning* and the *evidence* a taint finding carries are not.

**Date:** 2026-11-20. **Phase 0:** `docs/qa/IFDS_SPIKE.md` — the
measurement that asked whether this was worth doing. This document records
what was done, what it cost, and what it did not settle.

---

## 1. What Phase 1 is

Phase 0 measured two things on three corpora. The first: a flow-sensitive,
kill-exact, labelled fixpoint over the module's own CFG **loses no taint
sink** the abstract layer finds — 0 lost sinks on all three corpora **as it
stood then**. The layer has moved since, and §6.1 has the current numbers:
the two differ by **three** sites on doubleML, in the direction that says the
*fixpoint* lost them, and §8a.6 says why. The
second: the abstract layer's **blanket loop rule** — "a tainted loop
condition taints every number the condition reads" — puts a **false** claim
at every site it touches, because the number it taints is the loop's
*counter*, and the counter does not carry the bound's taint.

Phase 0's verdict was that the rule should be **replaced**, not deleted:
the rule was a coarse encoding of one true fact — *this loop's bound is
untrusted* — and deleting it would drop that fact along with the false
claim.

**What Phase 1 changed, in three parts.**

| # | The change | Where |
| --- | --- | --- |
| 1 | **Labels.** The taint is a *set of sources*, not a bit. A finding says which parameter was untrusted. | `src/app/abs.mbt` |
| 2 | **Kill-exactness.** The taint follows the assignments and is killed by them; the blanket rule is gone. | `src/app/abs.mbt` |
| 3 | **The counter/bound relation.** A number compared with another number is narrowed by it — the relation the blanket rule approximated, stated in the domain that can hold it. | `src/app/abs.mbt`, `refine_into` |

And two things the verification turned up:

| # | The change | Where |
| --- | --- | --- |
| 4 | **The CFG's merge node had no outgoing edge**, and a loop's back edge came from one branch arm only. | `src/app/cfg.mbt` |
| 5 | **The coverage line divided by the wrong universe** — the scanner's function count, which includes the test blocks the flow pass never looks at. | `src/app/report.mbt` |

---

## 2. Labels — the taint says what was untrusted

**Before.** `AbsCell` carried `t : TaintMode`, a three-valued mode:
`TClean`, `TMaybe`, `TTainted`. A finding said *"tainted value may reach an
array index"* and its evidence was the expression — `buffer[[0,0]]`. Neither
the message nor the evidence said **which** value was untrusted, so a reader
looking at a finding had to guess.

**After.** `AbsCell` carries `srcs : Array[String]` — the set of sources
the taint came from. A source is `param:<name>`. The join is a **union**,
and the union is **finite**: the set is a subset of the function's
parameters, so it grows to at most one entry per parameter and the widening
can never run away. That is the difference between this domain and the
interval domain beside it, whose bound goes to a million in either
direction.

The label reaches the reader in the message:

```
tainted value from parameter `user` may reach an array index / buffer offset
tainted value from parameters `a` and `b` may control an allocation size
```

**MEASURED on `riantr/moonbit_doubleML@0.164.64`:** **1,094 of 1,094** of the
layer's taint findings name their source. The 202 taint findings in the
same report that do **not** are the *dynamic* layer's — a different engine,
with its own (concrete) semantics, and out of Phase 1's scope.

---

## 3. The blanket rule, and what replaced it

### 3.1 The rule is gone

The rule was `implicit_abs_taint`: at a `while` head, when the condition was
tainted, every **number the condition read** was marked tainted. It was the
only reason `TMaybe` existed.

**The claim it made was false.** The tainted value is the loop's *bound*; the
number it tainted is the loop's *counter*; and the counter does not carry the
bound's taint. What the counter's *value* has is a **relation** to the
bound — and a relation between two numbers is not a taint.

### 3.2 What the rule cost, measured

**MEASURED on `riantr/moonbit_doubleML@0.164.64`, the full funnel run:**

| family | before | after |
| --- | ---: | ---: |
| `TAINT-INDEX` | 236 | **225** |
| `TAINT-ALLOC` | 869 | 869 |
| `RANGE-VIOLATION` | 1,403 | 1,403 |
| `INDEX-OOB` | 684 | 684 |
| `INTEGER-OVERFLOW` | 90 | 90 |
| `UNSUPPORTED` | 20 | 20 |
| `DIVISION-BY-ZERO` | 14 | 14 |
| **L2 findings in total** | **3,316** | **3,305** |

**11 findings went, and they were the rule's.** The Phase-0 spike named the
13 *sites* (file + line) at which the rule was the only source of the taint.
Eleven of them are gone. **Two survived — with a different label**, because
at those two sites the index carries a *real* taint as well: `rdd.mbt:2724`
and `rdd.mbt:2729`, where the counter `a` is derived from `lo`, which comes
from a binary search over `u_r.length()`. The rule was **adding** to a taint
that was already there; the label now says so:

```
rdd.mbt:2724  tainted value from parameter `u_r` may reach an array index / buffer offset
```

### 3.3 The honest claim survived

At **every one** of the 13 sites, the layer already reported the claim the
rule was a proxy for: an index **out of bounds**. That claim is in the
**value** domain, and it is still there:

| site | before | after |
| --- | --- | --- |
| `rdd.mbt:2724` | `TAINT-INDEX` + `INDEX-OOB` | `TAINT-INDEX` (labelled) + `INDEX-OOB` |
| `ps_processor.mbt:552` | `TAINT-INDEX` + `INDEX-OOB` | `INDEX-OOB` |

**The fixture proves it.** `fixtures/vuln_demo/lib.mbt:6` is
`copy_prefix(buffer : Array[Int32], len : Int32)` — the function the
repository exists to test. Before Phase 1 it carried a `TAINT-INDEX` whose
message was *"tainted value may reach an array index"* and whose evidence was
`buffer[[0,0]]`: no sign of what was untrusted. After Phase 1 it carries the
honest claim, `INDEX-OOB` — the counter's value may exceed the array's
length — and no tainted-index claim at all.

### 3.4 The counter/bound relation

The relation the rule approximated now exists where a relation between two
numbers can be held: the **value** domain. `refine_into` gained the case
`x < y` where **y is a variable** — the existing code narrowed a number
against a *constant* and against a *length*, and not against another
variable, so `while i < len` narrowed nothing at all.

The narrowing is sound: `x < y` with `y ≤ y.hi` gives `x ≤ y.hi − 1`, and
`x ≥ y` with `y ≥ y.lo` gives `x ≥ y.lo`. The arithmetic is done in 64 bits
and clamped back, because MoonBit's own arithmetic *wraps* — a bound that
wrapped would be a wrong bound, and a wrong bound downstream is a false
finding somewhere else.

---

## 4. The CFG defect the verification found

Phase 1's verification is the Phase-0 harness, re-run against the new layer.
The harness compares the layer with the flow-sensitive fixpoint, and the
comparison **failed at first** — for a reason that had nothing to do with the
taint.

**`build_cfg` disagreed with itself about where a block ends.** The `if`
handler sets `cur = m` — the **merge** node is the block's exit. The helper
that finds a loop body's exit node (`last_node`) went into one of the
**arms** instead. So:

* the **merge node had no outgoing edge at all** — a dead end in the middle
  of the block; and
* the **back edge of a loop whose body ends in an `if` came from one arm
  only**, so whatever the *other* arm assigned never reached the loop head.

The abstract layer walks the AST, so it was never affected — it joins the
two branches and then joins with the loop head, which is right. The **flow
fixpoint** walks the CFG, so it lost the assignment.

**MEASURED on doubleML:** the flow-sensitive fixpoint found **1,289** taint
sites after the fix and **1,286** before it. The two sites the layer had and
the fixpoint did not — `rdd.mbt:2724` and `rdd.mbt:2729` — are the
binary-search pattern, and they came back.

The same defect reached the report: the CFG's mermaid diagrams, the
unreachable-statement findings and the program slices are all built from
this CFG. The fix is in `src/app/cfg.mbt` — the `if` case of `last_node` is
gone, and the block's exit is the merge, as `emit_stmts` already said.

---

## 5. The coverage accounting

The report's CFG-coverage line divided by `stats.funcs` — the **scanner's**
function count, which includes the test blocks the flow pass never looks at.
On doubleML that said *"600 of 2,529 — the first 600 in file order; 1,929
functions had no CFG"*, when the flow pass was given **1,411** functions and
left **811** of them without a CFG.

The denominator is now the number of functions the flow pass was **given**
(`ReportInput.cfg_universe`), so the line says *"600 of 1,411 — the first 600
in file order; 811 functions had no CFG and can carry no CFG finding"*.

---

## 6. The measurements, after Phase 1

### 6.1 The lost-sink measurement

The Phase-0 harness's M1 check — *every taint site the layer found is also a
site the flow-sensitive fixpoint found* — now compares against the **plain**
fixpoint, the one with **no blanket rule**. Before Phase 1 it had to compare
against the spike's `with-rule` mode, because the layer carried the rule too;
that made the check **vacuous** for the claim that matters, since the rule
invents taint on both sides.

| corpus | L2 taint sites | fixpoint (plain) | fixpoint (with rule) | sites the rule added | **L2 sites the fixpoint did NOT find** |
| --- | ---: | ---: | ---: | ---: | ---: |
| `fixtures/` | 7 | 8 | 10 | 2 | **0** |
| doubleML 0.164.64 | 1,110 | 1,289 | 1,317 | 28 | **3** |
| published LunaFlow 0.1.29 | 11 | 41 | 71 | 30 | **0** |

**Two of the three corpora still lose no sink; the third now loses three —
to the fixpoint, not to the layer.** MEASURED (2026-11-20) on the tree of
the value-domain repair (§8a), the three are `TAINT-ALLOC|did_aggregation.mbt|202`,
`:203` and `:204`, and they are in the direction M1 reads as "a sink the
flow-sensitive fixpoint LOST": the layer finds them and the fixpoint does
not. Before the repair the layer found **1,094** sites on doubleML and the
fixpoint **1,289**, and M1 held; the repair brought **16** sites back, and
three of them are sites the fixpoint's model cannot reach (§8, and §8a.6).
The layer
is therefore **more complete** than the reference on that shape, and the
reference is no longer a complete reference — which is exactly what M1 says
when it fails.

The other direction — the one the phase was about — did not go backwards. The
fixpoint has **182** sites the layer does not have on doubleML (it had
**195**), and **30** on the published module (it had **29**; the extra one is
`src/app/conc.mbt:1841`, whose `cyc[min]` is provably in range because
`min` is 0 or an index of the loop that ends at `cyc.length()`).

### 6.2 The scale

| corpus | L2 | fixpoint (plain) | fixpoint (with rule) |
| --- | ---: | ---: | ---: |
| doubleML | **260 ms** | 278 ms | 283 ms |

### 6.3 The reports

| artefact | report | of A12 (512 KB) | trace | of A12 (64 MB) |
| --- | ---: | ---: | ---: | ---: |
| doubleML 0.164.64 | **392,644 B** | 75 % | 39,479,846 B | 59 % |
| static_analysis 0.5.0 | **153,203 B** | 29 % | 2,618,138 B | 4 % |
| `fixtures/vuln_demo` | 35,578 B | 7 % | 80,740 B | 0 % |

The recipe is the documented one — `--funnel --trials 4` and one slice each —
and the artefacts reproduce **byte-identically** under it: all three traces and
all three findings sidecars are identical on a re-run, and the reports differ
only in their wall time.

**The recipe had drifted, and this is where it is recorded.** The artefacts
committed earlier on 2026-11-20 were generated with the **default `--trials 8`**
instead of the documented `--trials 4`, so they no longer matched the recipe,
the doubleML trace had doubled to 69.6 MB, and the 64 MB ceiling had to be
raised to 96 MB to hold it. The artefacts are back on the documented recipe, the
trace is **37.6 MB**, and the ceiling is back to **64 MB**. The L2 is unaffected
by the trial count — it is an abstract layer — so the findings in this document
are the same either way; the L1's event counts are not, and the ones above are
the ones the recipe produces.

### 6.4 The analyzer on its own source

The analyzer is one of the modules it analyses, so its own source is a corpus
like any other, and Phase 1 shows up in it.

| tree | files | statements | L1 events | L2 findings | taint sinks |
| --- | ---: | ---: | ---: | ---: | ---: |
| the 0.1.29 release (`8e50769`) | 51 | 6,388 | 9,903 | 46 | 7 |
| the D1+D2 tree (`7e35063`) | 53 | 6,579 | 9,903 | **59** | 7 |
| the Phase-1 tree | 54 | 6,644 | 10,198 | **54** | 8 |
| the repaired tree | 102 | 15,895 | 1,153,750 | **167** | 29 |

The **59 → 54** is Phase 1: the blanket rule invented **five** findings on this
tree — four in `src/app/interp.mbt` and one in `fixtures/vuln_demo` — and they
are not in the 54. The **46 → 59** is D1+D2, and it is *not* Phase 1: the EVA's
family-by-file distribution is **identical** between the D1+D2 tree and the
Phase-1 tree, 41 findings in both, the same 41 at the same places. That was
settled by building both trees side by side (`git worktree`) and diffing their
§5.3 tables, because the tempting conclusion — that the CFG repair had started
inventing `INDEX-OOB` findings — is **false**: reverting the CFG repair alone
leaves the count at 41, and reverting the three `abs.mbt` changes alone leaves
it at 41 as well.

The **54 → 46** is the value-domain repair recorded in §8: the eight false
positives in `family_count_table` are gone, the two in `conc.mbt` are gone, and
three new files (the lockstep scan and two whitebox test files) are new source.
The EVA's own count on this tree reads **32** findings, **14** of them under
`src/`.

**AND THE LAST ROW IS A LIVE ROW, SO IT HAS MOVED SINCE.** The three rows above it
are measurements of *named commits* — `8e50769`, `7e35063`, the Phase-1 tree —
and they are history. The last row is **this** tree, and it reads **118** L2
findings and **17** taint sinks rather than the **46** and **45** this paragraph
records, because three later releases added source and repaired the dynamic
layer's blanket loop rule. The **45 → 16** is that repair: the dynamic layer used
to taint every number a tainted loop condition read, so a counter compared with a
tainted bound was tainted and every index under it fired `TAINT-INDEX` — and the
value it observed for the counter was **0, 1, 2, …**. The L2 had already lost
that rule in Phase 1; the L1 kept it until the 0.1.41 release. `docs/qa/OPENSSH_REPORT.md`
has the measurement.

**AND IT MOVED AGAIN FOR THE QA ROUND OF 2026-12-06**: the tree that reads the
markdown corpus added three files, and the abstract layer's gap guard took one
false claim away. `docs/qa/MARKDOWN_REPORT.md` §4.1 has the measurement.

**AND THE LIVE ROW IS THIS TREE** (`102 files, 15,895 statements, 1,153,750 L1
events, 167 L2 findings, 29 taint sinks`): the round that answers the
causalnex QA added one test file, the relation helpers, the call-site premise
summary and the §5.10 bound with its wbtest, and the L2 count did not move —
the round changes verdicts and suppression, not how many L2 claims the
abstract layer makes on this source. The round that answers the openssl QA
(round 11) then added `src/app/classify.mbt` and `src/app/qa_round11_wbtest.mbt`
(94 -> 96 files, 14,396 -> 15,028 statements) and the typed-int/bitwise model
moved the L2 count 136 -> 181. The round that answers the causalnex QA a
second time (round 12) adds `src/app/qa_round12_wbtest.mbt` and turns the CFG
default to all 1,127 functions (96 -> 97 files, 15,028 -> 15,259 statements);
the L2 count stays 181, the dead-code count moves 0 -> 3 and the taint sinks
31 -> 29 (S2 retires the observed-in-range `TAINT-INDEX-RANGE` finding).
The round that puts the QA tool's name and version in every output file name
(round 13) adds `tool_version()` and `tool_tag()` in `src/command/command.mbt`
(15,259 -> 15,261 statements, events 1,115,536 -> 1,115,542, cfg 1,127 ->
1,129 of 1,129); every finding count stays as round 12 left it.
The round that answers the moonbit_doWhy QA (round 14) adds
`src/app/qa_round14_wbtest.mbt` and moves the cluster grouping out of
`report.mbt cluster_table` (41 `INDEX-OOB` claims) into the new shared
`report.mbt finding_clusters` (27 `INDEX-OOB` claims): 97 -> 98 files,
15,261 -> 15,438 statements, 1,739 -> 1,745 functions, events 1,115,542 ->
1,116,381, steps 286,340 -> 286,558, range_vars 639 -> 646, cfg 1,129 ->
1,131 of 1,131, and the L2 count 181 -> 167 (-14); the dead, unreachable,
infinite-loop and taint-sink counts stay 3 / 1 / 3 / 29.
The round that answers the tesseract and moonbit_openssl QA notes (round 15)
adds `src/app/digest.mbt` and `src/app/qa_round15_wbtest.mbt`: 98 -> 100
files, 15,438 -> 15,674 statements, 1,745 -> 1,758 functions, events
1,116,381 -> 1,118,212, steps 286,558 -> 287,119, range_vars 646 -> 675,
cfg 1,131 -> 1,138 of 1,138, and the L2 count 167 (unchanged); the dead,
unreachable, infinite-loop, taint-sink and findings counts stay 3 / 1 / 3 /
29 / 358.
The round that answers the LunaPack QA (round 16) adds
`src/app/qa_round16_wbtest.mbt` and the module-boundary, coverage and
gate-policy code in `model.mbt`, `scan.mbt`, `ffi.mbt`, `policy.mbt`,
`report.mbt` and `command.mbt`: 100 -> 101 files, 15,674 -> 15,861
statements, 1,758 -> 1,780 functions, events 1,118,212 -> 1,153,462, steps
287,119 -> 291,180, range_vars 675 -> 683, cfg 1,138 -> 1,151 of 1,151, and
the L2 count 167 (unchanged); the dead, unreachable, infinite-loop,
taint-sink and findings counts stay 3 / 1 / 3 / 29 / 358 (test excluded
29 -> 31).
The round that answers the WorkBuddy QA (round 17) adds
`src/app/qa_round17_wbtest.mbt` (nine tests) and the `is_empty()` guard
refinement plus the `refine_array_length` `OpEq` intersection in `abs.mbt`:
101 -> 102 files, 15,861 -> 15,895 statements, 1,780 -> 1,791 functions,
events 1,153,462 -> 1,153,750, steps 291,180 -> 291,227, cfg 1,151 -> 1,153
of 1,153, and the L2 count 167 (unchanged); the dead, unreachable,
infinite-loop, taint-sink and findings counts stay 3 / 1 / 3 / 29 / 358
(test excluded 31).
`docs/qa/STATUS_2026-12-13.md` §21, §22, §23, §24, §25, §26, §27 and §28 have the measurements.

The `git worktree` of the 0.1.29 release also **reproduced the README's
committed self-scan row exactly** — 51 files, 6,388 statements, 9,903 events,
46 L2 findings, 0 dead, 7 taint sinks, 2 / 1 / 3 VCs — which is what says the
new row was measured with the same recipe and not a different one.

**A README sentence was wrong because of this.** The Verification section said
the evolved value analysis "reports **exactly one** finding on LunaFlow's own
tree". It reported **32** at the 0.1.29 release and reports **41** now, 23 of
them in `src/`. The sentence is a 0.1.14-era figure that had been carried
forward as a present-tense claim; it is now stated with its date and its
measured value.

---

## 7. The assertions, and that they can fail

`src/app/taint_labels_wbtest.mbt` holds **10** assertions. Five of them pin
what Phase 1 *added*; five pin what it must *not* break.

The five that pin the new claims **fail on the pre-Phase-1 semantics** —
measured by reverting the three changes in `src/app/abs.mbt` and running
them:

| assertion | pre-Phase-1 |
| --- | --- |
| a tainted index names the parameter it came from | **fails** |
| a tainted allocation size names the parameter it came from | **fails** |
| a finding names every parameter that reached it | **fails** |
| a loop counter is not tainted by the bound it is compared against | **fails** |
| a counter is bounded by the number it is compared against | **fails** |

The other five — the kill, the re-bound variable, the honest out-of-bounds
claim, and the two families — hold on **both** sides by design: they are the
regression guards, and they are what says that Phase 1 did not change what
the tool claims, only what it can prove about the claim.

---

## 8. What is NOT settled

This section used to list three **defects** as open. They were root-caused
and repaired on 2026-11-20 — §8a says what each was, what it cost, and what
the repair was. What is left here is a scope statement, a measurement the
phase deliberately left alone, a release obligation, and one limit that was
characterised while the three defects were being repaired.

* **The fixpoint is not the layer.** Phase 1 did **not** replace the
  abstract layer's walk with a CFG worklist. The layer's own walk is already
  a join-based fixpoint at the loop heads, and the measurement says the two
  agree on every sink; replacing it would be a rewrite with no measurable
  gain. The CFG fixpoint remains the **reference** the layer is measured
  against. (They no longer agree on every sink: §6.1 has the three sites
  where the layer is the more complete of the two.)
* **The L1 still has its implicit flow.** The dynamic layer marks the
  numbers a tainted loop condition reads as tainted. That is a different
  engine with different semantics — it reports what it *observed* — and
  Phase 1 left it alone.
  **— CLOSED IN 0.1.41.** The rule is gone: the counter is not one of the
  tainted values, the **BOUND** is, and the repair is the same split this
  phase made in the abstract layer — the counter's VALUE is bounded by the
  bound, so the index MAY be out of bounds, and the abstract layer says so
  in its value domain. MEASURED on `riantr/moonbit_openssh@0.2.4`: **500**
  rows removed, of which **490** sat at sites where the abstract layer makes
  no tainted-index claim at all — the dynamic layer had invented them — and
  **10** at sites where its claim survives and is **stronger**, because it
  names the parameter where the one that went away warned about a range.
  The pins are in `src/app/loop_taint_wbtest.mbt` and `src/app/ipc_test.mbt`,
  and `scripts/qa/loop_taint_falsify.mjs` proves each of them can go red.
* **The length of a container inherits the container's CONTENT taint.** The
  layer propagates a container's element taint to its **length**, and the
  length is not a function of the elements' values. That is the same shape
  as the blanket loop rule Phase 1 removed — "the tainted value is the bound,
  and the counter does not carry the bound's taint"; here the tainted value
  is the *element* and the count does not carry the element's taint.
  MEASURED: the propagation makes a **provably constant** size look tainted
  — `let a = [user]; Array::make(a.length(), 0)` has a size of `[1,1]` — and
  the finding refuted itself; that case is guarded now (§8a.4), so the layer
  makes no claim its own value domain can refute. What is left is the case
  the value domain **cannot** refute: at the three doubleML sites of §6.1
  the size is `top`, the claim is a *may*-claim, and it is **true** — the
  count of distinct event times is a function of the tainted inputs — but
  the layer cannot PROVE it, and the fixpoint cannot see it either. The
  honest repair is to separate the taint that reached a container's **size**
  from the taint that reached its **contents**, which is a change to the
  value domain with a published-interface cost (`AbsVal`'s `AArr` would have
  to carry the size's taint) and is **not** made here.
  **— CLOSED IN 0.1.31 (the abstract layer) AND 0.1.41 (the dynamic layer).**
  Phase 2 made that change: `AbsVal`'s `AArr` carries the **size's** taint
  and the cell carries the **contents'**, and a string's length takes the
  string's own taint, because a string's length is a function of its bytes.
  The dynamic layer kept the old rule until 0.1.41, and this release gave it
  the same split — `GROUND TRUTH 2` and `GROUND TRUTH 3` of
  `src/app/ifds_spike_wbtest.mbt` need the string's half, and nothing needs
  the array's.
* **This was published in 0.1.30.** The published `.mbti` changed (see
  below), and the release notes declare it: the README's "What changed in
  0.1.30" carries the before/after table, and `AbsCell::new`'s second
  argument is `Array[String]` where it was `TaintMode`. The phase document
  alone would not have reached a consumer — it lives under `docs/qa/` and
  does not travel with the version, while the registry froze the 0.1.30
  README page at publish time, so the declaration reached the next
  release's page.

---

## 8a. The three defects this section listed, and what they were

This section used to list three open defects: the boolean literal that
pruned a loop (**D3**), the EVA's inability to relate two arrays' lengths,
and the **12 allocation sites** the fixpoint had and the layer did not. All
three were **root-caused and repaired** on 2026-11-20, and the measurement is
below. The repairs are in `src/app/abs.mbt` (the value domain),
`src/app/relation.mbt` (the relations), `src/app/lockstep.mbt` (a new file:
the function-level scan) and `src/app/eva.mbt` (the per-function facts).

A **fourth** defect turned up while the three were being repaired; it is in
§8a.4, and §8a.6 says what the repair did to the M1 measurement.

### 8a.1 The boolean literal was not exact — this was D3, and it was all three

`AbsVal`'s `ABool(t, f)` means "CAN be true" and "CAN be false". Every
construction of it in `abs.mbt` follows that reading — the comparisons, the
conjunction, the disjunction and the negation all swap or combine the two
flags correctly — **except the literal**, which built `ABool(b, b)`.

For `true` that was harmless. For `false` it was a **contradiction**: a value
that can be neither true nor false. And a contradiction propagates:

* `!flag` on it could not be true either, so `if !found { ... }` was
  **pruned**, and everything the branch assigned was lost;
* `while attempt < max_attempts && !succeeded` could not be true, so the
  **loop body was never analysed**;
* `if !succeeded { abort(...) }` reported **both** branches as unreachable,
  and returned an **empty** state — wiping every binding made before it.

**MEASURED (2026-11-20) on `riantr/moonbit_doubleML@0.164.64`:** the defect
cost two real sinks in `did_aggregation.mbt` (lines **229** and **231**), and
it made the layer claim both branches of one `if` unreachable in
`riantr/moonbit_static_analysis@0.5.0`'s `moonfiles.mbt` (line 1142). The
repair is one line — `EBool(b) => AbsCell::new(ABool(b, !b), [])` — and the
assertions that pin it are in `src/app/bool_literal_wbtest.mbt` (**6** of
them; **all 6 fail** when the repair is reverted, and all 6 pass when it is
restored).

**And the "12 allocation sites" were the same defect.** The spike's
attribution counts the sites the fixpoint has and the layer does not, by
cause; the `alloc` cause reads:

| tree | `alloc` cause |
| --- | ---: |
| the 0.1.29-era spike | 12 |
| the Phase-1 tree | 12 |
| the repaired tree | **1** |

The allocations the layer could not see were the ones **inside the pruned
loop bodies** — `apo.mbt:606`, `irm.mbt:801`, `iivm.mbt:895`,
`pliv.mbt:613`, `plpr.mbt:135` and `did_aggregation.mbt:202`, and their
siblings. The same repair brought **14** `TAINT-ALLOC` findings back on
doubleML.

### 8a.2 The EVA could not relate two arrays' lengths

`family_count_table` in `src/app/report.mbt` pushes `codes` and `counts` in
lockstep, so `counts.length()` is always `codes.length()`, and every
`counts[at]` in it is in range. The layer reported **8** `INDEX-OOB` findings
there, and the paired fixture showed it could not tell the safe shape from
the unsafe one: `safe_counts` (lockstep) and `unsafe_counts` (`counts` never
grows) produced the same two findings.

**The repair is four things, all of them in the value domain:**

1. **The length-equality relation** (`src/app/lockstep.mbt`,
   `src/app/relation.mbt`). Two arrays pushed in the **same statement list**,
   **once each**, with no other resize and no `return`/`break`/`continue` in
   that list, have the same length. The relation is established when the two
   are bound with the **same known length**, and it is dropped when either is
   rebound.
2. **The bound is inherited** (`inherit_length_bound`). `at = j` gives `at`
   the value `j` has, so a bound below `j` is a bound below `at`. Without it
   the bound was lost at the assignment.
3. **A smaller index is still below the length** (`index_is_bounded_by`). `j - 1`
   is below `j`, so a bound below `j` is a bound below `j - 1`.
4. **The relation survives the loop's join** (`prune_length_bounds`). The index
   keeps the value it had before the loop when the loop never ran, so the
   relation holds after the loop when that value is below the length too — and
   a **negative** index is below every length, because a length is never
   negative.

**MEASURED (2026-11-20):** the eight findings in `family_count_table` are
gone, and so are two more in `conc.mbt` (`min` really is below
`cyc.length()`) and one in `ifds_tabulate` (`work_fact` and `work_node` are
parallel worklists). On doubleML three `INDEX-OOB` findings went, and all
three were checked against the source and were wrong: two of them are reads a
short-circuiting guard means never happens, and the third is an index that is
provably inside the array. The paired fixture now **tells the two shapes
apart**: `safe_counts` reports nothing, `unsafe_counts` reports its one true
finding. The assertions are in `src/app/lockstep_wbtest.mbt` (**5**), and
each mechanism is falsifiable on its own — reverting the relation fails one
assertion, reverting the inheritance fails two, reverting the subtraction
rule fails one.

### 8a.3 The short-circuit was not modelled

`&&` and `||` short-circuit in MoonBit, and the layer evaluated **both**
sides in the same state. So `acc[acc.length() - 1]` was read in a state the
guard had already ruled out — the array was empty, so the index was exactly
minus one, and the finding said the access was **provably** out of bounds: a
claim about a read that never happens. The repair evaluates the right side in
the state the left side's refinement gives.

**MEASURED (2026-11-20):** two such findings went on doubleML
(`did_cs.mbt:118` and `:125`). The evidence for this one is the corpus, not
a unit fixture: the shape needs the whole function around it — the array that
stays empty, the loop over a parameter and the second array beside it.

### 8a.4 A size that is provably constant is not a size untrusted input chose

The allocation rule fired on the taint of the size expression, and the
length of a container inherits the container's **content** taint — so an
array holding one tainted element had a "tainted" length, and the layer said
a tainted value may control the size that length became. The size was
provably **1**: the array holds one element, whatever that element is.

**MEASURED (2026-11-20):** the finding refuted itself. It read

> tainted value from parameter `user` may control an allocation size
> — evidence `Array.make([1,1])`

`[1,1]` is the size's own interval: the size is 1, so no tainted value can
control it. The layer was making a claim its own value domain disproved,
which is the same standard the short-circuit repair (§8a.3) applied to a
claim about a read that never happens.

The repair is the same reasoning the `TAINT-INDEX` rule already uses: an
index that is provably inside the array it indexes is not an offset that
untrusted input chose, so it is not reported. A size whose interval is a
singleton is not an allocation size untrusted input chose, so it is not
reported either.

The assertions are in `src/app/alloc_rules_wbtest.mbt` (**2** new ones, and
they are falsifiable: with the guard reverted the first one fails and the
other 263 pass). The guard is also **free**: the three committed artefacts
have **zero** tainted allocations whose size interval is a singleton, so all
three findings sidecars are **byte-identical** before and after it
(`reports/`).

What the guard does NOT settle is the propagation itself, which §8 records
as still open.

### 8a.5 What the repair cost

| measurement | before | after |
| --- | ---: | ---: |
| doubleML L2 findings | 3,305 | **3,321** |
| doubleML L2 steps | 167,211 | **185,766** |
| static_analysis L2 findings | 190 | **188** |
| this tree's L2 findings | 54 | **46** |
| this tree's EVA findings | 41 | **32** |
| committed artefacts changed by the constant-size guard (§8a.4) | — | **0** |

The step count is the deterministic measure: the repair analyses the loop
bodies the defective literal used to prune, and that is **more** work by
design. The wall clock is machine-dependent — the same tree measured 8.4 s,
10.1 s and 17.6 s for the *previous* commit's tree in one session, and the
repaired tree read 13.2 s and 16.0 s for doubleML in another — so the
table in the README is the committed artefact's own `elapsed_ms`, and the
comparison that counts is the step count.

### 8a.6 What the repair did to the M1 measurement

The repair made the layer **more complete**, and M1 is a check on the
**reference**, so the check moved. MEASURED (2026-11-20), the spike over
doubleML, on the tree before the repair and on the tree after it:

| | before the repair | after |
| --- | ---: | ---: |
| L2 taint sites | 1,094 | **1,110** |
| sites the fixpoint has and the L2 does not | 195 | **182** |
| ... of which the L2's allocation rule did not fire | **12** | **1** |
| sites the L2 has and the fixpoint does not | **0** | **3** |
| M1 over doubleML | **PASS** | **FAIL** (3 sites) |

The first two rows are the repair working: the allocation rule fires at
**13** more sites, and the twelve it could not fire at are down to **one**.
The last row is the cost: the layer now finds **16** sites it did not, and
three of them are sites the fixpoint's model does not reach — the container
whose length carries its content's taint (§8). So the fixpoint is no longer
a complete reference, and M1 says so.

**This is the harness doing its job, not a regression.** M1 exists to catch
"a sink the flow-sensitive fixpoint LOST", and the fixpoint lost three. The
harness is **not** weakened: it still fails on doubleML, it still passes on
the other two corpora, and the three sites are named in §6.1. What the
release gate runs is the harness over the **fixture** corpus, where M1 still
holds (§6.1).

The published LunaFlow corpus moved too, in the other direction: the L2
found **12** taint sites there before the repair and **11** after, and the
site that went is `src/app/conc.mbt:1841` — `cyc[min]`, where `min` is 0 or
an index of the loop that ends at `cyc.length()`, so the access is provably
in range. It was a false positive, and the repair removed it.

---

## 9. The published interface

Phase 1 changes the published surface of the `app` package:

| before | after |
| --- | --- |
| `pub struct AbsCell { v : AbsVal, t : TaintMode }` | `pub struct AbsCell { v : AbsVal, srcs : Array[String] }` |
| `pub fn AbsCell::new(AbsVal, TaintMode) -> Self` | `pub fn AbsCell::new(AbsVal, Array[String]) -> Self` |
| `pub(all) enum TaintMode { TClean, TMaybe, TTainted }` | **removed** |
| `pub fn TaintMode::{code, equal, join, not_equal}` | **removed** |
| `pub(all) struct ReportInput { … abs_universe : Int32 }` | `… abs_universe : Int32, cfg_universe : Int32` |

`TaintMode` is gone because the taint is a set of sources and a mode is not
one. `AbsCell` and `AbsState` have **private** fields, so a consumer can
build an `AbsCell` but cannot read it — the practical break is
`AbsCell::new`'s second argument and the disappearance of `TaintMode`.

---

## 10. Reproduce

```sh
# The measurement, over the fixture corpus (this is the one CI runs).
node scripts/qa/ifds_spike.mjs --corpus fixtures --label fixtures

# ... and over the two fetched corpora.
moon fetch riantr/moonbit_doubleML --no-update
node scripts/qa/ifds_spike.mjs --corpus .repos/riantr/moonbit_doubleML/0.164.64 --label doubleML

moon fetch riantr/LunaFlow --no-update
node scripts/qa/ifds_spike.mjs --corpus .repos/riantr/LunaFlow/0.1.29 --label lunaflow

# The falsification: revert the three Phase-1 changes and watch the
# assertions fail.
node _build/qa/falsify_phase1.mjs break
moon test src/app --target native -f "phase1*"
node _build/qa/falsify_phase1.mjs restore
```
