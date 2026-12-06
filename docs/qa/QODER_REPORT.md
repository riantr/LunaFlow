# The qoder report — a corpus of forty projects, and the seven defects it found in the analyser

**Date:** 2026-12-06.
**Corpus:** forty MoonBit projects under `D:\src\qoder\Projects`, **1,297**
`.mbt` files as the published build read them, **863** as this tree reads them.
**Toolchain:** `moon 0.1.20261126`, Windows 11.
**This tree:** `65dd955` (the published **0.1.42**) plus the seven repairs this
document describes.

This round is the one where the analyser was pointed at somebody **else's**
code and the corpus was used to grade the **analyser**. Forty projects, 1,297
files, 419,933 abstract steps, 2,897 claims — and seven defects in this tool.
Five were found by a claim that was **wrong**; two more were found by the
**ecosystem baseline** afterwards, because the repairs of the first five made
the parser read whole blocks correctly, and two defects that had been hidden
behind a wrongly swallowed block became visible.

**The comparison is a controlled experiment, not a before and an after.**
Both sides were measured by the **same** script over the **same** corpus, with
one thing changed: the binary. The BEFORE binary is the tree at `65dd955`,
built in a worktree:

```
git worktree add --detach _build/qa/old_tree 65dd955
powershell -NoProfile -ExecutionPolicy Bypass -File _build/qa/build_old.ps1
node _build/qa/qoder_sweep.mjs D:/src/qoder/Projects _build/qa/qoder_before \
  --cli _build/qa/old_tree/_build/native/debug/build/src/cli/cli.exe
node _build/qa/qoder_sweep.mjs D:/src/qoder/Projects _build/qa/qoder_after \
  --cli _build/native/debug/build/src/cli/cli.exe
```

**And the sweep is reproducible.** The BEFORE run was repeated from scratch
with the worktree's binary and came back with the **same** 40 projects, the
**same** 1,297 files, the **same** 419,933 steps, the **same** 2,897 findings
and the **same** per-family counts — every one of them identical, not
approximately identical.

**And the file sets are the same file sets.** The driver walks the corpus
itself, with the analyser's own rules, and requires its count to agree with
**both** builds: **1,297** without the project's `.gitignore` (the BEFORE
build's count) and **863** with it (the AFTER build's count). A comparison
whose two sides were two different file sets would be meaningless, and this
is the check that says the two sides are not.

**Every number below has a rule, and §6 says how to recompute it.**
`scripts/qa/qoder_measure.mjs` recomputes all of them and writes
`docs/qa/QODER_MEASUREMENTS.json`; `scripts/qa/qoder_report_check.mjs`
compares this document with that artefact and goes red when they disagree.

---

## 1. THE CENSUS

| measure | before | after |
| --- | ---: | ---: |
| projects read | 40 | 40 |
| files read | 1297 | 863 |
| steps | 419933 | 270087 |
| findings | 2897 | 1319 |
| families | 17 | 16 |
| files in `moonbit_PumaScan` | 447 | 13 |
| findings in `moonbit_PumaScan` | 1607 | 17 |

The two rules behind the rows: **projects read** is the number of directories
under the corpus root that hold at least one `.mbt` file after the analyser's
own skip rules; **files read** is what the analyser's walk found, and it is
the count that the driver's own walk has to reproduce on both sides.

**`moonbit_PumaScan` is the whole story of this round in one row.** The
published build read **447** files there and filed **1,607** findings; this
tree reads **13** and files **17**. The difference is **434** files that live
in `.tmp/` — a directory that **the project itself** lists in its
`.gitignore`.

---

## 2. THE FAMILIES

| measure | before | after |
| --- | ---: | ---: |
| BUDGET-EXCEEDED | 67 | 50 |
| DEAD-CODE | 23 | 2 |
| DIVISION-BY-ZERO | 10 | 10 |
| FFI-ADDRESS-CONFLICT | 0 | 1 |
| FFI-ADDRESS-UNKNOWN | 3 | 3 |
| FFI-SIGNATURE-CONFLICT | 8 | 0 |
| FFI-UNANNOTATED-OWNERSHIP | 38 | 27 |
| INDEX-OOB | 1685 | 302 |
| INFINITE-LOOP | 7 | 5 |
| INTEGER-OVERFLOW | 376 | 330 |
| INVALID-CAST | 5 | 4 |
| RANGE-VIOLATION | 17 | 16 |
| TAINT-ALLOC | 94 | 79 |
| TAINT-INDEX | 489 | 445 |
| TAINT-INDEX-RANGE | 19 | 17 |
| UNBOUNDED-GROWTH | 5 | 0 |
| UNREACHABLE | 37 | 20 |
| UNSUPPORTED | 14 | 8 |

A count is the number of rows of the per-project `*_findings.jsonl`, summed
over the forty projects — not the number of report table lines and not the
number of distinct findings. Two families **appear** in the after column that
were not in the before column, and neither is a new defect:

* **FFI-ADDRESS-CONFLICT 0 → 1** is a claim the AFTER build can make because
  the code around it is now parsed: the claim was always true of the source,
  and the published build could not see the source.
* **FFI-SIGNATURE-CONFLICT 8 → 0** is a family that went away, and §4.1 says
  why all eight were about **two copies of one module**.

---

## 3. THE LAYERS

| measure | before | after |
| --- | ---: | ---: |
| L2-EVA | 2076 | 646 |
| L2-FFI | 49 | 31 |
| L2-abstract | 390 | 343 |
| L2-memory | 5 | 0 |
| dynamic | 68 | 51 |
| dynamic+symbolic | 282 | 244 |
| static | 27 | 4 |

The layer is the `method` field of the finding row. **L2-EVA** falls by
**1,430**, and **1,442** of that fall is `moonbit_PumaScan` alone — the
`.tmp/` tree. Outside that project the layer **rose by 12**: the repairs read
more code, so more of it is analysed.

---

## 4. THE DEFECTS

| measure | before | after |
| --- | ---: | ---: |
| F1  files read from a tree the project gitignores | 434 | 0 |
| F2  INDEX-OOB claims whose length side is the whole Int32 range | 1654 | 269 |
| F3  UNBOUNDED-GROWTH claims | 5 | 0 |

### 4.1 F1 — THE WALK READ THE TREE THE PROJECT SAYS IS NOT ITS SOURCE

`moonbit_PumaScan` keeps a `.tmp/` directory in its `.gitignore`. That
directory held **434** of the **1,297** files the published build read across
the forty projects — **33.5%** of the corpus — and it held **1,590** of the
**2,897** claims, **54.9%** of them.

Two things were in it that made the claims read as defects of the projects:

* **the analyser's own earlier output** — `cli.json`, `final.sarif` — so the
  tool was reading its own findings back as if they were source;
* **two copies of one third-party module**, which is why all **8**
  `FFI-SIGNATURE-CONFLICT` claims were about *a C symbol with two
  signatures* when the truth was *one module, copied twice*.

**The repair is the walk, not the caller.** `--exclude` already existed, so
the capability was there; what was missing was that the analyser did not
**know** what the project had excluded. It now reads the project's own root
`.gitignore` and skips the **bare directory names** in it — the directory
form `name/` and the bare name `name` are the same name, and nothing else is
used: a path-shaped entry, a glob and a negation are all left alone, because
this tree's own rule is that an **unknown shape** keeps the old behaviour
rather than guessing.

**And the skip is traceable.** Each skipped tree is written into the scan's
`skipped_files`, so "what did you not read" has an answer in the artefact.

### 4.2 F2 — `INDEX-OOB` WAS FILED WHEN THE ARRAY'S LENGTH IS NOT KNOWN, AND THE CONTRACT SAID IT MUST NOT BE

**1,654** of the **1,685** `INDEX-OOB` claims the published build filed had
**the whole Int32 range** as the length side — `length [0, 2147483647]`. That
is not a length; it is the absence of one. And the family's own published
contract said such an array was **excluded**:

> an array whose length is not known — a fixed-size array with an unknown
> size, and any array read through a pointer-like value

**The text and the implementation disagreed, and the implementation was
right.** The claim is **true**: the caller's array may be shorter than the
index, and a negative index is out of bounds for **every** length. Eight
published tests pin that behaviour, and this tree's own stated rule is that
*a finding that is true and numerous is still a finding*.

**So the repair is to the CONTRACT TEXT, not to the code.** `family.mbt` now
says what the implementation does: the index's interval is known and the
length is held as an **interval**; when the length is not known that interval
is the whole Int32 range, and the claim is that the index **may** be out of
bounds for a length the caller could have. The finding says the same thing in
its own message and carries the matching confidence — **0.95** when the index
is out of bounds for every length in the interval, **0.6** when it is out of
bounds for some of them.

The repair was tried the other way first — a guard that drops the claim when
the length is unknown — and it was **rolled back**: it killed eight claims
that published tests protect, including `xs[xs.length() - 1]` and the negative
index, which are real defect classes.

### 4.3 F3 — A LOCAL COLLECTION WAS FILED AS A MODULE-LEVEL ONE

The **5** `UNBOUNDED-GROWTH` claims named a "module-level collection" that
was in fact a `let` **inside** a function. The family fires on the module's
**globals**, so a local that lands in that table is filed as the unbounded
growth of a collection that dies with the function that made it — and the
family's own contract says a local is **excluded**.

The mechanism is a wrong parse, and it is worth naming because it is the
same wrong parse as F5: the shape is a **pattern in a `guard`**, as in
`guard designations is [.., b'\x00'] else { ... }`. The `]` of the pattern was
left behind by the unmodelled tail, the block ended early, and the rest of
the function's body was scanned as a row of **top-level declarations** — so
`let transitions : Array[Transition] = []` became a module-level binding.

**MEASURED on the corpus file `x/time/internal/tzif/parse.mbt`:** with the
tail's bracket accounting removed, the file loses **sixteen** statements —
the guard probe in §4.5 is the same shape, and it goes from **3** statements
to **5**.

### 4.4 F4 — THE `L` SUFFIX OF AN Int64 LITERAL WAS NOT PART OF THE LITERAL

`15L` is an `Int64` literal. The lexer split it into the number `15` and the
identifier `L`, so the parser left the closing delimiter of the expression
that held the literal behind as a statement of its own, and the CFG reported
it as unreachable code.

The suffix is now part of the literal: the lexer takes `L`/`l`/`u`/`U` after
a decimal and `L`/`l`/`u`/`U` after a hexadecimal, and `f`/`F` after a
double. **MEASURED with the toolchain:** `15L`, `15u`, `1.5f`, `0x1FL`,
`0xFFu`, `1_000L`, `0b1010L` and `-15L` are all accepted spellings.

**A literal with a type suffix names a type the abstract domain does not
have.** The domain's integer interval is 32 bits wide, so an `Int64` literal
gets the **same honest seed an `Int64` parameter already gets** — the top of
the domain — because a range claimed for it would be a range of the wrong
type. It is **not** counted as unsupported: the literal was understood, it
just cannot be narrowed.

### 4.5 F5 — FOUR SHAPES THE PARSER DID NOT KNOW

The corpus holds all four of these, and the counts are in §5.

1. **A method chain continues on the next line when that line starts with a
   dot.** `path` on one line and `.split("/")` on the next is **one**
   expression — MEASURED with the toolchain, it compiles. The parser left the
   chain links behind, each became a statement, and the ones that followed a
   `return` were reported as unreachable code.
2. **An arrow lambda is an argument.** `xs.any(c => pat == c)`: the body was
   left behind, so the closing `)` of the call was left behind with it, and a
   `)` that followed a `return` was reported as unreachable code.
3. **A cast inside a call's arguments.** `f(a as Int64)`: the argument list
   was not closed by the parser, so the `)` was left behind. The call now
   closes itself.
4. **An unmodelled tail still closes the call it opened.** `|>` is a legal
   MoonBit operator — MEASURED with the toolchain, `a |> f(b)` compiles — but
   it is not one of the binary operators the analyser models, so the
   right-hand side is swallowed as an unmodelled tail. The tail opens the
   call's `(` and owes its `)`, and the code that accounted for the brackets
   the tail opened sat **behind a break on `)` and `]`**, so it could never
   run.

**The fourth one is the root of the third.** Both are the same defect: a
fragment that belonged to the expression was left behind as a statement of
its own, and a statement that follows an exit is unreachable code.

### 4.6 F6 — A SLICE WITH NO LOWER BOUND

`a[:n]` is a slice, not an index. The index parser read the `:` as an
unknown expression and **ate** it, so the slice was not recognised as one,
the `]` was left behind, and it became a statement of its own — which a
`return` before it turned into a DEAD-CODE claim.

MEASURED on `moonbitlang/x@0.5.9` `fs/file_read.mbt:41`:

```
return buffer.unsafe_reinterpret_as_bytes()[:n].to_owned()
```

**This defect was there before this round.** What the round did was make it
*visible*: the published build swallowed the whole `if size_hint is Some(size)
{ … }` block into a single statement, so the `return` inside it was never
seen as an exit, and nothing after it could be unreachable. With the block
read correctly, the `return` is an exit, and the leftover `]` becomes the
claim it should never have been.

### 4.7 F7 — A `break` OR A `continue` MAY CARRY VALUES

MoonBit lets both of them carry values: `break input` leaves the loop with
`input`, and `continue i + 1, rest` leaves it with two values.

MEASURED with the toolchain: the shape compiles. MEASURED on the three
ecosystem corpora: **263** such statements, in `moonbitlang/x@0.5.9`,
`moonbitlang/async@0.22.11` and `moonbitlang/lexer@0.4.5`; and **44** in the
forty qoder projects.

The parser read the keyword as an unconditional exit and left the values
behind, so each of them became a statement of its own — and a statement that
follows an exit is unreachable code. The claims it produced were **false**:

| claim | the source |
| --- | --- |
| `moonbitlang/async@0.22.11` `src/http/utils.mbt:86` | `guard is_token_char(first) else { break input }` |
| `moonbitlang/lexer@0.4.5` `lex_env.mbt:170` | `continue i + 2` |
| `moonbitlang/x@0.5.9` `src/socket/addr_utils.mbt:243` | `continue i + 1, i + 1` |

The values are read and **discarded**: the analyser's model of a loop has no
place for the value a `break` leaves, and a value that is not modelled must
not become a statement. They are on the **same line** as the keyword —
MEASURED: all 44 and all 263 of them are — so the reader stops at the
newline and never eats the statement after it.

---

## 5. THE SHAPES

| measure | count |
| --- | ---: |
| an arrow lambda | 559 |
| a line that ends with an operator | 434 |
| a call argument that is an arrow lambda | 101 |
| a line that starts with a dot | 51 |
| the pipe operator | 7 |
| a cast inside a call argument | 5 |

The counts are over the **863** files this tree reads, and each is a regular
expression over the file's text: `=>` for an arrow lambda, `^[ \t]*\.` for a
line that starts with a dot, `\|>` for the pipe operator, and so on. **The
last three rows are the shapes F5 is about**, and they are not rare.

---

## 6. HOW EVERY NUMBER HERE IS RECOMPUTED, AND HOW THE FIXES ARE FALSIFIED

### 6.1 The driver

```
node scripts/qa/qoder_measure.mjs \
  --before _build/qa/qoder_before --after _build/qa/qoder_after \
  --before-cli _build/qa/old_tree/_build/native/debug/build/src/cli/cli.exe \
  --after-cli _build/native/debug/build/src/cli/cli.exe --write
```

It recomputes every number in §1–§5 from the two artefacts, writes
`docs/qa/QODER_MEASUREMENTS.json`, and prints the rows of this document's
tables ready to paste. It needs the corpus and the two builds; the **check**
does not.

### 6.2 The check, and the proof that it can fail

```
node scripts/qa/qoder_report_check.mjs      # the report against the artefact
node scripts/qa/qoder_report_falsify.mjs    # the check, broken four ways
```

The check needs nothing but the two tracked files, so it runs in the gate.
The falsifier breaks a **copy** — a changed number, a dropped measurement row,
a published row with no measurement, a dropped cell — and requires the check
to go red **and to name the right thing**, with an unmodified copy as the
control that must stay green.

### 6.3 The falsification of the repairs themselves

Every repair has a test in `src/app/qoder_round_wbtest.mbt`, and every one of
them is **red when the defect is back**:

* the `.gitignore` reader takes the bare names and leaves the rest alone;
* an index into an array of unknown length **is** a claim, and an index past
  the end of an array of known length **is** a claim too — **this one is F2,
  and F2 was a CONTRACT defect, not a code defect** (see §4), so there is no
  line of code to put back: what was repaired is the family's own published
  text, and the test pins the BEHAVIOUR the text now describes;
* the `L` suffix is **one** token, and an `Int64` literal in parentheses
  leaves **no** statement behind;
* a chain continued on the next line is **one** statement, an arrow lambda
  leaves **no** statement behind, an unmodelled tail closes the call it
  opened, and a local binding is **not** a module-level binding;
* a slice with no lower bound is **one** statement, and a `break` or a
  `continue` that carries values leaves **no** statement behind.

**And the repairs were measured by putting them back.** The tail's bracket
accounting was removed from the build and the corpus file
`x/time/internal/tzif/parse.mbt` was read again: **sixteen** statements
gone. The `L` suffix was removed from the lexer and the same file was read
again: **no** change, which is why the suffix is **not** credited for F3.
The `break` values were removed from the build and the whole suite ran:
**exactly two** of the new tests went red and the other **425** stayed green.

**AND EVERY REPAIR WAS PUT BACK, ONE AT A TIME, IN A COPY OF THE TREE, AND
THE PACKAGE'S OWN SUITE WAS REQUIRED TO GO RED: 13 of 13 checks pass.** The
control copy, unmutated, is **427 of 427** green. Each mutation edits the
**source**, not a fixture, and the copy is what runs the suite — so the tree
the gate runs on is never the thing at risk.

| mutation | the suite goes red | the red is |
| --- | --- | --- |
| F1  the `.gitignore` reader takes every line | **2** of 427 | both `.gitignore` reader tests |
| F4  the `L` suffix is not taken | **1** of 427 | the `Int64` literal test |
| F5  the chain is not continued | **1** of 427 | the chain test |
| F5  the tail does not own the bracket it opened | **2** of 427 | the tail test **and** the local-binding test |
| F6  the slice's colon is not read first | **1** of 427 | the slice test |
| F7  the values a `break` carries are not read | **2** of 427 | both `break`-value tests |

**TWO OF THOSE ROWS CARRY A FINDING OF THEIR OWN.** The chain rule lives in
**two** places — `parse_postfix` and `swallow_expr_tail` — and taking back
**one** of them leaves the test **green**: the other copy carries it. That is
the measurement that says the rule is duplicated, and it is why the mutation
takes both out. And the tail's mutation takes **F3's** test red as well,
because **F3 and F5 share a root cause**: the pattern in the guard left its
`]` behind, the block ended early, and the rest of the body was scanned as
top-level declarations — which is the same defect the tail's bracket
accounting is. The extra red is reported, not hidden.

### 6.4 The five probes, before and after

The driver builds five small packages from the shapes the corpus showed and
reads them with **both** binaries:

| measure | before | after |
| --- | ---: | ---: |
| F5  DEAD-CODE claims in the chain probe | 3 | 0 |
| F5  statements in the chain probe | 12 | 4 |
| F5  DEAD-CODE claims in the suffix probe | 1 | 0 |
| F5  statements in the suffix probe | 4 | 3 |
| F5  DEAD-CODE claims in the guard probe | 0 | 0 |
| F5  statements in the guard probe | 3 | 5 |
| F6  DEAD-CODE claims in the slice probe | 1 | 0 |
| F6  statements in the slice probe | 4 | 1 |
| F7  DEAD-CODE claims in the breakvalue probe | 1 | 0 |
| F7  statements in the breakvalue probe | 5 | 4 |

The **guard** probe is the one that loses statements when the repair is
removed: the `]` of a pattern in a `guard` ends the block early, and the rest
of the function is read as top-level declarations — which is exactly the
mechanism of F3.

---

## 7. WHAT THIS ROUND DOES NOT CLAIM

* **It does not claim the corpus is clean.** 1,319 findings remain, and the
  largest families are `TAINT-INDEX`, `INTEGER-OVERFLOW` and `INDEX-OOB` —
  all of them may-claims over whole input abstractions, not defects.
* **It does not claim the seven repairs are the only defects.** The corpus is
  863 files of other people's code; it found seven defects in the analyser and
  it may well have found only seven of them. **TWO OF THE SEVEN WERE NOT
  FOUND BY THIS CORPUS AT ALL** — they were found by the ecosystem baseline,
  after the repairs of the other five had made the parser read whole blocks
  correctly, and two defects that had been hidden behind a wrongly swallowed
  block became visible. A corpus that grades the analyser is a corpus that
  finds more defects the better the analyser gets.
* **It does not claim the `.tmp/` tree is worthless.** The files in it are
  real MoonBit, and the analyser can read them — with `--exclude`, which
  existed before this round. What changed is that the analyser no longer
  reads a tree **the project itself** has excluded, without being asked.
* **It does not claim the peer parses these files.** The peer's coverage is
  measured elsewhere (`scripts/qa/peer_scan.mjs`), on its own corpus, and
  nothing here changes it.
* **It does not claim the ecosystem baseline is still right.** A baseline
  measured with the published build is a baseline of the published build; the
  controlled re-baseline is its own step, and it is named as such.
* **It does not claim the analyser can follow a qualified call.** It cannot:
  `@app.helper(n)` is read as a **method call** — `@app` is a name and
  `.helper` is a field — and the interpreter's method branch records the call
  and returns an unknown value **without ever entering a user function**. That
  is a **blind spot with a name**, and it is not repaired by this round — it
  was found here by a number that moved, and the repair would change every
  count in this report, so it belongs to the next round with its own controlled
  experiment. What this round claims is only that
  the blind spot is **measured**, not that it is closed.
