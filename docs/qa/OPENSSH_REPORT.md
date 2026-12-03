# The openssh report — what was reported, what was measured, and what was adjudicated

**Date:** 2026-12-03.
**Corpus:** `riantr/moonbit_openssh@latest` → **0.2.4** — **383** `.mbt` files,
**3,077** functions, **103** packages.
**Toolchain:** `moon 0.1.20261126` (ccd306a, 2026-11-26), Windows 11.

This is the record of a report that came from **outside** this project: someone
pointed the published analyser at a module and read its output. Three of the
things they reported were false positives, and **all three were this
analyser's own bugs**. Two of the four claims did not reproduce, and this
document says so rather than quietly dropping them.

The measurements below are reproducible:

```sh
# the scan
_build\native\debug\build\src\cli\cli.exe analyze riantr/moonbit_openssh@latest \
  --out _build\qa\openssh --funnel --trials 4
moon build src/cli --target wasm
& "$env:USERPROFILE\.moon\bin\moonrun.exe" _build\wasm\debug\build\src\cli\cli.wasm \
  analyze riantr/moonbit_openssh@latest --out _build\qa\openssh_wasm --funnel
```

---

## 1. What was reported, and what the measurement says

| the report | the measurement | the verdict |
| --- | ---: | --- |
| the scan crashes — 455 events overflow the wasm linear memory | **5,033,310** events, **749.1 MB** of trace, exit **0** | **NOT REPRODUCED** |
| `FFI-LENGTH-MISMATCH` — all false | **27** rows | **TRUE — the check compared NAMES, not LENGTHS** |
| `TAINT-INDEX` / `TAINT-INDEX-RANGE` — systematic | **500** rows removed on the wasm artifact | **TRUE — the dynamic layer still had the blanket loop rule** |
| `DEAD-CODE` — all false | **0** rows | **NOT REPRODUCED** |

### 1.1 The crash did not reproduce, on any of the three ways

| build | trials | events | findings | trace | result |
| --- | ---: | ---: | ---: | ---: | --- |
| native, this tree | 4 | 3,227,548 | 1,729 | 479.2 MB | exit **0** |
| wasm, this tree | 8 | 5,033,310 | 1,822 | 749.1 MB | exit **0** |
| wasm, the published **0.1.40** | 8 | 5,033,310 | 1,822 | — | exit **0** |

The published artifact and the local build agree on the event count to the
digit, so the difference between them is not the version. **The crash is not
in this analyser on this module**, and closing that claim needs the exact
command, the error text, the module version and the machine's memory — none of
which this record has.

### 1.2 `DEAD-CODE` did not reproduce

**0** rows on the native build, **0** on the wasm build, **0** through the
published `0.1.40`. Whatever was reported, it was not this module at this
version.

---

## 2. The FFI length check was comparing NAMES

### 2.1 The family says LENGTHS; the check said NAMES

`src/app/family.mbt` states the family as:

> the integer parameter is the LENGTH of the pointer parameter … and the
> argument is a literal or the length of a DIFFERENT object, so the
> disagreement is a fact and not a guess

The check implemented that by comparing **names**: the name the length was
spelled with, against the name the object was passed under. Two shapes in
`openssh@0.2.4` break it, and **every one of the 27 rows was one of them**.

**A length-preserving copy.** `src/agentpipe/agentpipe_native.mbt:54-55`:

```moonbit
let bytes = utf8_bytes(name)
let view = Bytes::from_array(bytes)
mb_agentpipe_server_create(view, bytes.length())
```

`view` is a DIFFERENT object from `bytes` — the call is handed `view` — but
`Bytes::from_array(bytes)` copies the bytes and keeps their count, so `view`
holds exactly `bytes`' length. The check reported:

> 'mb_agentpipe_server_create' is given the length of 'bytes', which is not
> one of the objects it is given ('view').

**An allocation named by its size.** `src/keyperm/keyperm_native.mbt:34-39`:

```moonbit
let bytes : FixedArray[Byte] = FixedArray::make(path.length(), b'\x00')
let b = Bytes::from_array(bytes)
mb_keyperm_protect(b, path.length())
```

`b` is `path.length()` bytes long. The check could not see the allocation, so
it reported the same false disagreement.

### 2.2 The repair

The check now follows the bindings and compares the **DATA** each object
holds:

- `ffi_length_root` — the name of the data whose length an expression
  describes: `x` names `x`; `x.length()` names `x`; a length-preserving copy
  names what it copies; an allocation names the size it was made with.
- `ffi_binding_of` — the expression a local was bound to, searched in the
  function's own statements, so the chain `bytes → view` and
  `path.length() → bytes → b` is followed.
- `ffi_object_length_root` — the chain, followed to a fixed depth, with a
  cycle stopping it.

**MEASURED: 27 → 0** on `openssh@0.2.4`, native and wasm alike.

### 2.3 The family is NOT silenced

Two pins, one in each direction:

| pin | expectation | what it proves |
| --- | ---: | --- |
| *a length of an object the call is given through a copy is not reported* | **0** | the repair works |
| *a length of an object the call is given through an allocation is not reported* | **0** | the repair works |
| *a length of an object the call is not given is still reported* | **1** | **the repair did not silence the family** |

---

## 3. The dynamic layer still had the blanket loop rule

### 3.1 The rule

> when the loop's condition is tainted, every NUMBER the condition reads is
> tainted too

`src/app/interp.mbt` applied it to the state going into the loop body, so:

```moonbit
for i = 0; i < s.length(); i = i + 1 {
  s[i]        // <- TAINT-INDEX, every time
}
```

The counter `i` was compared with a tainted bound and incremented by one, so
the rule tainted it — and the index `s[i]` was then a tainted index. The
value the interpreter OBSERVED for `i` was **0, 1, 2, …**.

### 3.2 The abstract layer had dropped it, eight releases earlier

The abstract layer never had this rule. IFDS Phase 1 removed it, and
`docs/qa/IFDS_PHASE1.md` records why:

> The tainted value is the *bound*, and the counter does not carry the bound's
> taint.

The same document records what was left undone:

> **The L1 still has its implicit flow.** The dynamic layer marks the numbers
> a tainted loop condition reads as tainted. That is a different engine with
> different semantics — it reports what it *observed* — and Phase 1 left it
> alone.

That is the defect, stated in the project's own records, and it stayed for
eight releases.

### 3.3 The length, and the split

The repair needed a second decision, because the blanket rule was not the
only source of the taint: **`.length()` inherited the receiver's taint**. So
`i < s.length()` was tainted even when the counter was not.

The abstract layer already says what the right rule is, and it says it in two
parts (`src/app/abs.mbt`):

- an ARRAY's length takes the **SIZE's** taint — *"the sources that decide
  HOW MANY elements there are. It is NOT the contents' taint"*;
- a STRING's length takes the **STRING's own** taint, because a string's
  length is a function of the string's own bytes.

The dynamic layer now says the same. The split matters, and the ground truth
pins it:

| ground truth | needs |
| --- | --- |
| GROUND TRUTH 2 — `let n = user.length(); ys[n]` is a sink | the STRING's half |
| GROUND TRUTH 3 — `Array::make(user.length(), 0)` is a tainted allocation | the STRING's half |
| nothing | the ARRAY's half |

MEASURED on this toolchain: `"é".length()` is **1**, and `s[0]` is the
character — so a string's length is a CHARACTER count, not a byte count.

### 3.4 The measurement

| | findings | taint sinks | `TAINT-INDEX` | `TAINT-INDEX-RANGE` | `TAINT-ALLOC` | `FFI-LENGTH-MISMATCH` |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| wasm, before | 1,822 | 733 | 600 | 352 | 16 | 27 |
| wasm, after | **1,289** | **227** | **426** | **23** | **13** | **0** |
| native, before | 1,729 | 644 | 581 | 282 | 16 | 27 |
| native, after | **1,274** | **216** | **422** | **16** | **13** | **0** |

And the L2's own column, which the repair did not touch:

| | L2 findings | the L2's own rows |
| --- | ---: | ---: |
| before | 947 | 313 |
| after | **947** | **313 — 0 gone, 0 added** |

### 3.5 The adjudication: were any of the removed rows TRUE?

The abstract layer never had the blanket rule, so its verdict on every one of
those sites is an **independent adjudication**. Of the **500** removed rows on
the wasm artifact:

- **490** are at sites where the abstract layer makes **no** tainted-index
  claim at all — the dynamic layer had invented them;
- **10** are at sites where the abstract layer **does** claim it — and there
  the claim **SURVIVES**, in the stronger form. The row that remains is the
  abstract layer's: an **error** naming the parameter (`tainted value from
  parameter 'buffer_len' may reach an array index / buffer offset`), where the
  one that went away was the dynamic layer's weaker **warning** about the same
  site.

**NOT ONE CLAIM WAS LOST.** The ten sites are the same ten on the native
build, and the cross-check is in `_build/measure_loop_taint.mjs`.

---

## 4. The falsification

A pin that cannot go red is not a pin. `scripts/qa/loop_taint_falsify.mjs`
puts the old behaviour back — **three** mutations — and requires the pin that
polices each one to go red:

| mutation | the pin that must go red | measured |
| --- | --- | --- |
| **M1** the blanket loop rule returns | *the loop counter is not tainted by the bound it is compared against*; *a tainted string's length in a loop bound does not taint the counter* | **2 red** |
| **M2** an array's length inherits its contents' taint again | *an array's length does not carry its contents' taint* | **1 red** |
| **M3** the FFI check compares names instead of lengths | *a length of an object the call is given through a copy is not reported*; *…through an allocation…* | **2 red** |

and the pin that must stay **green** — *a length of an object the call is not
given is still reported* — stayed green, or the check would have failed.

The mode is the gate's own: **exit 1 when a pin stayed green**. The step is
`node scripts/qa/loop_taint_falsify.mjs` in `scripts/qa/gate-steps.json`.

---

## 5. What the corpus did, and what it did not

The committed corpus was regenerated with the published recipe, because the
corpus is what the analyser sees:

| | before | after |
| --- | ---: | ---: |
| doubleML taint sinks | 265 | **77** |
| doubleML events | 508,422 | **507,978** |
| static-analysis taint sinks | 293 | **144** |
| static-analysis events | 677,028 | **677,003** |
| doubleML L2 findings | 3,356 | **3,356** |
| static-analysis L2 findings | 190 | **190** |

**The L2 column did not move at all** — the abstract layer had already dropped
the rule — and the ecosystem baseline moved with the corpus:
`moonbitlang/x` **194 → 187** findings, `moonbitlang/async` **268 → 265**, and
the `FFI-LENGTH-MISMATCH` row in `moonbitlang/async` is **gone**.

---

## 6. The gap in the harness, stated

**The defect was found by a user, not by the harness.** The ecosystem
regression set is three modules chosen by the registry's DOWNLOAD RANKING:
`moonbitlang/x`, `moonbitlang/async`, `moonbitlang/lexer`. **A rule that only
shows up in code that reads the network is not exercised by three
cryptographic libraries**, so the blanket rule was invisible to the set — and
the `FFI-LENGTH-MISMATCH` shape needs a byte buffer built from a length, which
none of the three has either.

What this release does about it:

- this tree's own source is now a regression target for the rule
  (`src/app/loop_taint_wbtest.mbt`), and the repair is **falsifiable**;
- the release notes name the gap, rather than the harness quietly becoming
  "complete".

What it does **not** do: the regression set is still three targets. Widening it
to a module that reads the network is a decision for the next release, and
this document does not pretend it was taken.

---

## 7. What the repair did to this project's own records

Two of the checks that guard this tree went RED while the repair was being
made, and both of them were about the analyser's claims about its **own**
source. They are recorded here because they are part of what the repair
changed, and because the second one is a blind spot the analyser still has.

### 7.1 The register of the analyser's claims: 62 → 35

`src/app/selfscan_guards_wbtest.mbt` holds the register: every claim the
analyser makes about its own source, and the guard that answers it.
`scripts/qa/selfscan_register.mjs` re-measures it on every gate run, in both
directions — every claim the analyser makes must be in the register with the
count that was measured, and every claim in the register must still be made.

The register said **62** claims. The analyser now makes **35**. The
twenty-seven that went are the claims that rested on the two rules this
release removed:

| the claim that went | how many | what it rested on |
| --- | ---: | --- |
| `TAINT-INDEX-RANGE` | 19 | the index is in a tainted RANGE — the blanket rule tainted the BOUND, and a container's length inherited its contents' taint |
| `TAINT-INDEX` | 8 | the index itself was tainted — the blanket rule tainted the COUNTER, and a container's length inherited its contents' taint |

Each of them is accounted for by an **independent adjudication**: the abstract
layer never had the blanket rule — it states the relation instead (*"the
counter's VALUE is bounded by the bound"*, so a tainted bound makes a tainted
RANGE and not a tainted counter) — and it separated a container's SIZE from
its CONTENTS in IFDS Phase 2.

The cross-check on `openssh` is the evidence that these were **false** and not
merely gone: of the **500** rows the repair removed, **490** sat at sites
where the abstract layer makes no tainted-index claim at all, and **10** sat
at sites where its claim survives and is stronger (§3.5).

The register was rewritten from the measurement, row by row. A register that
kept the twenty-seven would be stating claims the analyser does not make; a
register that dropped them without saying why would be hiding the repair.

### 7.2 The analyser found a FALSE claim of its own — in the repair's own code

The same check reported one claim the analyser still made and the register did
not carry: an **unreachable** branch in `src/app/ffi.mbt`, in the FFI
repair's own new code. The claim was **false** — the branch is reached
whenever the analyser cannot name an object's length — and the cause was a
blind spot the analyser has always had:

> **A `match` STATEMENT is read as a statement the analyser does not model.**

`src/app/parser.mbt` turns a match statement into an unsupported statement,
so a flag that is set inside one is **invisible** to the abstract layer. The
new FFI code set `every_object_measurable = false` inside a `match`, so the
layer read the guard below it as always true and reported the branch as
unreachable.

The code was rewritten so the flag is set by an `if`, the abstract layer can
see it, and the `UNREACHABLE` row is gone — the family count of the live
self-scan went **30 → 31 → 30**. The blind spot itself is **not** fixed: a
`match` statement is still not modelled, and a flag set inside one is still
invisible to the abstract layer. It is written down here rather than left for
the next reader to find.

### 7.3 The falsifier runs on a COPY now

The first version of `scripts/qa/loop_taint_falsify.mjs` rewrote the tracked
files and **refused to run** while they carried uncommitted work — and the
files it polices are uncommitted by definition until the release is made. The
step was therefore **UNKNOWN** (exit 2) exactly when it was needed. It now
copies the tree into a scratch directory **outside** the repository, mutates
the **copy**, runs `moon test` there, and checks a **control**: the unmodified
copy must be green, or "the pin went red" would say nothing.
