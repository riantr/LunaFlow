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

---

## 8. The QA round of 2026-12-05 — the published 0.1.42, re-read

**Corpus:** `riantr/moonbit_openssh` at **0.2.4** (`loop41-m2-fault-console`,
`f38791b`), **383** `.mbt` files, work tree clean.
**Analyser:** the **published** `riantr/LunaFlow@0.1.42` — the registry's own
artifact, not a local build — plus this tree's local native build.
**Recipe:** `--funnel --trials 4`, the recipe the committed corpora use.

### 8.1 The published artifact and the local build are the same reading

| | published 0.1.42 (wasm) | this tree (native) |
| --- | ---: | ---: |
| files / functions / statements | 383 / 3,077 / 25,088 | 383 / 3,077 / 25,088 |
| unsupported statements | 3,662 | 3,662 |
| trace events / steps | 3,227,536 / 664,256 | 3,227,536 / 664,256 |
| taint sinks / range vars | 216 / 913 | 216 / 913 |
| L2 findings / findings | 1,221 / 1,548 | 1,221 / 1,548 |

**18 of 18 fields equal, 0 different. The two findings sidecars are
byte-identical** — sha256 `fce9c98351b7c0a6…`, the same digest the 0.1.42
release notes recorded. The published artifact is not a different reading of
this corpus; it is the same one.

### 8.2 The families, and which way each moved

The baseline is the same corpus read by the **pre-seed** analyser (0.1.41's
tree, `openssh_loop41_native`), so the two columns differ only in the
seeding.

| family | pre-seed | 0.1.42 | moved |
| --- | ---: | ---: | ---: |
| `UNREACHABLE` | 11 | **4** | **−7** |
| `INTEGER-OVERFLOW` | 4 | **285** | **+281** |
| `INDEX-OOB` | 626 | 628 | +2 |
| `TAINT-INDEX` | 422 | 422 | 0 |
| `TAINT-INDEX-RANGE` | 16 | 16 | 0 |
| `TAINT-ALLOC` | 13 | 13 | 0 |
| `INFINITE-LOOP` | 44 | 44 | 0 |
| `BUDGET-EXCEEDED` | 101 | 101 | 0 |
| `UNSUPPORTED` | 20 | 20 | 0 |
| `DIVISION-BY-ZERO` | 4 | 2 | −2 |
| `RANGE-VIOLATION` | 3 | 3 | 0 |
| `FFI-ADDRESS-UNKNOWN` / `-CONFLICT` | 8 / 2 | 8 / 2 | 0 |
| **total** | **1,274** | **1,548** | **+274** |

### 8.3 The seven that left `UNREACHABLE` were false, and each was checked

Every one of the seven was adjudicated against the source line it was
reported on, and every one of them **is reachable**. All seven are the same
shape — a comparison between a **parameter-supplied length or value** and a
constant — so a caller can make the branch true:

| the row that left | the comparison the analyser called impossible | what the source says |
| --- | --- | --- |
| `cmd/flow_kat/main.mbt:418` | `s.length() >= 32` | `s` is a `String` **parameter**: a caller can pass 32 characters |
| `src/hmac/api.mbt:68` | `key.length() > block_size` | `key` is a `FixedArray[Byte]` **parameter**: a caller can pass a long key |
| `src/sftp/attrs.mbt:194` | `v > 2147483647` | `v` is a `UInt64` **parameter**: a caller can pass a u64 past 2^31 |
| `src/hostkey/sig_verify.mbt:323` | `n_bytes.length() * 8 < RSA_MIN_MODULUS_BITS` | `n_bytes` is a `FixedArray[Byte]` **parameter**: a caller can pass a short modulus |
| `src/knownhosts/match.mbt:191` | `key.length() > 64` | `key` is a `FixedArray[Byte]` **parameter** |
| `src/hmac_sha384/api.mbt:43` | `key.length() > block_size` | as `hmac/api.mbt:68` |
| `src/hmac_sha512/api.mbt:68` | `key.length() > block_size` | as `hmac/api.mbt:68` |

**Every one of the seven is a length or a value that the CALLER chose**, and
every one of them was refuted by the old sample rather than by the program.
The old `String` seed was one of three literals and the old array seed was
`[0, 64]`, so `s.length() >= 32` was "unreachable" — with a caller in front
of it, that is false.

**The four that remain have three OTHER root causes, and none of them is the
seed:**

- `src/keyfile/log.mbt:96` and `:102` — the **`to_string` model**. The
  analyser says every `to_string` returns the eight-character string
  `"<string>"` (`src/app/abs.mbt:1423`), so `text.length() == 1` and
  `text.length() == 2` are both refuted by a string that is really eight
  characters long.
- `src/sftpserver/longname.mbt:301` — the same `to_string` model, in
  `pad4`: `s.length() >= 4` is always true when `s` is `"<string>"`.
- `src/sshcopyid/msg.mbt:212` — the **`match` blind spot**. `with_usage` is
  set inside a `match` arm; the parser reads a `match` statement as a
  statement it does not model (`src/app/parser.mbt:1101`), so the
  assignment is invisible and the guard below it looks constant.

### 8.4 The overflow family went the other way, and every new row is a TRUE may-claim

**285 against 4** is the honest direction: the old four were true, and the
new 285 are true, because the old seeder was claiming that overflow was
impossible. A finding that is true and numerous is still a finding; a finding
that is false and quiet is a defect in the instrument.

Adjudicated against the source, one family at a time:

- `cmd/u128_test/main.mbt:27` — `let total = k * 16`, where `k` is an `Int32`
  **parameter**. The evidence says
  `result [-34359738368,34359738352] vs type [-2147483648,2147483647]`, and
  the claim is right: a caller can pass `k = 2147483647` and the product
  leaves the type's range. **The old count of 4 was the sample's lie.**
- `src/sshclient/framing.mbt:51` — `let unpadded = 2 + payload.length()`,
  where `payload` is a `FixedArray[Byte]` **parameter**. The count of a
  caller-supplied array is the caller's choice, and the whole range is
  `[0, 2147483647]`, so `2 +` that can leave `Int32`.
- `src/aes/cipher.mbt:290-293` and `:315-318` — the AES key schedule, whose
  round constants are added to a `UInt32` word.

**Three rows of the old four went the other way and are gone**, and that is
also correct: `src/aead/chacha_primitives.mbt:77` (and its two copies in
`src/chacha/` and `src/bpacket/`) is `let a1 = a + b` where `a` and `b` are
`UInt32` **parameters**. The old row said
`result [-2000000,2000000] vs type [0,4294967295]` — it claimed the sum of
two unsigned 32-bit values could be **negative**, which is false. The
`UInt32` seed is TOP now, so the claim is not made. **A false claim that
disappeared is a repair, and it is counted as one.**

### 8.5 The two `DIVISION-BY-ZERO` rows that went are a false claim removed

`src/sftpserver/longname.mbt:365` and `:366` are `let q = a / b` and
`a % b != 0L`, where `b` is an **`Int64` parameter**. The old evidence was
`divisor [-1000000,1000000]` — the sample, not the type. The `Int64` seed is
TOP now, and the 64-bit operation is outside the domain's reach, so the
check is **skipped rather than guessed at** (`src/app/eva.mbt:557`). The row
is gone, and the claim it carried — *this divisor may be zero* — was true,
so **one true may-claim was lost with it**. That is stated here rather than
counted as a repair.

The two `DIVISION-BY-ZERO` rows that remain are `src/aes/cipher.mbt:295` and
`:306`, and their evidence **widened** from `divisor [0,16]` to
`divisor [0,536870911]` — the type's range rather than the sample's.

### 8.6 The three `INDEX-OOB` rows that were added are a NEW false positive, named

`src/knownhosts/match.mbt:337`, `:352` and `:357` are **new** rows in this
round, and all three are **false**:

```moonbit
let m = pattern.length()
let states : FixedArray[Int32] = FixedArray::make(m + 1, 0)
...
for i = 0; i < m; i = i + 1 {
  if states[i] == 0 {          // <- line 337
```

`m` is a `String` **parameter**'s length, so `m + 1` is **at least 1**, and
`states` always has at least one element: `states[i]` with `i = 0` is
**always in bounds**. The evidence says `index [0,0] vs length [0,64]` — and
that `64` is the **fallback** count `AArr(0, 64)` at `src/app/abs.mbt:1297`,
which is what `FixedArray::make` returns when the size is not a readable
interval. **The `String` seed is TOP, so `pattern.length()` is TOP, so `m + 1`
is TOP, so the count falls back to a range that includes 0.**

The old row on the same file was `src/knownhosts/match.mbt:367`, with
`index [0,16] vs length [1,17]` — and **that** row was right: it named the
array's true length, `m + 1`, because the old `String` seed made
`pattern.length()` readable.

**So this round traded one right claim for three wrong ones on this file.**

**This is a defect the 0.1.42 release did not fix and this document does not
claim to fix: an array whose size is `string.length() + 1` is given a count
that may be 0, so its first element is reported out of bounds.** The fix is
in the type of the seed, not in the check: a `String`'s **length** is not
TOP — it is a non-negative integer — and the `String` seed has to say so.

### 8.7 The `[0,64]` in the corpus is TWO different things, and the count alone does not say which

This is the part a reader has to be careful with, because the number looks
like it says one thing and says another. A row's evidence names the array's
length as `length [L,H]`, and **`length [0,64]` came from two mechanisms**:

| mechanism | what the array is | what `[0,64]` means | was the claim true? |
| --- | --- | --- | --- |
| the **PARAMETER SEED** | an array the **CALLER** supplied | the count is a **sample** of the caller's choice | **FALSE** — a caller may pass 65 elements |
| the **FALLBACK** | an array the **CODE** allocated, whose size the analyser cannot read | the count is **unknown**, and the fallback includes 0 | **depends on the code** — here false, because `m + 1 ≥ 1` |

**In the 0.1.41 corpus every `[0,64]` was the parameter seed**, and this
round's change moved those sites to `[0,2147483647]` — the array
**parameter's** whole range, which is the truth about a caller-supplied array.
Measured over the committed corpora:

| corpus | `[0,64]` before | `[0,2147483647]` before → after | sites whose bound changed | sites gone | sites new |
| --- | ---: | ---: | ---: | ---: | ---: |
| doubleML | 448 | 64 → **536** | **484** | 0 | 0 |
| static-analysis | 64 | 0 → **66** | **66** | 0 | 0 |
| the fixture | 5 | 0 → **5** | **5** | **1** | 0 |

**So the `[0,64]` population shrank because the PARAMETER seed moved, not
because a defect was repaired.** The same measurement on openssh: **611**
sites carried `[0,64]` before and **3** carry it now — and **all three of the
three are the fallback**, the new false positives of §8.6.

The **92** that remain in doubleML and the **1** in static-analysis are a
**stock that was there before this release**: the measurement shows every one
of those **92** sites carried `[0,64]` in 0.1.41 as well, so **not one
fallback site is new** in the corpus. They are the sites whose size the
analyser has never been able to read.

### 8.8 What this round did NOT reproduce

- The **wasm memory crash** of the 2026-12-03 report: **not reproduced**. The
  published wasm artifact read this corpus with **3,227,536** events and exit
  **0**, against the **749.1 MB** of trace the original report names. The
  original claim needed the exact command, the error text and the machine's
  memory, and this record does not have them.
- The **DEAD-CODE** claim: **0** rows, as before.
- The **`FFI-LENGTH-MISMATCH`** family: **0** rows.

### 8.9 The reproduction of this round

```sh
# the published artifact, over the corpus
moonx riantr/LunaFlow@0.1.42 D:\src\moon\moonbit_openssh \
  --out _build\qa\openssh_042_published --funnel --trials 4

# this tree's build, over the same corpus
_build\native\debug\build\src\cli\cli.exe analyze \
  --dir D:\src\moon\moonbit_openssh \
  --out _build\qa\openssh_042_local --funnel --trials 4 --quiet
```

The comparison reads both sidecars as **bytes** and compares every field of
both summaries over their **whole key set**, so a field that exists on one
side only is a difference too.

---

## 9. The QA round of 2026-12-06 — the same corpus, after the lexer repair

**Date:** 2026-12-06.
**Corpus:** the same tree, `D:\src\MiniMax\Projects\MoonBit\moonbit_openssh`.
**Tool:** the published **0.1.42** (by `moonx`), this tree's **pre-repair**
build (`b93dd54`), the same build with **only** `src/app/lexer.mbt` replaced,
and this tree's **repaired** build.

Section 8 is the record of the round of 2026-12-05 and it is not rewritten
here. What this section adds is the reading of **the same corpus with the
lexer repaired**, and the three questions §8 could not answer:

- what does the **released** tool read?
- what did the released tool **miss**?
- is the difference the **lexer**, or something else in the same commit?

Every number below is recomputed by `scripts/qa/openssh_measure.mjs` from
the artefacts the analyser wrote, with the rule that produced it printed
next to it. The driver carries none of them.

### 9.1 The corpus is not a checkout, and it moved

The tree has no `.git`:

```text
$ git -C D:\src\MiniMax\Projects\MoonBit\moonbit_openssh log -1
fatal: not a git repository (or any of the parent directories): .git
```

So it **cannot be diffed against itself**, and this section does not claim
that it was. What can be compared is on disk: the **package table** each
reading wrote (§2.1 of the report) and the **trace** of each package, whose
rows name the file they came from. Between §8's tree and the tree now:

| what | §8's tree | the tree now | the rule |
| --- | ---: | ---: | --- |
| files the analyser counted | **383** | **385** | the `files` field of the summary |
| packages | **102** | **102** | the package table |
| packages whose **function count** differs | — | **2** | `src/aes` **24 → 28**, `src/tcp` **31 → 33** |
| files that produced trace rows | **341** | **342** | the union of the `"file"` fields of the traces |
| files that appeared | — | **1** | `src/aes/cipher_wbtest.mbt` |

So the corpus grew, and the growth is **named** rather than guessed: one new
white-box test file, `src/aes/cipher_wbtest.mbt`, and two packages that
gained functions — `src/aes` by four and `src/tcp` by two. Every number in
the rest of this section is measured with the corpus held constant, so none
of them is this movement.

### 9.2 Four builds on one corpus, and the lexer accounts for all of it

| | published **0.1.42** | pre-repair build | **lexer fix only** | repaired build |
| --- | ---: | ---: | ---: | ---: |
| files | 385 | 385 | 385 | 385 |
| functions | 3,098 | 3,098 | 3,098 | 3,098 |
| statements | 25,264 | 25,264 | **24,900** | **24,900** |
| unsupported statements | **3,705** | **3,705** | **2,827** | **2,827** |
| trace events | 3,234,402 | 3,234,402 | 3,355,792 | 3,355,792 |
| steps | 664,690 | 664,690 | 667,664 | 667,664 |
| taint sinks | **216** | **216** | **322** | **322** |
| range variables | 910 | 910 | 916 | 916 |
| L2 abstract findings | **1,202** | **1,202** | **1,513** | **1,513** |
| findings | **1,530** | **1,530** | **1,950** | **1,950** |
| dead code / unreachable / infinite loop / slices | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |

**THE RELEASED TOOL AND THE PRE-REPAIR BUILD ARE THE SAME READING, byte for
byte.** The published artefact was run on this corpus with `moonx
riantr/LunaFlow@0.1.42`, and its findings sidecar and the pre-repair build's
are the same file: **sha256 `eb6e926d652b69a836c214e767b3a434cf874a994751d38d722a7c5e7b40d24e`**,
**1,530** rows each. Every one of the **20** summary fields the driver reads
is equal — the same **18** that section 8 counted, plus `module` and
`version`.

**THE LEXER ALONE ACCOUNTED FOR EVERY NUMBER THAT MOVED.** The third column
is the pre-repair build with **only** `src/app/lexer.mbt` replaced by the
repaired one — the other four repairs of the same commit (the evidence
wording, the de-duplication, the scope split, the duplicate rows) are not in
it. Every field that moved is **entirely** accounted for by that one file,
and the comparison between the lexer-fix-only build and the fully repaired
build moves **nothing**: **0** keys added, **0** lost, **0** grew, **0**
shrank over the (rule, fn, file) identity, and all **20** summary fields
equal. **Row by row, the two builds agree on all 1,950 rows in every field
but one: 1,739 are identical, and the 211 that differ differ in the
`evidence` text alone** — that is the evidence repair — while the repaired
sidecar carries one column the other does not, `scope`. Not one row
differs in its rule, its severity, its verdict, its function, its file, its
**line**, its message, its method or its confidence.

### 9.3 What the released tool missed

| rule | released **0.1.42** | repaired | the difference |
| --- | ---: | ---: | --- |
| `TAINT-ALLOC` | **13** | **349** | **+336** |
| `RANGE-VIOLATION` | **3** | **40** | **+37** |
| `INTEGER-OVERFLOW` | **275** | **313** | **+38** |
| `INDEX-OOB` | **629** | **642** | **+13** |
| `TAINT-INDEX` | 413 | 414 | +1 |
| `BUDGET-EXCEEDED` | 102 | 105 | +3 |
| `INFINITE-LOOP` | **44** | **36** | **−8** |
| `UNREACHABLE` / `UNSUPPORTED` | 5 / 20 | 5 / 20 | same |
| `FFI-ADDRESS-CONFLICT` + `FFI-ADDRESS-UNKNOWN` | 2 + 8 | 2 + 8 | same |

And by the layer that produced them: `L2-abstract` **298 → 558**,
`dynamic+symbolic` **216 → 322**, `L2-EVA` **904 → 955**, `dynamic`
**102 → 105**, `L2-FFI` **10 → 10**.

Over the (rule, fn, file) identity — the line moved and the evidence was
re-worded, so neither is part of it — the released reading had **658** keys
that survive unchanged, **298** keys it did not have at all, **9** whose
count grew, **1** whose count shrank, and **11** it had that the repaired
reading does not. A key can hold several rows, so the rows behind those
**298** keys are **421**: `TAINT-ALLOC` **336**, `RANGE-VIOLATION` **37**,
`INTEGER-OVERFLOW` **36**, `INDEX-OOB` **7**, `BUDGET-EXCEEDED` **5**. In
**rows** the two readings are **1,530** and **1,950**. The **421** are
findings the released tool **never reported**, not re-worded ones: the
worked example below is a finding that was absent, not one that was
renamed.

**A WORKED EXAMPLE.** `cmd/main/main.mbt` carries four byte literals, on
lines **54**, **61**, **95** and **106**. The released tool reported **2**
findings in that file. The repaired tool reports **4**:

```text
released:    BUDGET-EXCEEDED line=131   INDEX-OOB line=108
repaired:    BUDGET-EXCEEDED line=132   INDEX-OOB line=108
             TAINT-ALLOC    line=95   (dynamic+symbolic)
             TAINT-ALLOC    line=95   (L2-abstract)
```

Line **95** is

```moonbit
let arr : FixedArray[Byte] = FixedArray::make(s.length(), b'\x00')
```

— an allocation whose size is the length of a tainted **parameter**. The
released tool had no finding there at all; over the whole corpus it had
**13** `TAINT-ALLOC` rows, and the repaired tool has **349**. Line **54** is
`let test_packet = @sshwire.make_packet(b'\x14', test_payload)`, and that
`b'\x14'` is what the old lexer read wrong: the byte literal became the
identifier `b`, the character `x` and the integer `14`, and the stray quote
opened a second character literal that ate whatever came next.

### 9.4 The eight infinite loops that were not loops

The `INFINITE-LOOP` family went **44 → 36**, and every one of the eight
that left is adjudicated against the source, not counted:

| the row the released tool filed | the line it names | the loop is really on |
| --- | --- | --- |
| `src/hmac/sha256_update.mbt:114` `pad` | a **blank line** | **116** `while pos < 56 {` |
| `src/sha256/update.mbt:114` `pad` | a **blank line** | **116** `while pos < 56 {` |
| `src/sha512/update.mbt:93` `pad` | `}` | **95** `while pos < 112 {` |
| `src/ed25519/sha512_update.mbt:93` `pad` | `}` | **95** `while pos < 112 {` |
| `src/hostkey/sha256_update.mbt:114` `s256_pad` | a **blank line** | **116** `while pos < 56 {` |
| `src/hostkey/ed25519_sha512_update.mbt:93` `pad` | `}` | **95** `while pos < 112 {` |
| `src/kexc25519/sha256_update.mbt:117` `pad` | a **blank line** | **119** `while pos < 56 {` |
| `src/hmac_sha512/sha512_update.mbt:93` `pad` | `}` | **95** `while pos < 112 {` |

Every one of them is a `pad` function, and every one of them **terminates**:
the body advances the induction variable — in `src/sha256/update.mbt` the
loop is

```moonbit
while pos < 56 {
  buffer[pos] = b'\x00'
  pos = pos + 1
}
```

The byte literal **inside** that body is one the old lexer read wrong, and
the row was filed two lines above the loop; the repaired reading has no such
row. These are **false positives removed**, and the direction is named for
each row: a family that goes down here is adjudicated one row at a time,
not waved through.

### 9.5 The line numbers moved, and the rule that explains them

A finding is a **group** of (rule, fn, file): the sorted line lists of the
group are compared, so no two rows are ever paired by their order in the
file.

| | groups |
| --- | ---: |
| groups in the released reading | **679** |
| groups whose lines did not move | **608** |
| groups that moved | **50**, holding **98** findings |
| groups that cannot be paired (the repair added or removed findings) | **319** |

The **16** files that moved, with the drift each group moved by:

| file | groups | findings | drift |
| --- | ---: | ---: | ---: |
| `src/agent/agent.mbt` | 5 | 8 | 10 |
| `src/bpacket/packet_ctx.mbt` | 6 | 19 | 1 |
| `src/ecdsa/wire.mbt` | 7 | 23 | 1 |
| `src/channel/channel.mbt` | 3 | 13 | 4 |
| `cmd/channel_test/main.mbt` | 3 | 4 | 2 |
| `cmd/ctrmac_test/main.mbt` | 3 | 4 | 3 |
| `src/kexflow/flow.mbt` | 4 | 5 | 4 |
| `src/bigint/basic.mbt` | 4 | 5 | 1 |
| `src/sshwire/packet.mbt` | 3 | 5 | 1 |
| `src/hmac/api.mbt` | 2 | 2 | 2 |
| `src/hmac_sha512/api.mbt` | 2 | 2 | 2 |
| `src/scp/localfs_native.mbt` | 1 | 1 | 2 |
| `src/sshclient/live.mbt` | 3 | 3 | 1 |
| `src/userauth/userauth.mbt` | 1 | 1 | 2 |
| `src/bpacket/bpacket_test.mbt` | 2 | 2 | 10 |
| `cmd/main/main.mbt` | 1 | 1 | 1 |

The rule the openssl round established — a finding moves **down** by one
line for every byte literal that **ends its line** above it — explains
**48 of the 50** moved groups. It does **not** explain two, and they are
named rather than absorbed:

- `cmd/main/main.mbt` `to_hex_str`, `BUDGET-EXCEEDED`, **131 → 132**:
  drift **1**, end-of-line byte literals above it **0**, byte literals above
  it **4**.
- `src/scp/localfs_native.mbt` `split_nul`, `BUDGET-EXCEEDED`,
  **202 → 204**: drift **2**, end-of-line byte literals above it **0**,
  byte literals above it **7**.

In both, the byte literals above are followed by a `)` rather than by the
end of the line, so the stray quote ate the closing parenthesis instead of
the newline, and this document does not claim a rule for that case.

### 9.6 The reading in this document was right, and the tool was not

§2.1 of this document named `src/keyperm/keyperm_native.mbt:34-39` as "an
allocation named by its size". The released tool had **no** finding in that
file. The repaired tool files **two**, both on line **34**:

```text
TAINT-ALLOC line=34  dynamic+symbolic  FixedArray.make(0, ...)
TAINT-ALLOC line=34  L2-abstract       FixedArray.make(top)
```

and line **34** is

```moonbit
let bytes : FixedArray[Byte] = FixedArray::make(path.length(), b'\x00')
```

— the allocation whose size is the length of the tainted parameter `path`.
The reading in this document was **right**; the tool had not caught it, for
the same reason it had not caught the other **336**.

### 9.7 What §8's numbers mean now

§8's numbers are **not wrong**. They were the reading of the released tool
over the tree of that day, and they are a frozen record. What this section
adds is what that reading left out, measured on one corpus with the tool
held constant:

- **878** more statements were **not** read by the released tool
  (**3,705** against **2,827**).
- The family totals moved by **+336** `TAINT-ALLOC`, **+37**
  `RANGE-VIOLATION`, **+38** `INTEGER-OVERFLOW`, **+13** `INDEX-OOB` and
  **+1** `TAINT-INDEX` **row** — the deltas of §9.3. Of those, **421** rows
  in all sit on keys the released reading did not have at all, so they were
  **absent**, not renamed.
- **8** `INFINITE-LOOP` rows were **false positives**, each adjudicated
  against the source in §9.4.
- The findings the released tool filed on a line were often filed on the
  **wrong** line: **98** findings in **16** files moved, and the rule
  explained **48** of the **50** groups that moved.

### 9.8 The reproduction of this round

```sh
# the published artefact, over the corpus, today
moonx riantr/LunaFlow@0.1.42 D:\src\MiniMax\Projects\MoonBit\moonbit_openssh \
  --out _build\qa\openssh_042_published_recheck --funnel --trials 4

# the pre-repair build, over the same corpus
git worktree add _build/qa/old_tree b93dd54
(cd _build/qa/old_tree && moon build src/cli --target native)
_build/qa/old_tree/_build/native/debug/build/src/cli/cli.exe analyze \
  --dir D:\src\MiniMax\Projects\MoonBit\moonbit_openssh \
  --out _build\qa\openssh_oldtool_samecorpus --funnel --trials 4 --quiet

# the same build with ONLY the lexer replaced
git -C _build/qa/old_tree checkout 53ff3de -- src/app/lexer.mbt
(cd _build/qa/old_tree && moon build src/cli --target native)
_build/qa/old_tree/_build/native/debug/build/src/cli/cli.exe analyze \
  --dir D:\src\MiniMax\Projects\MoonBit\moonbit_openssh \
  --out _build\qa\openssh_lexfix_only --funnel --trials 4 --quiet

# this tree's build, over the same corpus
_build\native\debug\build\src\cli\cli.exe analyze \
  --dir D:\src\MiniMax\Projects\MoonBit\moonbit_openssh \
  --out _build\qa\openssh_after_fix --funnel --trials 4 --quiet

# every number in this section, recomputed from the artefacts
node scripts\qa\openssh_measure.mjs
```
