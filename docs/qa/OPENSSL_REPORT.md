# The openssl report — what was reported, what was measured, and what was adjudicated

**Date:** 2026-12-04.
**Corpus:** `riantr/moonbit_openssl@0.1.0` — a local checkout at
`D:\src\MiniMax\Projects\MoonBit\moonbit_openssl`, **1,646** `.mbt` files,
of which **1,548** are under `.ref/`.
**Toolchain:** `moon 0.1.20261126`, Windows 11.
**This tree:** `b93dd54` (the published **0.1.42**) plus the repair this
document describes.

This is the record of a report that came from **outside** this project:
someone pointed the analyser at a module and read its output. Every claim in
it was about the **tool**, not about the module — a line number that pointed
at the wrong line, an evidence field that contradicted the code, one family
that had three different counts, a table with repeated rows, and a finding
set that mixed a third party's code into the module's own.

**Every claim reproduced.** The report's numbers are the numbers this
document measures: **606** findings, **72** project-level `TAINT-INDEX` rows,
**21** of them on a line with no array index on it, **501** findings under
`.ref/`, and the three different counts for `DEAD-CODE`. The before and
the after were measured **on the same tree, with the same command**, by
building the pre-repair commit in a worktree and running both.

**Every number here has a rule.** A count is only a number with the rule
that produced it. Where this document publishes a count, the rule is in the
sentence next to it, and §9 says how to recompute it.

---

## 1. What was reported, and what the measurement says

| the report | the measurement (before the repair) | the verdict |
| --- | --- | --- |
| line numbers drift; 21 of 72 project `TAINT-INDEX` rows point at a line with no index on it | **17** rows point at a line with no `[` at all and **4** more at a `fn` signature whose `[` is a type annotation — **21** | **TRUE — the lexer read a byte literal as three tokens** |
| the evidence field contradicts the code (`of length 0`, index `-1`, `x[-192]`) | the evidence printed the **model's** index value where the source's index expression belongs: every one of the 24 `digest.mbt` rows read `b[-1] of length 0`, `b[0] of length 0`, … `b[6] of length 0` | **TRUE — one field carried two meanings** |
| one family, three counts: summary **16**, findings **7**, report **17** rows | the summary counted the **rows** of the findings table (**16**, of which **7** distinct), the sidecar counted the **distinct findings** (**7**), and the report holds those 16 rows plus **one** family-count row in §5.11 | **TRUE — the tables were a second, drifting copy of the rule** |
| the report's tables have repeated rows (**54** groups, **159** rows) | **54** groups, **159** rows — **the same number**, measured with the same rule (the same table row text, anywhere in the report) on the same 8,332-line report | **TRUE** |
| the scope mixes in dependencies: **501** of **606** findings under `.ref/core` | **501** findings under `.ref/` — of which **495** in `.ref/core` and **6** in `.ref/mb-hash` | **TRUE — the report did not say which side a finding was on** |

---

## 2. Defect A — the line a finding is filed on

### 2.1 The mechanism, measured

The lexer had no byte-literal branch. `b'\x00'` was read as the identifier
`b`, then a character, then an integer — and the character literal that
followed the integer consumed **whatever came next**:

* the **newline** that ended the line, so every line after it was one line
  too low — one more too low for every further byte literal in the file; or
* the **`)`** that closed the call around it, so the parse of the whole
  expression went with it.

Both were confirmed against the toolchain, not against memory. A MoonBit
**byte** literal is one byte, and the escapes are the toolchain's own:

| the literal | the toolchain | the lexer now reads |
| --- | --- | --- |
| `b'\x00'`, `b'A'`, `b'\xFF'`, `b'\n'`, `b'\r'`, `b'\t'`, `b'\''`, `b'\\'` | **accepted** | yes |
| `'\u{41}'`, `'\x41'`, `'\\'`, `'\"'` | **accepted** | yes |
| `'\0'` and `b'\0'` | **rejected** (error 3001) | `\0` is read as the character `0`, which is what a source that cannot exist would get |
| `b'\u{41}'` | **rejected** (error 3001) | yes — `\u{...}` is a **char**-literal escape, and a byte literal may not carry one |

(Every verdict in that table is a `moon check` run on a package that holds
only that literal; §9 says how.)

The openssl tree has **2,920** byte literals in **292** files. (A count of
the `b'` **marker** gives 3,176 in 327 files; the marker also fires inside
strings and comments, so it is not a count of literals.)

### 2.2 The drift is countable, and the reporter's line numbers are the drift

The drift at a line is the number of **end-of-line** byte literals above it
— the ones that ate a newline. Every one of these reproduces:

| the file | the true line | the end-of-line byte literals above it | the line the report saw |
| --- | ---: | --- | ---: |
| `rsa/rsa.mbt` | **508** | 6 — lines 300, 301, 302, 379, 380, 387 | **502** |
| `md/blake2.mbt` | **113** | 1 — line 63 | **112** |
| `md/blake2.mbt` | **174** | 2 — lines 63, 133 | **172** |
| `md/blake2.mbt` | **184** | 2 — lines 63, 133 | **182** |
| `md/digest.mbt` | **672** | 4 — lines 433, 440, 454, 494 | **668** |
| `md/digest.mbt` | **681** | 4 | **677** |
| `md/digest.mbt` | **690** | 4 | **686** |
| `md/digest.mbt` | **703** | 4 | **699** |
| `ssl/handshake.mbt` | **587** | 11 | **576** |

`rsa/rsa.mbt` has six of them before line **508**, so the finding on the
true line **508** was reported at **508 − 6 = 502** — exactly the line the
report names, and the line the report says points at a comment. The report's
guess that the real `salt[i]` was at 500 is the other `salt[i]` in that
function; the one the finding is about is the read at 508.

**The row did not move — it changed kind.** After the repair, `rsa/rsa.mbt`
has no `TAINT-INDEX` row at all: the finding at 502 became two
`TAINT-INDEX-RANGE` rows, at **508** and **516**, the true lines. The old
parse saw `salt[0]`, a constant index; the new parse sees the tainted index
where the source has it.

`ssl/handshake.mbt:576` is the **other** mechanism: every byte literal in
that file is mid-line, so none of them ate a newline — they ate a `)`, and
the parse shifted. The finding the report saw on the `}` at 576 is the one
on the true line **587**, `body[cursor]`.

**AND THE ROWS THE REPORT CALLED "ACCURATE" WERE NOT.** The report says the
last four of each `digest.mbt` group (690-693 and 703-706) were right.
They were not: the drift below the fourth end-of-line byte literal is a
uniform −4, so the row reported at 690 is the finding for the statement at
**694**. It *looked* right because the source at 690 also carries a
subscript — `(b[off].to_uint64() << 56)` — so a reader sees an index on the
line and stops there. Pairing the two sidecars row by row settles it:

```
before 668  "b[-1] of length 0"   ->  after 672  "b[off] = -1 (synthesized input; array length 0 as modelled)"
before 690  "b[3] of length 0"    ->  after 694  "b[(off + 4)] = 3 (synthesized input; array length 0 as modelled)"
before 693  "b[6] of length 0"    ->  after 697  "b[(off + 7)] = 6 (synthesized input; array length 0 as modelled)"
```

### 2.3 Before and after, on the same tree, with the same command

```sh
# the BEFORE: the published 0.1.42, built in a worktree
git worktree add _build/qa/old_tree b93dd54
(cd _build/qa/old_tree && moon build src/cli --target native)
_build/qa/old_tree/_build/native/debug/build/src/cli/cli.exe analyze \
  --dir D:/src/MiniMax/Projects/MoonBit/moonbit_openssl \
  --out _build/qa/openssl_before --quiet

# the AFTER: this tree, the same command
_build/native/debug/build/src/cli/cli.exe analyze \
  --dir D:/src/MiniMax/Projects/MoonBit/moonbit_openssl \
  --out _build/qa/openssl_default --quiet
```

**Off-site** means: the source line the finding is filed on carries **no
subscript**. A subscript is a `[` whose name starts lower-case, with `_`,
or is a digit — it may be a field access (`self.watched[...]`,
`self.0[...]`) or the result of a call (`self.buf()[...]`). A **type
annotation** (`FixedArray[Byte]`) names a type, and a type name starts with
a capital, so it is not a subscript.

| the default scan (level 1) — the configuration the report used | before | after |
| --- | ---: | ---: |
| findings, whole tree | **606** | **821** |
| findings in the module's own code | 105 | **216** |
| findings in a vendored dependency | 501 | **605** |
| project-level `TAINT-INDEX` rows | **72** | **71** |
| ... of those, off-site | **21** (17 with no `[` at all) | **0** |
| dependency-level `TAINT-INDEX` rows | **199** | **199** |
| ... of those, off-site | **0** | **0** |

| the full funnel (`--funnel --trials 4`, level 3) | before | after |
| --- | ---: | ---: |
| findings, whole tree | **2,290** | **2,754** |
| project-level `TAINT-INDEX` rows | **154** | **188** |
| ... of those, off-site | **43** (35 with no `[` at all) | **0** |
| dependency-level `TAINT-INDEX` rows | **459** | **465** |
| ... of those, off-site | **0** | **0** |

The finding count moved because the **parse** moved: with the `)` restored,
the analyser reads statements the old parse had lost. That is the point of
the repair — the old numbers were about a different program. The whole
movement is attributable, family by family, and it adds up:

| the family | before | after | |
| --- | ---: | ---: | ---: |
| `FFI-ADDRESS-UNKNOWN` | 115 | 263 | **+148** |
| `TAINT-ALLOC` | 42 | 108 | **+66** |
| `TAINT-INDEX` | 271 | 270 | **−1** |
| `TAINT-INDEX-RANGE` | 16 | 18 | **+2** |
| the other seven families | unchanged | unchanged | 0 |
| **total** | **606** | **821** | **+215** |

### 2.4 The repair

`src/app/lexer.mbt` reads a byte literal as **one token** (`lex_quoted`), a
literal **never crosses a newline**, and the escapes are the ones MoonBit
writes: `\n`, `\r`, `\t`, `\b`, `\f`, `\\`, `\'`, `\"`, `\xHH` and
`\u{...}`. `\0` is not among them, because the toolchain does not accept it
in either form.

---

## 3. Defect B — the evidence field

**Before:** `b[-1] of length 0` — the **model's** index value printed where
a reader looks for the source's, and the model's array length printed as a
fact about the code. An index that is a constant in the source was printed
the same way, so one field carried two meanings.

**After:**

```text
b[off] = -1 (synthesized input; array length 0 as modelled)
b[(off + 4)] = 3 (synthesized input; array length 0 as modelled)
```

The index expression is the **source's** — `b[off]`, `b[(off + 4)]` — so the
reader can find it in the code; the value is the **analyser's**, and it says
so; and the array length is marked `as modelled`, because for a parameter
array it is the length the analyser had and not the length the source
declares.

---

## 4. Defect C — one family, three counts

**Before:** the summary said `dead_code: 16`, the sidecar held **7**
`DEAD-CODE` findings, and the report's table had **17** rows. The sidecar
deduplicated on `(kind, file, line, function, message)`; the tables did not,
and the summary counted the table.

The 17 lines are: **16** rows in the findings table of §4.2 — 7 distinct
findings, one of them (`unique_lcs` at `.ref/core/diff/unique_lcs.mbt:45`)
printed **6** times — and **one** family-count row in §5.11. The summary's
**16** is the row count; the sidecar's **7** is the finding count. Two
rules, one family, two numbers.

**After:** the deduplication happens **before** the report is built, so the
three numbers are **7 / 7 / 7** — one set, counted once, in three places.
A `grep` for `DEAD-CODE` in the repaired report still finds **9** lines:
the 7 finding rows, plus the family rows of the two count tables (§5.11 and
the new §10.1). Those two are the report saying how many, not a third
count of the findings.

---

## 5. Defect D — the repeated rows

**The metric matters, so it is written down.** Two are used here.

* **The reporter's:** the same table row **text**, anywhere in the report.
* **The gate's:** the same table row **twice in the same section** — the
  rule `scripts/qa/byte_literal.mjs` checks.

| | the reporter's metric | the gate's metric |
| --- | ---: | ---: |
| before, default scan | **54 groups / 159 rows** | 48 groups / 136 rows |
| before, full funnel | 415 groups / 988 rows | 406 groups / 950 rows |
| after, default scan | 17 groups / 47 rows | **1 group / 2 rows** |
| after, full funnel | 24 groups / 72 rows | **1 group / 2 rows** |

The reporter's **54 groups / 159 rows** is reproduced **exactly**, on the
same 8,332-line report (the table rows count 6,434 by this document's
count, 6,432 by the reporter's).

The gate's metric is the one the repair is judged by, and it goes from 48
groups to **one**. The one that is left is `Fd::from_unix` at
`.ref/core/async/internal/fd_util/pipe.mbt:31`, reported at one site by two
layers — a finding about the analyser, not about the module, and the next
round's business.

Under the reporter's metric the count does not go to zero, and it should
not: the report prints the family table **twice** (the count table and the
new scope table) and prints a header and a separator row in every table, so
the same text appears in two places **on purpose**. The repair removed the
rows that were duplicated by accident; the rows that are duplicated by
design are the report doing what it says it does.

Two causes, both fixed:

* the ranges table split a qualified name on its **first** `::`, so
  `Double::pow` put the type name in the function column and the method
  name in the variable column — the same row, spelled two ways, 20 times
  over;
* a table cell with a newline in it **ends the row**, and the rest of it is
  read as another one — the FFI declarations are multi-line.

---

## 6. Defect E — the scope of a finding

**Before:** the report did not say whether a finding was about the module or
about a copy of somebody else's code. On the openssl tree, `.ref/core` is
`moonbitlang/core` — **its own `moon.mod`**, another module — and **501 of
606** findings were under `.ref/`: **495** in `.ref/core` and **6** in
`.ref/mb-hash`.

**After:** every finding is filed on one of two scopes, and the report says
which:

* the findings tables carry a **Scope** column;
* §10.1 states the split, family by family;
* the summary carries `findings_project` and `findings_dependency`;
* the sidecar carries a `scope` field per row, so a consumer can filter.

| the default scan | project | dependency | total |
| --- | ---: | ---: | ---: |
| findings | **216** | **605** | **821** |
| the full funnel | **713** | **2,041** | **2,754** |

The rule is the **first segment** of the path, so `md/digest.mbt` is the
module's and `md/vendor/digest.mbt` is too. The names are a list, and the
list is stated in the report and in `src/app/scope.mbt`: `.ref`, `.mooncakes`,
`.repos`, `vendor`, `vendored`, `third_party`, `thirdparty`, `deps`,
`_deps`. A project that vendors under a name of its own can drop the
directory from the analysis with `--exclude <name>`.

---

## 7. What is pinned, and how it can fail

| the repair | the pin | the falsifier |
| --- | --- | --- |
| the byte literal is one token, and the line after it keeps its line | `src/app/lexer_test.mbt` | `scripts/qa/byte_literal_falsify.mjs`, M1 and M2 |
| the escapes are MoonBit's, and a literal never crosses a newline | `src/app/lexer_test.mbt` | M2 |
| the evidence names the source's expression and marks the value | `src/app/lexer_test.mbt` | M3 |
| the scope of a file | `src/app/scope_test.mbt` | M5 |
| the report, the summary and the sidecar agree | `scripts/qa/byte_literal.mjs` (17 checks on a corpus the check builds itself) | — |

**The falsifier runs on a copy** (a gate step that cannot run while the tree
is dirty is not a gate step), with a **control**: the unmodified copy must
be green, or "the pin went red" would say nothing. And with the **historical
file**: M4 puts the lexer back exactly as it was at `b93dd54` — taken from
git, not retyped — and requires it to make **exactly** the same pins red as
M1 and M2 together. The minimal mutations are the old behaviour, or they are
not.

**A NOTE ON THE FIRST VERSION OF THE PINS.** The first pins wrote their
source as `"let a = b'\x00'\n"`. MEASURED: a MoonBit **string** literal
decodes `\x00` into a NUL byte (the toolchain calls that syntax deprecated
in strings), so the lexer was being handed a bare NUL and the pins were
measuring a shape the real source never has — one of them passed on the
**old** code, which is what a pin that cannot fail looks like. The fixtures
now carry the doubled backslash, and a pin says so.

---

## 8. What was NOT done, and why

* **The committed corpus (`reports/`) was not regenerated.** The repair moves
  findings and their evidence, so the corpus no longer describes this tree.
  It is regenerated at the next release, with the published recipe.
* **moonx was not touched.** It is the MoonBit toolchain, not this project:
  it cannot pass `--help`, `--json` or `--taint` to the three tools — every
  one of them turns into "cannot locate source for target" — and it writes
  "Registry index updated successfully" to **stderr**, which raises an
  exception in a script that runs under `$ErrorActionPreference='Stop'`.
* **LunaShield was not touched from this repository.** It is another
  project; its own round is `docs/qa/LUNASHIELD_REPORT.md` in
  `riantr/LunaShield`.
* **`Fd::from_unix` is still reported twice.** One site, two layers, one
  identity. The deduplication now removes it from the tables, and the
  remaining pair is a finding about the analyser, not about the module.

---

## 9. Reproduce

**The driver is in the repository:** `scripts/qa/openssl_measure.mjs`. It
recomputes every number in this document from the four artefact directories
and prints the rule next to each one. It is not a gate step — it needs the
corpus checkout and the before-artefacts — so it is a tool you run, not a
check the gate runs.

```sh
node scripts/qa/openssl_measure.mjs        # the four artefacts, the rules, the numbers
```

```sh
# the repair's own checks
node scripts/qa/byte_literal.mjs            # 17 passed
node scripts/qa/byte_literal_falsify.mjs    # 11 passed

# the scan, before and after
git worktree add _build/qa/old_tree b93dd54
(cd _build/qa/old_tree && moon build src/cli --target native)
_build/qa/old_tree/_build/native/debug/build/src/cli/cli.exe analyze \
  --dir D:/src/MiniMax/Projects/MoonBit/moonbit_openssl \
  --out _build/qa/openssl_before --quiet
moon build src/cli --target native
_build/native/debug/build/src/cli/cli.exe analyze \
  --dir D:/src/MiniMax/Projects/MoonBit/moonbit_openssl \
  --out _build/qa/openssl_default --quiet

# the funnel, before and after
_build/qa/old_tree/_build/native/debug/build/src/cli/cli.exe analyze \
  --dir D:/src/MiniMax/Projects/MoonBit/moonbit_openssl \
  --out _build/qa/openssl_before_funnel --funnel --trials 4 --quiet
_build/native/debug/build/src/cli/cli.exe analyze \
  --dir D:/src/MiniMax/Projects/MoonBit/moonbit_openssl \
  --out _build/qa/openssl_scope --funnel --trials 4 --quiet

# the finding counts
node -e "const s=require('./_build/qa/openssl_default/riantr_moonbit_openssl_0.1.0_summary.json');console.log(s.findings,s.findings_project,s.findings_dependency)"
```
