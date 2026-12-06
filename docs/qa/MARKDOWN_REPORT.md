# The markdown report -- what was reported, what was measured, and what was adjudicated

**Date:** 2026-12-06.
**Corpus:** `riantr/moonbit_markdown@0.1.5` -- **39** `.mbt` files, **420**
functions, **4,476** statements, **6** packages.
**Corpus HEAD:** `9444100` ("State the bound every index read needs, and move
to 0.1.5").
**Toolchain:** `moon 0.1.20261126` (ccd306a, 2026-11-26), Windows 11.
**Tool:** this tree, at `8ea8e0c` plus the three repairs of section 4.

This is the record of a report that came from **outside** this project:
someone pointed the published analyser at a module and read its output.

The report said: **176 claims, 0 real defects**, 100% of files parsed, level 3,
42,590 steps against a 100,000 budget, stopped-by=none, and dead code 0,
unreachable 0, infinite loop 0 -- with a six-row table of families.

**THE HEADLINE NUMBER IS A VERSION'S OUTPUT, AND THE VERSION IS NOT THE
CURRENT ONE.** The 176 and the 124 are what **LunaFlow 0.1.35 to 0.1.40**
produced on this corpus. The published **0.1.42** produces **267** claims and
**94** taint claims on the same corpus, and this tree -- after the three
repairs of section 4 -- produces **248**. Every number in the report that was
reproduced is reproduced; the two that are not are the two that carry a
version with them, and section 2 says which version carries each.

**AND TWO OF THE SIX FAMILIES WERE FALSE POSITIVES OF THIS ANALYSER.** The
**17** `FFI-TARGET-MISMATCH` claims and the **2** `INFINITE-LOOP` claims were
this analyser's own bugs, and both are repaired here. The **0 real defects**
verdict of the report survives the repairs unchanged -- the repairs REMOVE
false claims, they do not add true ones.

The measurements below are reproducible:

```sh
# the corpus, at the commit the report was made against
git -C D:/src/MiniMax/Projects/MoonBit/moonbit_markdown worktree add \
  D:/src/MiniMax/Projects/MoonBit/moonbit_LunaFlow/_build/qa/markdown_head 9444100

# this tree's build, over that corpus
moon build src/cli --target native
_build\native\debug\build\src\cli\cli.exe analyze \
  --dir _build/qa/markdown_head --out _build/qa/markdown_fixed_head --funnel --quiet

# every number in this document, recomputed from the artefacts
node scripts/qa/markdown_measure.mjs
```

---

## 1. What was reported, and what the measurement says

| the report | the measurement | the verdict |
| --- | ---: | --- |
| **176** claims | **248** on this tree; **267** on the published 0.1.42; **176** on 0.1.35 to 0.1.40 | **REPRODUCED, WITH A VERSION** -- the 176 belongs to 0.1.35 to 0.1.40 |
| **0 real defects** | **0 real defects**, and **19** of the claims were false ones | **TRUE** -- and the verdict survives the repairs |
| 100% of files parsed | **39** of **39** files read; **4,476** of **4,667** statements parsed (**95.9%**) | **TRUE, WITH THE OTHER HALF OF THE SENTENCE** -- the file count is 100%, the statement count is not |
| level 3 | **3** | **REPRODUCED** |
| **42,590** steps | **42,590** | **REPRODUCED** |
| against a **100,000** budget | **100,000** (`DEFAULT_MAX_TOTAL_STEPS`), **2.35x** headroom | **REPRODUCED** |
| stopped-by=none | no package spent its budget; **315** functions entered | **REPRODUCED** |
| dead code **0** | **0** | **REPRODUCED** |
| unreachable **0** | **0** | **REPRODUCED** |
| infinite loop **0** | **0** | **REPRODUCED** -- but the number was **2** on the published 0.1.42, and both of those two were false |
| `TAINT-INDEX` / `-RANGE` = **124** | **94** on 0.1.42 and on this tree; **124** on 0.1.35 to 0.1.40 | **REPRODUCED, WITH A VERSION** |
| `INDEX-OOB` = **27** | **27** | **REPRODUCED** |
| `FFI-TARGET-MISMATCH` = **17** | **17** on 0.1.42; **0** after the repair | **TRUE, AND ALL SEVENTEEN WERE FALSE** -- section 4.3 |
| `BUDGET-EXCEEDED` = **5** | **5** | **REPRODUCED** -- and the verdict on all five is `unknown`, which is the point of the family |
| `INFINITE-LOOP` = **2** | **2** on 0.1.42; **0** after the repair | **TRUE, AND BOTH WERE FALSE** -- section 4.1 |
| `NONE-DEREF` = **1** | **1** | **REPRODUCED** -- and the one claim is false, section 3.9 |

### 1.1 "100% of files parsed" and the 191 statements it does not mention

The report's own summary says `files: 39` and the analyser read **39** of the
**39** `.mbt` files the corpus holds: the file count is complete. The
**statement** count is not, and the same summary says so:
**4,476** statements parsed and **191** unsupported, which is **95.9%**.

The 191 are `match` expressions: the frontend does not model `match` arms
(`src/app/parser.mbt`), so each one is folded into the statement it belongs
to. **That gap is the cause of defect A below** -- an arm the parser cannot
see is an arm whose `break` the analyser cannot see -- so it is not a
footnote here, and this document does not treat it as one.

---

## 2. The 176 and the 124 are 0.1.35 to 0.1.40

The report's two headline numbers are the ones that did not reproduce on the
published tool, so they were MEASURED against every published version of
this analyser. One scan per version, same corpus, same flags:

| the version | the claims | the taint claims | the steps | `INTEGER-OVERFLOW` | `INVALID-CAST` |
| --- | ---: | ---: | ---: | ---: | ---: |
| 0.1.30 to 0.1.34 | **131** | **79** | 26,489 | 0 | 0 |
| **0.1.35 to 0.1.40** | **176** | **124** | 42,590 | **0** | **0** |
| 0.1.41 | **146** | **94** | 42,590 | 0 | 0 |
| 0.1.42 | **267** | **94** | 42,590 | **119** | **2** |
| this tree | **248** | **94** | 42,590 | **119** | **2** |
| 0.1.29 and older | no finding set | -- | -- | -- | -- |

**SIX versions give 176 and 124**, and they are 0.1.35, 0.1.36, 0.1.37,
0.1.38, 0.1.39 and 0.1.40. The report's family table is ALSO that
version's: `TAINT-INDEX` 103, `INDEX-OOB` 27, `TAINT-INDEX-RANGE` 21,
`FFI-TARGET-MISMATCH` 17, `BUDGET-EXCEEDED` 5, `INFINITE-LOOP` 2,
`NONE-DEREF` 1 -- **176** in total, **124** of them taint.

**THE ARITHMETIC OF THE DIFFERENCE IS WORTH WRITING DOWN**, because it says
where the version boundary is and what is on each side of it:

```
  267   the published 0.1.42, over this corpus
- 119   INTEGER-OVERFLOW, a family 0.1.41 and earlier did not have
-   2   INVALID-CAST, the other one
= 146   what 0.1.41 gives
+ 30   the taint the 0.1.35 to 0.1.40 taint analysis found and 0.1.41 lost
= 176   what the report was made against
```

The 30 are real findings that a later release stopped making, and they are
NOT in this tree's output either: 0.1.41 lost them and this tree has not
got them back. **AND THE 30 ARE NAMED BY THE LAYER THAT MADE THEM**: the
**dynamic+symbolic** layer's taint claims went from **70** `TAINT-INDEX` and
**21** `TAINT-INDEX-RANGE` to **51** and **10**, while the **L2-abstract**
layer's **33** `TAINT-INDEX` claims are the same in every version from 0.1.35
to 0.1.42. So the change at 0.1.41 was in the DYNAMIC layer's taint claims,
and this round did not find out why. **That is a finding about the tool that
this round does not close**, and section 7 says so.

**THE VERSIONS 0.1.29 AND OLDER HAVE NO FINDING SET AT ALL.** Their scan
directories hold a report, a summary and a trace, and **no sidecar**: the
scan did not produce a finding set for them. The summary that IS there
carries the numbers of a scan that did not finish, so this document publishes
nothing for those versions. They are **UNKNOWN**, not zero.

---

## 3. The families, one by one

### 3.1 The family table

The published **0.1.42** over this corpus, and this tree over the same
corpus:

| family | 0.1.42 | this tree | what the repair did |
| --- | ---: | ---: | --- |
| `INTEGER-OVERFLOW` | 119 | **119** | -- |
| `TAINT-INDEX` | 84 | **84** | -- |
| `INDEX-OOB` | 27 | **27** | -- |
| `FFI-TARGET-MISMATCH` | 17 | **0** | **removed**, section 4.3 |
| `TAINT-INDEX-RANGE` | 10 | **10** | -- |
| `BUDGET-EXCEEDED` | 5 | **5** | -- |
| `INVALID-CAST` | 2 | **2** | -- |
| `INFINITE-LOOP` | 2 | **0** | **removed**, section 4.1 |
| `NONE-DEREF` | 1 | **1** | -- |
| **total** | **267** | **248** | **19 removed** |

The abstract layer's own findings went from **184** to **182**, and the
**42,590** steps did not move at all.

### 3.2 `INTEGER-OVERFLOW` -- 119 claims about the TYPE, not about the program

Every one of the 119 has the same shape: `result [X,Y] vs type
[-2147483648,2147483647]`, and there are only **27** distinct evidence
strings among them. The width of the result interval says how wide the
OPERAND was, and the widths fall into three bands:

| the operand's range | the claims |
| --- | ---: |
| the type's own range | **106** |
| the type's non-negative half | **7** |
| the difference of two type ranges | **5** |
| another shape | **1** |

**THE PROBE.** The family was measured on a corpus that says what the operand
is -- `let x = 1; x + 1` against `x + 1` on a parameter:

| the function | the claims |
| --- | ---: |
| `bounded` -- `let x = 1; x + 1` | **0** |
| `unbounded` -- `x + 1`, `x` a parameter | **1** |
| `twice` -- `x + x` | **1** |
| `subtract` -- `x - y` | **1** |

The claim on `unbounded` is `result [-2147483647,2147483648] vs type
[-2147483648,2147483647]`, which is **byte-identical** to the shape the
corpus's 119 claims have, and the claim on `subtract` is `result
[-4294967295,4294967295] vs type [-2147483648,2147483647]`, which is
byte-identical to the corpus's `src/md/refs.mbt:257`.

**SO THE FAMILY FIRES EXACTLY WHEN THE ANALYSER HAS NO BOUND FOR THE
OPERAND**, and a parameter has no bound because the analyser seeds it with
the type's whole range. The claim it then makes -- "the result may leave the
range of its integer type" -- is a statement about `Int`, not about the
program: *some* `Int` added to *some* `Int` leaves the range.

**THE CORPUS HAS NO INTEGER OVERFLOW.** MoonBit's integer arithmetic wraps
silently (`src/app/eva.mbt` names it: `Int::MAX_VALUE + 1` is
`Int::MIN_VALUE`, no panic, no diagnostic), so a real overflow would be a
wrong value the program keeps running with. None of these 119 is one: the
values that overflow are counters and offsets over strings and arrays whose
real lengths are bounded by the input.

**THE ONE CLAIM THAT IS NOT ABOUT A FULL-RANGE OPERAND** is
`src/md/block.mbt:76` (`(col / 4 + 1) * 4`), where the analyser DID narrow
the operand by the division and still found the product a step over the
type's top. It is a sound may-claim and it is still not reachable: `col` is
a column index in a line.

**THE VERDICT: 0 real defects, and 119 claims that carry no information
about this program.** They are the price of the seeding, and this analyser
says so about its own claims in `src/app/selfscan_guards_wbtest.mbt` -- the
same family, the same reason, counted there as "the honest price of it".

### 3.3 `TAINT-INDEX` (84) and `TAINT-INDEX-RANGE` (10)

**`TAINT-INDEX` -- "a tainted value may reach an array index".** The 84 are
**51** dynamic+symbolic and **33** L2-abstract. Two thirds of the dynamic
ones carry the evidence `cs[j] = -1 (synthesized input; array length 0 as
modelled)`: the model's array had **length 0**, so there was no length to
compare the index against, and the tool said so in the evidence instead of
guessing. The abstract ones carry `lines[[-2147483648,2147483647]]` -- an
index range that is the whole type.

The claim itself is TRUE and WEAK: the index of every one of these reads is
a counter whose bound is the length of a string that came from the input, so
the input's length does reach the index. What the claim does not say is that
the index is out of bounds, and in the corpus it is not: the loops are
`while j < cs.length()`, and the reads are inside them.

**`TAINT-INDEX-RANGE` -- "a tainted value reaches an index that is IN RANGE
on every observed path".** All 10 are dynamic+symbolic, all 10 carry an
`array length N as modelled` with N > 0, and the family says in its own
description that the index was **in range on every path the interpreter
executed**. The source agrees: `src/md/entity_decode.mbt:62` reads `cs[j]`
inside `while j < cs.length() && cs[j] != ';'`, and
`src/md/htmltag.mbt:326` reads `cs[at + 1]` under `at + 2 < cs.length()`.

**THE VERDICT: 0 real defects in both.** The first family says the input
reaches the index, which is true and not a defect; the second says the index
was in range, which is the opposite of a defect.

### 3.4 `INDEX-OOB` -- 27, and 18 of them know nothing

**18** of the 27 carry `index [-2147483648,2147483647] vs length
[0,2147483647]`: the index range is the WHOLE `Int` range, so the claim says
"an index somewhere in `Int` may be outside an array", which is a statement
about the type again.

**9** carry a narrower range, and each of the nine was read against its
source:

| the site | the evidence | the guard |
| --- | --- | --- |
| `src/printpdf/layout.mbt:99` | `index [-1,-1] vs length [0,0]` | line 98: `if !cols.is_empty()` |
| `src/printpdf/layout.mbt:99` | `index [-1,0] vs length [0,1]` | the same |
| `src/printpdf/layout.mbt:123` | `index [0,0] vs length [0,6]` | line 122: `while i + 1 < cols.length()` |
| `src/printpdf/layout.mbt:124` | `index [1,1] vs length [0,6]` | the same |
| `src/printpdf/layout.mbt:145` | `index [-1,0] vs length [0,6]` | line 143: `if j == 0 { cut = next }` |
| `src/md/emphasis.mbt:224` | `index [0,1] vs length [1,3]` | line 223: `if prev >= 0` |

**THE VERDICT: 0 real defects.** Nine are excluded by a guard the analyser
does not read; 18 are about the type.

### 3.5 `FFI-TARGET-MISMATCH` -- 17, and every one of them false

**THE PACKAGE SCOPES ITS FILES, AND THE ANALYSER NEVER READ THE SCOPE.**
`src/mdcli/moon.pkg` says:

```
options(
  "allow-experimental-packages": true,
  targets: {
    "argv_native.mbt": [ "native", "wasm", "wasm-gc" ],
    "argv_js.mbt": [ "js" ],
    "io_native.mbt": [ "native", "wasm" ],
    "io_js.mbt": [ "js" ],
    "io_wasm_gc.mbt": [ "wasm-gc" ],
  },
)
```

The module's `moon.mod` publishes `native`. So `io_js.mbt` is built for `js`
and `io_wasm_gc.mbt` for `wasm-gc`, and **neither file is in the native
build**. The 17 claims were **7** in `src/mdcli/io_js.mbt` (its
`extern "js"` declarations) and **10** in `src/mdcli/io_wasm_gc.mbt` (its
module imports).

**MEASURED, THREE WAYS.**

1. The corpus checks on all four targets: `moon check --target native`,
   `--target js`, `--target wasm` and `--target wasm-gc` all exit **0**.
2. **THE NEGATIVE CONTROL**, which is the one that decides it: the file
   `src/mdcli/io_js.mbt` was broken on purpose (a stray `fn broken( {`) and
   copied aside. `moon check --target native` on the broken copy still exits
   **0**, and `--target js` exits **1**. A file that is not in a build cannot
   break that build, so the native build does not compile it.
3. An isolated probe: `extern "js"` with no scope is **E4156** on native
   ("extern \"js\" is unsupported in native backend"); the same declaration
   with `options(targets: {"lib.mbt": ["js"]})` is **exit 0** on native.

**THE MESSAGES WERE ALSO WRONG.** The rule called every one of the 17 "a
module import", but the 7 in `io_js.mbt` are `extern "js"` declarations, not
imports. And the rule reported `extern "C"` on wasm alone, while the
toolchain rejects it on **js**, **wasm** and **wasm-gc**; and it reported
`extern "js"` on native alone, while the toolchain rejects it on native,
**wasm** and **wasm-gc**. The whole matrix was measured, one package per
cell, and section 4.3 has it.

**THE VERDICT: 17 false positives, and the repair is in section 4.3.**

### 3.6 `BUDGET-EXCEEDED` -- 5, and they are the honest unknowns

All five are the FUNCTION's own step budget, and all five carry the verdict
`unknown`: **3** in `src/text/text.mbt` (`text`, `trim_range` twice), **1** in
`src/md/emphasis.mbt` (`resolve_emphasis`), **1** in `src/md/htmltag.mbt`
(`scan_open_tag`). The verdict is the point: the analyser says "no claim
about the rest of this function was decided", which is different from "the
rest of this function is fine".

**THE VERDICT: 0 real defects, by construction -- this family is the
unknowns, not the defects.** See section 4.2 for the naming.

### 3.7 `INVALID-CAST` -- 2, and the message is TRUE

`src/md/md_test.mbt:741` (`tenths`) and `src/md/figurepage.mbt:267`
(`mm_text`) both do `(v * 10.0 + 0.5).to_int()`, and the evidence is
`value [-Infinity,Infinity]`.

**MEASURED ON THE TOOLCHAIN**, what `Double::to_int` does with those:

| the input | the result |
| --- | ---: |
| `1.0e300` | 2147483647 |
| `-1.0e300` | -2147483648 |
| `2147483648.0` | 2147483647 |
| `nan` | 0 |
| `inf` | 2147483647 |
| a normal value | the value |

So the conversion **saturates**, silently, and the message "the conversion
saturates it silently" is TRUE. The values in the corpus are millimetres and
tenths, bounded by the source.

**THE VERDICT: 0 real defects, and 2 accurate messages about a value the
program bounds.**

### 3.8 `INFINITE-LOOP` -- 2, and both false

Both are from the L2 abstract layer (`method: L2-abstract`), and both loops
end inside a `match` arm:

| the site | the loop | what the arm does |
| --- | --- | --- |
| `src/md/html.mbt:383` | `while true {` | the arm `None => { ...; break }` breaks out of it |
| `src/md/refs.mbt:325` | `while reading {` | the arms set `reading = false` (lines 331, 336, 340, 344, 349) |

The rule's own text says "loop condition is true for the whole abstract
input set **and has no break**", and the second half of that is false: the
break is there, and the parser does not model `match` arms, so the analyser
never saw it.

**THE OTHER TWO PRODUCERS OF THE SAME RULE ALREADY REFUSED THESE LOOPS.**
The CFG (`src/app/cfg.mbt`) and the interpreter (`src/app/interp.mbt`) both
apply the "the body holds a construct the parser did not model" guard, with
the reason written out in the source. The abstract layer was the only one of
the three that did not -- so the same loop was called infinite by one layer
and not-proven-infinite by the other two.

**THE VERDICT: 2 false positives, and the repair is in section 4.1.**

### 3.9 `NONE-DEREF` -- 1, and false

`src/md/block.mbt:928` is `marker.unwrap()`. Twenty-one lines earlier, at
line 907, the function has already returned on the `None` branch:

```
907:      if marker is None {
908:        ...
909:        break
910:      }
```

so the `unwrap` is on a `Some`. **THE VERDICT: 1 false positive**, and it is
left standing here: the analyser's `NONE-DEREF` rule is a may-analysis over
the abstract value of `marker`, and this claim is a may-claim that the
source excludes. Section 7 says what this round does not do about it.

### 3.10 The verdict

**0 REAL DEFECTS, and the verdict survives the repairs.** Every one of the
248 claims was adjudicated against the source, and the two families that
carried false claims were removed rather than argued away. What is left is:

- **231** claims that are true and carry no information about this program
  (the **119** type-level overflow claims, the **84** + **10** taint claims,
  the **18** type-level index claims),
- **9** index claims the source's own guards exclude,
- **5** unknowns, which say so,
- **2** accurate messages about a value the program bounds,
- **1** may-claim the source excludes.

---

## 4. The tool-side defects, and the repairs

**FIVE DEFECTS, AND THE CORPUS FOUND THREE OF THEM.** A, B and C are what
this corpus reported. D and E were found while this round re-based the
ecosystem regression set -- the rule that re-baselines says the commit has to
say what changed and why, and the only way to say it is to know what
changed. **Neither D nor E moves a single number in this document**: the
corpus has no `%builtin`, no inline wasm body and no file whose name names a
backend, MEASURED over all **39** files.

### 4.1 Defect A -- one rule, three producers, and one of them unguarded

**THE RULE NAME CARRIES THREE MEANINGS.** `FInfinite` is produced by three
layers -- the CFG (static), the abstract layer (L2, may-analysis) and the
interpreter (dynamic) -- and the three say different things in their
messages:

| the producer | the message | the guard it applies |
| --- | --- | --- |
| `src/app/cfg.mbt` | "loop has a back edge but no exit edge" | `!has_break_or_return(body) && !has_gap(body)` |
| `src/app/interp.mbt` | the iteration cap was reached | `is_literal_true(cond) && iterations >= 64 && !has_gap(body)` |
| `src/app/abs.mbt` | "loop condition is true for the whole abstract input set and has no break" | `!has_break_or_return(body)` -- **and nothing else** |

**THE THIRD ONE WAS THE ODD ONE OUT**, and the corpus found it: the two
corpus claims are both the abstract layer's, and both are false.

**THE REPAIR** is one condition in `src/app/abs.mbt`:

```moonbit
-      if may_true && !may_false && !has_break_or_return(body) {
+      if may_true && !may_false && !has_break_or_return(body) && !has_gap(body) {
```

`has_gap` is the function the other two producers already use, and its own
doc says what it is for: "Such a construct may hold a `break` or a `return`
that the CFG cannot see. A loop whose body holds one of them is therefore
not proven infinite."

**AND THE SUMMARY STOPPED DISAGREEING WITH THE REPORT.** The summary's
`infinite_loop` counted the CFG's findings alone, so the same run said
`infinite_loop: 0` in `summary.json` and printed `INFINITE-LOOP | 2 |` in
the report's family table. The counter now counts the RULE over the same
deduplicated finding set the family table counts, so the two cannot
disagree, and the report's section 4.3 names the three layers and says
which section files each one's claims (§4.2 for the CFG's and the
interpreter's, §5.2 for the abstract layer's).

**AND A CHANGE THAT WAS REVERTED, AND WHY.** The first version of this
repair put the abstract layer's infinite-loop claims into section 4.2's
table as well, so that all three producers' claims would be in one place.
**The gate caught it: a finding that two tables name is a finding the
count tables count twice.** The count tables and the sidecar have to
agree, and the report's tables each hold a finding once. So the claims
stay in the section of the layer that made them, and the pointer to both
sections is prose.

### 4.2 Defect B -- two step budgets, one word

There are TWO step budgets in this analyser and they were both called "the
budget":

| the budget | the value | where it is |
| --- | ---: | --- |
| the MODULE's total step budget | **100,000** | `src/app/interp.mbt`: `DEFAULT_MAX_TOTAL_STEPS` |
| the FUNCTION's own step budget | **2,000** | `src/command/command.mbt`: `max_steps: 2000` |

A reader who met the report's "the step budget (100000 steps) was not
reached" and a finding's "the execution budget was exhausted" could not tell
which one had run out -- and the five `BUDGET-EXCEEDED` findings carry the
evidence `max_steps=2000`, which is the OTHER one.

**THE REPAIR** names them apart: the finding now says "this function's own
step budget was exhausted" and its evidence says "function step budget
max_steps=2000"; the report's entry-selection row says "its own step budget
for the WHOLE package"; and the family's own description says "a function's
own step budget was exhausted, so the rest of that function was not
analysed".

### 4.3 Defect C -- the package scope the analyser never read

**THE ROOT.** `src/app/scan.mbt` treated `moon.pkg` as a directory MARKER
(`let own = @fs.kind(path_join(dir, "moon.pkg"))`) and never read its
contents. The module's `moon.mod` WAS read -- it gives the preferred target
-- so the analyser knew the build was native and did not know that two of
the package's files are not in it.

**THE REPAIR**, in three parts:

1. **`src/app/pkgscope.mbt` (new).** It reads the `targets` map out of a
   package's `moon.pkg`, with the lexer the analyser already has, and the
   shape it accepts is exactly one: `targets` `:` `{`, then `"file"` `:` `[`
   `"target"` ... `]`. **Anything else means the scope is NOT KNOWN**, and
   an unknown scope is not a scope: the analyser then says nothing about
   which targets the file is built for, and the declarations are read exactly
   as they were before. Guessing a scope would invent a build.
2. **`src/app/scan.mbt`.** The walker reads the package's `moon.pkg` when it
   finds one, and `SourceFile` carries the scope of its file.
3. **`src/app/ffi.mbt`.** The target rule now checks the file's scope
   before it claims anything, and it names the KIND of declaration it is
   talking about. The matrix, measured against the toolchain with one
   package per cell, **every cell measured**:

   | the declaration | native | js | wasm | wasm-gc |
   | --- | --- | --- | --- | --- |
   | `extern "C"` | ok | **E4156** | **E4156** | **E4156** |
   | `extern "js"` | **E4156** | ok | **E4156** | **E4156** |
   | a `%builtin` | ok | ok | ok | ok |
   | an inline wasm body | **E4156** | **E4156** | ok | ok |
   | a module import | **E4156** | ok | ok | ok |

   **The rule used to report `extern "C"` on wasm alone, `extern "js"` on
   native alone, and it called both of them a module import** -- and it
   called a `%builtin` and an inline wasm body a module import too. See
   §4.4 and §4.5.

**THE RESULT ON THE CORPUS: 17 claims gone, and no new ones.** The two
files the scope covers are `src/mdcli/io_js.mbt` (**7**) and
`src/mdcli/io_wasm_gc.mbt` (**10**).

### 4.4 Defect D -- three different declarations, one name

**THE ROOT.** `src/app/parser.mbt` read every foreign declaration without
an ABI as a MODULE IMPORT: `fn f() = "..."` was one shape, and the shape
was enough. But the toolchain reads **three** shapes out of that syntax,
and it treats them differently:

| the body | what it is | the toolchain |
| --- | --- | --- |
| `"%identity"` | a **builtin**, implemented by the runtime | every target |
| `"(func ...)"` | **inline wasm** | wasm and wasm-gc only |
| `"module" "sym"` | a **module import** | every target but native |

**MEASURED**, one package per cell, all twenty cells: a `%builtin` is
accepted on native, js, wasm and wasm-gc; an inline wasm body gives E4156
on native and on js; a module import gives E4156 on native alone.

**THE REPAIR.** `FfiDecl` carries the LINK FORM of a declaration without an
ABI, and the rule branches on it. A builtin is never a mismatch -- it is
accepted everywhere. An inline wasm body is a mismatch on native **and on
js** (the old rule claimed it on native alone, which missed the js cell).

**THIS CORPUS IS NOT AFFECTED, AND THE REPORT SAYS SO.** The corpus has no
`%builtin` and no inline wasm body: MEASURED over all **39** files, the
foreign declarations are **10** module imports in `src/mdcli/io_wasm_gc.mbt`
and **7** `extern "js"` declarations in `src/mdcli/io_js.mbt`, and nothing
else. **Every published number in this document is unchanged by the repair**
-- the driver recomputes all of them from the artefacts, and they match.

**WHERE THE DEFECT WAS FOUND, AND WHAT IT COST.** Not in this corpus: in the
ecosystem regression set, whose baseline this round has to re-baseline
anyway. MEASURED on `moonbitlang/async@0.22.11`: **thirteen** claims about
builtins, every one of them false -- `fn CreateMode::to_int(self :
CreateMode) -> Int32 = "%identity"` is accepted on native, and the analyser
called it a defect of the native build.

### 4.5 Defect E -- a file's name is a scope of its own

**THE ROOT.** The scope of a file came from the package's `moon.pkg` and
from nothing else. But the toolchain also reads the file's NAME:

| the name | built for |
| --- | --- |
| `x.js.mbt` | js only |
| `x.wasm.mbt` | wasm only |
| `x.native.mbt` | native only |
| `x.wasm_gc.mbt` | every target |
| `io_js.mbt` | every target |

**MEASURED**, one package per cell, with a control file whose name says
nothing (`other.mbt`, `io_js.mbt`): the convention is a **DOT**, not an
underscore, and it names one of the three backends the convention knows.
The underscore form says nothing, so `io_js.mbt` and `io_wasm_gc.mbt` are
ordinary files -- **which is why this corpus's two files are covered by the
package's scope and not by their names.**

**THE REPAIR.** `src/app/pkgscope.mbt` reads the name as well -- but only for
the files the package does not scope.

**THE PACKAGE WINS WHEN THE TWO DISAGREE, AND THAT WAS MEASURED BEFORE THE
CODE WAS WRITTEN.** MEASURED, both ways:

| the package says | the file's name says | the toolchain builds it for |
| --- | --- | --- |
| `"x.js.mbt": [ "native" ]` | js | **native** |
| `"x.native.mbt": [ "js" ]` | native | **js** |

So the two are **not** intersected: the package's entry, when it names the
file, is the whole of the scope, and the name is consulted only for the
files the package leaves alone. **Intersecting them would have hidden a true
claim in both of those cells** -- an `extern "js"` in the first file and an
`extern "C"` in the second are both defects of the build the package named.
This is why the scope is read in that order.

**WHERE IT WAS FOUND.** `moonbitlang/async@0.22.11` again: **two** claims
about `src/internal/event_loop/timer.js.mbt`, and both false -- the
toolchain does not compile a `.js.mbt` file for native, and the package does
not name that file.

**THE THREE REPAIRS TOGETHER, ON THAT ONE CORPUS.** The baseline said
**158** `FFI-TARGET-MISMATCH` claims; this tree says **none**. The **143**
in files the package scopes away are defect C; the **13** builtins are
defect D; the **2** in `timer.js.mbt` are defect E. **143 + 13 + 2 = 158.**

**WHERE EACH OF THOSE NUMBERS CAN BE READ.** The **158** and the **338**
are in the baseline this commit replaces -- the parent commit's version of
`docs/qa/ecosystem/baseline.json`; the **180** and the **241** are in the
baseline this commit publishes, in the same path. The split is read off the
**per-file map** of the two baselines. The **13** builtins are the seven
files whose FFI claims they were: five that vanish from the map --
`src/types/types.mbt` (**1**), `src/internal/coroutine/scheduler.mbt`
(**2**), `src/internal/coroutine/async_primitive.mbt` (**4**),
`src/internal/event_loop/stdio.mbt` (**1**) and
`src/internal/event_loop/event_loop.mbt` (**2**) -- and two that lose some,
`src/fs/file.mbt` (**1**) and `src/signal/signal.mbt` (**2**). The **2** are
`src/internal/event_loop/timer.js.mbt`, which vanishes as well. The **143**
are the files the package scopes away. The harness that measures all of it
is `scripts/qa/ecosystem_regression.mjs`.

---

## 5. What the repairs did to the counts

| | 0.1.42 | this tree |
| --- | ---: | ---: |
| findings | 267 | **248** |
| abstract findings | 184 | **182** |
| steps | 42,590 | **42,590** |
| functions | 420 | **420** |
| statements | 4,476 | **4,476** |
| files | 39 | **39** |
| level | 3 | **3** |
| dead code / unreachable / infinite loop | 0 / 0 / 2 | **0 / 0 / 0** |
| taint sinks / range vars | 61 / 222 | **61 / 222** |
| vcs proved / failed / unknown | 171 / 3 / 32 | **171 / 3 / 32** |

**THE 42,590 STEPS DID NOT MOVE.** The repairs removed claims, not work: the
abstract layer's two false infinite loops cost two statements of analysis.

---

## 6. The falsification

Every repair is falsifiable, and the falsifier is a test that can go red:

| the repair | the test | what a weakened guard would do |
| --- | --- | --- |
| A -- the gap guard | `src/app/loop_gap_test.mbt`: a loop with a `match` arm is **not** claimed, and a fully modelled `while true` **is** | a guard that refused every loop would pass the first and fail the second |
| B -- the two budgets | the finding's message and evidence name the function's budget; the report's row names the package's | a rename that kept "budget" in both would fail the wording check |
| C -- the package scope | `src/app/pkgscope_test.mbt`: the scope is read; a scope of an unknown shape is **not** read; a scoped-away file is not claimed; an unscoped file **is**; the ABI matrix, cell by cell | a scope that silenced every file would pass the third test and fail the fourth |
| D -- the link form | the same file: a `%builtin` is claimed on **no** target, an inline wasm body on native **and** js, a module import on native alone | a rule that claimed every body would pass the module-import test and fail the builtin one |
| E -- the file's name | the same file: `x.js.mbt` is not part of the native build, `x.wasm.mbt` is not either, `x.native.mbt` is not part of the js build, and `io_js.mbt` is part of every one; **and the package's scope wins over the name, both ways** | a name rule that read every file as js-only would pass the first and fail the last |

The test suite went from **387** to **408** tests, and all **408** pass.

---

## 7. What this round does NOT establish

- **The 30 taint claims that 0.1.41 LOST are still lost.** 0.1.35 to 0.1.40
  found **124** taint claims and 0.1.41 found **94**; this tree finds **94**.
  The **30** are the dynamic+symbolic layer's -- its `TAINT-INDEX` went from
  **70** to **51** and its `TAINT-INDEX-RANGE` from **21** to **10** -- while
  the L2-abstract layer's **33** did not move. **This round did not find out
  why the dynamic layer stopped making them.** That is an open question about
  this analyser, not about the corpus.
- **The `NONE-DEREF` claim is still standing** even though the source
  excludes it. The rule is a may-analysis over an abstract value, and this
  round did not change it.
- **The ecosystem baseline was re-based, and that is a published change.**
  `docs/qa/ecosystem/baseline.json` records what THIS analyser says on three
  pinned ecosystem modules, so a change to the analyser moves it. This round
  moved it: `moonbitlang/x@0.5.9` keeps its **241** findings and changes
  only in the text of the budget finding (defect B), and
  `moonbitlang/async@0.22.11` goes from **338** findings to **180**, every
  one of the **158** removed ones accounted for in §4.3, §4.4 and §4.5.
  `moonbitlang/lexer@0.4.5` does not move at all.
- **The versions 0.1.29 and older are UNKNOWN**, not clean: their scans
  produced no finding set.
- **The corpus moved under the tool.** The corpus checkout holds **6**
  uncommitted modifications, and reading the working tree instead of the
  commit gives **422** functions, **4,484** statements and **42,589** steps
  instead of **420**, **4,476** and **42,590**. Every number in this
  document is the COMMIT (`9444100`), and the report's own 42,590 is that
  commit too.
- **The `INTEGER-OVERFLOW` family was not changed.** It is sound but
  imprecise, and it says so.

---

## 8. The reproduction of this round

```sh
# the corpus, at the commit
git -C D:/src/MiniMax/Projects/MoonBit/moonbit_markdown worktree add \
  D:/src/MiniMax/Projects/MoonBit/moonbit_LunaFlow/_build/qa/markdown_head 9444100

# the BEFORE artefacts: the published 0.1.42 over the same corpus
_build/qa/markdown_head_run/riantr_moonbit_markdown_0.1.5_summary.json

# the AFTER artefacts: this tree over the same corpus
moon build src/cli --target native
_build\native\debug\build\src\cli\cli.exe analyze \
  --dir _build/qa/markdown_head --out _build/qa/markdown_fixed_head --funnel --quiet

# the probe
node scripts/qa/markdown_measure.mjs --probe _build/qa/intprobe_out

# every number in this document, recomputed from the artefacts
node scripts/qa/markdown_measure.mjs
```

The driver carries no number of this document: it recounts the artefacts and
prints, next to each number, the rule that produced it. The version sweep
is the one input it cannot produce by itself, and the command that produced
it is in the driver's header:

```sh
node _build/qa/md_version_sweep.mjs _build/qa/md_versions \
  _build/qa/markdown_head "$env:USERPROFILE/.moon/registry/cache/riantr/LunaFlow"
```
