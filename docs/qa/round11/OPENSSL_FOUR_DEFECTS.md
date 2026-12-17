# The four real defects behind the openssl QA -- checked on the current source (LunaFlow 0.1.50)

**Date:** 2026-12-17.
**Resolves:** `docs/qa/STATUS_2026-12-13.md` section 22.7, which left the
"four real defects" claim unverified.

## 1. Where the four are, and what the frozen report actually says

The frozen `docs/qa/OPENSSL_REPORT.md` (2026-12-04, tool tree `b93dd54`, the
published 0.1.42 plus the repair it describes) does **not** list four module
defects.  It adjudicates **five defects of the tool** -- A (the lexer read a
byte literal as three tokens, so line numbers drifted), B (the evidence field
printed the model's index value in the source's slot), C (one family, three
counts), D (repeated rows), E (the scope mixed dependencies in) -- and its
section 2.2 table lists the line-drift **finding sites** of the 0.1.42 report
(`rsa/rsa.mbt` 508/516, `md/blake2.mbt` 113/174/184, `md/digest.mbt`
672/681/690/703, `ssl/handshake.mbt` 587).  Those are where findings landed at
the time, not defects in the module.

The four real defects are recorded by the `moonbit_openssl` project itself, in
`D:/src/MiniMax/Projects/MoonBit/moonbit_openssl/evidence/qa/round-7-lunaflow-qa.md`
section 3 ("The four defects found while reading the flagged functions";
measured 2026-12-17 with the published LunaFlow 0.1.48 through `moonx`; pre-fix
reproductions in `evidence/qa/round-7-probe-*.log`; regression tests in
`*/..._hardening_test.mbt`).  That ledger is the source of the meta-advice
sentence "four real defects all sit at the sites the findings marked".  As the
ledger states, LunaFlow did not report the defects themselves -- it reported
the functions (`TAINT-ALLOC` / `TAINT-INDEX` / `BUDGET-EXCEEDED`), and reading
the flagged functions found the four.

## 2. What was checked, and on which tree

- **Corpus:** `D:/src/MiniMax/Projects/MoonBit/moonbit_openssl`
  (`moon.mod`: `riantr/moonbit_openssl` 0.1.0).  The five repaired source files
  were last written 2026-12-17 00:48-00:50, the hardening tests 00:42; the
  0.1.50 analysis ran on this same tree at 08:46 the same day.
- **Tool:** LunaFlow **0.1.50**.  The findings quoted below are read from the
  pinned after-sidecar `docs/qa/round11/openssl_after_findings.jsonl`
  (sha256 `0e7d956a9bcd73656810065025e1418d44f2c120f5a3171b27dfd36a550773fa`),
  which is byte-identical to the final-binary run's sidecar
  (`_build/qa/r11-openssl-after-final/riantr_moonbit_openssl_0.1.0_findings.jsonl`).
  `node docs/qa/round11/probes/defect_sites.cjs` re-derives every count below
  (20/20 checked, exit 0).
- **The module's own gate:** `moon test` in `moonbit_openssl`, 2026-12-17,
  exit 0, **Total tests: 98, passed: 98, failed: 0** (log saved at
  `_build/qa/r11-openssl-hardening-test.log` in this repository).  The suite
  includes the four `*_hardening_test.mbt` files the repairs added.

Not done in this round: the pre-fix probes were read from the round-7 logs,
not re-executed on a pre-fix tree; no runtime probe was run for the residual
noted under Defect 2 (source reading plus the 0.1.50 finding only).

## 3. The four defects, one by one

### Defect 1 -- `asn1/asn1.mbt` `asn1_read`: the length guard adds and wraps

| | |
| --- | --- |
| before (`round-7-probe-asn1-overflow.log`) | input `30 84 7f ff ff ff`: `cursor=6`, `content_length=0x7fffffff`; `content_length < 0 \|\| cursor + content_length > buf.length()` is false because `6 + 0x7fffffff` wraps to a negative Int32; the item is returned with a negative next offset |
| current source | `asn1/asn1.mbt:132` `if content_length < 0 \|\| content_length > buf.length() - cursor { raise Asn1Error::Truncated }` (comment 128-131: subtraction form); `cursor` is in `[1, buf.length()]` there |
| regression test | `asn1/asn1_hardening_test.mbt`: "asn1_read rejects a four-byte length that would overflow the end offset" |
| 0.1.50 at the function | 5 rows: `TAINT-INDEX` unknown L80 (`TAINT-INDEX.unwitnessed`, `buf[offset] = 0 (synthesized input)`); 4 `INTEGER-OVERFLOW` certain at L89/99/108/125 (`INTEGER-OVERFLOW.witnessed`, `witnessed: "static"`, the `cursor + 1` / `cursor += 1` increments under a synthesized offset; range `[1,2147483648]` / `[2,2147483648]` / `[3,2147483648]`).  **No row on the fixed guard at L132.** (0.1.49 had 9 rows here: also 2 `BUDGET-EXCEEDED`, 3 `TAINT-INDEX`.) |
| verdict | **fixed; verified on the current source.** The remaining rows are static may-claims about the cursor increments at the top of Int32, not the removed `cursor + content_length` sum. |

### Defect 2 -- `ssl/tls.mbt` `tls_read_record` / `handshake_read`: a negative offset was not guarded

| | |
| --- | --- |
| before (`round-7-probe-tls-negative-offset.log`) | 16 zero bytes, `offset = -1`: `offset + 5 > len` (and `offset + 4 > len`) is false; `BytesView::at` aborts (`tls.mbt:150:35` and `tls.mbt:185:20`, the lines of the two `TAINT-INDEX` findings) |
| current source | `ssl/tls.mbt:142` `if offset < 0 \|\| offset + 5 > buf.length() { raise TlsError::ShortRecord }`; `ssl/tls.mbt:178` `if offset < 0 \|\| offset + 4 > buf.length() { raise TlsError::Incomplete }`.  The access lines are still 150 and 185. |
| regression tests | `ssl/tls_hardening_test.mbt`: "tls_read_record refuses a negative offset", "handshake_read refuses a negative offset" |
| 0.1.50 at the functions | `tls_read_record`: 4 `INTEGER-OVERFLOW` certain at L142/145/146/154 (`result [5,2147483652]` / `[3,2147483650]` ... vs Int32); `handshake_read`: 4 `INTEGER-OVERFLOW` certain at L178/181/182/196 (`result [4,2147483651]` / `[1,2147483648]` ...).  **No row on the access lines 150/185** (`handshake_read`'s 0.1.49 `TAINT-INDEX` unknown row is gone). |
| verdict | **the reported defect (negative offset) is fixed; verified.** |

**Residual found while checking (not one of the four; not fixed here).**  The
guard rejects `offset < 0`, but `offset + 5` (or `offset + 4`) still wraps for
a large positive `offset` near `Int32::max`: the comparison against
`buf.length()` then stays false, and `get_u16(buf, offset + 3)` (or
`get_u24(buf, offset + 1)`) indexes a negative offset at `tls.mbt` 145/146 and
181/182/196.  The 0.1.50 analyser reports exactly this at the two fixed guard
lines (142, 178) as `INTEGER-OVERFLOW.witnessed` (certain, `witnessed:
"static"`, method `L2-EVA`, evidence `result [5,2147483652] vs type
[-2147483648,2147483647]`).  The round-7 test pins only `offset = -1`.  This is
a follow-up for the `moonbit_openssl` project, not a defect of LunaFlow.

### Defect 3 -- `rsa/rsa.mbt` `rsa_sign_pss` / `rsa_verify_pss`: the salt bound check adds and wraps

| | |
| --- | --- |
| before (`round-7-probe-rsa-salt-overflow.log`) | `salt_length = 2147483647`: `em_length < hash_length + salt_length + 2` wraps to a negative right side and passes; `FixedArray::make(8 + hash_length + salt_length)` then throws `RangeError: Invalid typed array length: -2147483609` at `rsa.mbt:503:17` |
| current source | `rsa/rsa.mbt:488-490` `if salt_length < 0 { raise RsaError::InvalidEncoding(...) }`; `:495` `if em_length < hash_length + 2 \|\| salt_length > em_length - hash_length - 2 { raise RsaError::InvalidKey(...) }`; `rsa_verify_pss` `:567-568` rejects negative salt and `:574-576` uses the same subtraction bound, returning `false`.  The pre-fix crashing allocation `FixedArray::make(8 + hash_length + salt_length)` is now at `:506` and is reached only after the bound. |
| regression test | `rsa/rsa_hardening_test.mbt`: "rsa_sign_pss refuses a salt length that would overflow the bound check" |
| 0.1.50 at the functions | `rsa_sign_pss`: 14 rows -- 5 `TAINT-ALLOC` unknown (`TAINT-ALLOC.may-parameter`, L501/506/516/522/533), 4 `TAINT-INDEX` unknown (`TAINT-INDEX.may-parameter`, L511/519/524/535), 5 `INDEX-OOB` certain static (`INDEX-OOB.may-out-of-bounds`, L511/519/524/530/535); **no row on the fixed guard at L495 and no `INTEGER-OVERFLOW` in the function.** `rsa_verify_pss`: 12 rows -- 3 `TAINT-ALLOC` unknown (L586/592/618), 2 `TAINT-INDEX` unknown (L594/623), 6 `INDEX-OOB` certain (L594/600/603/608/611/623), 1 `INTEGER-OVERFLOW` certain at L623 (index arithmetic `db[index + 1 + i]`); **no row on the fixed guard at L574.** (0.1.49 had 25 and 15 rows here, including 5 + 3 `FFI-ADDRESS-UNKNOWN` that S1 removed.) |
| verdict | **fixed; verified.**  The `TAINT-*` rows are may-claims (`verdict: unknown`, `witnessed: "no"`); the `INDEX-OOB` rows are static may-claims (`witnessed: "static"`); none claims the defect round 7 fixed. |

### Defect 4 -- `kdf/kdf.mbt` and `kdf/scrypt.mbt`: the KDF entry points did not validate their parameters

| | |
| --- | --- |
| before (`round-7-probe-kdf-negative-lengths.log`) | 7 probes all wrong: `pbkdf2(...,-1)` -> 0 bytes silently; `hkdf_expand(...,-1)` -> 0 bytes; `tls12_prf(...,-1)` -> `RangeError -1` at `kdf.mbt:144:13`; `hkdf_expand_label(...,-1)` -> 0 bytes; `scrypt(n=0)` -> 16 bytes of wrong key; `scrypt(r=-1)` -> `RangeError -96` at `kdf.mbt:16:13` via `scrypt.mbt:150:11`; `scrypt(keylen=-1)` -> 0 bytes |
| current source | `kdf/kdf.mbt:7-10` `pub(all) suberror KdfError { InvalidLength(Int32) InvalidIterations(Int32) InvalidParameter(String) }`; `pbkdf2` (L23) checks `keylen < 0 \|\| keylen > 2147483647 - hlen` (L31) and `iterations <= 0` (L34); `hkdf_expand` (L100) checks `length < 0 \|\| length > 255 * hlen` (L107); `hkdf` (L142) delegates to `hkdf_expand` (L150); `tls12_prf` (L160) checks `length < 0` (L167); `hkdf_expand_label` (L212) checks `6 + label.length() > 255` and `context.length() > 255` (L219-224) and delegates `length` to `hkdf_expand` (L243); `kdf/scrypt.mbt` `scrypt` (L144) checks `n` a power of two greater than one (L152), `r, p > 0` (L157), `keylen >= 0` (L160), `r <= 16777215` (L163), and that `n` and `p` times `128 * r` fit Int32 (L166-169) |
| regression tests | `kdf/kdf_hardening_test.mbt` (3 tests: invalid lengths, oversized label/context, scrypt outside RFC 7914) |
| 0.1.50 at the functions | `pbkdf2`: 3 `TAINT-ALLOC` unknown (L38/41/51); `hkdf_expand`: 5 `TAINT-ALLOC` unknown (L111 x2 -- one `may-parameter`, one `unwitnessed.size-not-computed`; L115 x2; L127); `hkdf`: 0 rows; `tls12_prf`: 4 `TAINT-ALLOC` -- 3 unknown `may-parameter` (L171/178/183) + 1 **certain** `TAINT-ALLOC.witnessed` at L178 (`FixedArray.make(0, ...)`, `witnessed: "yes"`, the dynamic run over a synthesized input of length 0); `hkdf_expand_label`: 1 `TAINT-ALLOC` unknown (L228); `scrypt`: 4 rows -- 1 `TAINT-ALLOC` unknown (L171), 3 `INTEGER-OVERFLOW` certain (L170/171/176, `p * 128 * r` and `i * 128 * r`, `result [128,274877906816]`).  **No row on any validation guard line (kdf.mbt 31-36, 107-109, 167-169, 219-224; scrypt.mbt 152-169).** |
| verdict | **fixed; verified.**  The remaining rows are may-claims or static range claims over synthesized inputs: the interval model does not carry the guard's relational constraint (`p <= 2147483647 / (128 * r)`), so the `p * 128 * r` rows stay.  The ledger's own open item stands: a large POSITIVE `length` in `tls12_prf` / `hkdf_expand` is left to the allocator (OOM), not caught. |

## 4. Conclusions

| # | function(s) | defect | fixed on current source | 0.1.50 row on the defect / fix site | verdict |
| --- | --- | --- | --- | --- | --- |
| 1 | `asn1/asn1.mbt` `asn1_read` | addition in the length guard wraps | yes, `asn1/asn1.mbt:132` | none on L132 | **fixed** |
| 2 | `ssl/tls.mbt` `tls_read_record`, `handshake_read` | `offset < 0` not guarded | yes, `ssl/tls.mbt:142`, `:178` | `INTEGER-OVERFLOW` at 142/178 for the residual large positive offset | **fixed for the reported case; residual noted** |
| 3 | `rsa/rsa.mbt` `rsa_sign_pss`, `rsa_verify_pss` | addition in the salt bound check wraps | yes, `rsa/rsa.mbt:495`, `:574` | none on L495/L574 | **fixed** |
| 4 | `kdf/kdf.mbt` (`pbkdf2`, `hkdf_expand`, `hkdf`, `tls12_prf`, `hkdf_expand_label`), `kdf/scrypt.mbt` | no parameter validation | yes, `kdf/kdf.mbt:7-10` and guards at L31/L107/L167/L219, `kdf/scrypt.mbt:152-169` | none on any guard line | **fixed** |

1. The four real defects exist at the functions the round-7 ledger names, each
   has a pre-fix reproduction, and **all four are fixed in the current
   `moonbit_openssl` source**: the vulnerable expressions are gone, the
   regression tests are in the tree, and `moon test` passes 98/98.
2. The frozen `docs/qa/OPENSSL_REPORT.md` is not the record of these four; it
   is the 0.1.42 record of five tool defects (A-E), already repaired in 0.43.
   The "four real defects" sentence belongs to the `moonbit_openssl` round-7
   ledger.
3. LunaFlow 0.1.50 does not, and did not, claim any of the four defects: the
   findings at those functions are may-claims over synthesized inputs
   (`verdict: unknown`) or static range may-claims (`witnessed: "static"`).
   This matches the ledger: the tool's site list was a reading index, not a
   defect witness.  After the fixes 0.1.50 reports **none** of the four as a
   witnessed defect, and the fixed guard lines carry no `TAINT-*` row.
4. The one residual found by this check is Defect 2's integer addition in the
   guard (`offset + 5` / `offset + 4` wraps for `offset` near `Int32::max`);
   0.1.50 already reports it at `ssl/tls.mbt:142` / `:178` as
   `INTEGER-OVERFLOW.witnessed`.  It is recorded here as a follow-up for the
   `moonbit_openssl` project; the four-defect ledger did not cover it.
5. Section 22.7's "unverified" is resolved: the claim is **verified true**
   (four real defects at the flagged functions) and their current state is
   **fixed** in the corpus 0.1.50 measured.
