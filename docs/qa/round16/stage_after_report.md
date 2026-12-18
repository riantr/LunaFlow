# LunaFlow analysis report — local/module@0.0.0

> Trace-driven (dynamic-first) control-flow, data-flow, value-range and slicing analysis for a mooncakes.io module.

## 0. Finding clusters

Every distinct finding (the same set as section 10.1 and the `_findings.jsonl` sidecar), grouped by the rule, the stable reason code, the message shape and the evidence shape. This is the shape of the finding set in one place; the detail is in the sections below. Each row's `Cluster` id is the `cluster_id` on every `_findings.jsonl` row, and the row's `cluster_message`, `cluster_evidence` and `cluster_size` (the cluster's total across all scopes) are there too, so the table and the sidecar join row by row. Project and test findings are in the first table; dependency findings are listed separately.

**Coverage limit, not defects:** 56 of the 353 findings are `BUDGET-EXCEEDED` coverage reports (per-function step budget `max_steps=2000`: 55 row(s); recursion depth `max_depth=6`: 1 row(s); abstract step budget: 0 row(s); other step cap: 0 row(s); package step budget `400000`: 0 package(s) stopped by budget; the budget rows come from 56 function(s)); `findings_actionable` = 297.

### 0.1 Project and test findings (353)

The table holds 353 distinct row(s); the `_findings.jsonl` sidecar holds 353 row(s) across all scopes; the packages reported 13707 observation(s) before de-duplication.

| Cluster | Rule | Reason code | Message shape | Evidence shape | Project | Test | Total |
| --- | --- | --- | --- | --- | ---: | ---: | ---: |
| C1 | INTEGER-OVERFLOW | INTEGER-OVERFLOW.may-overflow | the result may leave the range of its integer type, and MoonBit wraps it silently | result [-N,N] vs type [-N,N] | 58 | 0 | 58 |
| C2 | BUDGET-EXCEEDED | BUDGET-EXCEEDED.function-steps | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | function step budget max_steps=N | 55 | 0 | 55 |
| C3 | INDEX-OOB | INDEX-OOB.may-out-of-bounds | index may be out of bounds on some inputs | index [N,N] vs length [N,N] | 50 | 0 | 50 |
| C4 | INTEGER-OVERFLOW | INTEGER-OVERFLOW.may-overflow | the result may leave the range of its integer type, and MoonBit wraps it silently | result [N,N] vs type [-N,N] | 31 | 0 | 31 |
| C5 | TAINT-ABORT | TAINT-ABORT.may-parameter | tainted value from parameter `X` may reach abort/panic | fail | 23 | 0 | 23 |
| C6 | TAINT-ALLOC | TAINT-ALLOC.may-parameter | tainted value from parameter `X` may control an allocation size | synthesized input | 22 | 0 | 22 |
| C7 | TAINT-INDEX | TAINT-INDEX.unwitnessed | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | synthesized input | 18 | 0 | 18 |
| C8 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | s[[N,N]] | 16 | 0 | 16 |
| C9 | TAINT-ALLOC | TAINT-ALLOC.unwitnessed | tainted value controls an allocation size | synthesized input | 12 | 0 | 12 |
| C10 | TAINT-INDEX | TAINT-INDEX.unwitnessed | tainted value reaches an array index / buffer offset | synthesized input; parameter array (length as modelled, observed index negative) | 11 | 0 | 11 |
| C11 | TAINT-ALLOC | TAINT-ALLOC.unwitnessed.size-negative | tainted value controls an allocation size; no allocation was witnessed (the analyser's own size is negative) | synthesized input | 8 | 0 | 8 |
| C12 | RANGE-VIOLATION | RANGE-VIOLATION.allocation-size-may-be-negative | allocation size may be negative | size [-N,N] | 8 | 0 | 8 |
| C13 | TAINT-ALLOC | TAINT-ALLOC.may-parameter | tainted value from parameters `X` and `X` may control an allocation size | synthesized input | 5 | 0 | 5 |
| C14 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | block[[N,N]] | 5 | 0 | 5 |
| C15 | TAINT-ABORT | TAINT-ABORT.may-parameter | tainted value from parameters `X` and `X` may reach abort/panic | fail | 3 | 0 | 3 |
| C16 | INDEX-OOB | INDEX-OOB.proven-out-of-bounds | abstract interval proves the index is out of bounds | index [N,N] vs length [N,N] | 2 | 0 | 2 |
| C17 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | args[[N,N]] | 2 | 0 | 2 |
| C18 | FFI-ADDRESS-UNKNOWN | FFI-ADDRESS-UNKNOWN.constant-elsewhere | the argument in slot N of 'CreateProcessW' is computed here, while the module passes a constant in the same slot elsewhere. If that slot carries an address, the region this call touches cannot be named. | real_create_process_w(inherit_handles) | 2 | 0 | 2 |
| C19 | TAINT-ALLOC | TAINT-ALLOC.witnessed | tainted value controls an allocation size | synthesized input | 1 | 0 | 1 |
| C20 | TAINT-ALLOC | TAINT-ALLOC.may-parameter | tainted value from parameters `X`, `X` and `X` may control an allocation size | synthesized input | 1 | 0 | 1 |
| C21 | TAINT-ALLOC | TAINT-ALLOC.unwitnessed.size-not-computed | tainted value controls an allocation size; no allocation was witnessed (the size is not a number the analyser computed) | synthesized input | 1 | 0 | 1 |
| C22 | TAINT-INDEX | TAINT-INDEX.unwitnessed | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | synthesized input; array length as modelled | 1 | 0 | 1 |
| C23 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | table[top] | 1 | 0 | 1 |
| C24 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X`, `X` and `X` may reach an array index / buffer offset | out[top] | 1 | 0 | 1 |
| C25 | UNREACHABLE | UNREACHABLE.certain | else-branch is unreachable for the abstract input set | (!finished \|\| (produced != size)) | 1 | 0 | 1 |
| C26 | UNREACHABLE | UNREACHABLE.certain | then-branch is unreachable for the abstract input set | (width <= N) | 1 | 0 | 1 |
| C27 | INFINITE-LOOP | INFINITE-LOOP.cap-reached | loop condition is true for the whole abstract input set and has no break | ((msg.length() % N) != N) | 1 | 0 | 1 |
| C28 | BUDGET-EXCEEDED | BUDGET-EXCEEDED.depth | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | max_depth=N depth=N call=shaN | 1 | 0 | 1 |
| C29 | FFI-ADDRESS-UNKNOWN | FFI-ADDRESS-UNKNOWN.constant-elsewhere | the argument in slot N of 'CreateFileW' is computed here, while the module passes a constant in the same slot elsewhere. If that slot carries an address, the region this call touches cannot be named. | real_create_file_w(flags) | 1 | 0 | 1 |
| C30 | FFI-ADDRESS-UNKNOWN | FFI-ADDRESS-UNKNOWN.constant-elsewhere | the argument in slot N of 'CreateFileW' is computed here, while the module passes a constant in the same slot elsewhere. If that slot carries an address, the region this call touches cannot be named. | real_create_file_w(file_attributes) | 1 | 0 | 1 |
| C31 | FFI-ADDRESS-UNKNOWN | FFI-ADDRESS-UNKNOWN.constant-elsewhere | the argument in slot N of 'CreateFileW' is computed here, while the module passes a constant in the same slot elsewhere. If that slot carries an address, the region this call touches cannot be named. | real_create_file_w(FILE_ATTRIBUTE_NORMAL) | 1 | 0 | 1 |
| C32 | FFI-ADDRESS-UNKNOWN | FFI-ADDRESS-UNKNOWN.constant-elsewhere | the argument in slot N of 'CreateProcessW' is computed here, while the module passes a constant in the same slot elsewhere. If that slot carries an address, the region this call touches cannot be named. | real_create_process_w(flags) | 1 | 0 | 1 |
| C33 | FFI-ADDRESS-UNKNOWN | FFI-ADDRESS-UNKNOWN.constant-elsewhere | the argument in slot N of 'CreateProcessW' is computed here, while the module passes a constant in the same slot elsewhere. If that slot carries an address, the region this call touches cannot be named. | real_create_process_w((flags \| CREATE_UNICODE_ENVIRONMENT)) | 1 | 0 | 1 |
| C34 | FFI-ADDRESS-CONFLICT | FFI-ADDRESS-CONFLICT.multi-symbol | the constant NxN is handed to N different C symbols (CreateFileMappingW, MapViewOfFile, OpenFileMappingW, BCryptOpenAlgorithmProvider, BCryptHash, CreateThread, BeginUpdateResourceW, UpdateResourceW, EndUpdateResourceW, CreateProcessW). If it is an address, at most one of them can own it, so what the C side does with it depends on which call ran last. | NxN -> CreateFileMappingW, MapViewOfFile, OpenFileMappingW, BCryptOpenAlgorithmProvider, BCryptHash, CreateThread, BeginUpdateResourceW, UpdateResourceW, EndUpdateResourceW, CreateProcessW | 1 | 0 | 1 |
| C35 | FFI-SIGNATURE-CONFLICT | FFI-SIGNATURE-CONFLICT.certain | the C symbol 'GetModuleFileNameW' is declared with two different signatures: (IntN, IntN, IntN) -> IntN here and (IntN, Bytes, IntN) -> IntN at launcher.mbt:N. The C function has ONE prototype, so one of the two claims is wrong. | real_get_module_file_name_w / get_module_filename -> GetModuleFileNameW | 1 | 0 | 1 |
| C36 | FFI-SIGNATURE-CONFLICT | FFI-SIGNATURE-CONFLICT.certain | the C symbol 'GetModuleFileNameW' is declared with two different signatures: (IntN, Bytes, IntN) -> IntN here and (IntN, IntN, IntN) -> IntN at runtime/thunks.mbt:N. The C function has ONE prototype, so one of the two claims is wrong. | get_module_filename / real_get_module_file_name_w -> GetModuleFileNameW | 1 | 0 | 1 |
| C37 | FFI-SIGNATURE-CONFLICT | FFI-SIGNATURE-CONFLICT.certain | the C symbol 'WriteFile' is declared with two different signatures: (IntN, IntN, IntN, IntN, IntN) -> IntN here and (IntN, Bytes, IntN, Bytes, IntN) -> IntN at launcher.mbt:N. The C function has ONE prototype, so one of the two claims is wrong. | real_write_file / write_file -> WriteFile | 1 | 0 | 1 |
| C38 | FFI-SIGNATURE-CONFLICT | FFI-SIGNATURE-CONFLICT.certain | the C symbol 'WriteFile' is declared with two different signatures: (IntN, Bytes, IntN, Bytes, IntN) -> IntN here and (IntN, IntN, IntN, IntN, IntN) -> IntN at runtime/thunks.mbt:N. The C function has ONE prototype, so one of the two claims is wrong. | write_file / real_write_file -> WriteFile | 1 | 0 | 1 |
| C39 | FFI-SIGNATURE-CONFLICT | FFI-SIGNATURE-CONFLICT.certain | the C symbol 'CreateProcessW' is declared with two different signatures: (IntN, IntN, IntN, IntN, IntN, IntN, IntN, IntN, IntN, IntN) -> IntN here and (IntN, Bytes, IntN, IntN, IntN, IntN, IntN, Bytes, Bytes, Bytes) -> IntN at launcher.mbt:N. The C function has ONE prototype, so one of the two claims is wrong. | real_create_process_w / create_process_w -> CreateProcessW | 1 | 0 | 1 |
| C40 | FFI-SIGNATURE-CONFLICT | FFI-SIGNATURE-CONFLICT.certain | the C symbol 'CreateProcessW' is declared with two different signatures: (IntN, Bytes, IntN, IntN, IntN, IntN, IntN, Bytes, Bytes, Bytes) -> IntN here and (IntN, IntN, IntN, IntN, IntN, IntN, IntN, IntN, IntN, IntN) -> IntN at runtime/proc.mbt:N. The C function has ONE prototype, so one of the two claims is wrong. | create_process_w / real_create_process_w -> CreateProcessW | 1 | 0 | 1 |

### 0.2 Dependency findings (0)

_No dependency findings._


## 1. Acquisition and version pinning

| Item | Value |
| --- | --- |
| Requested coordinate | `local/module` |
| Resolved version | `0.0.0` |
| Analyzer | LunaFlow 0.1.55 |
| Analyzer command | `D:\src\MiniMax\Projects\MoonBit\moonbit_LunaFlow\_build\native\debug\build\src\cli\cli.exe analyze --dir C:\Users\31379\AppData\Local\Temp\lunapack-static-src --out D:\src\MiniMax\Projects\MoonBit\moonbit_LunaFlow\_build\qa\r16b-after-stage --funnel --metrics --max-functions 5000 --max-cfg-functions 5000` |
| Source tree digest | `30238c9821a611fe` (poly60 over the parsed paths and lines) |
| Per-function step budget | `max_steps=2000` |
| Recursion depth budget | `max_depth=6` |
| Per-package step budget | `400000` steps |
| Pinning strategy | explicit local directory without moon.mod |
| Source root | `C:\Users\31379\AppData\Local\Temp\lunapack-static-src` |
| Declared target | `` |
| Direct dependencies | (none) |

## 2. Ingestion statistics

| Metric | Value |
| --- | --- |
| Source files parsed | 74 |
| Functions extracted | 1250 |
| Statements understood | 10465 |
| Statements unsupported | 122 |
| Frontend coverage | 98.8% |
| Parse issues | 0 |
| CFG functions | 965 of 965 — every function |
| Budget-undecided functions | 56: package_key, bundle_program, bytes_to_hex, lz4_compress_frame, Vfs::search_virtual, Vfs::resolve, Vfs::add_alias, register_dirs, Vfs::add_file, Vfs::find_first, build_child_env, Vfs::export_blob and 44 more |
| Trace events | 1997678 |
| Interpreted steps | 233973 |
| Observed functions | 964 |
| Entry selection | every function was entered, PACKAGE BY PACKAGE: each of the 1 packages had its own step budget for the WHOLE package (400000 steps) and none of them was reached; 964 functions were entered |

### 2.1 The packages

The scan ran package by package, and each package was a run of its own with its own step budget. The table says what each one cost. The `Finding observations` column counts every finding the package's executions reported, BEFORE de-duplication across trials and layers -- it is a measure of how much the scan observed, not the number of distinct findings. The distinct count is the family table (§5.11 / §10.1) and the `_findings.jsonl` sidecar; the two are different quantities and are not comparable.

| Package | Functions entered | Functions skipped | Steps | Trace events | Finding observations | Its own package step budget |
| --- | --- | --- | --- | --- | --- | --- |
| `` | 964 | 1 | 233973 | 1997678 | 13707 | not reached |

| Wall time (analyzer) | 3105 ms |
| Selected level | L3 (funnel: L1 → L2 → L3) |

### 2.2 Coverage and analysis state

| Item | Value |
| --- | --- |
| Coverage complete | **no** |
| CFG functions covered | 965 of 965 |
| Functions with unsupported statements or expressions | 193 |
| Analysis-state rows (BUDGET-EXCEEDED + UNSUPPORTED) | 56 (BUDGET-EXCEEDED 56, UNSUPPORTED 0) |
| Findings after excluding analysis state | 297 of 353 |
| Module manifests (`moon.mod`) seen | 0 (none: a single module, module boundaries unknown) |
| Same-symbol FFI pairs across modules (not compared) | 0 |

Coverage is complete only when the CFG pass covered its universe, no function holds an unsupported statement or expression, no `BUDGET-EXCEEDED` row was produced, and the file walk did not stop at the file limit. Analysis-state rows (`BUDGET-EXCEEDED`, `UNSUPPORTED`) describe the analysis rather than the program: they stay in the sidecar and the family table, `findings_actionable` excludes them, and `--fail-on` never counts them in `witnessed`, `certain` or `actionable` (only `coverage` and `strict` gate on coverage). A same-symbol FFI pair that spans two modules is not compared, because a module is a link unit; the row above says how many such pairs the tree holds, and a tree with 0 manifests is one module whose boundaries are unknown.


## 3. Proof-strength levels and funnel

The same program is analyzed at three proof strengths. Levels are cumulative: L2 adds abstract interpretation on top of L1, L3 adds contract verification on top of the escalated functions. `--funnel` runs all three and reports what each level adds.

### 3.1 Level definitions

| Level | Name | Engine | Input model | Result strength |
| --- | --- | --- | --- | --- |
| L1 | Interpreter | concrete execution on the formal interpreter | concrete boundary values (`--trials`) | observed facts; may miss unexecuted inputs and paths |
| L2 | Value | abstract interpretation over a value-set / interval domain | whole input sets (`Int` intervals, `Bool`/`String` sets, array length intervals) | exhaustive over the abstract state; may-taint and may-range alarms (false positives possible) |
| L3 | Proof-by-contract | WP-style weakest-precondition VC generation + interval decision | ACSL-style `//@ requires` / `//@ ensures` specs | `proved` / `failed` / `unknown` per verification condition; specs are mandatory |

### 3.2 Funnel

```mermaid
flowchart LR
  classDef l1 fill:#dcedc8,stroke:#33691e
  classDef l2 fill:#fff9c4,stroke:#f9a825
  classDef l3 fill:#e1bee7,stroke:#6a1b9a
  L1["L1 concrete: 128 findings"]:::l1
  L2["L2 abstract: 268 findings, 224 new"]:::l2
  L3["L3 contracts: 0 proved / 0 failed / 0 unknown"]:::l3
  L1 -->|"dedup, escalate"| L2
  L2 -->|"critical functions"| L3
```

| Level | Checks | New vs previous | Functions / VCs | Note |
| --- | --- | --- | --- | --- |
| L1 concrete | 128 findings | — | 964 functions | observed facts |
| L2 abstract | 268 findings | 224 | 964 functions, 102934 steps | exhaustive over the input abstraction |
| L3 contracts | 0 VCs | 0 failed, 0 unknown | 156 critical functions | specs required |

### 3.3 Escalation and specification gaps

Escalated functions (have at least one L1/L2 finding or a contract): `update`, `parse_flags`, `package_key`, `bundle_program`, `bytes_to_hex`, `hex_to_bytes`, `zero_bytes`, `lz4_compress_block`, `lz4_compress_frame`, `le_u16`, `le_u32`, `le_u64`, `cstring`, `bytes_slice`, `utf16le_no_nul`, `ascii_bytes`, `utf16le`, `str_slice`, `char_str`, `bytes_write`, `Vfs::search_virtual`, `Vfs::resolve`, `Vfs::add_alias`, `register_dirs`, `Vfs::add_file`, `Vfs::find_first`, `build_child_env`, `utf16z`, `u64_at`, `hex_bytes`, `is_magic`, `img_slice`, `img_cstr`, `tl_get_type_info_type`, `blob_str`, `Vfs::export_blob`, `tl_u16`, `tl_guid`, `tl_hex`, `add_key_ancestors`, `VirtualRegistry::enum_key`, `VirtualRegistry::enum_value_at`, `synthetic_pe`, `synthetic_pe_features`, `archive_for_test`, `hkdf_expand_sha512`, `pbkdf2_sha512`, `bundle`, `bundle_with_files`, `sha256_hex`, `sha512_hex`, `download_to`, `install_studio`, `block_part`, `verify_integrity`, `entry_payload`, `extract_to`, `extract_to_reporting`, `unpack`, `unpack_reporting`, `verify`, `big_to_le`, `x25519`, `x25519_public_key`, `ed_slice`, `ed_big_to_le`, `ed_mul`, `ed25519_public_key`, `ed25519_sign`, `random_bytes`, `seal_entry`, `open_entry`, `truncate_bytes`, `seal_to_public_key`, `shared_with_secret_key`, `passphrase_secret`, `establish_encryption`, `recover_encryption`, `license_sign`, `encryption_to_json`, `virtual_to_json`, `manifest_to_json`, `gzip_inflate`, `compress_with`, `save_public_key_pair`, `save_secret_key`, `install_and_start`, `package_tag`, `complete_cache`, `extract_to_cache`, `pseudo_random`, `repetitive`, `manifest_mac`, `integrity_block_encrypted`, `sign_package`, `cut`, `slice_of`, `build_test_pe`, `at`, `with_text_at`, `replace_manifest_text`, `noise_bytes`, `license_public`, `signed_license`, `signed_with`, `hmac_sha512`, `license_lines`, `quarter_round`, `chacha20_xor`, `Poly1305::update`, `Poly1305::finish`, `chacha20poly1305_seal`, `check_flags`, `require_output`, `decimal_flag`, `bytes_concat`, `xxhash32`, `read_le32`, `lz4_decompress_frame`, `md5_rotl32`, `wide_from_bytes`, `nibble_char`, `entry_bytes`, `write_module_path`, `blob_to_bytes`, `tl_u32`, `tl_name_at`, `tl_string_at`, `tl_res_first`, `tlw_16`, `tlw_32`, `run_interpreter`, `open_download`, `has_marker_at`, `check_entry_paths`, `verify_written_file`, `write_entries`, `big_from_le`, `ed_big_from_le`, `record_salt`, `le8_to_i64`, `le32_at`, `load_secret_key`, `zip_u16`, `zip_u32`, `extract_zip`, `with_byte`, `reference_record_salt`, `reference_aad`, `build_pe`, `lz4_write_sequence`, `lz4_decompress_block`, `md5_compress`, `tl_res_child`, `sha512_compress`, `fit_line`

Functions escalated without any contract (spec gap at L3): `update (studio/frontend/main/main.mbt:279)`, `parse_flags (cli.mbt:44)`, `check_flags (cli.mbt:204)`, `require_output (cli.mbt:216)`, `package_key (cli.mbt:292)`, `bundle_program (cli.mbt:522)`, `decimal_flag (cli.mbt:1320)`, `bytes_to_hex (hex.mbt:32)`, `hex_to_bytes (hex.mbt:83)`, `bytes_concat (hex.mbt:107)`, `zero_bytes (hex.mbt:124)`, `xxhash32 (lz4.mbt:62)`, `read_le32 (lz4.mbt:110)`, `lz4_write_sequence (lz4.mbt:160)`, `lz4_compress_block (lz4.mbt:220)`, `lz4_decompress_block (lz4.mbt:297)`, `lz4_compress_frame (lz4.mbt:401)`, `lz4_decompress_frame (lz4.mbt:457)`, `md5_rotl32 (md5.mbt:54)`, `md5_compress (md5.mbt:84)`, `le_u16 (runtime/mem.mbt:159)`, `le_u32 (runtime/mem.mbt:164)`, `le_u64 (runtime/mem.mbt:172)`, `cstring (runtime/mem.mbt:226)`, `wide_from_bytes (runtime/mem.mbt:287)`, `utf16le_no_nul (runtime/mem.mbt:298)`, `ascii_bytes (runtime/mem.mbt:317)`, `utf16le (runtime/mem.mbt:327)`, `str_slice (runtime/vfs.mbt:131)`, `char_str (runtime/vfs.mbt:149)`, `bytes_slice (runtime/vfs.mbt:157)`, `bytes_write (runtime/vfs.mbt:169)`, `Vfs::search_virtual (runtime/vfs.mbt:334)`, `Vfs::resolve (runtime/vfs.mbt:517)`, `Vfs::add_alias (runtime/vfs.mbt:555)`, `register_dirs (runtime/vfs.mbt:574)`, `Vfs::add_file (runtime/vfs.mbt:587)`, `Vfs::find_first (runtime/vfs.mbt:1082)`, `build_child_env (runtime/proc.mbt:186)`, `utf16z (runtime/bundle.mbt:60)`, `u64_at (runtime/bundle.mbt:97)`, `nibble_char (runtime/bundle.mbt:108)`, `hex_bytes (runtime/bundle.mbt:141)`, `sha256_hex (runtime/bundle.mbt:196)`, `is_magic (runtime/bundle.mbt:298)`, `entry_bytes (runtime/bundle.mbt:558)`, `img_slice (runtime/mapper.mbt:158)`, `img_cstr (runtime/mapper.mbt:172)`, `tl_get_type_info_type (runtime/oleaut.mbt:259)`, `write_module_path (runtime/thunks.mbt:1245)`, `blob_str (runtime/vfs_io.mbt:26)`, `blob_to_bytes (runtime/vfs_io.mbt:53)`, `Vfs::export_blob (runtime/vfs_io.mbt:116)`, `tl_u16 (runtime/typelib.mbt:73)`, `tl_u32 (runtime/typelib.mbt:81)`, `tl_hex (runtime/typelib.mbt:94)`, `tl_guid (runtime/typelib.mbt:111)`, `tl_name_at (runtime/typelib.mbt:138)`, `tl_string_at (runtime/typelib.mbt:241)`, `tl_res_child (runtime/typelib.mbt:353)`, `tl_res_first (runtime/typelib.mbt:375)`, `add_key_ancestors (runtime/registry.mbt:93)`, `VirtualRegistry::enum_key (runtime/registry.mbt:479)`, `VirtualRegistry::enum_value_at (runtime/registry.mbt:498)`, `synthetic_pe (runtime/runtime_wbtest.mbt:478)`, `synthetic_pe_features (runtime/runtime_wbtest.mbt:658)`, `tlw_16 (runtime/runtime_wbtest.mbt:963)`, `tlw_32 (runtime/runtime_wbtest.mbt:969)`, `archive_for_test (runtime/runtime_wbtest.mbt:1195)`, `hkdf_expand_sha512 (hkdf.mbt:26)`, `pbkdf2_sha512 (hkdf.mbt:80)`, `bundle (pack.mbt:425)`, `bundle_with_files (pack.mbt:455)`, `run_interpreter (script.mbt:87)`, `sha256_hex (sha256.mbt:77)`, `sha512_compress (sha512.mbt:78)`, `sha512_hex (sha512.mbt:217)`, `hmac_sha512 (sha512.mbt:226)`, `open_download (studio.mbt:352)`, `download_to (studio.mbt:424)`, `install_studio (studio.mbt:460)`, `block_part (unpack.mbt:56)`, `has_marker_at (unpack.mbt:68)`, `check_entry_paths (unpack.mbt:295)`, `verify_integrity (unpack.mbt:331)`, `entry_payload (unpack.mbt:481)`, `verify_written_file (unpack.mbt:529)`, `write_entries (unpack.mbt:575)`, `extract_to (unpack.mbt:644)`, `extract_to_reporting (unpack.mbt:654)`, `unpack (unpack.mbt:717)`, `unpack_reporting (unpack.mbt:732)`, `verify (unpack.mbt:857)`, `big_from_le (x25519.mbt:32)`, `big_to_le (x25519.mbt:44)`, `x25519 (x25519.mbt:103)`, `x25519_public_key (x25519.mbt:155)`, `ed_slice (ed25519.mbt:69)`, `ed_big_from_le (ed25519.mbt:81)`, `ed_big_to_le (ed25519.mbt:93)`, `ed_mul (ed25519.mbt:219)`, `ed25519_public_key (ed25519.mbt:320)`, `ed25519_sign (ed25519.mbt:333)`, `random_bytes (encrypt.mbt:112)`, `record_salt (encrypt.mbt:130)`, `seal_entry (encrypt.mbt:207)`, `open_entry (encrypt.mbt:226)`, `truncate_bytes (encrypt.mbt:261)`, `seal_to_public_key (encrypt.mbt:303)`, `shared_with_secret_key (encrypt.mbt:317)`, `passphrase_secret (encrypt.mbt:323)`, `establish_encryption (encrypt.mbt:369)`, `recover_encryption (encrypt.mbt:415)`, `license_sign (license.mbt:127)`, `encryption_to_json (LunaPack.mbt:453)`, `virtual_to_json (LunaPack.mbt:479)`, `manifest_to_json (LunaPack.mbt:525)`, `le8_to_i64 (LunaPack.mbt:820)`, `gzip_inflate (compress.mbt:168)`, `le32_at (compress.mbt:210)`, `compress_with (compress.mbt:226)`, `save_public_key_pair (keystore.mbt:123)`, `save_secret_key (keystore.mbt:207)`, `load_secret_key (keystore.mbt:293)`, `install_and_start (launcher.mbt:594)`, `install_and_start (launcher.mbt:653)`, `package_tag (launcher.mbt:810)`, `complete_cache (launcher.mbt:990)`, `extract_to_cache (launcher.mbt:1002)`, `pseudo_random (lz4_test.mbt:11)`, `repetitive (lz4_test.mbt:25)`, `fit_line (progress.mbt:110)`, `manifest_mac (integrity.mbt:124)`, `integrity_block_encrypted (integrity.mbt:153)`, `sign_package (signature.mbt:71)`, `zip_u16 (studio_zip.mbt:23)`, `zip_u32 (studio_zip.mbt:28)`, `extract_zip (studio_zip.mbt:110)`, `hex_bytes (crypto_test.mbt:9)`, `cut (ed25519_test.mbt:9)`, `slice_of (LunaPack_test.mbt:41)`, `build_test_pe (LunaPack_test.mbt:597)`, `at (integrity_test.mbt:14)`, `with_byte (integrity_test.mbt:44)`, `with_text_at (integrity_test.mbt:59)`, `replace_manifest_text (integrity_test.mbt:96)`, `reference_record_salt (reference_test.mbt:62)`, `reference_aad (reference_test.mbt:80)`, `noise_bytes (LunaPack_wbtest.mbt:107)`, `build_pe (LunaPack_wbtest.mbt:1005)`, `license_public (LunaPack_wbtest.mbt:1316)`, `signed_license (LunaPack_wbtest.mbt:1324)`, `signed_with (LunaPack_wbtest.mbt:1333)`, `license_lines (LunaPack_wbtest.mbt:1453)`, `quarter_round (chacha20poly1305.mbt:41)`, `chacha20_xor (chacha20poly1305.mbt:113)`, `Poly1305::update (chacha20poly1305.mbt:265)`, `Poly1305::finish (chacha20poly1305.mbt:293)`, `chacha20poly1305_seal (chacha20poly1305.mbt:399)`

## 4. Control-flow analysis

CFG nodes are built from the parsed statement tree; execution paths come from the concrete-execution trace engine. Dead/unreachable detection is static; path coverage and budget findings are dynamic. See `docs/design.md` §5 for the mapping rules.

### 4.1 CFG diagrams (top 8 by cyclomatic complexity)

#### `update` (studio/frontend/main/main.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry update"]):::entryNode
  n1(["exit"]):::exitNode
  n2{"match msg"}:::branchNode
  n3["(model, @rabbita.none)"]:::stmtNode
  n4["({ .. model, input_exe : text, error : None,}, @rabbita.none)"]:::stmtNode
  n5["({ .. model, output_exe : text, error : None,}, @rabbita.none)"]:::stmtNode
  n6["({ .. model, cli_path : text,}, @rabbita.none)"]:::stmtNode
  n7["({ .. model, launcher : text,}, @rabbita.none)"]:::stmtNode
  n8["({ .. model, name : text,}, @rabbita.none)"]:::stmtNode
  n9["({ .. model, version : text,}, @rabbita.none)"]:::stmtNode
  n10["({ .. model, target_os : text,}, @rabbita.none)"]:::stmtNode
  n11["({ .. model, arch : text,}, @rabbita.none)"]:::stmtNode
  n12["({ .. model, compression : text,}, @rabbita.none)"]:::stmtNode
  n13["( { .. model, virtual_enabled : on, compression : if on { none} else { model.compressio..."]:::stmtNode
  n14["({ .. model, virtual_root : text,}, @rabbita.none)"]:::stmtNode
  n15["({ .. model, virtual_temp : text,}, @rabbita.none)"]:::stmtNode
  n16["({ .. model, registry_json : text,}, @rabbita.none)"]:::stmtNode
  n17["({ .. model, runtime_image : text,}, @rabbita.none)"]:::stmtNode
  n18["({ .. model, tab, menu : ,}, @rabbita.none)"]:::stmtNode
  n19["( { .. model, menu : if model.menu == key { } else { key},}, @rabbita.none,)"]:::stmtNode
  n20["(model, pick_cmd(emit, input, input, model.input_exe))"]:::stmtNode
  n21["(model, pick_cmd(emit, output, output, model.output_exe))"]:::stmtNode
  n22["(model, pick_cmd(emit, cli, cli, model.cli_path))"]:::stmtNode
  n23["(model, pick_cmd(emit, launcher, launcher, model.launcher))"]:::stmtNode
  n24["(model, pick_cmd(emit, runtime, runtime, model.runtime_image))"]:::stmtNode
  n25["(model, pick_cmd(emit, folder, folder, ))"]:::stmtNode
  n26["if model.selected #gt;= 0 && model.selected #lt; model.folders.length() {(model, pick_c..."]:::stmtNode
  n27["if model.selected #gt;= 0 && model.selected #lt; model.folders.length() {( { .. model, ..."]:::stmtNode
  n28["( { .. model, selected : index, nodes :[],}, scan_cmd(emit, model.folders[index]),)"]:::stmtNode
  n29["({ .. model, output : ,}, @rabbita.none)"]:::stmtNode
  n30["if reply.path ==  {(model, @rabbita.none)} else { match tag { input =#gt;({ .. model, i..."]:::stmtNode
  n31["({ .. model, nodes : reply.nodes,}, @rabbita.none)"]:::stmtNode
  n32["( apply_startup(model, reply), @proton_rabbita.invoke( @shared.probe_cli, { hint : ,}, ..."]:::stmtNode
  n33["let next = if reply.found && model.cli_path ==  { { .. model, cli_path : reply.cli_path..."]:::stmtNode
  n34{"if (((next.folders.length() #gt; 0) && (next.selected #gt;= 0)) && (next.nodes.length()..."}:::branchNode
  n35["(next, scan_cmd(emit, next.folders[next.selected]))"]:::stmtNode
  n36["(next, @rabbita.none)"]:::stmtNode
  n37("merge"):::mergeNode
  n38["if model.busy {(model, @rabbita.none)} else if model.input_exe ==  &#124;&#124; model.o..."]:::stmtNode
  n39["( { .. model, busy : false, status : if reply.ok { Bundle written.} else { Packing fail..."]:::stmtNode
  n40["( { .. model, busy : false, error : Some(failure_message(error)),}, @rabbita.none,)"]:::stmtNode
  n41("merge"):::mergeNode
  n0 --> n2
  n2 -->|true| n3
  n2 -->|true| n4
  n2 -->|true| n5
  n2 -->|true| n6
  n2 -->|true| n7
  n2 -->|true| n8
  n2 -->|true| n9
  n2 -->|true| n10
  n2 -->|true| n11
  n2 -->|true| n12
  n2 -->|true| n13
  n2 -->|true| n14
  n2 -->|true| n15
  n2 -->|true| n16
  n2 -->|true| n17
  n2 -->|true| n18
  n2 -->|true| n19
  n2 -->|true| n20
  n2 -->|true| n21
  n2 -->|true| n22
  n2 -->|true| n23
  n2 -->|true| n24
  n2 -->|true| n25
  n2 -->|true| n26
  n2 -->|true| n27
  n2 -->|true| n28
  n2 -->|true| n29
  n2 -->|true| n30
  n2 -->|true| n31
  n2 -->|true| n32
  n33 --> n34
  n34 -->|true| n35
  n34 -->|false| n36
  n35 --> n37
  n36 --> n37
  n2 -->|true| n33
  n2 -->|true| n38
  n2 -->|true| n39
  n2 -->|true| n40
  n3 --> n41
  n4 --> n41
  n5 --> n41
  n6 --> n41
  n7 --> n41
  n8 --> n41
  n9 --> n41
  n10 --> n41
  n11 --> n41
  n12 --> n41
  n13 --> n41
  n14 --> n41
  n15 --> n41
  n16 --> n41
  n17 --> n41
  n18 --> n41
  n19 --> n41
  n20 --> n41
  n21 --> n41
  n22 --> n41
  n23 --> n41
  n24 --> n41
  n25 --> n41
  n26 --> n41
  n27 --> n41
  n28 --> n41
  n29 --> n41
  n30 --> n41
  n31 --> n41
  n32 --> n41
  n37 --> n41
  n38 --> n41
  n39 --> n41
  n40 --> n41
  n41 --> n1
```

Observed path (trial 0, first 21 events): `call@320` -> `call@322` -> `call@323` -> `call@325` -> `call@327` -> `call@328` -> `index@331` -> `call@331` -> `index@352` -> `call@352` -> `call@368` -> `def@368` -> `call@377` -> `call@392` -> `call@403` -> `call@404` -> `def@412` -> `cond@419` -> `index@422` -> `call@422` -> `def@279`

#### `hex_value` (hex.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry hex_value"]):::entryNode
  n1(["exit"]):::exitNode
  n2{"match code"}:::branchNode
  n3["0"]:::stmtNode
  n4["1"]:::stmtNode
  n5["2"]:::stmtNode
  n6["3"]:::stmtNode
  n7["4"]:::stmtNode
  n8["5"]:::stmtNode
  n9["6"]:::stmtNode
  n10["7"]:::stmtNode
  n11["8"]:::stmtNode
  n12["9"]:::stmtNode
  n13["10"]:::stmtNode
  n14["11"]:::stmtNode
  n15["12"]:::stmtNode
  n16["13"]:::stmtNode
  n17["14"]:::stmtNode
  n18["15"]:::stmtNode
  n19["10"]:::stmtNode
  n20["11"]:::stmtNode
  n21["12"]:::stmtNode
  n22["13"]:::stmtNode
  n23["14"]:::stmtNode
  n24["15"]:::stmtNode
  n25["- 1"]:::stmtNode
  n26("merge"):::mergeNode
  n0 --> n2
  n2 -->|true| n3
  n2 -->|true| n4
  n2 -->|true| n5
  n2 -->|true| n6
  n2 -->|true| n7
  n2 -->|true| n8
  n2 -->|true| n9
  n2 -->|true| n10
  n2 -->|true| n11
  n2 -->|true| n12
  n2 -->|true| n13
  n2 -->|true| n14
  n2 -->|true| n15
  n2 -->|true| n16
  n2 -->|true| n17
  n2 -->|true| n18
  n2 -->|true| n19
  n2 -->|true| n20
  n2 -->|true| n21
  n2 -->|true| n22
  n2 -->|true| n23
  n2 -->|true| n24
  n2 -->|true| n25
  n3 --> n26
  n4 --> n26
  n5 --> n26
  n6 --> n26
  n7 --> n26
  n8 --> n26
  n9 --> n26
  n10 --> n26
  n11 --> n26
  n12 --> n26
  n13 --> n26
  n14 --> n26
  n15 --> n26
  n16 --> n26
  n17 --> n26
  n18 --> n26
  n19 --> n26
  n20 --> n26
  n21 --> n26
  n22 --> n26
  n23 --> n26
  n24 --> n26
  n25 --> n26
  n26 --> n1
```

Observed path (trial 0, first 1 events): `def@51`

#### `Vfs::import_blob` (runtime/vfs_io.mbt)

_Diagram omitted: 124 nodes exceeds the readability cap (90). Findings for this function are listed below._

#### `parse_startup_args` (studio/backend/core/startup.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry parse_startup_args"]):::entryNode
  n1(["exit"]):::exitNode
  n2["let mut reply = empty_startup_reply()"]:::stmtNode
  n3["let mut no_virtual = false"]:::stmtNode
  n4{{"for pair in flag_pairs(argv)"}}:::loopNode
  n5{"if (pair.key == #quot;no-virtual#quot;)"}:::branchNode
  n6["no_virtual = true"]:::stmtNode
  n7["reply = { .. reply, virtual_enabled : false, has_args : true,}"]:::stmtNode
  n8["continue"]:::stmtNode
  n9("merge"):::mergeNode
  n10{"if ((pair.key == #quot;virtual#quot;) && (pair.value == #quot;#quot;))"}:::branchNode
  n11["reply = { .. reply, virtual_enabled : true, has_args : true,}"]:::stmtNode
  n12["continue"]:::stmtNode
  n13("merge"):::mergeNode
  n14{"if (pair.value == #quot;#quot;)"}:::branchNode
  n15["continue"]:::stmtNode
  n16("merge"):::mergeNode
  n17["reply = { .. reply, has_args : true,}"]:::stmtNode
  n18{"match pair.key"}:::branchNode
  n19["reply"]:::stmtNode
  n20["reply"]:::stmtNode
  n21["reply.file_dirs.push(pair.value)"]:::stmtNode
  n22["reply"]:::stmtNode
  n23["reply"]:::stmtNode
  n24["reply"]:::stmtNode
  n25["reply"]:::stmtNode
  n26["reply"]:::stmtNode
  n27["reply"]:::stmtNode
  n28["reply"]:::stmtNode
  n29["if pair.value == false &#124;&#124; pair.value == 0 { reply = { .. reply, virtual_enabl..."]:::stmtNode
  n30["reply"]:::stmtNode
  n31["reply"]:::stmtNode
  n32["reply"]:::stmtNode
  n33["reply"]:::stmtNode
  n34["()"]:::stmtNode
  n35("merge"):::mergeNode
  n36("after-loop"):::mergeNode
  n37{"if no_virtual"}:::branchNode
  n38["{ .. reply, virtual_enabled : false, virtual_root : , virtual_temp : , registry_json : ..."]:::stmtNode
  n39["reply"]:::stmtNode
  n40("merge"):::mergeNode
  n0 --> n2
  n2 --> n3
  n3 --> n4
  n6 --> n7
  n7 --> n8
  n5 -->|true| n6
  n5 -->|false| n9
  n9 --> n10
  n11 --> n12
  n10 -->|true| n11
  n10 -->|false| n13
  n13 --> n14
  n14 -->|true| n15
  n14 -->|false| n16
  n16 --> n17
  n17 --> n18
  n18 -->|true| n19
  n18 -->|true| n20
  n18 -->|true| n21
  n18 -->|true| n22
  n18 -->|true| n23
  n18 -->|true| n24
  n18 -->|true| n25
  n18 -->|true| n26
  n18 -->|true| n27
  n18 -->|true| n28
  n18 -->|true| n29
  n18 -->|true| n30
  n18 -->|true| n31
  n18 -->|true| n32
  n18 -->|true| n33
  n18 -->|true| n34
  n19 --> n35
  n20 --> n35
  n21 --> n35
  n22 --> n35
  n23 --> n35
  n24 --> n35
  n25 --> n35
  n26 --> n35
  n27 --> n35
  n28 --> n35
  n29 --> n35
  n30 --> n35
  n31 --> n35
  n32 --> n35
  n33 --> n35
  n34 --> n35
  n4 -->|true| n5
  n35 -.->|back| n4
  n4 -->|false| n36
  n36 --> n37
  n37 -->|true| n38
  n37 -->|false| n39
  n38 --> n40
  n39 --> n40
  n40 --> n1
```

Observed path (trial 0, first 7 events): `call@97` -> `def@97` -> `def@98` -> `call@99` -> `gap@99` -> `cond@149` -> `def@96`

#### `lz4_decompress_block` (lz4.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry lz4_decompress_block"]):::entryNode
  n1(["exit"]):::exitNode
  n2{"if (((start #lt; 0) &#124;&#124; (end #gt; src.length())) &#124;&#124; (start #gt; end))"}:::branchNode
  n3["return None"]:::stmtNode
  n4("merge"):::mergeNode
  n5{"if ((out_len #lt; 0) &#124;&#124; (out_len #gt; out.length()))"}:::branchNode
  n6["return None"]:::stmtNode
  n7("merge"):::mergeNode
  n8["let mut ip = start"]:::stmtNode
  n9["let mut op = out_len"]:::stmtNode
  n10{{"while (ip #lt; end)"}}:::loopNode
  n11["let token = src.at(ip).to_int()"]:::stmtNode
  n12["ip = ip + 1"]:::stmtNode
  n13["let mut lit_len = token #gt;#gt; 4"]:::stmtNode
  n14{"if (lit_len == 15)"}:::branchNode
  n15["let mut more = true"]:::stmtNode
  n16{{"while more"}}:::loopNode
  n17{"if (ip #gt;= end)"}:::branchNode
  n18["return None"]:::stmtNode
  n19("merge"):::mergeNode
  n20["let b = src.at(ip).to_int()"]:::stmtNode
  n21["ip = ip + 1"]:::stmtNode
  n22{"if (lit_len #gt; ((end - ip) - b))"}:::branchNode
  n23["return None"]:::stmtNode
  n24("merge"):::mergeNode
  n25["lit_len = lit_len + b"]:::stmtNode
  n26["more = b == 255"]:::stmtNode
  n27("after-loop"):::mergeNode
  n28("merge"):::mergeNode
  n29{"if ((lit_len #gt; (end - ip)) &#124;&#124; (lit_len #gt; (out.length() - op)))"}:::branchNode
  n30["return None"]:::stmtNode
  n31("merge"):::mergeNode
  n32["let mut i = 0"]:::stmtNode
  n33{{"while (i #lt; lit_len)"}}:::loopNode
  n34["out[op] = src.at(ip)"]:::stmtNode
  n35["op = op + 1"]:::stmtNode
  n36["ip = ip + 1"]:::stmtNode
  n37["i = i + 1"]:::stmtNode
  n38("after-loop"):::mergeNode
  n39{"if (ip #gt;= end)"}:::branchNode
  n40["break"]:::stmtNode
  n41("merge"):::mergeNode
  n42{"if ((ip + 2) #gt; end)"}:::branchNode
  n43["return None"]:::stmtNode
  n44("merge"):::mergeNode
  n45["let distance = src.at(ip).to_int() &#124;(src.at(ip + 1).to_int() #lt;#lt; 8)"]:::stmtNode
  n46["ip = ip + 2"]:::stmtNode
  n47{"if ((distance #lt; 1) &#124;&#124; (distance #gt; op))"}:::branchNode
  n48["return None"]:::stmtNode
  n49("merge"):::mergeNode
  n50["let mut match_len = token & 15"]:::stmtNode
  n51{"if (match_len == 15)"}:::branchNode
  n52["let mut more = true"]:::stmtNode
  n53{{"while more"}}:::loopNode
  n54{"if (ip #gt;= end)"}:::branchNode
  n55["return None"]:::stmtNode
  n56("merge"):::mergeNode
  n57["let b = src.at(ip).to_int()"]:::stmtNode
  n58["ip = ip + 1"]:::stmtNode
  n59{"if (match_len #gt; (((out.length() - op) - LZ4_MIN_MATCH) - b))"}:::branchNode
  n60["return None"]:::stmtNode
  n61("merge"):::mergeNode
  n62["match_len = match_len + b"]:::stmtNode
  n63["more = b == 255"]:::stmtNode
  n64("after-loop"):::mergeNode
  n65("merge"):::mergeNode
  n66["match_len = match_len + LZ4_MIN_MATCH"]:::stmtNode
  n67{"if (match_len #gt; (out.length() - op))"}:::branchNode
  n68["return None"]:::stmtNode
  n69("merge"):::mergeNode
  n70["let mut m = op - distance"]:::stmtNode
  n71["let mut k = 0"]:::stmtNode
  n72{{"while (k #lt; match_len)"}}:::loopNode
  n73["out[op] = out[m]"]:::stmtNode
  n74["op = op + 1"]:::stmtNode
  n75["m = m + 1"]:::stmtNode
  n76["k = k + 1"]:::stmtNode
  n77("after-loop"):::mergeNode
  n78("after-loop"):::mergeNode
  n79["Some(op)"]:::stmtNode
  n0 --> n2
  n3 --> n1
  n2 -->|true| n3
  n2 -->|false| n4
  n4 --> n5
  n6 --> n1
  n5 -->|true| n6
  n5 -->|false| n7
  n7 --> n8
  n8 --> n9
  n9 --> n10
  n11 --> n12
  n12 --> n13
  n13 --> n14
  n15 --> n16
  n18 --> n1
  n17 -->|true| n18
  n17 -->|false| n19
  n19 --> n20
  n20 --> n21
  n21 --> n22
  n23 --> n1
  n22 -->|true| n23
  n22 -->|false| n24
  n24 --> n25
  n25 --> n26
  n16 -->|true| n17
  n26 -.->|back| n16
  n16 -->|false| n27
  n14 -->|true| n15
  n27 --> n28
  n14 -->|false| n28
  n28 --> n29
  n30 --> n1
  n29 -->|true| n30
  n29 -->|false| n31
  n31 --> n32
  n32 --> n33
  n34 --> n35
  n35 --> n36
  n36 --> n37
  n33 -->|true| n34
  n37 -.->|back| n33
  n33 -->|false| n38
  n38 --> n39
  n39 -->|true| n40
  n39 -->|false| n41
  n41 --> n42
  n43 --> n1
  n42 -->|true| n43
  n42 -->|false| n44
  n44 --> n45
  n45 --> n46
  n46 --> n47
  n48 --> n1
  n47 -->|true| n48
  n47 -->|false| n49
  n49 --> n50
  n50 --> n51
  n52 --> n53
  n55 --> n1
  n54 -->|true| n55
  n54 -->|false| n56
  n56 --> n57
  n57 --> n58
  n58 --> n59
  n60 --> n1
  n59 -->|true| n60
  n59 -->|false| n61
  n61 --> n62
  n62 --> n63
  n53 -->|true| n54
  n63 -.->|back| n53
  n53 -->|false| n64
  n51 -->|true| n52
  n64 --> n65
  n51 -->|false| n65
  n65 --> n66
  n66 --> n67
  n68 --> n1
  n67 -->|true| n68
  n67 -->|false| n69
  n69 --> n70
  n70 --> n71
  n71 --> n72
  n73 --> n74
  n74 --> n75
  n75 --> n76
  n72 -->|true| n73
  n76 -.->|back| n72
  n72 -->|false| n77
  n10 -->|true| n11
  n10 -.->|back| n10
  n10 -->|false| n78
  n78 --> n79
  n79 --> n1
```

Observed path (trial 0, first 3 events): `cond@304` -> `ret@305` -> `def@297`

#### `hex_char_of` (hex.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry hex_char_of"]):::entryNode
  n1(["exit"]):::exitNode
  n2{"match n"}:::branchNode
  n3["0"]:::stmtNode
  n4["1"]:::stmtNode
  n5["2"]:::stmtNode
  n6["3"]:::stmtNode
  n7["4"]:::stmtNode
  n8["5"]:::stmtNode
  n9["6"]:::stmtNode
  n10["7"]:::stmtNode
  n11["8"]:::stmtNode
  n12["9"]:::stmtNode
  n13["a"]:::stmtNode
  n14["b"]:::stmtNode
  n15["c"]:::stmtNode
  n16["d"]:::stmtNode
  n17["e"]:::stmtNode
  n18["f"]:::stmtNode
  n19["0"]:::stmtNode
  n20("merge"):::mergeNode
  n0 --> n2
  n2 -->|true| n3
  n2 -->|true| n4
  n2 -->|true| n5
  n2 -->|true| n6
  n2 -->|true| n7
  n2 -->|true| n8
  n2 -->|true| n9
  n2 -->|true| n10
  n2 -->|true| n11
  n2 -->|true| n12
  n2 -->|true| n13
  n2 -->|true| n14
  n2 -->|true| n15
  n2 -->|true| n16
  n2 -->|true| n17
  n2 -->|true| n18
  n2 -->|true| n19
  n3 --> n20
  n4 --> n20
  n5 --> n20
  n6 --> n20
  n7 --> n20
  n8 --> n20
  n9 --> n20
  n10 --> n20
  n11 --> n20
  n12 --> n20
  n13 --> n20
  n14 --> n20
  n15 --> n20
  n16 --> n20
  n17 --> n20
  n18 --> n20
  n19 --> n20
  n20 --> n1
```

Observed path (trial 0, first 1 events): `def@8`

#### `lz4_decompress_frame` (lz4.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry lz4_decompress_frame"]):::entryNode
  n1(["exit"]):::exitNode
  n2{"if ((size #lt; 0) &#124;&#124; (src.length() #lt; 7))"}:::branchNode
  n3["return src"]:::stmtNode
  n4("merge"):::mergeNode
  n5["let max_output = src.length().to_int64() * 256L + 65536L"]:::stmtNode
  n6{"if (size.to_int64() #gt; max_output)"}:::branchNode
  n7["return src"]:::stmtNode
  n8("merge"):::mergeNode
  n9["let magic = read_le32(src, 0)"]:::stmtNode
  n10{"if (magic != LZ4_MAGIC)"}:::branchNode
  n11["return src"]:::stmtNode
  n12("merge"):::mergeNode
  n13["let flg = src.at(4).to_uint()"]:::stmtNode
  n14{"if ((((flg #gt;#gt; 6) & 3U) != 1U) &#124;&#124; ((flg & 2U) != 0U))"}:::branchNode
  n15["return src"]:::stmtNode
  n16("merge"):::mergeNode
  n17["let mut p = 6"]:::stmtNode
  n18{"if ((flg & 8U) != 0U)"}:::branchNode
  n19["p = p + 8"]:::stmtNode
  n20("merge"):::mergeNode
  n21{"if ((flg & 1U) != 0U)"}:::branchNode
  n22["p = p + 4"]:::stmtNode
  n23("merge"):::mergeNode
  n24["p = p + 1"]:::stmtNode
  n25{"if (p #gt; src.length())"}:::branchNode
  n26["return src"]:::stmtNode
  n27("merge"):::mergeNode
  n28["let out = FixedArray::make(size,  )"]:::stmtNode
  n29["let mut written = 0"]:::stmtNode
  n30{{"while true"}}:::loopNode
  n31{"if (4 #gt; (src.length() - p))"}:::branchNode
  n32["return src"]:::stmtNode
  n33("merge"):::mergeNode
  n34["let header = read_le32(src, p)"]:::stmtNode
  n35["p = p + 4"]:::stmtNode
  n36{"if (header == 0U)"}:::branchNode
  n37["break"]:::stmtNode
  n38("merge"):::mergeNode
  n39["let stored =(header & 0x80000000U) != 0U"]:::stmtNode
  n40["let len =(header & 0x7FFFFFFFU).reinterpret_as_int()"]:::stmtNode
  n41{"if (len #gt; (src.length() - p))"}:::branchNode
  n42["return src"]:::stmtNode
  n43("merge"):::mergeNode
  n44{"if stored"}:::branchNode
  n45{"if (len #gt; (out.length() - written))"}:::branchNode
  n46["return src"]:::stmtNode
  n47("merge"):::mergeNode
  n48["let mut i = 0"]:::stmtNode
  n49{{"while (i #lt; len)"}}:::loopNode
  n50["out[written] = src.at(p + i)"]:::stmtNode
  n51["written = written + 1"]:::stmtNode
  n52["i = i + 1"]:::stmtNode
  n53("after-loop"):::mergeNode
  n54{"match lz4_decompress_block(src, p, (p + len), out, written)"}:::branchNode
  n55["written"]:::stmtNode
  n56["return src"]:::stmtNode
  n57("merge"):::mergeNode
  n58("merge"):::mergeNode
  n59["p = p + len"]:::stmtNode
  n60{"if ((flg & 16U) != 0U)"}:::branchNode
  n61{"if (4 #gt; (src.length() - p))"}:::branchNode
  n62["return src"]:::stmtNode
  n63("merge"):::mergeNode
  n64["p = p + 4"]:::stmtNode
  n65("merge"):::mergeNode
  n66("after-loop"):::mergeNode
  n67["Bytes::from_array(out[:])"]:::stmtNode
  n0 --> n2
  n3 --> n1
  n2 -->|true| n3
  n2 -->|false| n4
  n4 --> n5
  n5 --> n6
  n7 --> n1
  n6 -->|true| n7
  n6 -->|false| n8
  n8 --> n9
  n9 --> n10
  n11 --> n1
  n10 -->|true| n11
  n10 -->|false| n12
  n12 --> n13
  n13 --> n14
  n15 --> n1
  n14 -->|true| n15
  n14 -->|false| n16
  n16 --> n17
  n17 --> n18
  n18 -->|true| n19
  n19 --> n20
  n18 -->|false| n20
  n20 --> n21
  n21 -->|true| n22
  n22 --> n23
  n21 -->|false| n23
  n23 --> n24
  n24 --> n25
  n26 --> n1
  n25 -->|true| n26
  n25 -->|false| n27
  n27 --> n28
  n28 --> n29
  n29 --> n30
  n32 --> n1
  n31 -->|true| n32
  n31 -->|false| n33
  n33 --> n34
  n34 --> n35
  n35 --> n36
  n36 -->|true| n37
  n36 -->|false| n38
  n38 --> n39
  n39 --> n40
  n40 --> n41
  n42 --> n1
  n41 -->|true| n42
  n41 -->|false| n43
  n43 --> n44
  n46 --> n1
  n45 -->|true| n46
  n45 -->|false| n47
  n47 --> n48
  n48 --> n49
  n50 --> n51
  n51 --> n52
  n49 -->|true| n50
  n52 -.->|back| n49
  n49 -->|false| n53
  n54 -->|true| n55
  n56 --> n1
  n54 -->|true| n56
  n55 --> n57
  n44 -->|true| n45
  n44 -->|false| n54
  n53 --> n58
  n57 --> n58
  n58 --> n59
  n59 --> n60
  n62 --> n1
  n61 -->|true| n62
  n61 -->|false| n63
  n63 --> n64
  n60 -->|true| n61
  n64 --> n65
  n60 -->|false| n65
  n30 -->|true| n31
  n65 -.->|back| n30
  n30 -->|false| n66
  n66 --> n67
  n67 --> n1
```

Observed path (trial 0, first 3 events): `cond@458` -> `ret@462` -> `def@457`

#### `hex_digit` (md5.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry hex_digit"]):::entryNode
  n1(["exit"]):::exitNode
  n2{"match n"}:::branchNode
  n3["0"]:::stmtNode
  n4["1"]:::stmtNode
  n5["2"]:::stmtNode
  n6["3"]:::stmtNode
  n7["4"]:::stmtNode
  n8["5"]:::stmtNode
  n9["6"]:::stmtNode
  n10["7"]:::stmtNode
  n11["8"]:::stmtNode
  n12["9"]:::stmtNode
  n13["a"]:::stmtNode
  n14["b"]:::stmtNode
  n15["c"]:::stmtNode
  n16["d"]:::stmtNode
  n17["e"]:::stmtNode
  n18["f"]:::stmtNode
  n19["0"]:::stmtNode
  n20("merge"):::mergeNode
  n0 --> n2
  n2 -->|true| n3
  n2 -->|true| n4
  n2 -->|true| n5
  n2 -->|true| n6
  n2 -->|true| n7
  n2 -->|true| n8
  n2 -->|true| n9
  n2 -->|true| n10
  n2 -->|true| n11
  n2 -->|true| n12
  n2 -->|true| n13
  n2 -->|true| n14
  n2 -->|true| n15
  n2 -->|true| n16
  n2 -->|true| n17
  n2 -->|true| n18
  n2 -->|true| n19
  n3 --> n20
  n4 --> n20
  n5 --> n20
  n6 --> n20
  n7 --> n20
  n8 --> n20
  n9 --> n20
  n10 --> n20
  n11 --> n20
  n12 --> n20
  n13 --> n20
  n14 --> n20
  n15 --> n20
  n16 --> n20
  n17 --> n20
  n18 --> n20
  n19 --> n20
  n20 --> n1
```

Observed path (trial 0, first 7 events): `def@212` -> `def@127` -> `cond@128` -> `cond@136` -> `cond@136` -> `abort@135` -> `def@126`

### 4.2 CFG findings

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| BUDGET-EXCEEDED | warning | unknown | package_key | cli.mbt:292 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | bundle_program | cli.mbt:522 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | bytes_to_hex | hex.mbt:32 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | lz4_compress_frame | lz4.mbt:401 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Vfs::search_virtual | runtime/vfs.mbt:334 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Vfs::resolve | runtime/vfs.mbt:517 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Vfs::add_alias | runtime/vfs.mbt:555 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | register_dirs | runtime/vfs.mbt:574 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Vfs::add_file | runtime/vfs.mbt:587 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Vfs::find_first | runtime/vfs.mbt:1082 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | build_child_env | runtime/proc.mbt:186 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Vfs::export_blob | runtime/vfs_io.mbt:116 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | add_key_ancestors | runtime/registry.mbt:93 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | bundle | pack.mbt:425 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | bundle_with_files | pack.mbt:455 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | sha256_hex | sha256.mbt:77 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | sha512_hex | sha512.mbt:217 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | download_to | studio.mbt:424 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | install_studio | studio.mbt:460 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | verify_integrity | unpack.mbt:331 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | entry_payload | unpack.mbt:481 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | extract_to | unpack.mbt:644 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | extract_to_reporting | unpack.mbt:654 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | unpack | unpack.mbt:717 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | unpack_reporting | unpack.mbt:732 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | verify | unpack.mbt:857 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | x25519 | x25519.mbt:103 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | x25519_public_key | x25519.mbt:155 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | ed_mul | ed25519.mbt:219 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | ed25519_public_key | ed25519.mbt:320 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | ed25519_sign | ed25519.mbt:333 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | seal_entry | encrypt.mbt:207 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | open_entry | encrypt.mbt:226 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | seal_to_public_key | encrypt.mbt:303 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | shared_with_secret_key | encrypt.mbt:317 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | passphrase_secret | encrypt.mbt:323 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | establish_encryption | encrypt.mbt:369 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | recover_encryption | encrypt.mbt:415 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | license_sign | license.mbt:127 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | encryption_to_json | LunaPack.mbt:453 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | virtual_to_json | LunaPack.mbt:479 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | manifest_to_json | LunaPack.mbt:525 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | compress_with | compress.mbt:226 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | save_public_key_pair | keystore.mbt:123 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | save_secret_key | keystore.mbt:207 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | install_and_start | launcher.mbt:594 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | package_tag | launcher.mbt:810 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | complete_cache | launcher.mbt:990 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | extract_to_cache | launcher.mbt:1002 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | manifest_mac | integrity.mbt:124 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | integrity_block_encrypted | integrity.mbt:153 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | sign_package | signature.mbt:71 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | hmac_sha512 | sha512.mbt:229 | project | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | chacha20_xor | chacha20poly1305.mbt:113 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Poly1305::update | chacha20poly1305.mbt:265 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | chacha20poly1305_seal | chacha20poly1305.mbt:399 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |

### 4.3 Static vs dynamic attribution

| Signal | Method | What a hit means | Known limitation |
| --- | --- | --- | --- |
| Unreachable statement | static | no CFG predecessor; often after `return`/`break` | parser gaps can hide real predecessors |
| Infinite loop | static (CFG), L2 abstract, dynamic | constant-true condition without break, or iteration cap reached | a loop whose body holds a construct the parser does not model is NOT claimed: all three producers refuse it, because the `break` may be inside the unmodelled part |
| Uncovered code | dynamic (coverage import) | zero hits in the observed test suite | absence of execution is not proof of dead code |

The infinite-loop rule is produced by three layers, and each of them files its claims in its own section: the CFG's and the interpreter's are in section 4.2 above, and the abstract layer's are in section 5.2. The family table in section 10.1 counts the rule over the whole deduplicated finding set, which is the same set the summary carries.

## 5. Data flow, taint and the memory layout

Sources are entry-function parameters (and `@env.args` when the frontend sees it); propagation follows recorded definitions and the variables read by each statement; sinks are array-index expressions and allocation sizes. The graph below is the *observed* propagation, not a may-analysis over all inputs.

```mermaid
flowchart LR
  classDef src fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef step fill:#fff9c4,stroke:#f9a825
  classDef sink fill:#c8e6c9,stroke:#1b5e20,stroke-width:2px
  t0["source: data"]:::src
  t1["source: off"]:::src
  t2["i = -1"]:::step
  t3["#lt;ret#gt; = ?"]:::step
  t4["source: data"]:::src
  t5["source: off"]:::src
  t6["i = 0"]:::step
  t7["#lt;ret#gt; = ?"]:::step
  t8["source: data"]:::src
  t9["source: off"]:::src
  t10["i = 1"]:::step
  t11["#lt;ret#gt; = ?"]:::step
  t12["source: data"]:::src
  t13["source: off"]:::src
  t14["i = 2"]:::step
  t15["#lt;ret#gt; = ?"]:::step
  t16["source: data"]:::src
  t17["source: off"]:::src
  t18["i = 5"]:::step
  t19["#lt;ret#gt; = ?"]:::step
  t20["source: data"]:::src
  t21["source: off"]:::src
  t22["i = -1"]:::step
  t23["#lt;ret#gt; = ?"]:::step
  t24["source: data"]:::src
  t25["source: off"]:::src
  t26["i = 0"]:::step
  t27["#lt;ret#gt; = ?"]:::step
  t28["source: data"]:::src
  t29["source: off"]:::src
  t30["i = 1"]:::step
  t31["#lt;ret#gt; = ?"]:::step
  t32["source: data"]:::src
  t33["source: off"]:::src
  t34["i = -1"]:::step
  t35["#lt;ret#gt; = ?"]:::step
  t36["source: data"]:::src
  t37["source: off"]:::src
  t38["i = 0"]:::step
  t39["#lt;ret#gt; = ?"]:::step
  t1 -->|propagates| t2
  t0 -->|propagates| t3
  t2 -->|propagates| t3
  t5 -->|propagates| t6
  t4 -->|propagates| t7
  t6 -->|propagates| t7
  t9 -->|propagates| t10
  t8 -->|propagates| t11
  t10 -->|propagates| t11
  t13 -->|propagates| t14
  t12 -->|propagates| t15
  t14 -->|propagates| t15
  t17 -->|propagates| t18
  t16 -->|propagates| t19
  t18 -->|propagates| t19
  t21 -->|propagates| t22
  t20 -->|propagates| t23
  t22 -->|propagates| t23
  t25 -->|propagates| t26
  t24 -->|propagates| t27
  t26 -->|propagates| t27
  t29 -->|propagates| t30
  t28 -->|propagates| t31
  t30 -->|propagates| t31
  t33 -->|propagates| t34
  t32 -->|propagates| t35
  t34 -->|propagates| t35
  t37 -->|propagates| t38
  t36 -->|propagates| t39
  t38 -->|propagates| t39
```

### 5.1 Taint sinks

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| TAINT-INDEX | warning | unknown | update | studio/frontend/main/main.mbt:331 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | parse_flags | cli.mbt:50 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | hex_to_bytes | hex.mbt:88 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | warning | unknown | zero_bytes | hex.mbt:125 | project | tainted value controls an allocation size; no allocation was witnessed (the analyser's own size is negative) | dynamic+symbolic | 0.6 |
| TAINT-ALLOC | warning | unknown | lz4_compress_block | lz4.mbt:227 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | le_u16 | runtime/mem.mbt:160 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | le_u32 | runtime/mem.mbt:165 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | le_u32 | runtime/mem.mbt:166 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | le_u32 | runtime/mem.mbt:167 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | le_u32 | runtime/mem.mbt:168 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | le_u64 | runtime/mem.mbt:176 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-ALLOC | warning | unknown | cstring | runtime/mem.mbt:227 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | warning | unknown | bytes_slice | runtime/vfs.mbt:159 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | bytes_slice | runtime/vfs.mbt:161 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-ALLOC | warning | unknown | utf16le_no_nul | runtime/mem.mbt:299 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | warning | unknown | ascii_bytes | runtime/mem.mbt:318 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | warning | unknown | utf16le | runtime/mem.mbt:328 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | str_slice | runtime/vfs.mbt:134 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | char_str | runtime/vfs.mbt:150 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | warning | unknown | bytes_write | runtime/vfs.mbt:175 | project | tainted value controls an allocation size; no allocation was witnessed (the size is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-ALLOC | warning | unknown | utf16z | runtime/bundle.mbt:61 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | u64_at | runtime/bundle.mbt:101 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-ALLOC | warning | unknown | hex_bytes | runtime/bundle.mbt:145 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | is_magic | runtime/bundle.mbt:305 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-ALLOC | warning | unknown | img_slice | runtime/mapper.mbt:163 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | img_slice | runtime/mapper.mbt:165 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | img_cstr | runtime/mapper.mbt:180 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | tl_get_type_info_type | runtime/oleaut.mbt:269 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-ALLOC | warning | unknown | blob_str | runtime/vfs_io.mbt:27 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | tl_u16 | runtime/typelib.mbt:77 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | tl_guid | runtime/typelib.mbt:117 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | tl_hex | runtime/typelib.mbt:101 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | VirtualRegistry::enum_key | runtime/registry.mbt:492 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | VirtualRegistry::enum_value_at | runtime/registry.mbt:510 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | VirtualRegistry::enum_value_at | runtime/registry.mbt:514 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-ALLOC | warning | unknown | hkdf_expand_sha512 | hkdf.mbt:27 | project | tainted value controls an allocation size; no allocation was witnessed (the analyser's own size is negative) | dynamic+symbolic | 0.6 |
| TAINT-ALLOC | warning | unknown | pbkdf2_sha512 | hkdf.mbt:86 | project | tainted value controls an allocation size; no allocation was witnessed (the analyser's own size is negative) | dynamic+symbolic | 0.6 |
| TAINT-ALLOC | warning | unknown | block_part | unpack.mbt:57 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | warning | unknown | big_to_le | x25519.mbt:46 | project | tainted value controls an allocation size; no allocation was witnessed (the analyser's own size is negative) | dynamic+symbolic | 0.6 |
| TAINT-ALLOC | warning | unknown | ed_slice | ed25519.mbt:70 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | warning | unknown | ed_big_to_le | ed25519.mbt:95 | project | tainted value controls an allocation size; no allocation was witnessed (the analyser's own size is negative) | dynamic+symbolic | 0.6 |
| TAINT-ALLOC | warning | unknown | random_bytes | encrypt.mbt:114 | project | tainted value controls an allocation size; no allocation was witnessed (the analyser's own size is negative) | dynamic+symbolic | 0.6 |
| TAINT-ALLOC | warning | unknown | truncate_bytes | encrypt.mbt:262 | project | tainted value controls an allocation size; no allocation was witnessed (the analyser's own size is negative) | dynamic+symbolic | 0.6 |
| TAINT-ALLOC | warning | unknown | gzip_inflate | compress.mbt:169 | project | tainted value controls an allocation size; no allocation was witnessed (the analyser's own size is negative) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | quarter_round | chacha20poly1305.mbt:48 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | quarter_round | chacha20poly1305.mbt:49 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | quarter_round | chacha20poly1305.mbt:50 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | quarter_round | chacha20poly1305.mbt:51 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | quarter_round | chacha20poly1305.mbt:52 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | quarter_round | chacha20poly1305.mbt:53 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | quarter_round | chacha20poly1305.mbt:54 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | quarter_round | chacha20poly1305.mbt:55 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |

### 5.2 L2 abstract findings (may-analysis)

Abstract interpretation joins all paths and widens loops, so these alarms are *may* properties: a hit means the abstract state cannot exclude the defect, not that a concrete input was observed. Three rules keep the may-analysis from crying wolf. A branch that is unreachable in ONE iteration of a loop is not reported, because the loop's state changes between the iterations. A tainted index is only claimed when the container is known to be an array: the analyzer cannot see the type of a struct's field, and a Map's key is not an offset that untrusted input chose. And an allocation size that is PROVABLY CONSTANT is not claimed as one that untrusted input chose: no tainted value controls a size that is the same on every input.

**Scope.** The abstract layer analysed 964 of 964 — every function the abstract layer can analyse, in 102934 steps.

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| TAINT-ABORT | error | unknown | check_flags | cli.mbt:206 | project | tainted value from parameter `flags` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | require_output | cli.mbt:218 | project | tainted value from parameter `flag_name` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | decimal_flag | cli.mbt:1327 | project | tainted value from parameter `key` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ALLOC | error | unknown | hex_to_bytes | hex.mbt:88 | project | tainted value from parameter `text` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | unknown | bytes_concat | hex.mbt:108 | project | tainted value from parameters `a` and `b` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | unknown | zero_bytes | hex.mbt:125 | project | tainted value from parameter `count` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | unknown | zero_bytes | hex.mbt:125 | project | allocation size may be negative | L2-abstract | 0.9 |
| TAINT-ALLOC | error | unknown | lz4_compress_block | lz4.mbt:227 | project | tainted value from parameters `end` and `start` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | unknown | lz4_compress_block | lz4.mbt:227 | project | allocation size may be negative | L2-abstract | 0.9 |
| TAINT-INDEX | error | unknown | lz4_compress_block | lz4.mbt:244 | project | tainted value from parameters `src` and `start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ALLOC | error | unknown | lz4_decompress_frame | lz4.mbt:494 | project | tainted value from parameter `size` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | unknown | cstring | runtime/mem.mbt:227 | project | tainted value from parameter `s` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | unknown | utf16le_no_nul | runtime/mem.mbt:299 | project | tainted value from parameter `s` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | unknown | ascii_bytes | runtime/mem.mbt:318 | project | tainted value from parameter `s` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | unknown | utf16le | runtime/mem.mbt:328 | project | tainted value from parameter `s` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | unknown | bytes_slice | runtime/vfs.mbt:159 | project | tainted value from parameters `end` and `start` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | unknown | bytes_slice | runtime/vfs.mbt:159 | project | allocation size may be negative | L2-abstract | 0.9 |
| TAINT-ALLOC | error | unknown | bytes_write | runtime/vfs.mbt:175 | project | tainted value from parameters `off`, `data` and `chunk` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | unknown | utf16z | runtime/bundle.mbt:61 | project | tainted value from parameter `s` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | unknown | hex_bytes | runtime/bundle.mbt:145 | project | tainted value from parameter `text` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | entry_bytes | runtime/bundle.mbt:562 | project | tainted value from parameter `e` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | entry_bytes | runtime/bundle.mbt:570 | project | tainted value from parameter `e` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | entry_bytes | runtime/bundle.mbt:573 | project | tainted value from parameter `e` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | entry_bytes | runtime/bundle.mbt:582 | project | tainted value from parameters `b` and `e` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | entry_bytes | runtime/bundle.mbt:593 | project | tainted value from parameter `e` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | entry_bytes | runtime/bundle.mbt:596 | project | tainted value from parameter `e` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ALLOC | error | unknown | img_slice | runtime/mapper.mbt:163 | project | tainted value from parameter `len` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | unknown | blob_str | runtime/vfs_io.mbt:27 | project | tainted value from parameter `s` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | unknown | blob_to_bytes | runtime/vfs_io.mbt:54 | project | tainted value from parameter `a` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | unknown | hkdf_expand_sha512 | hkdf.mbt:27 | project | tainted value from parameter `length` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | unknown | hkdf_expand_sha512 | hkdf.mbt:27 | project | allocation size may be negative | L2-abstract | 0.9 |
| TAINT-ALLOC | error | unknown | pbkdf2_sha512 | hkdf.mbt:86 | project | tainted value from parameter `length` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | unknown | pbkdf2_sha512 | hkdf.mbt:86 | project | allocation size may be negative | L2-abstract | 0.9 |
| TAINT-ABORT | error | unknown | bundle_with_files | pack.mbt:527 | project | tainted value from parameter `launcher` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | run_interpreter | script.mbt:94 | project | tainted value from parameter `interp` may reach abort/panic | L2-abstract | 0.5 |
| INFINITE-LOOP | warning | certain | sha256_hex | sha256.mbt:94 | project | loop condition is true for the whole abstract input set and has no break | L2-abstract | 0.7 |
| TAINT-ABORT | error | unknown | open_download | studio.mbt:374 | project | tainted value from parameter `url` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | check_entry_paths | unpack.mbt:298 | project | tainted value from parameter `manifest` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | check_entry_paths | unpack.mbt:306 | project | tainted value from parameter `manifest` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | verify_written_file | unpack.mbt:536 | project | tainted value from parameter `path` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | verify_written_file | unpack.mbt:539 | project | tainted value from parameters `path` and `expected_md5` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | write_entries | unpack.mbt:590 | project | tainted value from parameter `archive` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | write_entries | unpack.mbt:593 | project | tainted value from parameter `archive` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | unpack_reporting | unpack.mbt:768 | project | tainted value from parameter `dest` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | unpack_reporting | unpack.mbt:785 | project | tainted value from parameter `dest` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | unpack_reporting | unpack.mbt:801 | project | tainted value from parameters `pkg` and `dest` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ALLOC | error | unknown | big_from_le | x25519.mbt:33 | project | tainted value from parameter `data` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | unknown | ed_big_from_le | ed25519.mbt:82 | project | tainted value from parameter `data` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | unknown | random_bytes | encrypt.mbt:114 | project | tainted value from parameter `count` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | unknown | random_bytes | encrypt.mbt:114 | project | allocation size may be negative | L2-abstract | 0.9 |
| TAINT-ALLOC | error | unknown | record_salt | encrypt.mbt:131 | project | tainted value from parameter `salt` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | unknown | truncate_bytes | encrypt.mbt:262 | project | tainted value from parameter `count` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | unknown | truncate_bytes | encrypt.mbt:262 | project | allocation size may be negative | L2-abstract | 0.9 |
| TAINT-ABORT | error | unknown | load_secret_key | keystore.mbt:297 | project | tainted value from parameter `path` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ALLOC | error | unknown | load_secret_key | keystore.mbt:341 | project | tainted value from parameter `path` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | extract_zip | studio_zip.mbt:119 | project | tainted value from parameter `data` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | extract_zip | studio_zip.mbt:150 | project | tainted value from parameter `data` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | extract_zip | studio_zip.mbt:154 | project | tainted value from parameter `data` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ALLOC | error | unknown | chacha20_xor | chacha20poly1305.mbt:120 | project | tainted value from parameter `data` may control an allocation size | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | parse_flags | cli.mbt:64 | project | tainted value from parameter `start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | parse_flags | cli.mbt:65 | project | tainted value from parameter `start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | lz4_decompress_block | lz4.mbt:380 | project | tainted value from parameters `src`, `start` and `out_len` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | md5_compress | md5.mbt:100 | project | tainted value from parameter `off` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | md5_compress | md5.mbt:101 | project | tainted value from parameter `off` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | md5_compress | md5.mbt:102 | project | tainted value from parameter `off` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | md5_compress | md5.mbt:103 | project | tainted value from parameter `off` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | sha512_compress | sha512.mbt:98 | project | tainted value from parameter `off` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ALLOC | error | unknown | block_part | unpack.mbt:57 | project | tainted value from parameters `end` and `start` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | entry_payload | unpack.mbt:494 | project | tainted value from parameter `e` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ALLOC | error | unknown | ed_slice | ed25519.mbt:70 | project | tainted value from parameters `end` and `start` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | unknown | gzip_inflate | compress.mbt:169 | project | tainted value from parameter `size` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | unknown | gzip_inflate | compress.mbt:169 | project | allocation size may be negative | L2-abstract | 0.9 |
| UNREACHABLE | info | certain | gzip_inflate | compress.mbt:202 | project | else-branch is unreachable for the abstract input set | L2-abstract | 0.8 |
| UNREACHABLE | info | certain | fit_line | progress.mbt:111 | project | then-branch is unreachable for the abstract input set | L2-abstract | 0.8 |
| TAINT-INDEX | error | unknown | quarter_round | chacha20poly1305.mbt:48 | project | tainted value from parameter `a` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | quarter_round | chacha20poly1305.mbt:48 | project | tainted value from parameter `b` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | quarter_round | chacha20poly1305.mbt:49 | project | tainted value from parameter `d` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | quarter_round | chacha20poly1305.mbt:49 | project | tainted value from parameter `a` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | quarter_round | chacha20poly1305.mbt:50 | project | tainted value from parameter `c` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | quarter_round | chacha20poly1305.mbt:50 | project | tainted value from parameter `d` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | quarter_round | chacha20poly1305.mbt:51 | project | tainted value from parameter `b` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | quarter_round | chacha20poly1305.mbt:51 | project | tainted value from parameter `c` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | quarter_round | chacha20poly1305.mbt:52 | project | tainted value from parameter `a` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | quarter_round | chacha20poly1305.mbt:52 | project | tainted value from parameter `b` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | quarter_round | chacha20poly1305.mbt:53 | project | tainted value from parameter `d` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | quarter_round | chacha20poly1305.mbt:53 | project | tainted value from parameter `a` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | quarter_round | chacha20poly1305.mbt:54 | project | tainted value from parameter `c` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | quarter_round | chacha20poly1305.mbt:54 | project | tainted value from parameter `d` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | quarter_round | chacha20poly1305.mbt:55 | project | tainted value from parameter `b` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | quarter_round | chacha20poly1305.mbt:55 | project | tainted value from parameter `c` may reach an array index / buffer offset | L2-abstract | 0.6 |

### 5.3 EVA findings (evolved value analysis)

The evolved value analysis rides on the same fixpoint and asks the second question about a value: not *what is its range* but *what happens when it is used*. These are the memory-safety and undefined-behaviour classes, mapped onto what MoonBit actually does — MoonBit's integer arithmetic WRAPS instead of trapping, so an overflow here is a silent wrong value and not a crash.

The index class is proved by the interval the abstract domain already computes — the array's length and the index's range are both known, so the comparison covers the whole input abstraction — and it is filed here because an index is a value USED to address storage.

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| INTEGER-OVERFLOW | error | unknown | xxhash32 | lz4.mbt:71 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | xxhash32 | lz4.mbt:76 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | xxhash32 | lz4.mbt:78 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | xxhash32 | lz4.mbt:80 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | xxhash32 | lz4.mbt:82 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | xxhash32 | lz4.mbt:84 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | xxhash32 | lz4.mbt:90 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | xxhash32 | lz4.mbt:91 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | xxhash32 | lz4.mbt:94 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | read_le32 | lz4.mbt:112 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | read_le32 | lz4.mbt:113 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | read_le32 | lz4.mbt:114 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_compress_block | lz4.mbt:225 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_compress_block | lz4.mbt:226 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_compress_block | lz4.mbt:237 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_compress_block | lz4.mbt:239 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_compress_block | lz4.mbt:257 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_compress_block | lz4.mbt:259 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_compress_block | lz4.mbt:260 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_compress_block | lz4.mbt:272 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_compress_block | lz4.mbt:285 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_decompress_frame | lz4.mbt:524 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_decompress_frame | lz4.mbt:529 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_decompress_frame | lz4.mbt:535 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_decompress_frame | lz4.mbt:503 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_decompress_frame | lz4.mbt:519 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | md5_rotl32 | md5.mbt:55 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | le_u16 | runtime/mem.mbt:160 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | le_u32 | runtime/mem.mbt:166 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | le_u32 | runtime/mem.mbt:167 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | le_u32 | runtime/mem.mbt:168 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | le_u64 | runtime/mem.mbt:176 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | wide_from_bytes | runtime/mem.mbt:288 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | wide_from_bytes | runtime/mem.mbt:291 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | bytes_slice | runtime/vfs.mbt:158 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | u64_at | runtime/bundle.mbt:101 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | nibble_char | runtime/bundle.mbt:109 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | is_magic | runtime/bundle.mbt:300 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | is_magic | runtime/bundle.mbt:305 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | write_module_path | runtime/thunks.mbt:1252 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_u16 | runtime/typelib.mbt:74 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_u16 | runtime/typelib.mbt:77 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_u32 | runtime/typelib.mbt:82 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_guid | runtime/typelib.mbt:112 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_guid | runtime/typelib.mbt:117 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_guid | runtime/typelib.mbt:122 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_guid | runtime/typelib.mbt:124 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_name_at | runtime/typelib.mbt:142 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_name_at | runtime/typelib.mbt:143 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_name_at | runtime/typelib.mbt:147 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_name_at | runtime/typelib.mbt:152 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_string_at | runtime/typelib.mbt:245 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_string_at | runtime/typelib.mbt:246 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_string_at | runtime/typelib.mbt:250 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_string_at | runtime/typelib.mbt:255 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_res_first | runtime/typelib.mbt:376 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_res_first | runtime/typelib.mbt:377 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_res_first | runtime/typelib.mbt:380 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_res_first | runtime/typelib.mbt:384 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | hkdf_expand_sha512 | hkdf.mbt:37 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | hkdf_expand_sha512 | hkdf.mbt:38 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | hkdf_expand_sha512 | hkdf.mbt:47 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | pbkdf2_sha512 | hkdf.mbt:108 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | pbkdf2_sha512 | hkdf.mbt:120 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | pbkdf2_sha512 | hkdf.mbt:113 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | pbkdf2_sha512 | hkdf.mbt:114 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | pbkdf2_sha512 | hkdf.mbt:123 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | sha256_hex | sha256.mbt:109 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha256_hex | sha256.mbt:110 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha256_hex | sha256.mbt:111 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha256_hex | sha256.mbt:108 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha256_hex | sha256.mbt:117 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha256_hex | sha256.mbt:118 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha256_hex | sha256.mbt:119 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha256_hex | sha256.mbt:120 | project | abstract interval proves the index is out of bounds | L2-EVA | 0.95 |
| INDEX-OOB | error | unknown | sha256_hex | sha256.mbt:121 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha256_hex | sha256.mbt:121 | project | abstract interval proves the index is out of bounds | L2-EVA | 0.95 |
| INDEX-OOB | error | unknown | sha256_hex | sha256.mbt:136 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | has_marker_at | unpack.mbt:69 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | has_marker_at | unpack.mbt:74 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | le8_to_i64 | LunaPack.mbt:824 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | le32_at | compress.mbt:212 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | le32_at | compress.mbt:213 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | le32_at | compress.mbt:214 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | zip_u16 | studio_zip.mbt:24 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | zip_u32 | studio_zip.mbt:29 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_write_sequence | lz4.mbt:178 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_write_sequence | lz4.mbt:183 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_write_sequence | lz4.mbt:187 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_write_sequence | lz4.mbt:192 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_write_sequence | lz4.mbt:191 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_write_sequence | lz4.mbt:199 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_write_sequence | lz4.mbt:204 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_write_sequence | lz4.mbt:208 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_decompress_block | lz4.mbt:340 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_decompress_block | lz4.mbt:347 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_decompress_block | lz4.mbt:350 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | lz4_decompress_block | lz4.mbt:351 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | md5_compress | md5.mbt:100 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | md5_compress | md5.mbt:101 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | md5_compress | md5.mbt:102 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | md5_compress | md5.mbt:103 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | md5_compress | md5.mbt:108 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | md5_compress | md5.mbt:109 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | md5_compress | md5.mbt:110 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | md5_compress | md5.mbt:111 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | md5_compress | md5.mbt:130 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | md5_compress | md5.mbt:131 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | md5_compress | md5.mbt:135 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | md5_compress | md5.mbt:136 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | md5_compress | md5.mbt:137 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | md5_compress | md5.mbt:138 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | tl_res_child | runtime/typelib.mbt:355 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_res_child | runtime/typelib.mbt:358 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_res_child | runtime/typelib.mbt:361 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | tl_res_child | runtime/typelib.mbt:364 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | sha512_compress | sha512.mbt:98 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha512_compress | sha512.mbt:115 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha512_compress | sha512.mbt:116 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha512_compress | sha512.mbt:117 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha512_compress | sha512.mbt:118 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha512_compress | sha512.mbt:119 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha512_compress | sha512.mbt:120 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha512_compress | sha512.mbt:121 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha512_compress | sha512.mbt:122 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha512_compress | sha512.mbt:143 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha512_compress | sha512.mbt:144 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha512_compress | sha512.mbt:145 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha512_compress | sha512.mbt:146 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha512_compress | sha512.mbt:147 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha512_compress | sha512.mbt:148 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha512_compress | sha512.mbt:149 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sha512_compress | sha512.mbt:150 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | quarter_round | chacha20poly1305.mbt:48 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | quarter_round | chacha20poly1305.mbt:49 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | quarter_round | chacha20poly1305.mbt:50 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | quarter_round | chacha20poly1305.mbt:51 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | quarter_round | chacha20poly1305.mbt:52 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | quarter_round | chacha20poly1305.mbt:53 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | quarter_round | chacha20poly1305.mbt:54 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | quarter_round | chacha20poly1305.mbt:55 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |

### 5.4 The global region

MoonBit resolves top-level bindings by DEPENDENCY, not by file order: a global may read a global declared later in the file. The analyzer evaluates the global region once, in dependency order, outside the trials -- so a global's value does not depend on the input the analyzer happened to sample.

A top-level binding is IMMUTABLE in MoonBit: `let mut` at the top level is a parse error, so a global is a constant of the module. The analyzer still leaves a global unknown when the module assigns to it, because the analyzer does not compile the target and cannot know that the assignment is an error.

| Global | Type | Value | Location | State |
| --- | --- | --- | --- | --- |
| `M32` | UInt64 | ? | sha256.mbt:9 | resolved in dependency order |
| `S_OK` | Int32 | 0 | runtime/oleaut.mbt:28 | resolved in dependency order |
| `MAGIC` | String | "APPKGD02" | LunaPack.mbt:30 | resolved in dependency order |
| `XH_P1` | UInt32 | ? | lz4.mbt:32 | resolved in dependency order |
| `XH_P2` | UInt32 | ? | lz4.mbt:35 | resolved in dependency order |
| `XH_P3` | UInt32 | ? | lz4.mbt:38 | resolved in dependency order |
| `XH_P4` | UInt32 | 668265263 | lz4.mbt:41 | resolved in dependency order |
| `XH_P5` | UInt32 | 374761393 | lz4.mbt:44 | resolved in dependency order |
| `E_FAIL` | Int32 | -2147467259 | runtime/oleaut.mbt:40 | resolved in dependency order |
| `LZ4_BD` | UInt32 | 112 | lz4.mbt:397 | resolved in dependency order |
| `MAP_OK` | Int32 | 0 | runtime/mapper.mbt:74 | resolved in dependency order |
| `REG_SZ` | Int32 | 1 | runtime/registry.mbt:21 | resolved in dependency order |
| `LZ4_FLG` | UInt32 | 96 | lz4.mbt:393 | resolved in dependency order |
| `MD5_M32` | UInt64 | ? | md5.mbt:15 | resolved in dependency order |
| `RT_ICON` | Int64 | 3 | pe.mbt:227 | resolved in dependency order |
| `FILE_END` | Int32 | 2 | runtime/vfs.mbt:75 | resolved in dependency order |
| `INFINITE` | Int32 | -1 | launcher.mbt:187 | resolved in dependency order |
| `run_pack` | @proton_contract.Command[ProcessRequest, ProcessReply] | ? | studio/shared/contract.mbt:229 | resolved in dependency order |
| `scan_dir` | @proton_contract.Command[ScanRequest, ScanReply] | ? | studio/shared/contract.mbt:219 | resolved in dependency order |
| `CHACHA_C0` | UInt32 | 1634760805 | chacha20poly1305.mbt:10 | resolved in dependency order |
| `CHACHA_C1` | UInt32 | 857760878 | chacha20poly1305.mbt:13 | resolved in dependency order |
| `CHACHA_C2` | UInt32 | 2036477234 | chacha20poly1305.mbt:16 | resolved in dependency order |
| `CHACHA_C3` | UInt32 | 1797285236 | chacha20poly1305.mbt:19 | resolved in dependency order |
| `E_NOTIMPL` | Int32 | -2147467263 | runtime/oleaut.mbt:31 | resolved in dependency order |
| `E_POINTER` | Int32 | -2147467261 | runtime/oleaut.mbt:37 | resolved in dependency order |
| `FILE_OPEN` | Int32 | 1 | runtime/ntdll.mbt:44 | resolved in dependency order |
| `KEY_BYTES` | Int32 | 32 | encrypt.mbt:24 | resolved in dependency order |
| `KEY_MAGIC` | String | "LUNAPK01" | keystore.mbt:42 | resolved in dependency order |
| `LZ4_MAGIC` | UInt32 | 407708164 | lz4.mbt:121 | resolved in dependency order |
| `MAP_EMPTY` | Int32 | 10 | runtime/mapper.mbt:104 | resolved in dependency order |
| `REG_DWORD` | Int32 | 4 | runtime/registry.mbt:27 | resolved in dependency order |
| `TAG_BYTES` | Int32 | 16 | chacha20poly1305.mbt:461 | resolved in dependency order |
| `g_runtime` | RuntimeState | ? | runtime/state.mbt:92 | resolved in dependency order |
| `pick_path` | @proton_contract.Command[PickRequest, PickReply] | ? | studio/shared/contract.mbt:214 | resolved in dependency order |
| `probe_cli` | @proton_contract.Command[ProbeRequest, ProbeReply] | ? | studio/shared/contract.mbt:224 | resolved in dependency order |
| `BLOB_MAGIC` | Int32 | 1398165580 | runtime/vfs_io.mbt:11 | resolved in dependency order |
| `CREATE_NEW` | Int32 | 1 | runtime/vfs.mbt:52 | resolved in dependency order |
| `DLATTR_RVA` | Int64 | 1 | runtime/pe_features.mbt:18 | resolved in dependency order |
| `FILE_BEGIN` | Int32 | 0 | runtime/vfs.mbt:69 | resolved in dependency order |
| `GZIP_LEVEL` | Int32 | 1 | compress.mbt:15 | resolved in dependency order |
| `HKEY_USERS` | Int64 | ? | runtime/registry.mbt:18 | resolved in dependency order |
| `MAP_BAD_MZ` | Int32 | 1 | runtime/mapper.mbt:77 | resolved in dependency order |
| `MAP_BAD_PE` | Int32 | 2 | runtime/mapper.mbt:80 | resolved in dependency order |
| `MEM_COMMIT` | Int32 | 4096 | runtime/mapper.mbt:21 | resolved in dependency order |
| `REG_BINARY` | Int32 | 3 | runtime/registry.mbt:24 | resolved in dependency order |
| `SALT_BYTES` | Int32 | 16 | encrypt.mbt:20 | resolved in dependency order |
| `CLI_VERSION` | String | "0.1.31" | studio.mbt:16 | resolved in dependency order |
| `FILE_CREATE` | Int32 | 2 | runtime/ntdll.mbt:47 | resolved in dependency order |
| `KEY_VERSION` | Int32 | 1 | keystore.mbt:46 | resolved in dependency order |
| `LABEL_ENTRY` | String | "lunapack-v1|entry" | encrypt.mbt:52 | resolved in dependency order |
| `MAP_NOT_X64` | Int32 | 3 | runtime/mapper.mbt:83 | resolved in dependency order |
| `MEM_RELEASE` | Int32 | 32768 | runtime/mapper.mbt:27 | resolved in dependency order |
| `MEM_RESERVE` | Int32 | 8192 | runtime/mapper.mbt:24 | resolved in dependency order |
| `NONCE_BYTES` | Int32 | 12 | encrypt.mbt:28 | resolved in dependency order |
| `OPEN_ALWAYS` | Int32 | 4 | runtime/vfs.mbt:61 | resolved in dependency order |
| `BLOB_VERSION` | Int32 | 1 | runtime/vfs_io.mbt:14 | resolved in dependency order |
| `FILE_CURRENT` | Int32 | 1 | runtime/vfs.mbt:72 | resolved in dependency order |
| `FILE_OPEN_IF` | Int32 | 3 | runtime/ntdll.mbt:50 | resolved in dependency order |
| `FOOTER_BYTES` | Int64 | 24 | unpack.mbt:24 | resolved in dependency order |
| `GENERIC_READ` | Int32 | -2147483648 | runtime/bundle.mbt:39 | resolved in dependency order |
| `LABEL_MASTER` | String | "lunapack-v1|master" | encrypt.mbt:36 | resolved in dependency order |
| `LZ4_MF_LIMIT` | Int32 | 12 | lz4.mbt:137 | resolved in dependency order |
| `SHA512_BYTES` | Int32 | 64 | hkdf.mbt:13 | resolved in dependency order |
| `startup_args` | @proton_contract.Command[StartupRequest, StartupReply] | ? | studio/shared/contract.mbt:234 | resolved in dependency order |
| `CHECKSUM_ALGO` | String | "sha256" | LunaPack.mbt:48 | resolved in dependency order |
| `CREATE_ALWAYS` | Int32 | 2 | runtime/vfs.mbt:55 | resolved in dependency order |
| `ERROR_SUCCESS` | Int32 | 0 | runtime/vfs.mbt:29 | resolved in dependency order |
| `E_NOINTERFACE` | Int32 | -2147467262 | runtime/oleaut.mbt:34 | resolved in dependency order |
| `E_OUTOFMEMORY` | Int32 | -2147024882 | runtime/oleaut.mbt:43 | resolved in dependency order |
| `FILE_MAP_READ` | Int32 | 4 | runtime/proc.mbt:24 | resolved in dependency order |
| `KEY_ALGORITHM` | Int32 | 1 | keystore.mbt:50 | resolved in dependency order |
| `LZ4_HASH_SIZE` | Int32 | 65536 | lz4.mbt:141 | resolved in dependency order |
| `LZ4_MIN_MATCH` | Int32 | 4 | lz4.mbt:129 | resolved in dependency order |
| `MACHINE_AMD64` | Int64 | 34404 | runtime/mapper.mbt:66 | resolved in dependency order |
| `MAP_TRUNCATED` | Int32 | 4 | runtime/mapper.mbt:86 | resolved in dependency order |
| `METHOD_X25519` | String | "x25519" | encrypt.mbt:56 | resolved in dependency order |
| `OPEN_EXISTING` | Int32 | 3 | runtime/vfs.mbt:58 | resolved in dependency order |
| `PAGE_READONLY` | Int32 | 2 | runtime/mapper.mbt:30 | resolved in dependency order |
| `REG_EXPAND_SZ` | Int32 | 2 | runtime/host_api.mbt:13 | resolved in dependency order |
| `RT_GROUP_ICON` | Int64 | 14 | pe.mbt:230 | resolved in dependency order |
| `RUNTIME_ENTRY` | String | "@runtime/lpvirt.dll" | runtime/bundle.mbt:371 | resolved in dependency order |
| `TKIND_COCLASS` | Int32 | 5 | runtime/typelib.mbt:33 | resolved in dependency order |
| `WAIT_INFINITE` | Int32 | -1 | runtime/host_api.mbt:17 | resolved in dependency order |
| `CHOICE_SECONDS` | Int32 | 15 | launcher.mbt:349 | resolved in dependency order |
| `FILE_MAP_WRITE` | Int32 | 2 | runtime/proc.mbt:21 | resolved in dependency order |
| `FILE_OVERWRITE` | Int32 | 4 | runtime/ntdll.mbt:53 | resolved in dependency order |
| `FILE_SUPERSEDE` | Int32 | 0 | runtime/ntdll.mbt:41 | resolved in dependency order |
| `FORMAT_VERSION` | Int32 | 7 | LunaPack.mbt:44 | resolved in dependency order |
| `INVALID_HANDLE` | Int64 | -1 | runtime/bundle.mbt:46 | resolved in dependency order |
| `KEY_EVENT_TYPE` | Int32 | 1 | launcher.mbt:275 | resolved in dependency order |
| `KEY_SALT_BYTES` | Int32 | 16 | keystore.mbt:54 | resolved in dependency order |
| `LICENSE_HEADER` | String | "lunapack-license v1" | license.mbt:32 | resolved in dependency order |
| `LZ4_BLOCK_SIZE` | Int32 | 4194304 | lz4.mbt:125 | resolved in dependency order |
| `MAP_IMPORT_API` | Int32 | 8 | runtime/mapper.mbt:98 | resolved in dependency order |
| `MAP_IMPORT_DLL` | Int32 | 7 | runtime/mapper.mbt:95 | resolved in dependency order |
| `PAGE_READWRITE` | Int32 | 4 | runtime/iat.mbt:11 | resolved in dependency order |
| `PE32PLUS_MAGIC` | Int64 | 523 | runtime/mapper.mbt:69 | resolved in dependency order |
| `PROGRESS_WIDTH` | Int32 | 78 | launcher.mbt:341 | resolved in dependency order |
| `PSOA_INTERFACE` | String | "{00020420-0000-0000-C000-000000000046}" | runtime/oleaut.mbt:59 | resolved in dependency order |
| `STATUS_SUCCESS` | Int32 | 0 | runtime/ntdll.mbt:16 | resolved in dependency order |
| `TKIND_DISPATCH` | Int32 | 4 | runtime/typelib.mbt:30 | resolved in dependency order |
| `DISP_E_BADINDEX` | Int32 | -2147352565 | runtime/oleaut.mbt:47 | resolved in dependency order |
| `ENTRY_STUB_SIZE` | Int64 | 4096 | runtime/entry.mbt:34 | resolved in dependency order |
| `ERROR_MORE_DATA` | Int32 | 234 | runtime/registry.mbt:30 | resolved in dependency order |
| `FILE_SHARE_BOTH` | Int32 | 3 | runtime/bundle.mbt:43 | resolved in dependency order |
| `LABEL_ENTRY_KEY` | String | "lunapack-v1|entry-key" | encrypt.mbt:40 | resolved in dependency order |
| `LABEL_KEY_CHECK` | String | "lunapack-v1|key-check" | encrypt.mbt:48 | resolved in dependency order |
| `MAP_NEEDS_RELOC` | Int32 | 6 | runtime/mapper.mbt:92 | resolved in dependency order |
| `MAX_IMPORT_NAME` | Int64 | 256 | pe.mbt:392 | resolved in dependency order |
| `NT_SCRATCH_SIZE` | Int32 | 4096 | runtime/registry.mbt:138 | resolved in dependency order |
| `TKIND_INTERFACE` | Int32 | 3 | runtime/typelib.mbt:27 | resolved in dependency order |
| `DEFAULT_FILETIME` | Int64 | ? | runtime/vfs.mbt:84 | resolved in dependency order |
| `INTEGRITY_MARKER` | String | "LPMANIFU" | integrity.mbt:44 | resolved in dependency order |
| `KEY_HEADER_BYTES` | Int32 | 42 | keystore.mbt:58 | resolved in dependency order |
| `LZ4_MAX_DISTANCE` | Int32 | 65535 | lz4.mbt:145 | resolved in dependency order |
| `MAP_ALLOC_FAILED` | Int32 | 5 | runtime/mapper.mbt:89 | resolved in dependency order |
| `PE_SUBSYSTEM_CUI` | Int32 | 3 | pe.mbt:289 | resolved in dependency order |
| `PE_SUBSYSTEM_GUI` | Int32 | 2 | pe.mbt:285 | resolved in dependency order |
| `REGKIND_REGISTER` | Int32 | 1 | runtime/oleaut.mbt:54 | resolved in dependency order |
| `SIGNATURE_HEADER` | String | "lunapack-signature v1" | signature.mbt:30 | resolved in dependency order |
| `STARTUPINFO_SIZE` | Int32 | 104 | launcher.mbt:182 | resolved in dependency order |
| `STD_INPUT_HANDLE` | Int32 | -10 | launcher.mbt:332 | resolved in dependency order |
| `ENTRY_STUB_OFFSET` | Int64 | 32 | runtime/entry.mbt:43 | resolved in dependency order |
| `ERROR_FILE_EXISTS` | Int32 | 80 | runtime/vfs.mbt:44 | resolved in dependency order |
| `FILE_OVERWRITE_IF` | Int32 | 5 | runtime/ntdll.mbt:56 | resolved in dependency order |
| `GZIP_HEADER_BYTES` | Int32 | 10 | compress.mbt:37 | resolved in dependency order |
| `HKEY_CLASSES_ROOT` | Int64 | ? | runtime/registry.mbt:9 | resolved in dependency order |
| `HKEY_CURRENT_USER` | Int64 | ? | runtime/registry.mbt:12 | resolved in dependency order |
| `INPUT_RECORD_SIZE` | Int32 | 20 | launcher.mbt:270 | resolved in dependency order |
| `LABEL_ENTRY_NONCE` | String | "lunapack-v1|entry-nonce" | encrypt.mbt:44 | resolved in dependency order |
| `LICENSE_ALGORITHM` | String | "ed25519" | license.mbt:36 | resolved in dependency order |
| `LZ4_LAST_LITERALS` | Int32 | 5 | lz4.mbt:133 | resolved in dependency order |
| `METHOD_PASSPHRASE` | String | "passphrase" | encrypt.mbt:60 | resolved in dependency order |
| `PAGE_EXECUTE_READ` | Int32 | 32 | runtime/mapper.mbt:33 | resolved in dependency order |
| `PUBLIC_KEY_HEADER` | String | "lunapack-public-key v1" | keystore.mbt:62 | resolved in dependency order |
| `STD_OUTPUT_HANDLE` | Int32 | -11 | launcher.mbt:337 | resolved in dependency order |
| `TRUNCATE_EXISTING` | Int32 | 5 | runtime/vfs.mbt:64 | resolved in dependency order |
| `DLL_PROCESS_ATTACH` | Int64 | 1 | runtime/entry.mbt:38 | resolved in dependency order |
| `FOOTER_SCAN_WINDOW` | Int64 | 65536 | unpack.mbt:90 | resolved in dependency order |
| `GZIP_TRAILER_BYTES` | Int32 | 8 | compress.mbt:42 | resolved in dependency order |
| `HKEY_LOCAL_MACHINE` | Int64 | ? | runtime/registry.mbt:15 | resolved in dependency order |
| `LABEL_MANIFEST_MAC` | String | "lunapack-v6|manifest-mac" | integrity.mbt:80 | resolved in dependency order |
| `LABEL_SIGNING_SEED` | String | "lunapack-v6|ed25519-seed" | keystore.mbt:74 | resolved in dependency order |
| `MAP_ORDINAL_IMPORT` | Int32 | 9 | runtime/mapper.mbt:101 | resolved in dependency order |
| `PROGRESS_BAR_WIDTH` | Int32 | 24 | launcher.mbt:345 | resolved in dependency order |
| `PUBLIC_KEY_SIGNING` | String | "ed25519" | keystore.mbt:70 | resolved in dependency order |
| `ERROR_ACCESS_DENIED` | Int32 | 5 | runtime/vfs.mbt:35 | resolved in dependency order |
| `ERROR_NO_MORE_FILES` | Int32 | 18 | runtime/vfs.mbt:41 | resolved in dependency order |
| `ERROR_NO_MORE_ITEMS` | Int32 | 259 | runtime/registry_api.mbt:14 | resolved in dependency order |
| `GENERIC_READ_ACCESS` | Int32 | 2147483647 | runtime/vfs.mbt:79 | resolved in dependency order |
| `IMAGE_SCN_MEM_WRITE` | Int64 | ? | runtime/mapper.mbt:57 | resolved in dependency order |
| `INTEGRITY_MAC_BYTES` | Int32 | 32 | integrity.mbt:60 | resolved in dependency order |
| `LICENSE_ANY_MACHINE` | String | "*" | license.mbt:40 | resolved in dependency order |
| `PE_SUBSYSTEM_OFFSET` | Int64 | 68 | pe.mbt:296 | resolved in dependency order |
| `REG_CREATED_NEW_KEY` | Int32 | 1 | runtime/registry_api.mbt:23 | resolved in dependency order |
| `SIGNATURE_ALGORITHM` | String | "ed25519" | signature.mbt:34 | resolved in dependency order |
| `STATUS_UNSUCCESSFUL` | Int32 | -1073741823 | runtime/ntdll.mbt:19 | resolved in dependency order |
| `ERROR_ALREADY_EXISTS` | Int32 | 183 | runtime/vfs.mbt:47 | resolved in dependency order |
| `ERROR_FILE_NOT_FOUND` | Int32 | 2 | runtime/vfs.mbt:32 | resolved in dependency order |
| `ERROR_INVALID_HANDLE` | Int32 | 6 | runtime/vfs.mbt:38 | resolved in dependency order |
| `INVALID_HANDLE_VALUE` | Int64 | -1 | runtime/vfs.mbt:14 | resolved in dependency order |
| `REG_OPTION_OPEN_LINK` | Int32 | 8 | runtime/registry_api.mbt:20 | resolved in dependency order |
| `FILE_ATTRIBUTE_NORMAL` | Int32 | 128 | runtime/vfs.mbt:26 | resolved in dependency order |
| `IMAGE_REL_BASED_DIR64` | Int64 | 10 | runtime/mapper.mbt:63 | resolved in dependency order |
| `IMAGE_SCN_MEM_EXECUTE` | Int64 | 536870912 | runtime/mapper.mbt:54 | resolved in dependency order |
| `INTEGRITY_MARKER_BYTES` | Int32 | 8 | integrity.mbt:52 | resolved in dependency order |
| `INTEGRITY_DIGEST_BYTES` | Int32 | 32 | integrity.mbt:56 | resolved in dependency order |
| `INTEGRITY_BLOCK_BYTES` | Int32 | 40 | integrity.mbt:65 | resolved in dependency order |
| `MAX_DEFLATE_EXPANSION` | Int64 | 1032 | compress.mbt:28 | resolved in dependency order |
| `PASSPHRASE_ITERATIONS` | Int32 | 210000 | encrypt.mbt:32 | resolved in dependency order |
| `PUBLIC_KEY_ENCRYPTION` | String | "x25519" | keystore.mbt:66 | resolved in dependency order |
| `RUNTIME_FUNCTION_SIZE` | Int64 | 12 | runtime/pe_features.mbt:21 | resolved in dependency order |
| `STATUS_INVALID_HANDLE` | Int32 | -1073741816 | runtime/ntdll.mbt:22 | resolved in dependency order |
| `FILE_ATTRIBUTE_ARCHIVE` | Int32 | 32 | runtime/vfs.mbt:23 | resolved in dependency order |
| `PAGE_EXECUTE_READWRITE` | Int32 | 64 | runtime/mapper.mbt:36 | resolved in dependency order |
| `ERROR_FILE_EXISTS_WIN32` | Int32 | 80 | runtime/ntdll.mbt:37 | resolved in dependency order |
| `ERROR_INVALID_PARAMETER` | Int32 | 87 | runtime/registry_api.mbt:17 | resolved in dependency order |
| `FILE_ATTRIBUTE_READONLY` | Int32 | 1 | runtime/vfs.mbt:17 | resolved in dependency order |
| `IMAGE_REL_BASED_HIGHLOW` | Int64 | 3 | runtime/mapper.mbt:60 | resolved in dependency order |
| `LABEL_LICENSE_SIGNATURE` | String | "lunapack-v1|license-signature" | license.mbt:28 | resolved in dependency order |
| `LABEL_PACKAGE_SIGNATURE` | String | "lunapack-v6|package-signature" | signature.mbt:26 | resolved in dependency order |
| `REG_OPENED_EXISTING_KEY` | Int32 | 2 | runtime/registry_api.mbt:26 | resolved in dependency order |
| `STATUS_ACCESS_DENIED_NT` | Int32 | -1073741790 | runtime/ntdll.mbt:25 | resolved in dependency order |
| `STATUS_BUFFER_TOO_SMALL` | Int32 | -1073741789 | runtime/registry_nt.mbt:15 | resolved in dependency order |
| `FILE_ATTRIBUTE_DIRECTORY` | Int32 | 16 | runtime/vfs.mbt:20 | resolved in dependency order |
| `ERROR_ACCESS_DENIED_WIN32` | Int32 | 5 | runtime/ntdll.mbt:34 | resolved in dependency order |
| `ERROR_INSUFFICIENT_BUFFER` | Int32 | 122 | runtime/thunks.mbt:1238 | resolved in dependency order |
| `IMAGE_DIRECTORY_ENTRY_TLS` | Int32 | 9 | runtime/mapper.mbt:48 | resolved in dependency order |
| `CREATE_UNICODE_ENVIRONMENT` | Int32 | 1024 | runtime/proc.mbt:27 | resolved in dependency order |
| `INTEGRITY_MARKER_ENCRYPTED` | String | "LPMANIFE" | integrity.mbt:48 | resolved in dependency order |
| `KEY_NAME_INFORMATION_CLASS` | Int32 | 3 | runtime/registry_nt.mbt:200 | resolved in dependency order |
| `KEY_VALUE_BASIC_INFORMATION` | Int32 | 1 | runtime/registry_nt.mbt:18 | resolved in dependency order |
| `IMAGE_DIRECTORY_ENTRY_EXPORT` | Int32 | 0 | runtime/exports.mbt:15 | resolved in dependency order |
| `IMAGE_DIRECTORY_ENTRY_IMPORT` | Int32 | 1 | runtime/mapper.mbt:39 | resolved in dependency order |
| `STATUS_OBJECT_NAME_COLLISION` | Int32 | -1073741771 | runtime/ntdll.mbt:31 | resolved in dependency order |
| `STATUS_OBJECT_NAME_NOT_FOUND` | Int32 | -1073741772 | runtime/ntdll.mbt:28 | resolved in dependency order |
| `KEY_VALUE_PARTIAL_INFORMATION` | Int32 | 2 | runtime/registry_nt.mbt:21 | resolved in dependency order |
| `IMAGE_DIRECTORY_ENTRY_BASERELOC` | Int32 | 5 | runtime/mapper.mbt:42 | resolved in dependency order |
| `IMAGE_DIRECTORY_ENTRY_EXCEPTION` | Int32 | 3 | runtime/mapper.mbt:45 | resolved in dependency order |
| `INTEGRITY_BLOCK_BYTES_ENCRYPTED` | Int32 | 72 | integrity.mbt:71 | resolved in dependency order |
| `IMAGE_DIRECTORY_ENTRY_DELAY_IMPORT` | Int32 | 13 | runtime/mapper.mbt:51 | resolved in dependency order |


### 5.5 Where the allocations live

MoonBit has no addresses: there is no pointer type, no address arithmetic and no address space, so a hardware memory model -- frames at fixed addresses, a heap, MMIO registers -- has nothing to model here. What there IS to model is placement. A **global** binding lives in the module's global region. An allocation that does not **escape** the function that made it could live in that function's frame. An allocation that **escapes** -- returned, stored into another object, handed to a call the analyzer cannot see into -- outlives the frame, so it is heap-allocated. A value from **outside** the analysed module has a region the analyzer cannot name.

The classification is STATIC: it is computed over the AST, so it does not depend on which inputs a run sampled.

Allocation sites: 178 — HEAP 155, FRAME 23.

| Allocation | Kind | Region | Location | Why |
| --- | --- | --- | --- | --- |
| parse_pe | array literal | **FRAME** — frame (does not escape) | pe.mbt:80 | bound to the local sections and never leaves the frame |
| dir_entries | array literal | **HEAP** — heap (escapes the frame) | pe.mbt:123 | returned as the last expression of the function, so it outlives the frame |
| extract_icon | array literal | **HEAP** — heap (escapes the frame) | pe.mbt:252 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| bytes_at | array literal | **HEAP** — heap (escapes the frame) | pe.mbt:420 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| pe_import_dlls | array literal | **HEAP** — heap (escapes the frame) | pe.mbt:456 | returned as the last expression of the function, so it outlives the frame |
| pe_delay_import_dlls | array literal | **HEAP** — heap (escapes the frame) | pe.mbt:487 | returned as the last expression of the function, so it outlives the frame |
| set_pe_subsystem | FixedArray.make | **HEAP** — heap (escapes the frame) | pe.mbt:531 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| flag_pairs | array literal | **HEAP** — heap (escapes the frame) | studio/backend/core/startup.mbt:36 | returned as the last expression of the function, so it outlives the frame |
| bundle_arguments_with_registry | array literal | **HEAP** — heap (escapes the frame) | studio/backend/core/arguments.mbt:41 | returned as the last expression of the function, so it outlives the frame |
| handle_scan | array literal | **FRAME** — frame (does not escape) | studio/backend/logic/backend.mbt:35 | bound to the local nodes and never leaves the frame |
| append_folder | array literal | **HEAP** — heap (escapes the frame) | studio/frontend/main/main.mbt:129 | returned as the last expression of the function, so it outlives the frame |
| remove_folder_at | array literal | **HEAP** — heap (escapes the frame) | studio/frontend/main/main.mbt:139 | returned as the last expression of the function, so it outlives the frame |
| replace_folder_at | array literal | **HEAP** — heap (escapes the frame) | studio/frontend/main/main.mbt:154 | returned as the last expression of the function, so it outlives the frame |
| tree_panel | array literal | **HEAP** — heap (escapes the frame) | studio/frontend/main/main.mbt:686 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| parse_flags | array literal | **HEAP** — heap (escapes the frame) | cli.mbt:45 | returned as the last expression of the function, so it outlives the frame |
| file_dirs_of | array literal | **HEAP** — heap (escapes the frame) | cli.mbt:126 | returned as the last expression of the function, so it outlives the frame |
| unknown_flags | array literal | **HEAP** — heap (escapes the frame) | cli.mbt:168 | returned as the last expression of the function, so it outlives the frame |
| unknown_flags_message | array literal | **FRAME** — frame (does not escape) | cli.mbt:183 | bound to the local names and never leaves the frame |
| unknown_flags_message | array literal | **FRAME** — frame (does not escape) | cli.mbt:187 | bound to the local all and never leaves the frame |
| registry_seeds_from | array literal | **HEAP** — heap (escapes the frame) | cli.mbt:592 | returned as the last expression of the function, so it outlives the frame |
| hex_to_bytes | FixedArray.make | **HEAP** — heap (escapes the frame) | hex.mbt:88 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| bytes_concat | FixedArray.make | **HEAP** — heap (escapes the frame) | hex.mbt:108 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| zero_bytes | FixedArray.make | **HEAP** — heap (escapes the frame) | hex.mbt:125 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| lz4_compress_block | FixedArray.make | **HEAP** — heap (escapes the frame) | lz4.mbt:227 | returned, so it outlives the frame |
| lz4_compress_block | FixedArray.make | **FRAME** — frame (does not escape) | lz4.mbt:233 | bound to the local table and never leaves the frame |
| lz4_compress_frame | array literal | **HEAP** — heap (escapes the frame) | lz4.mbt:403 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| lz4_decompress_frame | FixedArray.make | **HEAP** — heap (escapes the frame) | lz4.mbt:494 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| md5_compress | array literal | **FRAME** — frame (does not escape) | md5.mbt:97 | bound to the local x and never leaves the frame |
| patch_slot | Bytes.make | **HEAP** — heap (escapes the frame) | runtime/iat.mbt:15 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| patch_slot | Bytes.make | **HEAP** — heap (escapes the frame) | runtime/iat.mbt:25 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| eligible_for_patch | Bytes.make | **FRAME** — frame (does not escape) | runtime/iat.mbt:185 | bound to the local path_buf and never leaves the frame |
| peek_bytes | Bytes.make | **HEAP** — heap (escapes the frame) | runtime/mem.mbt:146 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| u32le | FixedArray.make | **HEAP** — heap (escapes the frame) | runtime/mem.mbt:199 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| u64le | FixedArray.make | **HEAP** — heap (escapes the frame) | runtime/mem.mbt:210 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| cstring | FixedArray.make | **HEAP** — heap (escapes the frame) | runtime/mem.mbt:227 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| utf16le_no_nul | FixedArray.make | **HEAP** — heap (escapes the frame) | runtime/mem.mbt:299 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| ascii_bytes | FixedArray.make | **HEAP** — heap (escapes the frame) | runtime/mem.mbt:318 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| utf16le | FixedArray.make | **HEAP** — heap (escapes the frame) | runtime/mem.mbt:328 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| str_slice | array literal | **HEAP** — heap (escapes the frame) | runtime/vfs.mbt:132 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| bytes_slice | FixedArray.make | **HEAP** — heap (escapes the frame) | runtime/vfs.mbt:159 | passed to a call the analyzer cannot see into, so it may outlive the frame |

_Showing the first 40 of 178 allocation sites._


#### 5.5.1 A collection that only grows

MoonBit's type system makes the MEMORY-LEAK class inexpressible in safe code: there is no `free`, and every allocation is the garbage collector's business. One shape survives that, and this check reports it. A **module-level** collection -- a top-level `let`, which lives for as long as the module does -- that is only ever **added** to: nothing in the module ever removes an element from it, and nothing ever replaces it with a fresh one; and that is added to inside a **loop whose trip count the analyzer cannot bound**. The loop can run any number of times, every iteration adds an element, and nothing ever takes one away, so the collection grows without bound.

What is NOT claimed: a collection filled once at start-up, or once per call -- the analyzer cannot see how often the module is called; a collection that is trimmed somewhere; and a **local** collection, which dies with the function that made it.

_No collection grows without bound._


### 5.6 Layout stability: does the conclusion depend on the run?

_The stability self-check was not run._ Pass `--stability` to re-sample the analysis and compare the findings.


### 5.7 The foreign address space

MoonBit has no pointer type, no address arithmetic and no address space: nothing in the language IS an address. The C boundary is where an address appears, and it appears on the **other** side of it. There are two spaces here, and the analysis is about the boundary between them: the **MoonBit** space (the reference-counted heap, the global region, the frame) and the **foreign** space (what the C code owns, plus the payload of an `#external` object).

Every claim below rests on a measurement against the toolchain, not on a reading of a document. `extern "C" fn name(args) -> Ret = "c_symbol"` is the only C form and the `= "c_symbol"` part is required; the wasm backend REJECTS `extern "C"` (E4156) and native REJECTS a module import, so the two forms are not interchangeable; a `String` crosses as `uint16_t *` and a `Bytes` as `uint8_t *`, so the C side receives the ADDRESS of a MoonBit heap object while the scalars cross by value; the toolchain refuses a pointer-typed parameter without an ownership annotation (E0055) and says the current default will change; and the toolchain does NOT enforce that annotation and does NOT notice two declarations claiming the same C symbol with different signatures -- those last two are this analyzer's own checks.

#### 5.7.1 The foreign declarations

| Declaration | Kind | C symbol | Parameters | Returns | Location |
| --- | --- | --- | --- | --- | --- |
| `memcpy_into` | C extern | `memcpy` | dst : Bytes (heap pointer, borrow); src : Int64 (value, default); n : Int64 (value, default) | Int64 | runtime/mem.mbt:12 |
| `memmove_out` | C extern | `memmove` | dst : Int64 (value, default); src : Bytes (heap pointer, borrow); n : Int64 (value, default) | Int64 | runtime/mem.mbt:18 |
| `get_module_handle_a` | C extern | `GetModuleHandleA` | name : Bytes (heap pointer, borrow) | Int64 | runtime/mem.mbt:22 |
| `get_module_file_name_a` | C extern | `GetModuleFileNameA` | hmod : Int64 (value, default); buf : Bytes (heap pointer, borrow); cap : Int32 (value, default) | Int32 | runtime/mem.mbt:29 |
| `real_get_proc_address` | C extern | `GetProcAddress` | hmod : Int64 (value, default); name : Bytes (heap pointer, borrow) | Int64 | runtime/mem.mbt:37 |
| `real_load_library_w` | C extern | `LoadLibraryW` | name : Int64 (value, default) | Int64 | runtime/mem.mbt:44 |
| `real_load_library_ex_a` | C extern | `LoadLibraryExA` | name : Int64 (value, default); file : Int64 (value, default); flags : Int32 (value, default) | Int64 | runtime/mem.mbt:47 |
| `real_load_library_ex_w` | C extern | `LoadLibraryExW` | name : Int64 (value, default); file : Int64 (value, default); flags : Int32 (value, default) | Int64 | runtime/mem.mbt:54 |
| `lstrlen_w` | C extern | `lstrlenW` | s : Int64 (value, default) | Int32 | runtime/mem.mbt:61 |
| `lstrlen_a` | C extern | `lstrlenA` | s : Int64 (value, default) | Int32 | runtime/mem.mbt:66 |
| `set_last_error` | C extern | `SetLastError` | code : Int32 (value, default) | Unit | runtime/mem.mbt:84 |
| `set_event` | C extern | `SetEvent` | handle : Int64 (value, default) | Int32 | runtime/mem.mbt:88 |
| `exit_thread` | C extern | `ExitThread` | code : Int32 (value, default) | Unit | runtime/mem.mbt:93 |
| `virtual_protect` | C extern | `VirtualProtect` | addr : Int64 (value, default); size : Int64 (value, default); protect : Int32 (value, default); old : Bytes (heap pointer, borrow) | Int32 | runtime/mem.mbt:137 |
| `real_create_process_w` | C extern | `CreateProcessW` | app : Int64 (value, default); cmd : Int64 (value, default); pa : Int64 (value, default); ta : Int64 (value, default); inherit_handles : Int32 (value, default); flags : Int32 (value, default); env : Int64 (value, default); dir : Int64 (value, default); si : Int64 (value, default); pi : Int64 (value, default) | Int32 | runtime/proc.mbt:30 |
| `real_create_process_a` | C extern | `CreateProcessA` | app : Int64 (value, default); cmd : Int64 (value, default); pa : Int64 (value, default); ta : Int64 (value, default); inherit_handles : Int32 (value, default); flags : Int32 (value, default); env : Int64 (value, default); dir : Int64 (value, default); si : Int64 (value, default); pi : Int64 (value, default) | Int32 | runtime/proc.mbt:44 |
| `create_file_mapping_w` | C extern | `CreateFileMappingW` | file : Int64 (value, default); attrs : Int64 (value, default); protect : Int32 (value, default); hi : Int32 (value, default); lo : Int32 (value, default); name : Int64 (value, default) | Int64 | runtime/proc.mbt:58 |
| `open_file_mapping_w` | C extern | `OpenFileMappingW` | access : Int32 (value, default); inherit_handles : Int32 (value, default); name : Int64 (value, default) | Int64 | runtime/proc.mbt:68 |
| `map_view_of_file` | C extern | `MapViewOfFile` | handle : Int64 (value, default); access : Int32 (value, default); hi : Int32 (value, default); lo : Int32 (value, default); n : Int64 (value, default) | Int64 | runtime/proc.mbt:75 |
| `unmap_view_of_file` | C extern | `UnmapViewOfFile` | addr : Int64 (value, default) | Int32 | runtime/proc.mbt:84 |
| `get_environment_variable_w` | C extern | `GetEnvironmentVariableW` | name : Int64 (value, default); buf : Int64 (value, default); cap : Int32 (value, default) | Int32 | runtime/proc.mbt:87 |
| `set_environment_variable_w` | C extern | `SetEnvironmentVariableW` | name : Int64 (value, default); value : Int64 (value, default) | Int32 | runtime/proc.mbt:94 |
| `get_environment_strings_w` | C extern | `GetEnvironmentStringsW` | none | Int64 | runtime/proc.mbt:97 |
| `free_environment_strings_w` | C extern | `FreeEnvironmentStringsW` | p : Int64 (value, default) | Int32 | runtime/proc.mbt:100 |
| `get_current_process_id` | C extern | `GetCurrentProcessId` | none | Int32 | runtime/proc.mbt:103 |
| `init_once_execute_once` | C extern | `InitOnceExecuteOnce` | init_once : Int64 (value, default); callback : Int64 (value, default); param : Int64 (value, default); context : Int64 (value, default) | Int32 | runtime/entry.mbt:26 |
| `get_last_error` | C extern | `GetLastError` | none | Int32 | runtime/ntdll.mbt:59 |
| `bundle_exit` | C extern | `ExitProcess` | code : Int32 (value, default) | Unit | runtime/bundle.mbt:29 |
| `bcrypt_open_algorithm` | C extern | `BCryptOpenAlgorithmProvider` | out : Bytes (heap pointer, borrow); alg : Bytes (heap pointer, borrow); implementation : Bytes (heap pointer, borrow); flags : Int32 (value, default) | Int32 | runtime/bundle.mbt:169 |
| `bcrypt_hash` | C extern | `BCryptHash` | alg : Int64 (value, default); secret : Int64 (value, default); secret_len : Int32 (value, default); input : Bytes (heap pointer, borrow); input_len : Int32 (value, default); output : Bytes (heap pointer, borrow); output_len : Int32 (value, default) | Int32 | runtime/bundle.mbt:178 |
| `bcrypt_close_algorithm` | C extern | `BCryptCloseAlgorithmProvider` | alg : Int64 (value, default); flags : Int32 (value, default) | Int32 | runtime/bundle.mbt:189 |
| `virtual_alloc` | C extern | `VirtualAlloc` | addr : Int64 (value, default); size : Int64 (value, default); kind : Int32 (value, default); protect : Int32 (value, default) | Int64 | runtime/mapper.mbt:109 |
| `virtual_free` | C extern | `VirtualFree` | addr : Int64 (value, default); size : Int64 (value, default); kind : Int32 (value, default) | Int32 | runtime/mapper.mbt:117 |
| `load_library_a` | C extern | `LoadLibraryA` | name : Bytes (heap pointer, borrow) | Int64 | runtime/mapper.mbt:121 |
| `flush_instruction_cache` | C extern | `FlushInstructionCache` | process : Int64 (value, default); base : Int64 (value, default); size : Int64 (value, default) | Int32 | runtime/mapper.mbt:124 |
| `real_load_typelib_ex` | C extern | `LoadTypeLibEx` | path : Int64 (value, default); regkind : Int32 (value, default); out : Int64 (value, default) | Int32 | runtime/oleaut.mbt:64 |
| `real_load_typelib` | C extern | `LoadTypeLib` | path : Int64 (value, default); out : Int64 (value, default) | Int32 | runtime/oleaut.mbt:71 |
| `real_register_typelib` | C extern | `RegisterTypeLib` | tlb : Int64 (value, default); path : Int64 (value, default); help_dir : Int64 (value, default) | Int32 | runtime/oleaut.mbt:74 |
| `real_register_typelib_for_user` | C extern | `RegisterTypeLibForUser` | tlb : Int64 (value, default); path : Int64 (value, default); help_dir : Int64 (value, default) | Int32 | runtime/oleaut.mbt:81 |
| `real_unregister_typelib` | C extern | `UnRegisterTypeLib` | libid : Int64 (value, default); major : Int32 (value, default); minor : Int32 (value, default); lcid : Int32 (value, default); syskind : Int32 (value, default) | Int32 | runtime/oleaut.mbt:88 |
| `real_unregister_typelib_for_user` | C extern | `UnRegisterTypeLibForUser` | libid : Int64 (value, default); major : Int32 (value, default); minor : Int32 (value, default); lcid : Int32 (value, default); syskind : Int32 (value, default) | Int32 | runtime/oleaut.mbt:97 |
| `real_load_reg_typelib` | C extern | `LoadRegTypeLib` | libid : Int64 (value, default); major : Int32 (value, default); minor : Int32 (value, default); lcid : Int32 (value, default); out : Int64 (value, default) | Int32 | runtime/oleaut.mbt:106 |
| `real_create_file_w` | C extern | `CreateFileW` | path : Int64 (value, default); access : Int32 (value, default); share : Int32 (value, default); sec : Int64 (value, default); disp : Int32 (value, default); flags : Int32 (value, default); tmpl : Int64 (value, default) | Int64 | runtime/thunks.mbt:10 |
| `real_read_file` | C extern | `ReadFile` | handle : Int64 (value, default); buf : Int64 (value, default); len : Int32 (value, default); written : Int64 (value, default); overlapped : Int64 (value, default) | Int32 | runtime/thunks.mbt:21 |
| `real_close_handle` | C extern | `CloseHandle` | handle : Int64 (value, default) | Int32 | runtime/thunks.mbt:30 |
| `real_get_file_attributes_w` | C extern | `GetFileAttributesW` | path : Int64 (value, default) | Int32 | runtime/thunks.mbt:33 |
| `real_search_path_w` | C extern | `SearchPathW` | path : Int64 (value, default); file_name : Int64 (value, default); extension : Int64 (value, default); n_buffer : Int32 (value, default); buffer : Int64 (value, default); file_part : Int64 (value, default) | Int32 | runtime/thunks.mbt:38 |
| `real_search_path_a` | C extern | `SearchPathA` | path : Int64 (value, default); file_name : Int64 (value, default); extension : Int64 (value, default); n_buffer : Int32 (value, default); buffer : Int64 (value, default); file_part : Int64 (value, default) | Int32 | runtime/thunks.mbt:48 |
| `real_get_file_size_ex` | C extern | `GetFileSizeEx` | handle : Int64 (value, default); size : Int64 (value, default) | Int32 | runtime/thunks.mbt:58 |
| `real_get_file_type` | C extern | `GetFileType` | handle : Int64 (value, default) | Int32 | runtime/thunks.mbt:63 |
| `real_find_first_file_w` | C extern | `FindFirstFileW` | path : Int64 (value, default); data : Int64 (value, default) | Int64 | runtime/thunks.mbt:66 |
| `real_find_first_file_ex_w` | C extern | `FindFirstFileExW` | path : Int64 (value, default); level : Int32 (value, default); data : Int64 (value, default); search_op : Int32 (value, default); filter : Int64 (value, default); flags : Int32 (value, default) | Int64 | runtime/thunks.mbt:72 |
| `real_find_next_file_w` | C extern | `FindNextFileW` | handle : Int64 (value, default); data : Int64 (value, default) | Int32 | runtime/thunks.mbt:82 |
| `real_get_full_path_name_w` | C extern | `GetFullPathNameW` | path : Int64 (value, default); n_buffer : Int32 (value, default); buffer : Int64 (value, default); file_part : Int64 (value, default) | Int32 | runtime/thunks.mbt:88 |
| `real_get_full_path_name_a` | C extern | `GetFullPathNameA` | path : Int64 (value, default); n_buffer : Int32 (value, default); buffer : Int64 (value, default); file_part : Int64 (value, default) | Int32 | runtime/thunks.mbt:96 |
| `real_reg_open_key_ex_w` | C extern | `RegOpenKeyExW` | hkey : Int64 (value, default); subkey : Int64 (value, default); options : Int32 (value, default); sam : Int32 (value, default); result : Int64 (value, default) | Int32 | runtime/thunks.mbt:104 |
| `real_reg_query_value_ex_w` | C extern | `RegQueryValueExW` | hkey : Int64 (value, default); name : Int64 (value, default); reserved : Int64 (value, default); typ : Int64 (value, default); data : Int64 (value, default); size : Int64 (value, default) | Int32 | runtime/thunks.mbt:113 |
| `real_reg_set_value_ex_w` | C extern | `RegSetValueExW` | hkey : Int64 (value, default); name : Int64 (value, default); reserved : Int64 (value, default); typ : Int32 (value, default); data : Int64 (value, default); len : Int32 (value, default) | Int32 | runtime/thunks.mbt:123 |
| `real_reg_close_key` | C extern | `RegCloseKey` | hkey : Int64 (value, default) | Int32 | runtime/thunks.mbt:133 |
| `real_write_file` | C extern | `WriteFile` | handle : Int64 (value, default); buf : Int64 (value, default); len : Int32 (value, default); written : Int64 (value, default); overlapped : Int64 (value, default) | Int32 | runtime/thunks.mbt:138 |
| `real_delete_file_w` | C extern | `DeleteFileW` | path : Int64 (value, default) | Int32 | runtime/thunks.mbt:147 |
| `real_move_file_ex_w` | C extern | `MoveFileExW` | old_path : Int64 (value, default); new_path : Int64 (value, default); flags : Int32 (value, default) | Int32 | runtime/thunks.mbt:150 |
| `real_set_file_pointer_ex` | C extern | `SetFilePointerEx` | handle : Int64 (value, default); distance : Int64 (value, default); new_pos : Int64 (value, default); method : Int32 (value, default) | Int32 | runtime/thunks.mbt:157 |
| `real_get_file_information_by_handle` | C extern | `GetFileInformationByHandle` | handle : Int64 (value, default); info : Int64 (value, default) | Int32 | runtime/thunks.mbt:165 |
| `real_get_file_attributes_ex_w` | C extern | `GetFileAttributesExW` | path : Int64 (value, default); level : Int32 (value, default); info : Int64 (value, default) | Int32 | runtime/thunks.mbt:171 |
| `real_get_queued_completion_status` | C extern | `GetQueuedCompletionStatus` | port : Int64 (value, default); bytes : Int64 (value, default); key : Int64 (value, default); overlapped : Int64 (value, default); timeout : Int32 (value, default) | Int32 | runtime/thunks.mbt:178 |
| `real_create_file_a` | C extern | `CreateFileA` | path : Int64 (value, default); access : Int32 (value, default); share : Int32 (value, default); sec : Int64 (value, default); disp : Int32 (value, default); flags : Int32 (value, default); tmpl : Int64 (value, default) | Int64 | runtime/thunks.mbt:567 |
| `real_get_file_attributes_a` | C extern | `GetFileAttributesA` | path : Int64 (value, default) | Int32 | runtime/thunks.mbt:578 |
| `real_get_file_attributes_ex_a` | C extern | `GetFileAttributesExA` | path : Int64 (value, default); level : Int32 (value, default); info : Int64 (value, default) | Int32 | runtime/thunks.mbt:581 |
| `real_find_first_file_a` | C extern | `FindFirstFileA` | path : Int64 (value, default); data : Int64 (value, default) | Int64 | runtime/thunks.mbt:588 |
| `real_find_next_file_a` | C extern | `FindNextFileA` | handle : Int64 (value, default); data : Int64 (value, default) | Int32 | runtime/thunks.mbt:591 |
| `real_delete_file_a` | C extern | `DeleteFileA` | path : Int64 (value, default) | Int32 | runtime/thunks.mbt:594 |
| `real_move_file_ex_a` | C extern | `MoveFileExA` | old_path : Int64 (value, default); new_path : Int64 (value, default); flags : Int32 (value, default) | Int32 | runtime/thunks.mbt:597 |
| `real_get_temp_path_w` | C extern | `GetTempPathW` | len : Int32 (value, default); buf : Int64 (value, default) | Int32 | runtime/thunks.mbt:604 |
| `real_get_module_file_name_w` | C extern | `GetModuleFileNameW` | hmod : Int64 (value, default); buf : Int64 (value, default); cap : Int32 (value, default) | Int32 | runtime/thunks.mbt:1231 |
| `create_thread` | C extern | `CreateThread` | attr : Int64 (value, default); stack : Int32 (value, default); start : Int64 (value, default); param : Int64 (value, default); flags : Int32 (value, default); id : Int64 (value, default) | Int64 | runtime/host_api.mbt:27 |
| `wait_for_single_object` | C extern | `WaitForSingleObject` | handle : Int64 (value, default); millis : Int32 (value, default) | Int32 | runtime/host_api.mbt:37 |
| `get_exit_code_thread` | C extern | `GetExitCodeThread` | handle : Int64 (value, default); out : Int64 (value, default) | Int32 | runtime/host_api.mbt:40 |
| `close_handle` | C extern | `CloseHandle` | handle : Int64 (value, default) | Int32 | runtime/host_api.mbt:43 |
| `rtl_add_function_table` | C extern | `RtlAddFunctionTable` | table : Int64 (value, default); count : Int32 (value, default); image_base : Int64 (value, default) | Int32 | runtime/pe_features.mbt:24 |
| `rtl_delete_function_table` | C extern | `RtlDeleteFunctionTable` | table : Int64 (value, default) | Int32 | runtime/pe_features.mbt:31 |
| `tls_alloc` | C extern | `TlsAlloc` | none | Int32 | runtime/pe_features.mbt:34 |
| `real_nt_open_key` | C extern | `NtOpenKey` | key_handle : Int64 (value, default); access : Int32 (value, default); object_attributes : Int64 (value, default) | Int32 | runtime/registry_nt.mbt:24 |
| `real_nt_query_value_key` | C extern | `NtQueryValueKey` | key : Int64 (value, default); value_name : Int64 (value, default); info_class : Int32 (value, default); info : Int64 (value, default); length : Int32 (value, default); result_length : Int64 (value, default) | Int32 | runtime/registry_nt.mbt:31 |
| `nt_query_key` | C extern | `NtQueryKey` | key : Int64 (value, default); info_class : Int32 (value, default); info : Int64 (value, default); length : Int32 (value, default); result_length : Int64 (value, default) | Int32 | runtime/registry_nt.mbt:203 |
| `real_reg_get_value_w` | C extern | `RegGetValueW` | hkey : Int64 (value, default); subkey : Int64 (value, default); value : Int64 (value, default); flags : Int32 (value, default); typ : Int64 (value, default); data : Int64 (value, default); size : Int64 (value, default) | Int32 | runtime/registry_api.mbt:29 |
| `real_reg_create_key_ex_w` | C extern | `RegCreateKeyExW` | hkey : Int64 (value, default); subkey : Int64 (value, default); reserved : Int32 (value, default); class : Int64 (value, default); options : Int32 (value, default); sam : Int32 (value, default); sa : Int64 (value, default); result : Int64 (value, default); disposition : Int64 (value, default) | Int32 | runtime/registry_api.mbt:40 |
| `real_reg_delete_key_w` | C extern | `RegDeleteKeyW` | hkey : Int64 (value, default); subkey : Int64 (value, default) | Int32 | runtime/registry_api.mbt:53 |
| `real_reg_delete_value_w` | C extern | `RegDeleteValueW` | hkey : Int64 (value, default); name : Int64 (value, default) | Int32 | runtime/registry_api.mbt:56 |
| `real_reg_enum_key_ex_w` | C extern | `RegEnumKeyExW` | hkey : Int64 (value, default); index : Int32 (value, default); name : Int64 (value, default); cch : Int64 (value, default); reserved : Int64 (value, default); class : Int64 (value, default); cch_class : Int64 (value, default); last_write : Int64 (value, default) | Int32 | runtime/registry_api.mbt:59 |
| `real_reg_enum_value_w` | C extern | `RegEnumValueW` | hkey : Int64 (value, default); index : Int32 (value, default); name : Int64 (value, default); cch : Int64 (value, default); reserved : Int64 (value, default); typ : Int64 (value, default); data : Int64 (value, default); cb : Int64 (value, default) | Int32 | runtime/registry_api.mbt:71 |
| `real_reg_query_info_key_w` | C extern | `RegQueryInfoKeyW` | hkey : Int64 (value, default); class : Int64 (value, default); cch_class : Int64 (value, default); reserved : Int64 (value, default); subkeys : Int64 (value, default); max_subkey : Int64 (value, default); max_class : Int64 (value, default); values : Int64 (value, default); max_value_name : Int64 (value, default); max_value_data : Int64 (value, default); sec_desc : Int64 (value, default); last_write : Int64 (value, default) | Int32 | runtime/registry_api.mbt:83 |
| `real_reg_open_key_ex_a` | C extern | `RegOpenKeyExA` | hkey : Int64 (value, default); subkey : Int64 (value, default); options : Int32 (value, default); sam : Int32 (value, default); result : Int64 (value, default) | Int32 | runtime/registry_api.mbt:99 |
| `real_reg_create_key_ex_a` | C extern | `RegCreateKeyExA` | hkey : Int64 (value, default); subkey : Int64 (value, default); reserved : Int32 (value, default); class : Int64 (value, default); options : Int32 (value, default); sam : Int32 (value, default); sa : Int64 (value, default); result : Int64 (value, default); disposition : Int64 (value, default) | Int32 | runtime/registry_api.mbt:108 |
| `real_reg_delete_key_a` | C extern | `RegDeleteKeyA` | hkey : Int64 (value, default); subkey : Int64 (value, default) | Int32 | runtime/registry_api.mbt:121 |
| `begin_update_resource_w` | C extern | `BeginUpdateResourceW` | path : Bytes (heap pointer, borrow); delete_existing : Int32 (value, default) | Int64 | icon.mbt:89 |
| `update_resource_w` | C extern | `UpdateResourceW` | handle : Int64 (value, default); rtype : Int64 (value, default); name : Int64 (value, default); lang : Int32 (value, default); data : Bytes (heap pointer, borrow); size : Int32 (value, default) | Int32 | icon.mbt:97 |
| `end_update_resource_w` | C extern | `EndUpdateResourceW` | handle : Int64 (value, default); discard : Int32 (value, default) | Int32 | icon.mbt:108 |
| `c_exit` | C extern | `exit` | code : Int32 (value, default) | Unit | exitcode.mbt:30 |
| `get_module_filename` | C extern | `GetModuleFileNameW` | handle : Int64 (value, default); buf : Bytes (heap pointer, borrow); size : Int32 (value, default) | Int32 | launcher.mbt:120 |
| `get_current_process_id` | C extern | `GetCurrentProcessId` | none | Int32 | launcher.mbt:129 |
| `get_console_process_list` | C extern | `GetConsoleProcessList` | buf : Bytes (heap pointer, borrow); slots : Int32 (value, default) | Int32 | launcher.mbt:135 |
| `create_process_w` | C extern | `CreateProcessW` | application : Int64 (value, default); command : Bytes (heap pointer, borrow); process_attr : Int64 (value, default); thread_attr : Int64 (value, default); inherit_handles : Int32 (value, default); flags : Int32 (value, default); environment : Int64 (value, default); cwd : Bytes (heap pointer, borrow); startup : Bytes (heap pointer, borrow); info : Bytes (heap pointer, borrow) | Int32 | launcher.mbt:142 |
| `wait_for_single_object` | C extern | `WaitForSingleObject` | handle : Int64 (value, default); milliseconds : Int32 (value, default) | Int32 | launcher.mbt:158 |
| `get_exit_code_process` | C extern | `GetExitCodeProcess` | handle : Int64 (value, default); code : Bytes (heap pointer, borrow) | Int32 | launcher.mbt:167 |
| `close_handle` | C extern | `CloseHandle` | handle : Int64 (value, default) | Int32 | launcher.mbt:172 |
| `free_console` | C extern | `FreeConsole` | none | Int32 | launcher.mbt:177 |
| `get_std_handle` | C extern | `GetStdHandle` | which : Int32 (value, default) | Int64 | launcher.mbt:208 |
| `write_file` | C extern | `WriteFile` | handle : Int64 (value, default); buffer : Bytes (heap pointer, borrow); length : Int32 (value, default); written : Bytes (heap pointer, borrow); overlapped : Int64 (value, default) | Int32 | launcher.mbt:214 |
| `read_console_w` | C extern | `ReadConsoleW` | handle : Int64 (value, default); buffer : Bytes (heap pointer, borrow); length : Int32 (value, default); read : Bytes (heap pointer, borrow); reserved : Int64 (value, default) | Int32 | launcher.mbt:226 |
| `get_console_mode` | C extern | `GetConsoleMode` | handle : Int64 (value, default); mode : Bytes (heap pointer, borrow) | Int32 | launcher.mbt:238 |
| `peek_console_input_w` | C extern | `PeekConsoleInputW` | handle : Int64 (value, default); buffer : Bytes (heap pointer, borrow); length : Int32 (value, default); read : Bytes (heap pointer, borrow) | Int32 | launcher.mbt:244 |
| `read_console_input_w` | C extern | `ReadConsoleInputW` | handle : Int64 (value, default); buffer : Bytes (heap pointer, borrow); length : Int32 (value, default); read : Bytes (heap pointer, borrow) | Int32 | launcher.mbt:255 |

#### 5.7.2 The named addresses

| Constant | C symbols | Along with | Sites |
| --- | --- | --- | --- |
| 0x208 | GetModuleFileNameA | — | GetModuleFileNameA@runtime/iat.mbt:186 |
| 0x0 | CreateFileMappingW, MapViewOfFile, OpenFileMappingW, BCryptOpenAlgorithmProvider, BCryptHash, CreateThread, BeginUpdateResourceW, UpdateResourceW, EndUpdateResourceW, CreateProcessW | 0x0, 0x20 | CreateFileMappingW@runtime/proc.mbt:255, MapViewOfFile@runtime/proc.mbt:267, OpenFileMappingW@runtime/proc.mbt:574, MapViewOfFile@runtime/proc.mbt:579, BCryptOpenAlgorithmProvider@runtime/bundle.mbt:198, BCryptHash@runtime/bundle.mbt:204, CreateThread@runtime/host_api.mbt:182, CreateThread@runtime/host_api.mbt:303, BeginUpdateResourceW@icon.mbt:51, UpdateResourceW@icon.mbt:57, UpdateResourceW@icon.mbt:62, EndUpdateResourceW@icon.mbt:73, CreateProcessW@launcher.mbt:706 |
| 0x20 | BCryptHash | 0x0 | BCryptHash@runtime/bundle.mbt:204 |
| 0x80 | CreateFileW | — | CreateFileW@runtime/bundle.mbt:252 |
| 0x400 | ReadConsoleW | — | ReadConsoleW@launcher.mbt:458 |

#### 5.7.3 The calls across the boundary

| Call | C symbol | Arguments | Location |
| --- | --- | --- | --- |
| `virtual_protect` | `VirtualProtect` | `addr`, `ptr_size.to_int64()`, `PAGE_READWRITE`, `old` | runtime/iat.mbt:16 in patch_slot |
| `virtual_protect` | `VirtualProtect` | `addr`, `ptr_size.to_int64()`, `saved.to_int()`, `scratch` | runtime/iat.mbt:26 in patch_slot |
| `get_module_handle_a` | `GetModuleHandleA` | `cstring(name)` | runtime/iat.mbt:139 in patch_crt_modules |
| `get_module_handle_a` | `GetModuleHandleA` | `cstring("lpvirt.dll")` | runtime/iat.mbt:176 in eligible_for_patch |
| `get_module_file_name_a` | `GetModuleFileNameA` | `module_base`, `path_buf`, `520` | runtime/iat.mbt:186 in eligible_for_patch |
| `lstrlen_a` | `lstrlenA` | `addr` | runtime/mem.mbt:76 in ansi_to_string |
| `memcpy_into` | `memcpy` | `b`, `addr`, `n.to_int64()` | runtime/mem.mbt:147 in peek_bytes |
| `memmove_out` | `memmove` | `addr`, `data`, `n.to_int64()` | runtime/mem.mbt:154 in poke_bytes |
| `lstrlen_w` | `lstrlenW` | `addr` | runtime/mem.mbt:257 in wide_to_string |
| `virtual_alloc` | `VirtualAlloc` | `0L`, `w.length().to_int64()`, `MEM_COMMIT`, `PAGE_READWRITE` | runtime/proc.mbt:115 in scratch_wide |
| `virtual_alloc` | `VirtualAlloc` | `0L`, `cap.to_int64()`, `MEM_COMMIT`, `PAGE_READWRITE` | runtime/proc.mbt:131 in env_get |
| `get_environment_variable_w` | `GetEnvironmentVariableW` | `nptr`, `buf`, `cap` | runtime/proc.mbt:134 in env_get |
| `virtual_free` | `VirtualFree` | `buf`, `0L`, `MEM_RELEASE` | runtime/proc.mbt:138 in env_get |
| `virtual_free` | `VirtualFree` | `nptr`, `0L`, `MEM_RELEASE` | runtime/proc.mbt:140 in env_get |
| `lstrlen_a` | `lstrlenA` | `src` | runtime/proc.mbt:169 in push_env_entry |
| `get_environment_strings_w` | `GetEnvironmentStringsW` | none | runtime/proc.mbt:193 in build_child_env |
| `lstrlen_a` | `lstrlenA` | `p` | runtime/proc.mbt:209 in build_child_env |
| `free_environment_strings_w` | `FreeEnvironmentStringsW` | `src` | runtime/proc.mbt:213 in build_child_env |
| `virtual_alloc` | `VirtualAlloc` | `0L`, `bytes.length().to_int64()`, `MEM_COMMIT`, `PAGE_READWRITE` | runtime/proc.mbt:226 in build_child_env |
| `get_current_process_id` | `GetCurrentProcessId` | none | runtime/proc.mbt:246 in publish_blob |
| `create_file_mapping_w` | `CreateFileMappingW` | `INVALID_HANDLE_VALUE`, `0L`, `PAGE_READWRITE`, `0`, `size`, `nptr` | runtime/proc.mbt:255 in publish_blob |
| `virtual_free` | `VirtualFree` | `nptr`, `0L`, `MEM_RELEASE` | runtime/proc.mbt:263 in publish_blob |
| `map_view_of_file` | `MapViewOfFile` | `h`, `FILE_MAP_WRITE`, `0`, `0`, `0L` | runtime/proc.mbt:267 in publish_blob |
| `real_close_handle` | `CloseHandle` | `h` | runtime/proc.mbt:269 in publish_blob |
| `unmap_view_of_file` | `UnmapViewOfFile` | `view` | runtime/proc.mbt:274 in publish_blob |
| `real_get_file_attributes_w` | `GetFileAttributesW` | `w` | runtime/proc.mbt:383 in followable_program |
| `virtual_free` | `VirtualFree` | `w`, `0L`, `MEM_RELEASE` | runtime/proc.mbt:384 in followable_program |
| `virtual_free` | `VirtualFree` | `block`, `0L`, `MEM_RELEASE` | runtime/proc.mbt:435 in redirect_launch |
| `real_create_process_w` | `CreateProcessW` | `0L`, `cmdptr`, `0L`, `0L`, `inherit_handles`, `(flags \| CREATE_UNICODE_ENVIRONMENT)`, `block`, `dir`, `si`, `pi` | runtime/proc.mbt:441 in redirect_launch |
| `get_last_error` | `GetLastError` | none | runtime/proc.mbt:453 in redirect_launch |
| `virtual_free` | `VirtualFree` | `cmdptr`, `0L`, `MEM_RELEASE` | runtime/proc.mbt:454 in redirect_launch |
| `virtual_free` | `VirtualFree` | `block`, `0L`, `MEM_RELEASE` | runtime/proc.mbt:455 in redirect_launch |
| `set_last_error` | `SetLastError` | `err` | runtime/proc.mbt:459 in redirect_launch |
| `real_create_process_w` | `CreateProcessW` | `app`, `cmd`, `pa`, `ta`, `inherit_handles`, `flags`, `env`, `dir`, `si`, `pi` | runtime/proc.mbt:490 in lp_create_process_w |
| `real_create_process_a` | `CreateProcessA` | `app`, `cmd`, `pa`, `ta`, `inherit_handles`, `flags`, `env`, `dir`, `si`, `pi` | runtime/proc.mbt:520 in lp_create_process_a |
| `virtual_free` | `VirtualFree` | `nptr`, `0L`, `MEM_RELEASE` | runtime/proc.mbt:540 in lp_set_bootstrap_path |
| `virtual_free` | `VirtualFree` | `vptr`, `0L`, `MEM_RELEASE` | runtime/proc.mbt:543 in lp_set_bootstrap_path |
| `set_environment_variable_w` | `SetEnvironmentVariableW` | `nptr`, `vptr` | runtime/proc.mbt:547 in lp_set_bootstrap_path |
| `virtual_free` | `VirtualFree` | `nptr`, `0L`, `MEM_RELEASE` | runtime/proc.mbt:548 in lp_set_bootstrap_path |
| `virtual_free` | `VirtualFree` | `vptr`, `0L`, `MEM_RELEASE` | runtime/proc.mbt:549 in lp_set_bootstrap_path |
| `open_file_mapping_w` | `OpenFileMappingW` | `FILE_MAP_READ`, `0`, `nptr` | runtime/proc.mbt:574 in lp_import_inherited_state |
| `virtual_free` | `VirtualFree` | `nptr`, `0L`, `MEM_RELEASE` | runtime/proc.mbt:575 in lp_import_inherited_state |
| `map_view_of_file` | `MapViewOfFile` | `h`, `FILE_MAP_READ`, `0`, `0`, `0L` | runtime/proc.mbt:579 in lp_import_inherited_state |
| `real_close_handle` | `CloseHandle` | `h` | runtime/proc.mbt:581 in lp_import_inherited_state |
| `unmap_view_of_file` | `UnmapViewOfFile` | `view` | runtime/proc.mbt:590 in lp_import_inherited_state |
| `real_close_handle` | `CloseHandle` | `h` | runtime/proc.mbt:591 in lp_import_inherited_state |
| `virtual_alloc` | `VirtualAlloc` | `0L`, `ENTRY_STUB_SIZE`, `(MEM_COMMIT \| MEM_RESERVE)`, `PAGE_EXECUTE_READWRITE` | runtime/entry.mbt:81 in run_entry_point |
| `flush_instruction_cache` | `FlushInstructionCache` | `-1L`, `stub`, `code.length().to_int64()` | runtime/entry.mbt:95 in run_entry_point |
| `init_once_execute_once` | `InitOnceExecuteOnce` | `page`, `stub`, `0L`, `0L` | runtime/entry.mbt:98 in run_entry_point |
| `virtual_alloc` | `VirtualAlloc` | `0L`, `w.length().to_int64()`, `MEM_COMMIT`, `PAGE_READWRITE` | runtime/ntdll.mbt:140 in nt_wide_scratch |
| `real_create_file_w` | `CreateFileW` | `raw`, `desired_access`, `share_access`, `0L`, `disp`, `file_attributes`, `0L` | runtime/ntdll.mbt:191 in lp_nt_create_file |
| `virtual_free` | `VirtualFree` | `raw`, `0L`, `MEM_RELEASE` | runtime/ntdll.mbt:194 in lp_nt_create_file |
| `get_last_error` | `GetLastError` | none | runtime/ntdll.mbt:196 in lp_nt_create_file |
| `real_create_file_w` | `CreateFileW` | `raw`, `desired_access`, `share_access`, `0L`, `OPEN_EXISTING`, `FILE_ATTRIBUTE_NORMAL`, `0L` | runtime/ntdll.mbt:237 in lp_nt_open_file |
| `virtual_free` | `VirtualFree` | `raw`, `0L`, `MEM_RELEASE` | runtime/ntdll.mbt:246 in lp_nt_open_file |
| `get_last_error` | `GetLastError` | none | runtime/ntdll.mbt:248 in lp_nt_open_file |
| `real_read_file` | `ReadFile` | `handle`, `buffer`, `length`, `written`, `0L` | runtime/ntdll.mbt:298 in lp_nt_read_file |
| `get_last_error` | `GetLastError` | none | runtime/ntdll.mbt:302 in lp_nt_read_file |
| `virtual_alloc` | `VirtualAlloc` | `0L`, `40L`, `MEM_COMMIT`, `PAGE_READWRITE` | runtime/ntdll.mbt:305 in lp_nt_read_file |
| `real_read_file` | `ReadFile` | `handle`, `buffer`, `length`, `written`, `ov` | runtime/ntdll.mbt:315 in lp_nt_read_file |
| `virtual_free` | `VirtualFree` | `ov`, `0L`, `MEM_RELEASE` | runtime/ntdll.mbt:320 in lp_nt_read_file |
| `get_last_error` | `GetLastError` | none | runtime/ntdll.mbt:324 in lp_nt_read_file |
| `real_close_handle` | `CloseHandle` | `handle` | runtime/ntdll.mbt:343 in lp_nt_close |
| `virtual_alloc` | `VirtualAlloc` | `0L`, `NT_SCRATCH_SIZE.to_int64()`, `(MEM_COMMIT \| MEM_RESERVE)`, `PAGE_READWRITE` | runtime/state.mbt:229 in nt_scratch |
| `get_module_handle_a` | `GetModuleHandleA` | `cstring("lpvirt.dll")` | runtime/state.mbt:465 in thunk_address |
| `real_get_proc_address` | `GetProcAddress` | `self_mod`, `cstring(export_name)` | runtime/state.mbt:466 in thunk_address |
| `bundle_exit` | `ExitProcess` | `code` | runtime/bundle.mbt:52 in host_exit |
| `bcrypt_open_algorithm` | `BCryptOpenAlgorithmProvider` | `slot`, `utf16z("SHA256")`, `b""`, `0` | runtime/bundle.mbt:198 in sha256_hex |
| `bcrypt_hash` | `BCryptHash` | `alg`, `0L`, `0`, `data`, `data.length()`, `out`, `32` | runtime/bundle.mbt:204 in sha256_hex |
| `virtual_alloc` | `VirtualAlloc` | `0L`, `cap.to_int64()`, `MEM_COMMIT`, `PAGE_READWRITE` | runtime/bundle.mbt:217 in own_module_path |
| `real_get_module_file_name_w` | `GetModuleFileNameW` | `0L`, `buf`, `(cap / 2)` | runtime/bundle.mbt:222 in own_module_path |
| `virtual_alloc` | `VirtualAlloc` | `0L`, `path.length().to_int64()`, `MEM_COMMIT`, `PAGE_READWRITE` | runtime/bundle.mbt:241 in read_whole |
| `real_create_file_w` | `CreateFileW` | `nptr`, `GENERIC_READ`, `FILE_SHARE_BOTH`, `0L`, `OPEN_EXISTING`, `128`, `0L` | runtime/bundle.mbt:252 in read_whole |
| `virtual_alloc` | `VirtualAlloc` | `0L`, `8L`, `MEM_COMMIT`, `PAGE_READWRITE` | runtime/bundle.mbt:265 in read_whole |
| `real_get_file_size_ex` | `GetFileSizeEx` | `handle`, `size_slot` | runtime/bundle.mbt:270 in read_whole |
| `virtual_alloc` | `VirtualAlloc` | `0L`, `size`, `MEM_COMMIT`, `PAGE_READWRITE` | runtime/bundle.mbt:277 in read_whole |
| `virtual_alloc` | `VirtualAlloc` | `0L`, `8L`, `MEM_COMMIT`, `PAGE_READWRITE` | runtime/bundle.mbt:282 in read_whole |
| `real_read_file` | `ReadFile` | `handle`, `buf`, `size.to_int()`, `read_slot`, `0L` | runtime/bundle.mbt:287 in read_whole |
| `load_library_a` | `LoadLibraryA` | `cstring(dll)` | runtime/mapper.mbt:360 in resolve_imports |
| `real_get_proc_address` | `GetProcAddress` | `handle`, `cstring(api)` | runtime/mapper.mbt:387 in resolve_imports |
| `virtual_protect` | `VirtualProtect` | `base`, `layout.size_of_headers`, `PAGE_READONLY`, `header_scratch` | runtime/mapper.mbt:408 in apply_protections |
| `virtual_protect` | `VirtualProtect` | `(base + va)`, `span`, `protect`, `scratch` | runtime/mapper.mbt:432 in apply_protections |
| `virtual_alloc` | `VirtualAlloc` | `layout.image_base`, `layout.size_of_image`, `(MEM_COMMIT \| MEM_RESERVE)`, `PAGE_READWRITE` | runtime/mapper.mbt:447 in map_image_bytes |
| `virtual_alloc` | `VirtualAlloc` | `0L`, `layout.size_of_image`, `(MEM_COMMIT \| MEM_RESERVE)`, `PAGE_READWRITE` | runtime/mapper.mbt:456 in map_image_bytes |
| `virtual_free` | `VirtualFree` | `base`, `0L`, `MEM_RELEASE` | runtime/mapper.mbt:494 in map_image_bytes |
| `virtual_free` | `VirtualFree` | `base`, `0L`, `MEM_RELEASE` | runtime/mapper.mbt:501 in map_image_bytes |
| `flush_instruction_cache` | `FlushInstructionCache` | `-1L`, `base`, `layout.size_of_image` | runtime/mapper.mbt:511 in map_image_bytes |
| `virtual_free` | `VirtualFree` | `base`, `0L`, `MEM_RELEASE` | runtime/mapper.mbt:681 in lp_unmap_image |
| `virtual_alloc` | `VirtualAlloc` | `0L`, `(names.length() * 8).to_int64()`, `(MEM_COMMIT \| MEM_RESERVE)`, `PAGE_READWRITE` | runtime/oleaut.mbt:128 in typelib_vtable |
| `virtual_alloc` | `VirtualAlloc` | `0L`, `32L`, `(MEM_COMMIT \| MEM_RESERVE)`, `PAGE_READWRITE` | runtime/oleaut.mbt:155 in new_typelib_object |
| `virtual_free` | `VirtualFree` | `attr`, `0L`, `MEM_RELEASE` | runtime/oleaut.mbt:235 in tl_release |
| `virtual_free` | `VirtualFree` | `this`, `0L`, `MEM_RELEASE` | runtime/oleaut.mbt:237 in tl_release |
| `virtual_alloc` | `VirtualAlloc` | `0L`, `32L`, `(MEM_COMMIT \| MEM_RESERVE)`, `PAGE_READWRITE` | runtime/oleaut.mbt:286 in tl_get_lib_attr |
| `real_load_typelib_ex` | `LoadTypeLibEx` | `path`, `regkind`, `out` | runtime/oleaut.mbt:499 in thunk_load_typelib_ex |
| `real_load_typelib` | `LoadTypeLib` | `path`, `out` | runtime/oleaut.mbt:515 in thunk_load_typelib |
| `real_register_typelib` | `RegisterTypeLib` | `tlb`, `path`, `help_dir` | runtime/oleaut.mbt:535 in thunk_register_typelib |
| `real_register_typelib_for_user` | `RegisterTypeLibForUser` | `tlb`, `path`, `help_dir` | runtime/oleaut.mbt:555 in thunk_register_typelib_for_user |
| `real_unregister_typelib` | `UnRegisterTypeLib` | `libid`, `major`, `minor`, `lcid`, `syskind` | runtime/oleaut.mbt:601 in thunk_unregister_typelib |
| `real_unregister_typelib_for_user` | `UnRegisterTypeLibForUser` | `libid`, `major`, `minor`, `lcid`, `syskind` | runtime/oleaut.mbt:618 in thunk_unregister_typelib_for_user |
| `real_load_reg_typelib` | `LoadRegTypeLib` | `libid`, `major`, `minor`, `lcid`, `out` | runtime/oleaut.mbt:658 in thunk_load_reg_typelib |
| `set_last_error` | `SetLastError` | `ERROR_SUCCESS` | runtime/thunks.mbt:217 in thunk_create_file_w |
| `set_last_error` | `SetLastError` | `code` | runtime/thunks.mbt:221 in thunk_create_file_w |
| `real_create_file_w` | `CreateFileW` | `path`, `access`, `share`, `sec`, `disp`, `flags`, `tmpl` | runtime/thunks.mbt:226 in thunk_create_file_w |
| `set_event` | `SetEvent` | `ev` | runtime/thunks.mbt:260 in thunk_read_file |
| `set_last_error` | `SetLastError` | `ERROR_SUCCESS` | runtime/thunks.mbt:263 in thunk_read_file |
| `real_read_file` | `ReadFile` | `handle`, `buf`, `len`, `written`, `overlapped` | runtime/thunks.mbt:266 in thunk_read_file |
| `set_last_error` | `SetLastError` | `ERROR_SUCCESS` | runtime/thunks.mbt:275 in thunk_close_handle |
| `real_close_handle` | `CloseHandle` | `handle` | runtime/thunks.mbt:278 in thunk_close_handle |
| `real_get_file_attributes_w` | `GetFileAttributesW` | `path` | runtime/thunks.mbt:288 in thunk_get_file_attributes_w |
| `real_get_file_size_ex` | `GetFileSizeEx` | `handle`, `size` | runtime/thunks.mbt:305 in thunk_get_file_size_ex |
| `real_get_file_type` | `GetFileType` | `handle` | runtime/thunks.mbt:319 in thunk_get_file_type |
| `set_last_error` | `SetLastError` | `ERROR_SUCCESS` | runtime/thunks.mbt:330 in thunk_find_first_file_w |
| `real_find_first_file_w` | `FindFirstFileW` | `path`, `data` | runtime/thunks.mbt:333 in thunk_find_first_file_w |
| `set_last_error` | `SetLastError` | `ERROR_NO_MORE_FILES` | runtime/thunks.mbt:348 in thunk_find_next_file_w |
| `real_find_next_file_w` | `FindNextFileW` | `handle`, `data` | runtime/thunks.mbt:351 in thunk_find_next_file_w |
| `real_reg_open_key_ex_w` | `RegOpenKeyExW` | `hkey`, `subkey`, `options`, `sam`, `result` | runtime/thunks.mbt:375 in thunk_reg_open_key_ex_w |
| `real_reg_query_value_ex_w` | `RegQueryValueExW` | `hkey`, `name`, `reserved`, `typ`, `data`, `size` | runtime/thunks.mbt:400 in thunk_reg_query_value_ex_w |
| `real_reg_set_value_ex_w` | `RegSetValueExW` | `hkey`, `name`, `reserved`, `typ`, `data`, `len` | runtime/thunks.mbt:418 in thunk_reg_set_value_ex_w |
| `real_reg_set_value_ex_w` | `RegSetValueExW` | `hkey`, `name`, `reserved`, `typ`, `data`, `len` | runtime/thunks.mbt:424 in thunk_reg_set_value_ex_w |
| `real_reg_close_key` | `RegCloseKey` | `hkey` | runtime/thunks.mbt:437 in thunk_reg_close_key |
| `set_event` | `SetEvent` | `ev` | runtime/thunks.mbt:468 in thunk_write_file |
| `set_last_error` | `SetLastError` | `ERROR_SUCCESS` | runtime/thunks.mbt:471 in thunk_write_file |
| `real_write_file` | `WriteFile` | `handle`, `buf`, `len`, `written`, `overlapped` | runtime/thunks.mbt:474 in thunk_write_file |
| `set_last_error` | `SetLastError` | `ERROR_SUCCESS` | runtime/thunks.mbt:483 in thunk_delete_file_w |
| `real_delete_file_w` | `DeleteFileW` | `path` | runtime/thunks.mbt:486 in thunk_delete_file_w |
| `set_last_error` | `SetLastError` | `ERROR_SUCCESS` | runtime/thunks.mbt:499 in thunk_move_file_ex_w |
| `real_move_file_ex_w` | `MoveFileExW` | `old_path`, `new_path`, `flags` | runtime/thunks.mbt:502 in thunk_move_file_ex_w |
| `set_last_error` | `SetLastError` | `ERROR_SUCCESS` | runtime/thunks.mbt:520 in thunk_set_file_pointer_ex |
| `real_set_file_pointer_ex` | `SetFilePointerEx` | `handle`, `distance`, `new_pos`, `method` | runtime/thunks.mbt:523 in thunk_set_file_pointer_ex |
| `set_last_error` | `SetLastError` | `ERROR_SUCCESS` | runtime/thunks.mbt:557 in thunk_get_file_information_by_handle |
| `real_get_file_information_by_handle` | `GetFileInformationByHandle` | `handle`, `info` | runtime/thunks.mbt:560 in thunk_get_file_information_by_handle |
| `set_last_error` | `SetLastError` | `ERROR_SUCCESS` | runtime/thunks.mbt:647 in thunk_get_file_attributes_ex_w |
| `real_get_file_attributes_ex_w` | `GetFileAttributesExW` | `path`, `level`, `info` | runtime/thunks.mbt:650 in thunk_get_file_attributes_ex_w |
| `set_last_error` | `SetLastError` | `ERROR_SUCCESS` | runtime/thunks.mbt:677 in thunk_get_queued_completion_status |
| `real_get_queued_completion_status` | `GetQueuedCompletionStatus` | `port`, `bytes`, `key`, `overlapped`, `timeout` | runtime/thunks.mbt:681 in thunk_get_queued_completion_status |
| `set_last_error` | `SetLastError` | `ERROR_SUCCESS` | runtime/thunks.mbt:703 in thunk_create_file_a |
| `set_last_error` | `SetLastError` | `code` | runtime/thunks.mbt:707 in thunk_create_file_a |
| `real_create_file_a` | `CreateFileA` | `path`, `access`, `share`, `sec`, `disp`, `flags`, `tmpl` | runtime/thunks.mbt:712 in thunk_create_file_a |
| `real_get_file_attributes_a` | `GetFileAttributesA` | `path` | runtime/thunks.mbt:723 in thunk_get_file_attributes_a |
| `set_last_error` | `SetLastError` | `ERROR_SUCCESS` | runtime/thunks.mbt:780 in thunk_search_path_w |
| `real_search_path_w` | `SearchPathW` | `path`, `file_name`, `extension`, `n_buffer`, `buffer`, `file_part` | runtime/thunks.mbt:785 in thunk_search_path_w |
| `set_last_error` | `SetLastError` | `ERROR_SUCCESS` | runtime/thunks.mbt:829 in thunk_search_path_a |
| `real_search_path_a` | `SearchPathA` | `path`, `file_name`, `extension`, `n_buffer`, `buffer`, `file_part` | runtime/thunks.mbt:834 in thunk_search_path_a |
| `set_last_error` | `SetLastError` | `ERROR_SUCCESS` | runtime/thunks.mbt:861 in thunk_find_first_file_ex_w |
| `real_find_first_file_ex_w` | `FindFirstFileExW` | `path`, `level`, `data`, `search_op`, `filter`, `flags` | runtime/thunks.mbt:866 in thunk_find_first_file_ex_w |
| `real_get_full_path_name_w` | `GetFullPathNameW` | `path`, `n_buffer`, `buffer`, `file_part` | runtime/thunks.mbt:890 in thunk_get_full_path_name_w |
| `real_get_full_path_name_a` | `GetFullPathNameA` | `path`, `n_buffer`, `buffer`, `file_part` | runtime/thunks.mbt:913 in thunk_get_full_path_name_a |
| `set_last_error` | `SetLastError` | `ERROR_SUCCESS` | runtime/thunks.mbt:950 in emit_full_path |
| `set_last_error` | `SetLastError` | `ERROR_SUCCESS` | runtime/thunks.mbt:965 in thunk_get_file_attributes_ex_a |
| `real_get_file_attributes_ex_a` | `GetFileAttributesExA` | `path`, `level`, `info` | runtime/thunks.mbt:968 in thunk_get_file_attributes_ex_a |
| `set_last_error` | `SetLastError` | `ERROR_SUCCESS` | runtime/thunks.mbt:979 in thunk_find_first_file_a |
| `real_find_first_file_a` | `FindFirstFileA` | `path`, `data` | runtime/thunks.mbt:982 in thunk_find_first_file_a |
| `set_last_error` | `SetLastError` | `ERROR_NO_MORE_FILES` | runtime/thunks.mbt:997 in thunk_find_next_file_a |
| `real_find_next_file_a` | `FindNextFileA` | `handle`, `data` | runtime/thunks.mbt:1000 in thunk_find_next_file_a |
| `set_last_error` | `SetLastError` | `ERROR_SUCCESS` | runtime/thunks.mbt:1010 in thunk_delete_file_a |
| `real_delete_file_a` | `DeleteFileA` | `path` | runtime/thunks.mbt:1013 in thunk_delete_file_a |
| `set_last_error` | `SetLastError` | `ERROR_SUCCESS` | runtime/thunks.mbt:1026 in thunk_move_file_ex_a |
| `real_move_file_ex_a` | `MoveFileExA` | `old_path`, `new_path`, `flags` | runtime/thunks.mbt:1029 in thunk_move_file_ex_a |
| `real_get_temp_path_w` | `GetTempPathW` | `len`, `buf` | runtime/thunks.mbt:1042 in thunk_get_temp_path_w |
| `real_get_proc_address` | `GetProcAddress` | `hmod`, `cstring(api)` | runtime/thunks.mbt:1102 in thunk_get_proc_address |
| `load_library_a` | `LoadLibraryA` | `cstring(ansi_to_string(name))` | runtime/thunks.mbt:1173 in thunk_load_library_a |
| `real_load_library_w` | `LoadLibraryW` | `name` | runtime/thunks.mbt:1186 in thunk_load_library_w |
| `real_load_library_ex_a` | `LoadLibraryExA` | `name`, `file`, `flags` | runtime/thunks.mbt:1203 in thunk_load_library_ex_a |
| `real_load_library_ex_w` | `LoadLibraryExW` | `name`, `file`, `flags` | runtime/thunks.mbt:1220 in thunk_load_library_ex_w |
| `set_last_error` | `SetLastError` | `ERROR_INSUFFICIENT_BUFFER` | runtime/thunks.mbt:1254 in write_module_path |
| `real_get_module_file_name_w` | `GetModuleFileNameW` | `hmod`, `buf`, `cap` | runtime/thunks.mbt:1271 in thunk_get_module_file_name_w |
| `exit_thread` | `ExitThread` | `code` | runtime/thunks.mbt:1284 in thunk_exit_process |
| `load_library_a` | `LoadLibraryA` | `cstring(dll_with_ext)` | runtime/exports.mbt:192 in resolve_forwarder |
| `get_module_handle_a` | `GetModuleHandleA` | `cstring("lpvirt.dll")` | runtime/fallback.mbt:130 in lp_virt_fallback_audit |
| `get_module_handle_a` | `GetModuleHandleA` | `cstring(p.module_name)` | runtime/fallback.mbt:138 in lp_virt_fallback_audit |
| `real_get_proc_address` | `GetProcAddress` | `mod`, `cstring(p.api_name)` | runtime/fallback.mbt:140 in lp_virt_fallback_audit |
| `virtual_alloc` | `VirtualAlloc` | `0L`, `4096L`, `(MEM_COMMIT \| MEM_RESERVE)`, `PAGE_READWRITE` | runtime/host_api.mbt:177 in host_run |
| `create_thread` | `CreateThread` | `0L`, `0`, `entry`, `0L`, `0`, `0L` | runtime/host_api.mbt:182 in host_run |
| `wait_for_single_object` | `WaitForSingleObject` | `thread`, `WAIT_INFINITE` | runtime/host_api.mbt:186 in host_run |
| `get_exit_code_thread` | `GetExitCodeThread` | `thread`, `page` | runtime/host_api.mbt:187 in host_run |
| `close_handle` | `CloseHandle` | `thread` | runtime/host_api.mbt:188 in host_run |
| `virtual_alloc` | `VirtualAlloc` | `0L`, `4096L`, `(MEM_COMMIT \| MEM_RESERVE)`, `PAGE_EXECUTE_READWRITE` | runtime/host_api.mbt:255 in host_call_sync |
| `virtual_alloc` | `VirtualAlloc` | `0L`, `4096L`, `(MEM_COMMIT \| MEM_RESERVE)`, `PAGE_READWRITE` | runtime/host_api.mbt:265 in host_call_sync |
| `flush_instruction_cache` | `FlushInstructionCache` | `-1L`, `stub`, `code.length().to_int64()` | runtime/host_api.mbt:284 in host_call_sync |
| `init_once_execute_once` | `InitOnceExecuteOnce` | `page`, `stub`, `0L`, `0L` | runtime/host_api.mbt:285 in host_call_sync |
| `virtual_alloc` | `VirtualAlloc` | `0L`, `4096L`, `(MEM_COMMIT \| MEM_RESERVE)`, `PAGE_READWRITE` | runtime/host_api.mbt:298 in call_address |
| `create_thread` | `CreateThread` | `0L`, `0`, `address`, `arg`, `0`, `0L` | runtime/host_api.mbt:303 in call_address |
| `wait_for_single_object` | `WaitForSingleObject` | `thread`, `WAIT_INFINITE` | runtime/host_api.mbt:307 in call_address |
| `get_exit_code_thread` | `GetExitCodeThread` | `thread`, `page` | runtime/host_api.mbt:308 in call_address |
| `close_handle` | `CloseHandle` | `thread` | runtime/host_api.mbt:309 in call_address |
| `nt_query_key` | `NtQueryKey` | `hkey`, `KEY_NAME_INFORMATION_CLASS`, `(scratch + 8L)`, `(NT_SCRATCH_SIZE - 8)`, `scratch` | runtime/registry.mbt:152 in nt_key_name |
| `load_library_a` | `LoadLibraryA` | `cstring(dll)` | runtime/pe_features.mbt:119 in resolve_delay_imports |
| `real_get_proc_address` | `GetProcAddress` | `handle`, `cstring(api)` | runtime/pe_features.mbt:154 in resolve_delay_imports |
| `real_get_proc_address` | `GetProcAddress` | `handle`, `cstring(api)` | runtime/pe_features.mbt:157 in resolve_delay_imports |
| `tls_alloc` | `TlsAlloc` | none | runtime/pe_features.mbt:200 in lp_get_tls_callbacks |
| `rtl_add_function_table` | `RtlAddFunctionTable` | `table`, `count`, `base` | runtime/pe_features.mbt:229 in lp_register_eh |
| `rtl_delete_function_table` | `RtlDeleteFunctionTable` | `g_runtime.eh_table` | runtime/pe_features.mbt:246 in lp_unregister_eh |
| `real_nt_open_key` | `NtOpenKey` | `key_handle`, `access`, `obj` | runtime/registry_nt.mbt:102 in lp_nt_open_key |
| `real_nt_open_key` | `NtOpenKey` | `key_handle`, `access`, `obj` | runtime/registry_nt.mbt:104 in lp_nt_open_key |
| `real_nt_query_value_key` | `NtQueryValueKey` | `key`, `value_name`, `info_class`, `info`, `length`, `result_length` | runtime/registry_nt.mbt:170 in lp_nt_query_value_key |
| `nt_query_key` | `NtQueryKey` | `key`, `info_class`, `info`, `length`, `result_length` | runtime/registry_nt.mbt:249 in lp_nt_query_key |
| `nt_query_key` | `NtQueryKey` | `key`, `info_class`, `info`, `length`, `result_length` | runtime/registry_nt.mbt:254 in lp_nt_query_key |
| `real_reg_get_value_w` | `RegGetValueW` | `hkey`, `subkey`, `value`, `flags`, `typ`, `data`, `size` | runtime/registry_api.mbt:201 in thunk_reg_get_value_w |
| `real_reg_create_key_ex_w` | `RegCreateKeyExW` | `hkey`, `subkey`, `reserved`, `class`, `options`, `sam`, `sa`, `result`, `disposition` | runtime/registry_api.mbt:232 in thunk_reg_create_key_ex_w |
| `real_reg_create_key_ex_w` | `RegCreateKeyExW` | `hkey`, `subkey`, `reserved`, `class`, `options`, `sam`, `sa`, `result`, `disposition` | runtime/registry_api.mbt:252 in thunk_reg_create_key_ex_w |
| `real_reg_create_key_ex_a` | `RegCreateKeyExA` | `hkey`, `subkey`, `reserved`, `class`, `options`, `sam`, `sa`, `result`, `disposition` | runtime/registry_api.mbt:275 in thunk_reg_create_key_ex_a |
| `real_reg_create_key_ex_a` | `RegCreateKeyExA` | `hkey`, `subkey`, `reserved`, `class`, `options`, `sam`, `sa`, `result`, `disposition` | runtime/registry_api.mbt:295 in thunk_reg_create_key_ex_a |
| `real_reg_open_key_ex_a` | `RegOpenKeyExA` | `hkey`, `subkey`, `options`, `sam`, `result` | runtime/registry_api.mbt:319 in thunk_reg_open_key_ex_a |
| `real_reg_delete_key_w` | `RegDeleteKeyW` | `hkey`, `subkey` | runtime/registry_api.mbt:336 in thunk_reg_delete_key_w |
| `real_reg_delete_key_a` | `RegDeleteKeyA` | `hkey`, `subkey` | runtime/registry_api.mbt:351 in thunk_reg_delete_key_a |
| `real_reg_delete_value_w` | `RegDeleteValueW` | `hkey`, `name` | runtime/registry_api.mbt:365 in thunk_reg_delete_value_w |
| `real_reg_enum_key_ex_w` | `RegEnumKeyExW` | `hkey`, `index`, `name`, `cch`, `reserved`, `class`, `cch_class`, `last_write` | runtime/registry_api.mbt:391 in thunk_reg_enum_key_ex_w |
| `real_reg_enum_value_w` | `RegEnumValueW` | `hkey`, `index`, `name`, `cch`, `reserved`, `typ`, `data`, `cb` | runtime/registry_api.mbt:424 in thunk_reg_enum_value_w |
| `real_reg_query_info_key_w` | `RegQueryInfoKeyW` | `hkey`, `class`, `cch_class`, `reserved`, `subkeys`, `max_subkey`, `max_class`, `values`, `max_value_name`, `max_value_data`, `sec_desc`, `last_write` | runtime/registry_api.mbt:463 in thunk_reg_query_info_key_w |
| `begin_update_resource_w` | `BeginUpdateResourceW` | `utf16_z(target_exe)`, `0` | icon.mbt:51 in copy_icon |
| `update_resource_w` | `UpdateResourceW` | `handle`, `RT_ICON`, `i.0`, `0`, `i.1`, `i.1.` | icon.mbt:57 in copy_icon |
| `update_resource_w` | `UpdateResourceW` | `handle`, `RT_GROUP_ICON`, `group_id`, `0`, `group`, `group.length()` | icon.mbt:62 in copy_icon |
| `end_update_resource_w` | `EndUpdateResourceW` | `handle`, `0` | icon.mbt:73 in copy_icon |
| `c_exit` | `exit` | `code` | exitcode.mbt:16 in exit_with |
| `get_module_filename` | `GetModuleFileNameW` | `0L`, `buf`, `size` | launcher.mbt:108 in windows_exe_path |
| `get_std_handle` | `GetStdHandle` | `STD_INPUT_HANDLE` | launcher.mbt:314 in stdin_is_console |
| `get_console_mode` | `GetConsoleMode` | `handle`, `mode` | launcher.mbt:319 in stdin_is_console |
| `get_console_process_list` | `GetConsoleProcessList` | `buf`, `slots` | launcher.mbt:357 in own_console_at_start |
| `get_current_process_id` | `GetCurrentProcessId` | none | launcher.mbt:367 in own_console_at_start |
| `get_std_handle` | `GetStdHandle` | `STD_OUTPUT_HANDLE` | launcher.mbt:383 in console_write |
| `write_file` | `WriteFile` | `handle`, `data`, `data.length()`, `written`, `0L` | launcher.mbt:389 in console_write |
| `peek_console_input_w` | `PeekConsoleInputW` | `handle`, `records`, `slots`, `count` | launcher.mbt:413 in console_take_key_press |
| `read_console_input_w` | `ReadConsoleInputW` | `handle`, `records`, `n`, `taken` | launcher.mbt:424 in console_take_key_press |
| `get_std_handle` | `GetStdHandle` | `STD_INPUT_HANDLE` | launcher.mbt:440 in read_console_line |
| `wait_for_single_object` | `WaitForSingleObject` | `handle`, `timeout_ms` | launcher.mbt:449 in read_console_line |
| `read_console_w` | `ReadConsoleW` | `handle`, `buffer`, `1024`, `read`, `0L` | launcher.mbt:458 in read_console_line |
| `create_process_w` | `CreateProcessW` | `0L`, `command`, `0L`, `0L`, `0`, `0`, `0L`, `cwd`, `startup`, `info` | launcher.mbt:706 in start_without_console |
| `free_console` | `FreeConsole` | none | launcher.mbt:712 in start_without_console |
| `wait_for_single_object` | `WaitForSingleObject` | `process`, `INFINITE` | launcher.mbt:715 in start_without_console |
| `get_exit_code_process` | `GetExitCodeProcess` | `process`, `code` | launcher.mbt:717 in start_without_console |
| `close_handle` | `CloseHandle` | `process` | launcher.mbt:718 in start_without_console |
| `close_handle` | `CloseHandle` | `thread` | launcher.mbt:719 in start_without_console |

#### 5.7.4 What the boundary costs

A `#borrow` cannot be checked: the C side is invisible to the analyzer, and the compiler does not enforce it either -- what the analyzer CAN see is the MoonBit side of the contract, which is where the two checks above live. A `#owned` argument that is used after the call is a use of memory the C side now owns, and that is a defect the toolchain lets through.

Four defect classes are ones safe MoonBit cannot express at all -- there is no pointer, no `free`, no format string, and no pointer arithmetic to be wrong -- and all four are real on the **other** side of this boundary. The analyzer reports them there, from what the MOONBIT side does:

- **FFI-ALLOCATION-NOT-RELEASED** -- a C function handed back an allocation and nothing in the module ever releases it. The release is recognised by the symbol's NAME and the allocation by the name AND by the fact that the function returns an address, because the C source is not visible and the name is all the analyzer has. An allocation the module HANDS ON -- returned, passed to a call, stored into another object -- is not a leak: whoever holds it now owns it.
- **FFI-FORMAT-STRING** -- a C function's format slot handed a string the module did not write out, so the C side reads whatever the caller put there as a format. The slot is recognised by the parameter's NAME, and the rule is the one GCC's `-Wformat-security` uses: a format slot with no other argument after it, and a value that comes from outside the function that makes the call.
- **FFI-ADDRESS-OOB** -- an address the module computes as a constant base plus a constant offset, past the end of the region it carved out. Only constant halves are nameable, so an address the module computes at run time is not claimed.
- **FFI-DOUBLE-FREE**, **FFI-USE-AFTER-FREE** and **FFI-USE-AFTER-MOVE** -- the release families above, which are the same class seen from the other direction.

The reserved families in §5.3 -- USE-AFTER-FREE, MEMORY-LEAK, POINTER-ARITHMETIC and FORMAT-STRING -- keep their contracts, and each contract now names the family that covers its class at this boundary.

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| FFI-SIGNATURE-CONFLICT | error | certain |  | runtime/proc.mbt:30 | project | the C symbol 'CreateProcessW' is declared with two different signatures: (Int64, Int64, Int64, Int64, Int32, Int32, Int64, Int64, Int64, Int64) -> Int32 here and (Int64, Bytes, Int64, Int64, Int32, Int32, Int64, Bytes, Bytes, Bytes) -> Int32 at launcher.mbt:142. The C function has ONE prototype, so one of the two claims is wrong. | L2-FFI | 0.9 |
| FFI-SIGNATURE-CONFLICT | error | certain |  | launcher.mbt:142 | project | the C symbol 'CreateProcessW' is declared with two different signatures: (Int64, Bytes, Int64, Int64, Int32, Int32, Int64, Bytes, Bytes, Bytes) -> Int32 here and (Int64, Int64, Int64, Int64, Int32, Int32, Int64, Int64, Int64, Int64) -> Int32 at runtime/proc.mbt:30. The C function has ONE prototype, so one of the two claims is wrong. | L2-FFI | 0.9 |
| FFI-SIGNATURE-CONFLICT | error | certain |  | runtime/thunks.mbt:138 | project | the C symbol 'WriteFile' is declared with two different signatures: (Int64, Int64, Int32, Int64, Int64) -> Int32 here and (Int64, Bytes, Int32, Bytes, Int64) -> Int32 at launcher.mbt:214. The C function has ONE prototype, so one of the two claims is wrong. | L2-FFI | 0.9 |
| FFI-SIGNATURE-CONFLICT | error | certain |  | launcher.mbt:214 | project | the C symbol 'WriteFile' is declared with two different signatures: (Int64, Bytes, Int32, Bytes, Int64) -> Int32 here and (Int64, Int64, Int32, Int64, Int64) -> Int32 at runtime/thunks.mbt:138. The C function has ONE prototype, so one of the two claims is wrong. | L2-FFI | 0.9 |
| FFI-SIGNATURE-CONFLICT | error | certain |  | runtime/thunks.mbt:1231 | project | the C symbol 'GetModuleFileNameW' is declared with two different signatures: (Int64, Int64, Int32) -> Int32 here and (Int64, Bytes, Int32) -> Int32 at launcher.mbt:120. The C function has ONE prototype, so one of the two claims is wrong. | L2-FFI | 0.9 |
| FFI-SIGNATURE-CONFLICT | error | certain |  | launcher.mbt:120 | project | the C symbol 'GetModuleFileNameW' is declared with two different signatures: (Int64, Bytes, Int32) -> Int32 here and (Int64, Int64, Int32) -> Int32 at runtime/thunks.mbt:1231. The C function has ONE prototype, so one of the two claims is wrong. | L2-FFI | 0.9 |
| FFI-ADDRESS-UNKNOWN | warning | unknown | redirect_launch | runtime/proc.mbt:441 | project | the argument in slot 4 of 'CreateProcessW' is computed here, while the module passes a constant in the same slot elsewhere. If that slot carries an address, the region this call touches cannot be named. | L2-FFI | 0.5 |
| FFI-ADDRESS-UNKNOWN | warning | unknown | redirect_launch | runtime/proc.mbt:441 | project | the argument in slot 5 of 'CreateProcessW' is computed here, while the module passes a constant in the same slot elsewhere. If that slot carries an address, the region this call touches cannot be named. | L2-FFI | 0.5 |
| FFI-ADDRESS-UNKNOWN | warning | unknown | lp_create_process_w | runtime/proc.mbt:490 | project | the argument in slot 4 of 'CreateProcessW' is computed here, while the module passes a constant in the same slot elsewhere. If that slot carries an address, the region this call touches cannot be named. | L2-FFI | 0.5 |
| FFI-ADDRESS-UNKNOWN | warning | unknown | lp_create_process_w | runtime/proc.mbt:490 | project | the argument in slot 5 of 'CreateProcessW' is computed here, while the module passes a constant in the same slot elsewhere. If that slot carries an address, the region this call touches cannot be named. | L2-FFI | 0.5 |
| FFI-ADDRESS-UNKNOWN | warning | unknown | lp_nt_create_file | runtime/ntdll.mbt:191 | project | the argument in slot 5 of 'CreateFileW' is computed here, while the module passes a constant in the same slot elsewhere. If that slot carries an address, the region this call touches cannot be named. | L2-FFI | 0.5 |
| FFI-ADDRESS-UNKNOWN | warning | unknown | lp_nt_open_file | runtime/ntdll.mbt:237 | project | the argument in slot 5 of 'CreateFileW' is computed here, while the module passes a constant in the same slot elsewhere. If that slot carries an address, the region this call touches cannot be named. | L2-FFI | 0.5 |
| FFI-ADDRESS-UNKNOWN | warning | unknown | thunk_create_file_w | runtime/thunks.mbt:226 | project | the argument in slot 5 of 'CreateFileW' is computed here, while the module passes a constant in the same slot elsewhere. If that slot carries an address, the region this call touches cannot be named. | L2-FFI | 0.5 |
| FFI-ADDRESS-CONFLICT | warning | unknown | publish_blob | runtime/proc.mbt:255 | project | the constant 0x0 is handed to 10 different C symbols (CreateFileMappingW, MapViewOfFile, OpenFileMappingW, BCryptOpenAlgorithmProvider, BCryptHash, CreateThread, BeginUpdateResourceW, UpdateResourceW, EndUpdateResourceW, CreateProcessW). If it is an address, at most one of them can own it, so what the C side does with it depends on which call ran last. | L2-FFI | 0.5 |

### 5.8 Concurrency: the tasks and the shared state

MoonBit tasks do **NOT** run MoonBit code on several OS threads. That was measured, not assumed: a spin-lock whose spin loop contains no `await` HANGS -- the spinner printed its marker and the second task never printed at all, because it never got to run. The runtime's thread pool (`max_worker_count = 1024` by default) executes the BLOCKING I/O; the coroutine waits on the event-loop thread.

So a task yields ONLY at an await point, and an await point is where another task may run. That makes the defect class here **interleaving sensitivity**, not a thread-level data race: a read-modify-write with no await inside it loses nothing (measured: 8 tasks x 200 000 increments = exactly 1 600 000 counted), while a read-AWAIT-write over a shared `Ref[Int]` lost 21 000 of 24 000 updates -- the SAME interleaving every run. The space is finite and reproducible, so a conflict can be FOUND rather than waited for.

_This module spawns no task._ There is no concurrency to model: no closure is handed to a spawn API.


### 5.9 IPC and buffers: the reads that can come back short

MoonBit's own IPC -- sockets, pipes and process stdio -- goes through the core's `BinaryReader` and `BinaryWriter` traits, and those traits have a contract. The defect classes here are the ways a program can break that contract, and every one of them was MEASURED against the core rather than read off a documentation page:

- **A read can come back SHORT.** `read_into(dst)` returns the number of bytes it read, and that number can be smaller than the buffer. Measured: a 16-byte buffer pre-filled with `0xFF`, a pipe with 3 bytes in it, one `read_into` -> returned **3**, and the buffer afterwards was `61 62 63 FF FF FF ... FF`. The bytes past the count were never written: they still held what the buffer held before. The count is the only thing that says so, and a program that discards it cannot tell a short read from a full one.
- **The offset is the caller's job.** Measured: `read_into(buf, offset=8)` returned 3 and wrote at `buf[8..11]`; `buf[0..8)` was untouched. Nothing advances the offset for you.
- **EOF is zero.** Measured: at the end of the stream `read_into` returns **0** and `read()` returns **None**. So 0 is both "no progress" and "the stream ended", and a loop that discards the count cannot tell them apart.
- **A peeked view goes stale.** The core says it outright -- "the caller of `peek` MUST NOT use the returned slice after any other `BinaryReader` operation is invoked on the same reader" -- because the reader keeps ONE buffer and reuses it. Measured: peeked `61 62 63`; after two `read()` calls the SAME view read `78 79 7A`.
- **A pending write is not a snapshot.** Measured: a 4-byte buffer of 'A' handed to `write`, then overwritten with 'B' while the write was still pending -> the reader received `42 42 42 42`, the 'B's, not the 'A's that were in the buffer when the write was issued.
- **A `peek` is a view only when the value is used AS ONE.** `peek` is a common name -- a parser has one and it returns a token -- so the name alone cannot decide. The analyzer requires evidence: the value is passed to a `BytesView` parameter, handed to the core's writer, or copied with a method only a view has. A peek whose result is only matched on is not a view, and is not reported.

One thing the measurement REFUSED to support: `write` is **exhaustive**. It loops until every byte has been handed over -- measured, 5 bytes written and read 2 at a time -> 5 bytes in 3 reads -- so there is no partial-write defect at the `write` level, and this model does not claim one.

#### 5.9.1 The calls on the readers and writers

| Call | Receiver | Count discarded | Bound to | Location |
| --- | --- | --- | --- | --- |
| `write` | `-` | yes | - | `pe.mbt:534` |
| `read` | `self` | no | `data` | `runtime/vfs.mbt:838` |
| `read` | `v` | no | `data` | `runtime/ntdll.mbt:280` |
| `read` | `v` | yes | - | `runtime/ntdll.mbt:283` |
| `read` | `v` | no | `data` | `runtime/thunks.mbt:243` |
| `read` | `v` | yes | - | `runtime/thunks.mbt:244` |
| `read_exactly` | `-` | no | `buf` | `pack.mbt:396` |
| `write` | `-` | yes | - | `pack.mbt:397` |
| `write` | `-` | yes | - | `studio.mbt:393` |
| `write` | `-` | yes | - | `studio.mbt:417` |
| `read` | `conn` | no | `chunk` | `studio.mbt:432` |
| `write` | `file` | yes | - | `studio.mbt:434` |
| `write` | `-` | yes | - | `studio.mbt:445` |
| `read_exactly` | `-` | no | `window` | `unpack.mbt:119` |
| `read_exactly` | `-` | no | - | `unpack.mbt:156` |
| `read_exactly` | `-` | no | `block` | `unpack.mbt:172` |
| `read_exactly` | `-` | no | `block` | `unpack.mbt:180` |
| `read_exactly` | `-` | no | `footer` | `unpack.mbt:219` |
| `read_exactly` | `-` | no | `head` | `unpack.mbt:234` |
| `read_exactly` | `-` | no | `mbytes` | `unpack.mbt:238` |
| `read_exactly` | `-` | no | `stored` | `unpack.mbt:488` |
| `write` | `file` | yes | - | `unpack.mbt:565` |

#### 5.9.2 The views that went stale

_No stale view._

#### 5.9.3 The buffers two sides write

_No shared buffer._

#### 5.9.4 What this model does NOT cover

The model is sound about what it reports and silent about the rest, so here is exactly what it does not model:

- **A reader the analyzer does not recognise by name.** The analyzer matches the METHOD NAME, because it does not infer types: a reader of your own with a method called `read_into` is treated as the core's reader. A reader with a different method name is not seen at all.
- **A peek whose use as a view is invisible.** A `peek` is only treated as a view when the analyzer can SEE the value used as one -- passed to a `BytesView` parameter, handed to the core's writer, or copied with a method only a view has. A value that is only matched on is not a view. That is deliberate: the analyzer's own source has FOUR `peek` results that are only matched on, and matching the name alone reported them THIRTEEN times.
- **A length that comes from the stream.** A length read off the wire and used to size an allocation is a real defect, and it is not judged here: the taint families (§5.4) are where a source has to be declared for that to be checkable. This model judges the LENGTH ARGUMENT AT THE C BOUNDARY (§5.7), not a length that came in over the socket.
- **A buffer reached through a field, a container or an array.** The shared buffers are the ones a task body CAPTURES by name. A buffer stored in a struct field or in a collection is not tracked.
- **A use of a view that was copied.** `to_owned()` makes a copy, and a copy is not a view: the model only reports the view itself.
- **A count that is used but an offset that is not advanced.** `read_into(buf, offset=k)` does not move `k` for you (measured). The model reports a DISCARDED count; a count that is used but an offset that is not advanced is not judged.
- **The C side of a socket.** What arrives is whatever the peer sent. §5.7 says the same about the other side of a C boundary.

_No findings._

### 5.10 Claims that could not be decided

343 claim(s) could not be decided. They are listed here rather than being absent: an absent claim and a claim that was decided and found clean are NOT the same thing, and only the second is good news.

| Family | Severity | Function | Location | What could not be decided |
| --- | --- | --- | --- | --- |
| BUDGET-EXCEEDED | warning | package_key | cli.mbt:292 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | bundle_program | cli.mbt:522 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | bytes_to_hex | hex.mbt:32 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | lz4_compress_frame | lz4.mbt:401 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Vfs::search_virtual | runtime/vfs.mbt:334 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Vfs::resolve | runtime/vfs.mbt:517 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Vfs::add_alias | runtime/vfs.mbt:555 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | register_dirs | runtime/vfs.mbt:574 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Vfs::add_file | runtime/vfs.mbt:587 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Vfs::find_first | runtime/vfs.mbt:1082 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | build_child_env | runtime/proc.mbt:186 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Vfs::export_blob | runtime/vfs_io.mbt:116 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | add_key_ancestors | runtime/registry.mbt:93 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | bundle | pack.mbt:425 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | bundle_with_files | pack.mbt:455 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | sha256_hex | sha256.mbt:77 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | sha512_hex | sha512.mbt:217 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | download_to | studio.mbt:424 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | install_studio | studio.mbt:460 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | verify_integrity | unpack.mbt:331 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | entry_payload | unpack.mbt:481 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | extract_to | unpack.mbt:644 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | extract_to_reporting | unpack.mbt:654 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | unpack | unpack.mbt:717 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | unpack_reporting | unpack.mbt:732 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | verify | unpack.mbt:857 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | x25519 | x25519.mbt:103 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | x25519_public_key | x25519.mbt:155 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | ed_mul | ed25519.mbt:219 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | ed25519_public_key | ed25519.mbt:320 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | ed25519_sign | ed25519.mbt:333 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | seal_entry | encrypt.mbt:207 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | open_entry | encrypt.mbt:226 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | seal_to_public_key | encrypt.mbt:303 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | shared_with_secret_key | encrypt.mbt:317 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | passphrase_secret | encrypt.mbt:323 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | establish_encryption | encrypt.mbt:369 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | recover_encryption | encrypt.mbt:415 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | license_sign | license.mbt:127 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | encryption_to_json | LunaPack.mbt:453 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | virtual_to_json | LunaPack.mbt:479 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | manifest_to_json | LunaPack.mbt:525 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | compress_with | compress.mbt:226 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | save_public_key_pair | keystore.mbt:123 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | save_secret_key | keystore.mbt:207 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | install_and_start | launcher.mbt:594 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | package_tag | launcher.mbt:810 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | complete_cache | launcher.mbt:990 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | extract_to_cache | launcher.mbt:1002 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | manifest_mac | integrity.mbt:124 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | integrity_block_encrypted | integrity.mbt:153 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | sign_package | signature.mbt:71 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | hmac_sha512 | sha512.mbt:229 | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided |
| BUDGET-EXCEEDED | warning | chacha20_xor | chacha20poly1305.mbt:113 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Poly1305::update | chacha20poly1305.mbt:265 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | chacha20poly1305_seal | chacha20poly1305.mbt:399 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| TAINT-INDEX | warning | update | studio/frontend/main/main.mbt:331 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | warning | parse_flags | cli.mbt:50 | tainted value reaches an array index / buffer offset |
| TAINT-ALLOC | warning | zero_bytes | hex.mbt:125 | tainted value controls an allocation size; no allocation was witnessed (the analyser's own size is negative) |
| TAINT-ALLOC | warning | lz4_compress_block | lz4.mbt:227 | tainted value controls an allocation size |
| TAINT-INDEX | warning | le_u16 | runtime/mem.mbt:160 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | warning | le_u32 | runtime/mem.mbt:165 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | warning | le_u32 | runtime/mem.mbt:166 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | warning | le_u32 | runtime/mem.mbt:167 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | warning | le_u32 | runtime/mem.mbt:168 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | warning | le_u64 | runtime/mem.mbt:176 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-ALLOC | warning | cstring | runtime/mem.mbt:227 | tainted value controls an allocation size |
| TAINT-ALLOC | warning | bytes_slice | runtime/vfs.mbt:159 | tainted value controls an allocation size |
| TAINT-INDEX | warning | bytes_slice | runtime/vfs.mbt:161 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-ALLOC | warning | utf16le_no_nul | runtime/mem.mbt:299 | tainted value controls an allocation size |
| TAINT-ALLOC | warning | ascii_bytes | runtime/mem.mbt:318 | tainted value controls an allocation size |
| TAINT-ALLOC | warning | utf16le | runtime/mem.mbt:328 | tainted value controls an allocation size |
| TAINT-INDEX | warning | str_slice | runtime/vfs.mbt:134 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | warning | char_str | runtime/vfs.mbt:150 | tainted value reaches an array index / buffer offset |
| TAINT-ALLOC | warning | bytes_write | runtime/vfs.mbt:175 | tainted value controls an allocation size; no allocation was witnessed (the size is not a number the analyser computed) |
| TAINT-ALLOC | warning | utf16z | runtime/bundle.mbt:61 | tainted value controls an allocation size |
| TAINT-INDEX | warning | u64_at | runtime/bundle.mbt:101 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-ALLOC | warning | hex_bytes | runtime/bundle.mbt:145 | tainted value controls an allocation size |
| TAINT-INDEX | warning | is_magic | runtime/bundle.mbt:305 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-ALLOC | warning | img_slice | runtime/mapper.mbt:163 | tainted value controls an allocation size |
| TAINT-INDEX | warning | img_slice | runtime/mapper.mbt:165 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | warning | img_cstr | runtime/mapper.mbt:180 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | warning | tl_get_type_info_type | runtime/oleaut.mbt:269 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-ALLOC | warning | blob_str | runtime/vfs_io.mbt:27 | tainted value controls an allocation size |
| TAINT-INDEX | warning | tl_u16 | runtime/typelib.mbt:77 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | warning | tl_guid | runtime/typelib.mbt:117 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | warning | tl_hex | runtime/typelib.mbt:101 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | warning | VirtualRegistry::enum_key | runtime/registry.mbt:492 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | warning | VirtualRegistry::enum_value_at | runtime/registry.mbt:510 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | warning | VirtualRegistry::enum_value_at | runtime/registry.mbt:514 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-ALLOC | warning | hkdf_expand_sha512 | hkdf.mbt:27 | tainted value controls an allocation size; no allocation was witnessed (the analyser's own size is negative) |
| TAINT-ALLOC | warning | pbkdf2_sha512 | hkdf.mbt:86 | tainted value controls an allocation size; no allocation was witnessed (the analyser's own size is negative) |
| TAINT-ALLOC | warning | block_part | unpack.mbt:57 | tainted value controls an allocation size |
| TAINT-ALLOC | warning | big_to_le | x25519.mbt:46 | tainted value controls an allocation size; no allocation was witnessed (the analyser's own size is negative) |
| TAINT-ALLOC | warning | ed_slice | ed25519.mbt:70 | tainted value controls an allocation size |
| TAINT-ALLOC | warning | ed_big_to_le | ed25519.mbt:95 | tainted value controls an allocation size; no allocation was witnessed (the analyser's own size is negative) |
| TAINT-ALLOC | warning | random_bytes | encrypt.mbt:114 | tainted value controls an allocation size; no allocation was witnessed (the analyser's own size is negative) |
| TAINT-ALLOC | warning | truncate_bytes | encrypt.mbt:262 | tainted value controls an allocation size; no allocation was witnessed (the analyser's own size is negative) |
| TAINT-ALLOC | warning | gzip_inflate | compress.mbt:169 | tainted value controls an allocation size; no allocation was witnessed (the analyser's own size is negative) |
| TAINT-INDEX | warning | quarter_round | chacha20poly1305.mbt:48 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | warning | quarter_round | chacha20poly1305.mbt:49 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | warning | quarter_round | chacha20poly1305.mbt:50 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | warning | quarter_round | chacha20poly1305.mbt:51 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | warning | quarter_round | chacha20poly1305.mbt:52 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | warning | quarter_round | chacha20poly1305.mbt:53 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | warning | quarter_round | chacha20poly1305.mbt:54 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | warning | quarter_round | chacha20poly1305.mbt:55 | tainted value reaches an array index / buffer offset |
| TAINT-ABORT | error | check_flags | cli.mbt:206 | tainted value from parameter `flags` may reach abort/panic |
| TAINT-ABORT | error | require_output | cli.mbt:218 | tainted value from parameter `flag_name` may reach abort/panic |
| TAINT-ABORT | error | decimal_flag | cli.mbt:1327 | tainted value from parameter `key` may reach abort/panic |
| TAINT-ALLOC | error | hex_to_bytes | hex.mbt:88 | tainted value from parameter `text` may control an allocation size |
| TAINT-ALLOC | error | bytes_concat | hex.mbt:108 | tainted value from parameters `a` and `b` may control an allocation size |
| TAINT-ALLOC | error | zero_bytes | hex.mbt:125 | tainted value from parameter `count` may control an allocation size |
| RANGE-VIOLATION | warning | zero_bytes | hex.mbt:125 | allocation size may be negative |
| TAINT-ALLOC | error | lz4_compress_block | lz4.mbt:227 | tainted value from parameters `end` and `start` may control an allocation size |
| RANGE-VIOLATION | warning | lz4_compress_block | lz4.mbt:227 | allocation size may be negative |
| TAINT-INDEX | error | lz4_compress_block | lz4.mbt:244 | tainted value from parameters `src` and `start` may reach an array index / buffer offset |
| TAINT-ALLOC | error | lz4_decompress_frame | lz4.mbt:494 | tainted value from parameter `size` may control an allocation size |
| TAINT-ALLOC | error | cstring | runtime/mem.mbt:227 | tainted value from parameter `s` may control an allocation size |
| TAINT-ALLOC | error | utf16le_no_nul | runtime/mem.mbt:299 | tainted value from parameter `s` may control an allocation size |
| TAINT-ALLOC | error | ascii_bytes | runtime/mem.mbt:318 | tainted value from parameter `s` may control an allocation size |
| TAINT-ALLOC | error | utf16le | runtime/mem.mbt:328 | tainted value from parameter `s` may control an allocation size |
| TAINT-ALLOC | error | bytes_slice | runtime/vfs.mbt:159 | tainted value from parameters `end` and `start` may control an allocation size |
| RANGE-VIOLATION | warning | bytes_slice | runtime/vfs.mbt:159 | allocation size may be negative |
| TAINT-ALLOC | error | bytes_write | runtime/vfs.mbt:175 | tainted value from parameters `off`, `data` and `chunk` may control an allocation size |
| TAINT-ALLOC | error | utf16z | runtime/bundle.mbt:61 | tainted value from parameter `s` may control an allocation size |
| TAINT-ALLOC | error | hex_bytes | runtime/bundle.mbt:145 | tainted value from parameter `text` may control an allocation size |
| TAINT-ABORT | error | entry_bytes | runtime/bundle.mbt:562 | tainted value from parameter `e` may reach abort/panic |
| TAINT-ABORT | error | entry_bytes | runtime/bundle.mbt:570 | tainted value from parameter `e` may reach abort/panic |
| TAINT-ABORT | error | entry_bytes | runtime/bundle.mbt:573 | tainted value from parameter `e` may reach abort/panic |
| TAINT-ABORT | error | entry_bytes | runtime/bundle.mbt:582 | tainted value from parameters `b` and `e` may reach abort/panic |
| TAINT-ABORT | error | entry_bytes | runtime/bundle.mbt:593 | tainted value from parameter `e` may reach abort/panic |
| TAINT-ABORT | error | entry_bytes | runtime/bundle.mbt:596 | tainted value from parameter `e` may reach abort/panic |
| TAINT-ALLOC | error | img_slice | runtime/mapper.mbt:163 | tainted value from parameter `len` may control an allocation size |
| TAINT-ALLOC | error | blob_str | runtime/vfs_io.mbt:27 | tainted value from parameter `s` may control an allocation size |
| TAINT-ALLOC | error | blob_to_bytes | runtime/vfs_io.mbt:54 | tainted value from parameter `a` may control an allocation size |
| TAINT-ALLOC | error | hkdf_expand_sha512 | hkdf.mbt:27 | tainted value from parameter `length` may control an allocation size |
| RANGE-VIOLATION | warning | hkdf_expand_sha512 | hkdf.mbt:27 | allocation size may be negative |
| TAINT-ALLOC | error | pbkdf2_sha512 | hkdf.mbt:86 | tainted value from parameter `length` may control an allocation size |
| RANGE-VIOLATION | warning | pbkdf2_sha512 | hkdf.mbt:86 | allocation size may be negative |
| TAINT-ABORT | error | bundle_with_files | pack.mbt:527 | tainted value from parameter `launcher` may reach abort/panic |
| TAINT-ABORT | error | run_interpreter | script.mbt:94 | tainted value from parameter `interp` may reach abort/panic |
| TAINT-ABORT | error | open_download | studio.mbt:374 | tainted value from parameter `url` may reach abort/panic |
| TAINT-ABORT | error | check_entry_paths | unpack.mbt:298 | tainted value from parameter `manifest` may reach abort/panic |
| TAINT-ABORT | error | check_entry_paths | unpack.mbt:306 | tainted value from parameter `manifest` may reach abort/panic |
| TAINT-ABORT | error | verify_written_file | unpack.mbt:536 | tainted value from parameter `path` may reach abort/panic |
| TAINT-ABORT | error | verify_written_file | unpack.mbt:539 | tainted value from parameters `path` and `expected_md5` may reach abort/panic |
| TAINT-ABORT | error | write_entries | unpack.mbt:590 | tainted value from parameter `archive` may reach abort/panic |
| TAINT-ABORT | error | write_entries | unpack.mbt:593 | tainted value from parameter `archive` may reach abort/panic |
| TAINT-ABORT | error | unpack_reporting | unpack.mbt:768 | tainted value from parameter `dest` may reach abort/panic |
| TAINT-ABORT | error | unpack_reporting | unpack.mbt:785 | tainted value from parameter `dest` may reach abort/panic |
| TAINT-ABORT | error | unpack_reporting | unpack.mbt:801 | tainted value from parameters `pkg` and `dest` may reach abort/panic |
| TAINT-ALLOC | error | big_from_le | x25519.mbt:33 | tainted value from parameter `data` may control an allocation size |
| TAINT-ALLOC | error | ed_big_from_le | ed25519.mbt:82 | tainted value from parameter `data` may control an allocation size |
| TAINT-ALLOC | error | random_bytes | encrypt.mbt:114 | tainted value from parameter `count` may control an allocation size |
| RANGE-VIOLATION | warning | random_bytes | encrypt.mbt:114 | allocation size may be negative |
| TAINT-ALLOC | error | record_salt | encrypt.mbt:131 | tainted value from parameter `salt` may control an allocation size |
| TAINT-ALLOC | error | truncate_bytes | encrypt.mbt:262 | tainted value from parameter `count` may control an allocation size |
| RANGE-VIOLATION | warning | truncate_bytes | encrypt.mbt:262 | allocation size may be negative |
| TAINT-ABORT | error | load_secret_key | keystore.mbt:297 | tainted value from parameter `path` may reach abort/panic |
| TAINT-ALLOC | error | load_secret_key | keystore.mbt:341 | tainted value from parameter `path` may control an allocation size |
| TAINT-ABORT | error | extract_zip | studio_zip.mbt:119 | tainted value from parameter `data` may reach abort/panic |
| TAINT-ABORT | error | extract_zip | studio_zip.mbt:150 | tainted value from parameter `data` may reach abort/panic |
| TAINT-ABORT | error | extract_zip | studio_zip.mbt:154 | tainted value from parameter `data` may reach abort/panic |
| TAINT-ALLOC | error | chacha20_xor | chacha20poly1305.mbt:120 | tainted value from parameter `data` may control an allocation size |
| TAINT-INDEX | error | parse_flags | cli.mbt:64 | tainted value from parameter `start` may reach an array index / buffer offset |
| TAINT-INDEX | error | parse_flags | cli.mbt:65 | tainted value from parameter `start` may reach an array index / buffer offset |
| TAINT-INDEX | error | lz4_decompress_block | lz4.mbt:380 | tainted value from parameters `src`, `start` and `out_len` may reach an array index / buffer offset |
| TAINT-INDEX | error | md5_compress | md5.mbt:100 | tainted value from parameter `off` may reach an array index / buffer offset |
| TAINT-INDEX | error | md5_compress | md5.mbt:101 | tainted value from parameter `off` may reach an array index / buffer offset |
| TAINT-INDEX | error | md5_compress | md5.mbt:102 | tainted value from parameter `off` may reach an array index / buffer offset |
| TAINT-INDEX | error | md5_compress | md5.mbt:103 | tainted value from parameter `off` may reach an array index / buffer offset |
| TAINT-INDEX | error | sha512_compress | sha512.mbt:98 | tainted value from parameter `off` may reach an array index / buffer offset |
| TAINT-ALLOC | error | block_part | unpack.mbt:57 | tainted value from parameters `end` and `start` may control an allocation size |
| TAINT-ABORT | error | entry_payload | unpack.mbt:494 | tainted value from parameter `e` may reach abort/panic |
| TAINT-ALLOC | error | ed_slice | ed25519.mbt:70 | tainted value from parameters `end` and `start` may control an allocation size |
| TAINT-ALLOC | error | gzip_inflate | compress.mbt:169 | tainted value from parameter `size` may control an allocation size |
| RANGE-VIOLATION | warning | gzip_inflate | compress.mbt:169 | allocation size may be negative |
| TAINT-INDEX | error | quarter_round | chacha20poly1305.mbt:48 | tainted value from parameter `a` may reach an array index / buffer offset |
| TAINT-INDEX | error | quarter_round | chacha20poly1305.mbt:48 | tainted value from parameter `b` may reach an array index / buffer offset |
| TAINT-INDEX | error | quarter_round | chacha20poly1305.mbt:49 | tainted value from parameter `d` may reach an array index / buffer offset |
| TAINT-INDEX | error | quarter_round | chacha20poly1305.mbt:49 | tainted value from parameter `a` may reach an array index / buffer offset |
| TAINT-INDEX | error | quarter_round | chacha20poly1305.mbt:50 | tainted value from parameter `c` may reach an array index / buffer offset |
| TAINT-INDEX | error | quarter_round | chacha20poly1305.mbt:50 | tainted value from parameter `d` may reach an array index / buffer offset |
| TAINT-INDEX | error | quarter_round | chacha20poly1305.mbt:51 | tainted value from parameter `b` may reach an array index / buffer offset |
| TAINT-INDEX | error | quarter_round | chacha20poly1305.mbt:51 | tainted value from parameter `c` may reach an array index / buffer offset |
| TAINT-INDEX | error | quarter_round | chacha20poly1305.mbt:52 | tainted value from parameter `a` may reach an array index / buffer offset |
| TAINT-INDEX | error | quarter_round | chacha20poly1305.mbt:52 | tainted value from parameter `b` may reach an array index / buffer offset |
| TAINT-INDEX | error | quarter_round | chacha20poly1305.mbt:53 | tainted value from parameter `d` may reach an array index / buffer offset |
| TAINT-INDEX | error | quarter_round | chacha20poly1305.mbt:53 | tainted value from parameter `a` may reach an array index / buffer offset |
| TAINT-INDEX | error | quarter_round | chacha20poly1305.mbt:54 | tainted value from parameter `c` may reach an array index / buffer offset |
| TAINT-INDEX | error | quarter_round | chacha20poly1305.mbt:54 | tainted value from parameter `d` may reach an array index / buffer offset |
| TAINT-INDEX | error | quarter_round | chacha20poly1305.mbt:55 | tainted value from parameter `b` may reach an array index / buffer offset |
| TAINT-INDEX | error | quarter_round | chacha20poly1305.mbt:55 | tainted value from parameter `c` may reach an array index / buffer offset |
| INTEGER-OVERFLOW | error | xxhash32 | lz4.mbt:71 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | xxhash32 | lz4.mbt:76 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | xxhash32 | lz4.mbt:78 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | xxhash32 | lz4.mbt:80 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | xxhash32 | lz4.mbt:82 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | xxhash32 | lz4.mbt:84 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | xxhash32 | lz4.mbt:90 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | xxhash32 | lz4.mbt:91 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | xxhash32 | lz4.mbt:94 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | read_le32 | lz4.mbt:112 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | read_le32 | lz4.mbt:113 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | read_le32 | lz4.mbt:114 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_compress_block | lz4.mbt:225 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_compress_block | lz4.mbt:226 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_compress_block | lz4.mbt:237 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_compress_block | lz4.mbt:239 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_compress_block | lz4.mbt:257 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_compress_block | lz4.mbt:259 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_compress_block | lz4.mbt:260 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_compress_block | lz4.mbt:272 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_compress_block | lz4.mbt:285 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_decompress_frame | lz4.mbt:524 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_decompress_frame | lz4.mbt:529 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_decompress_frame | lz4.mbt:535 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_decompress_frame | lz4.mbt:503 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_decompress_frame | lz4.mbt:519 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | md5_rotl32 | md5.mbt:55 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | le_u16 | runtime/mem.mbt:160 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | le_u32 | runtime/mem.mbt:166 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | le_u32 | runtime/mem.mbt:167 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | le_u32 | runtime/mem.mbt:168 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | le_u64 | runtime/mem.mbt:176 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | wide_from_bytes | runtime/mem.mbt:288 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | wide_from_bytes | runtime/mem.mbt:291 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | bytes_slice | runtime/vfs.mbt:158 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | u64_at | runtime/bundle.mbt:101 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | nibble_char | runtime/bundle.mbt:109 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | is_magic | runtime/bundle.mbt:300 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | is_magic | runtime/bundle.mbt:305 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | write_module_path | runtime/thunks.mbt:1252 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | tl_u16 | runtime/typelib.mbt:74 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | tl_u16 | runtime/typelib.mbt:77 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | tl_u32 | runtime/typelib.mbt:82 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | tl_guid | runtime/typelib.mbt:112 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | tl_guid | runtime/typelib.mbt:117 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | tl_guid | runtime/typelib.mbt:122 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | tl_guid | runtime/typelib.mbt:124 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | tl_name_at | runtime/typelib.mbt:142 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | tl_name_at | runtime/typelib.mbt:143 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | tl_name_at | runtime/typelib.mbt:147 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | tl_name_at | runtime/typelib.mbt:152 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | tl_string_at | runtime/typelib.mbt:245 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | tl_string_at | runtime/typelib.mbt:246 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | tl_string_at | runtime/typelib.mbt:250 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | tl_string_at | runtime/typelib.mbt:255 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | tl_res_first | runtime/typelib.mbt:376 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | tl_res_first | runtime/typelib.mbt:377 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | tl_res_first | runtime/typelib.mbt:380 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | tl_res_first | runtime/typelib.mbt:384 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | hkdf_expand_sha512 | hkdf.mbt:37 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | hkdf_expand_sha512 | hkdf.mbt:38 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | hkdf_expand_sha512 | hkdf.mbt:47 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INDEX-OOB | error | pbkdf2_sha512 | hkdf.mbt:108 | index may be out of bounds on some inputs |
| INDEX-OOB | error | pbkdf2_sha512 | hkdf.mbt:120 | index may be out of bounds on some inputs |
| INTEGER-OVERFLOW | error | pbkdf2_sha512 | hkdf.mbt:113 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | pbkdf2_sha512 | hkdf.mbt:114 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | pbkdf2_sha512 | hkdf.mbt:123 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INDEX-OOB | error | sha256_hex | sha256.mbt:109 | index may be out of bounds on some inputs |
| INDEX-OOB | error | sha256_hex | sha256.mbt:110 | index may be out of bounds on some inputs |
| INDEX-OOB | error | sha256_hex | sha256.mbt:111 | index may be out of bounds on some inputs |
| INDEX-OOB | error | sha256_hex | sha256.mbt:108 | index may be out of bounds on some inputs |
| INDEX-OOB | error | sha256_hex | sha256.mbt:117 | index may be out of bounds on some inputs |
| INDEX-OOB | error | sha256_hex | sha256.mbt:118 | index may be out of bounds on some inputs |
| INDEX-OOB | error | sha256_hex | sha256.mbt:119 | index may be out of bounds on some inputs |
| INDEX-OOB | error | sha256_hex | sha256.mbt:120 | abstract interval proves the index is out of bounds |
| INDEX-OOB | error | sha256_hex | sha256.mbt:121 | index may be out of bounds on some inputs |
| INDEX-OOB | error | sha256_hex | sha256.mbt:121 | abstract interval proves the index is out of bounds |
| INDEX-OOB | error | sha256_hex | sha256.mbt:136 | index may be out of bounds on some inputs |
| INTEGER-OVERFLOW | error | has_marker_at | unpack.mbt:69 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | has_marker_at | unpack.mbt:74 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | le8_to_i64 | LunaPack.mbt:824 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | le32_at | compress.mbt:212 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | le32_at | compress.mbt:213 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | le32_at | compress.mbt:214 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | zip_u16 | studio_zip.mbt:24 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | zip_u32 | studio_zip.mbt:29 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_write_sequence | lz4.mbt:178 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_write_sequence | lz4.mbt:183 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_write_sequence | lz4.mbt:187 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_write_sequence | lz4.mbt:192 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_write_sequence | lz4.mbt:191 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_write_sequence | lz4.mbt:199 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_write_sequence | lz4.mbt:204 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_write_sequence | lz4.mbt:208 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_decompress_block | lz4.mbt:340 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_decompress_block | lz4.mbt:347 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_decompress_block | lz4.mbt:350 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | lz4_decompress_block | lz4.mbt:351 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INDEX-OOB | error | md5_compress | md5.mbt:100 | index may be out of bounds on some inputs |
| INDEX-OOB | error | md5_compress | md5.mbt:101 | index may be out of bounds on some inputs |
| INDEX-OOB | error | md5_compress | md5.mbt:102 | index may be out of bounds on some inputs |
| INDEX-OOB | error | md5_compress | md5.mbt:103 | index may be out of bounds on some inputs |
| INDEX-OOB | error | md5_compress | md5.mbt:108 | index may be out of bounds on some inputs |
| INDEX-OOB | error | md5_compress | md5.mbt:109 | index may be out of bounds on some inputs |
| INDEX-OOB | error | md5_compress | md5.mbt:110 | index may be out of bounds on some inputs |
| INDEX-OOB | error | md5_compress | md5.mbt:111 | index may be out of bounds on some inputs |
| ... | ... | ... | ... | (truncated: showing the first 300 of 343 claims) |

_This table shows the first 300 of 343 undecided claims, in the order the analysis produced them. The count above is the whole set, and every finding -- the 43 not shown here among them -- is in the report's `_findings.jsonl` sidecar._


### 5.11 Which dimension found which rule

| Family | L2-EVA | L2-abstract | dynamic | dynamic+symbolic | L2-FFI | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| INTEGER-OVERFLOW | 89 | · | · | · | · | 89 |
| BUDGET-EXCEEDED | · | · | 56 | · | · | 56 |
| TAINT-INDEX | · | 25 | · | 30 | · | 55 |
| INDEX-OOB | 52 | · | · | · | · | 52 |
| TAINT-ALLOC | · | 28 | · | 22 | · | 50 |
| TAINT-ABORT | · | 26 | · | · | · | 26 |
| RANGE-VIOLATION | · | 8 | · | · | · | 8 |
| FFI-ADDRESS-UNKNOWN | · | · | · | · | 7 | 7 |
| FFI-SIGNATURE-CONFLICT | · | · | · | · | 6 | 6 |
| UNREACHABLE | · | 2 | · | · | · | 2 |
| INFINITE-LOOP | · | 1 | · | · | · | 1 |
| FFI-ADDRESS-CONFLICT | · | · | · | · | 1 | 1 |
| **Total** | **141** | **90** | **56** | **52** | **14** | **353** |

12 families over 5 method(s); 2 of them were found by MORE THAN ONE method and so rest on more than one kind of evidence: TAINT-INDEX, TAINT-ALLOC.


### 5.12 Counterexamples: the smallest input that reproduces each finding

_The counterexample minimisation was not run._ Pass `--counterexamples` to re-run each finding an execution produced on its own input, and to shrink that input to the smallest one that still reproduces it.


## 6. Value ranges

Ranges are the union of concrete samples across synthesized input trials. They are *observed* intervals, not abstract-interpretation fixpoints: a missing input can hide a wider interval.

### 6.1 Per-program-point observations

Every definition event is keyed by function, source line and variable, so a value can be inspected at the exact program point that produced it (the full stream is in the JSONL trace).

| Function | Line | Variable | Observed values |
| --- | --- | --- | --- |
| at | 16 | i | 0 |
| at | 19 | i | 1, 2, 3, 4, 5, 6 |
| cut | 11 | i | -1, 0 |
| cut | 14 | i | 0, 1, 2, 3, 4, 5 |
| at | 15 | out | ?, [], [" "], [" ", " "], [" ", " ", " ", " ", " "], [" "... |
| at | 18 | out | [?], [?, " "], [?, ?], [?, " ", " ", " ", " "], [?, ?, " ... |
| fmod | 22 | r | ? |
| hit | 132 | n | ? |
| le32 | 30 | v | 0 |
| le32 | 31 | i | 0 |
| le32 | 33 | v | ? |
| le32 | 34 | i | 1, 2, 3, 4 |
| put | 472 | d | [] |
| cut | 10 | out | [], [" "], [" ", " "], [" ", " ", " "], [" ", " ", " ", "... |
| cut | 13 | out | [?], [?, " "], [?, ?], [?, " ", " "], [?, ?, " "], [?, ?, ?] |
| pack | 372 | m | () |
| ed_mod | 41 | r | ? |
| tl_hex | 99 | i | 1, 7, 3, -2, -1, 0 |
| tlw_8 | 959 | a | [] |
| u16_at | 20 | i | -1, 0, 1, 2, 5, ? |
| u16le | 463 | a | [" ", " "] |
| u16le | 464 | a | [255, " "], [0, " "], [1, " "], [2, " "], [5, " "], [100,... |
| u16le | 465 | a | [255, 255], [0, 0], [1, 0], [2, 0], [5, 0], [100, 134] |
| u32_at | 26 | i | -1, 0, 1, 2, 5, 60 |
| u32le | 199 | a | [" ", " ", " ", " "] |
| u32le | 200 | x | ?, -1, 0, 1, 2, 5 |
| u32le | 202 | a | [?, " ", " ", " "], [255, " ", " ", " "], [0, " ", " ", "... |
| u32le | 203 | x | ?, -1, 0, 16, 64, 2 |
| u64_at | 98 | v | 0 |
| u64_at | 99 | i | 7 |
| u64le | 210 | a | [" ", " ", " ", " ", " ", " ", " ", " "] |
| u64le | 211 | x | -1, 0, 1, 2, 5, ? |
| u64le | 213 | a | [255, " ", " ", " ", " ", " ", " ", " "], [0, " ", " ", "... |
| u64le | 214 | x | -1, 0, ? |
| utf16z | 61 | a | [" ", " ", " ", " ", " ", " ", " ", " ", " ", " ", " ", "... |
| utf16z | 63 | a | [?, " ", " ", " ", " ", " ", " ", " ", " ", " ", " ", " "... |
| ed_add | 162 | a | () |
| ed_add | 163 | b | () |
| ed_add | 164 | c | () |
| ed_add | 165 | d | () |
| ed_add | 166 | e | () |
| ed_add | 167 | f | () |
| ed_add | 168 | g | () |
| ed_add | 169 | h | () |
| ed_mul | 221 | i | 255 |
| ed_mul | 228 | i | 254, 253, 252, 251, 250, 249 |
| hex_of | 116 | s | "" |
| hex_of | 118 | v | ? |
| hex_of | 119 | s | """?", """""?"?"?", """""""?"?"?"?"?", """""""""?"?"?"?"?... |
| hex_of | 120 | s | """"?"?", """"""?"?"?"?", """"""""?"?"?"?"?"?", """""""""... |
| i64_at | 786 | v | 0 |
| i64_at | 787 | i | 7 |
| i64_at | 789 | v | ? |
| i64_at | 790 | i | 6, 5, 4, 3, 2, 1 |
| le_u64 | 173 | v | 0 |
| le_u64 | 174 | i | 7 |
| le_u64 | 176 | v | ? |
| le_u64 | 177 | i | 6, 5, 4, 3, 2, 1 |
| tl_hex | 102 | i | 0, -1, 6, 5, 4, 3 |
| u64_at | 101 | v | ? |
| u64_at | 102 | i | 6, 5, 4, 3, 2, 1 |
| x25519 | 104 | p | () |
| x25519 | 105 | k | () |
| x25519 | 106 | u | () |
| x25519 | 114 | t | 254 |
| x25519 | 127 | a | () |
| x25519 | 129 | b | () |
| x25519 | 131 | e | () |
| x25519 | 132 | c | () |
| x25519 | 133 | d | () |
| x25519 | 142 | t | 253, 252, 251, 250, 249, 248 |
| arr_has | 168 | i | 0 |
| arr_has | 173 | i | 1 |
| blob_str | 27 | a | [], [" ", " ", " "], [" ", " ", " ", " ", " ", " ", " ", ... |
| blob_str | 29 | a | [?, " ", " "], [?, " ", " ", " ", " ", " ", " ", " ", " "... |
| cstring | 227 | a | [" ", " ", " ", " ", " ", " ", " ", " ", " ", " ", " "], ... |
| cstring | 229 | a | [?, " ", " ", " ", " ", " ", " ", " ", " ", " ", " "], [?... |
| decimal | 226 | n | 0 |
| decimal | 229 | c | ? |
| decimal | 233 | n | ? |
| dir_seen | 10 | d | "" |
| dirname | 115 | n | 0, 25, ?, 3, 16, 64 |
| dirname | 116 | i | -1, 24, ?, 2, 15, 63 |
| dirname | 120 | c | ? |
| dirname | 127 | i | 23, 22, 21, 20, 19, 18 |
| ed_base | 238 | y | () |
| ed_slice | 71 | i | -1, 0, 32 |
| ed_slice | 74 | i | 0, 1, 2, 3, 4, 5 |
| find_in | 116 | f | "" |
| flag_has | 98 | f | -1, 0 |
| is_ascii | 62 | i | 0 |
| le64_of | 466 | v | ? |
| le64_of | 468 | i | 0 |
| le64_of | 471 | i | 1, 2, 3, 4, 5, 6 |
| main | 22 | image | ? |
| pack | 365 | base | () |
| parse_pe | 81 | i | 0 |
| parse_pe | 95 | i | 1, 2, 3, 4, 5, 6 |
| put16 | 583 | arr | [] |
| put16 | 584 | arr | [] |
| put32 | 589 | arr | [] |
| put32 | 590 | arr | [] |
| put32 | 591 | arr | [] |
| put32 | 592 | arr | [] |
| relpath | 163 | n | 0, 3 |
| slice_of | 43 | i | -1, 0 |
| slice_of | 46 | i | 0, 1, 2, 3, 4, 5 |
| tl_hex | 98 | out | "" |
| utf16le | 328 | a | [" ", " "], [" ", " ", " ", " ", " ", " ", " ", " "], [" ... |
| utf16le | 330 | a | [?, " ", " ", " ", " ", " ", " ", " "], [?, " ", " ", " "... |
| x25519 | 108 | x1 | () |
| x25519 | 109 | x2 | ? |
| x25519 | 110 | z2 | ? |
| x25519 | 111 | x3 | () |
| x25519 | 112 | z3 | ? |
| x25519 | 120 | x2 | () |
| x25519 | 121 | x3 | () |
| x25519 | 124 | z2 | () |
| x25519 | 125 | z3 | () |
| x25519 | 128 | aa | () |
| x25519 | 130 | bb | () |
| x25519 | 134 | da | () |
| x25519 | 135 | cb | () |
| x25519 | 138 | x3 | () |
| x25519 | 139 | z3 | () |
| x25519 | 140 | x2 | () |
| x25519 | 141 | z2 | () |
| xxhash32 | 68 | p | -1, 0 |
| xxhash32 | 71 | h | 374761392, 374761393, 374761394, 374761395, 374761398 |
| xxhash32 | 90 | h | ? |
| xxhash32 | 97 | h | ? |
| xxhash32 | 98 | h | ? |
| xxhash32 | 99 | p | 0, 1, 2 |
| <global> | 9 | M32 | ? |
| ascii_at | 237 | b | () |
| ascii_at | 239 | i | 0 |
| ascii_at | 241 | c | ? |
| basename | 146 | n | 0, 3, 16, 64 |
| basename | 147 | i | -1, 2, 15, 63 |
| basename | 151 | c | ? |
| basename | 155 | i | 1, 0, -1, 14, 13, 12 |
| basename | 274 | i | -1, 2, 15, 63, ? |
| big_to_le | 47 | i | 0 |
| big_to_le | 50 | i | 1, 2, 3, 4, 5 |
| bytes_at | 421 | i | 0 |
| bytes_at | 424 | i | 1, 2, 3, 4, 5, 6 |
| do_info | 1215 | m | () |
| ed_clamp | 297 | i | 0 |
| ed_clamp | 300 | i | 1, 2, 3, 4, 5, 6 |
| ed_mul | 224 | bit | ? |
| find_eocd | 36 | n | ? |
| find_eocd | 41 | i | ? |
| fit_line | 114 | w | 72, 1, 2, 5 |
| img_cstr | 174 | i | 0 |
| img_cstr | 180 | c | ? |
| is_magic | 303 | i | 0 |
| layer_of | 472 | v | ? |
| pack | 366 | files | () |
| pack | 367 | items | [] |
| same_hex | 110 | i | 0 |
| same_hex | 112 | x | ? |
| same_hex | 113 | y | ? |
| tl_digit | 225 | v | -1, 0, 1, 2, 5 |
| tl_hex | 101 | out | """?", """"?"?", """""?"?"?", """"""?"?"?"?", """""""?"?"... |
| tlw_guid | 998 | i | 0 |
| utf16_z | 15 | arr | [] |
| wants_gui | 38 | a | "", "x" |
| with_byte | 46 | i | 0 |
| with_byte | 49 | i | 1, 2, 3, 4, 5, 6 |
| x25519 | 116 | bit | ? |
| x25519 | 136 | sum | () |
| xxhash32 | 101 | h | ? |
| xxhash32 | 102 | h | ? |
| xxhash32 | 103 | h | ? |
| xxhash32 | 104 | h | ? |
| Vfs::seek | 867 | p | ? |
| Vfs::size | 899 | p | ? |
| block_part | 58 | i | -1, 0, 8, 40 |
| block_part | 61 | i | 0, 1, 2, 3, 4, 5 |
| build_pe | 1018 | n | "" |
| build_pe | 1021 | n | "", "x" |
| build_pe | 1061 | i | 0 |
| build_pe | 1071 | i | 1 |
| build_pe | 1073 | i | 0 |
| build_pe | 1083 | i | 1, 2, 3 |
| copy_icon | 46 | pe | ? |
| cstr_at | 408 | end | -1, 0, 1, 2, 5 |
| cstr_at | 410 | end | 0, 1, 2, 3, 4, 5 |
| ed_encode | 254 | i | 0 |
| ed_encode | 257 | i | 1, 2, 3, 4, 5, 6 |
| ed_slice | 70 | out | [], [" "], [" ", " "], [" ", " ", " "], [" ", " ", " ", "... |
| ed_slice | 73 | out | [?], [?, " "], [?, ?], [?, " ", " "], [?, ?, " "], [?, ?, ?] |
| entry_aad | 153 | n | -1, 0 |
| flag_pairs | 38 | i | 1 |
| flag_pairs | 51 | i | 2 |
| flag_pairs | 62 | i | 3 |
| flag_value | 83 | f | -1, 0 |
| hex_bytes | 146 | i | 0 |
| hex_bytes | 151 | i | 2, 4, 6, 8, 10, 12 |
| hex_digit | 127 | v | -1, 0, 1, 2, 5 |
| hex_equal | 276 | i | 0 |
| hex_equal | 278 | x | ? |
| hex_equal | 279 | y | ? |
| img_cstr | 176 | at | -1, 0 |
| img_slice | 162 | n | 0, 1 |
| img_slice | 163 | a | [], [" "] |
| img_slice | 165 | a | [?] |
| key_of | 211 | info | ? |
| le64_of | 467 | out | [" ", " ", " ", " ", " ", " ", " ", " "] |
| le64_of | 470 | out | [?, " ", " ", " ", " ", " ", " ", " "], [?, ?, " ", " ", ... |
| norm_path | 239 | s | ? |
| norm_path | 242 | s | ""//"()" |
| norm_path | 245 | s | () |
| pack | 371 | digest | ? |
| parse_pe | 70 | opt | ? |
| parse_pe | 83 | off | ? |
| read_from | 794 | p | ? |
| repetitive | 27 | i | 0 |
| repetitive | 30 | i | 1, 2, 3, 4, 5 |
| same_name | 209 | x | () |
| same_name | 210 | y | () |
| say | 392 | newline | ? |
| sha256_hex | 78 | k | () |
| sha256_hex | 79 | h | [1779033703, ?, 1013904242, ?, 1359893119, ?, 528734635, ... |
| sha256_hex | 83 | n | ? |
| sha256_hex | 88 | i | 0 |
| sha256_hex | 91 | i | 1, 2, 3, 4, 5, 6 |
| sha256_hex | 97 | j | 0 |
| slice_of | 42 | out | ? |
| state_reg | 250 | r | ? |
| state_vfs | 159 | v | ? |
| str_slice | 132 | a | [] |
| string_in | 412 | i | 0 |
| text_lines | 83 | i | 0 |
| text_lines | 89 | i | 1, 2, 3, 4, 5, 6 |
| tl_hex | 95 | table | ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "A", "... |
| tlw_ascii | 976 | i | 0 |
| tlw_ascii | 979 | i | 1, 2, 3, 4, 5, 6 |
| tlw_guid | 1001 | i | 1, 2, 3, 4, 5, 6 |
| trim_line | 484 | c | ? |
| trim_line | 492 | c | ? |
| update | 412 | next | ? |
| verify | 858 | file | ? |
| x25519 | 113 | swap | ? |
| x25519 | 117 | swap | ? |
| x25519 | 126 | swap | ? |
| x25519 | 137 | diff | () |
| <global> | 28 | S_OK | 0 |
| ascii_at | 238 | out | "" |
| big_from_le | 34 | i | 0 |
| big_from_le | 37 | i | 1, 2, 3, 4, 5, 6 |
| build_pe | 1060 | at | 564, 596, 660, 628, 584, 616 |
| build_pe | 1070 | at | 585, 617, 681, 649 |
| build_pe | 1082 | at | 597, 661, 662, 663, 629, 630 |
| bytes_at | 419 | len | -1, 0, 1, 2, 5, 64 |
| bytes_at | 420 | arr | [] |
| cstr_at | 403 | stop | ? |
| data_dir | 378 | off | ? |
| ed_clamp | 296 | out | [" ", " ", " ", " ", " ", " ", " ", " ", " ", " ", " ", "... |
| ed_clamp | 299 | out | [?, " ", " ", " ", " ", " ", " ", " ", " ", " ", " ", " "... |
| ed_clamp | 302 | out | [?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,... |
| ed_clamp | 303 | out | [?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,... |
| ed_clamp | 304 | out | [?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,... |
| ed_double | 193 | xx | () |
| ed_double | 194 | yy | () |
| ed_double | 195 | zz | () |
| ed_double | 196 | tt | () |
| ed_double | 202 | tz | () |
| ed_double | 203 | tz | () |
| ed_encode | 249 | zi | () |
| ed_encode | 250 | xa | () |
| ed_encode | 251 | ya | () |
| ed_encode | 253 | le | () |
| env_get | 126 | nptr | 0 |
| fit_line | 118 | out | "" |
| fit_line | 120 | out | """" "" |
| folder_of | 79 | dir | () |
| hex_bytes | 148 | hi | () |
| hex_bytes | 149 | lo | () |
| i64_to_le8 | 810 | i | 0 |
| i64_to_le8 | 813 | i | 1, 2, 3, 4, 5, 6 |
| img_cstr | 173 | out | "" |
| key_header | 242 | i | 0 |
| key_header | 245 | i | 1, 2, 3, 4, 5, 6 |
| key_header | 249 | n | -1 |
| key_header | 254 | i | 0 |
| key_header | 257 | i | 1, 2, 3, 4, 5, 6 |
| key_header | 259 | i | 0 |
| key_header | 262 | i | 1, 2, 3, 4, 5, 6 |
| le8_to_i64 | 821 | v | 0 |
| le8_to_i64 | 822 | i | 0 |
| le8_to_i64 | 824 | v | ? |
| le8_to_i64 | 825 | i | 1, 2, 3, 4, 5, 6 |
| nt_scratch | 229 | p | foreign(VirtualAlloc) |
| ov_offset | 111 | lo | () |
| ov_offset | 112 | hi | () |
| parent_dir | 262 | i | -1, 2, 15, 63, ? |
| parse_flags | 46 | i | -1, 0, 1, 2, 5 |
| parse_flags | 50 | a | ?, "", "x" |
| parse_flags | 60 | i | 0 |
| ... | ... | ... | (truncated at 300 rows) |

### 6.2 Function-level range union (L1)

| Function | Variable | Min | Max | Samples | Observed values | First site |
| --- | --- | --- | --- | --- | --- | --- |
| at | i | 0 | 8 | 323 | 0, 1, 2, 3, 4, 5, 6, 7, 8 | integrity_test.mbt:16:3 |
| cut | i | -1 | 5 | 21 | -1, 0, 1, 2, 3, 4, 5 | ed25519_test.mbt:11:3 |
| le32 | i | 0 | 4 | 2500 | 0, 1, 2, 3, 4 | chacha20poly1305.mbt:31:3 |
| le32 | v | 0 | 0 | 500 | 0 | chacha20poly1305.mbt:30:3 |
| u32le | x | -1 | 16384 | 2791 | -1, 0, 1, 2, 5, 128, 4096, 16, 16384, 64, 512... | runtime/mem.mbt:200:3 |
| u64le | x | -1 | 5 | 8060 | -1, 0, 1, 2, 5 | runtime/mem.mbt:211:3 |
| ed_mul | i | 245 | 255 | 197 | 255, 254, 253, 252, 251, 250, 249, 248, 247, ... | ed25519.mbt:221:3 |
| i64_at | i | -1 | 7 | 72 | 7, 6, 5, 4, 3, 2, 1, 0, -1 | launcher.mbt:787:3 |
| i64_at | v | 0 | 0 | 8 | 0 | launcher.mbt:786:3 |
| le_u64 | i | -1 | 7 | 954 | 7, 6, 5, 4, 3, 2, 1, 0, -1 | runtime/mem.mbt:174:3 |
| le_u64 | v | 0 | 0 | 106 | 0 | runtime/mem.mbt:173:3 |
| tl_hex | i | -2 | 7 | 8457 | 1, 0, -1, 7, 6, 5, 4, 3, 2, -2 | runtime/typelib.mbt:99:3 |
| u16_at | i | -1 | 18 | 56 | -1, 0, 1, 2, 5, 10, 12, 11, 13, 14, 15, 16 | pe.mbt:20:3 |
| u32_at | i | -1 | 60 | 55 | -1, 0, 1, 2, 5, 60 | pe.mbt:26:3 |
| u64_at | i | -1 | 7 | 72 | 7, 6, 5, 4, 3, 2, 1, 0, -1 | runtime/bundle.mbt:99:3 |
| u64_at | v | 0 | 0 | 8 | 0 | runtime/bundle.mbt:98:3 |
| x25519 | t | 240 | 254 | 579 | 254, 253, 252, 251, 250, 249, 248, 247, 246, ... | x25519.mbt:114:3 |
| arr_has | i | 0 | 1 | 63 | 0, 1 | runtime/state.mbt:168:3 |
| decimal | n | 0 | 0 | 16 | 0 | studio.mbt:226:3 |
| dirname | i | -1 | 63 | 1575 | -1, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14 | platform.mbt:116:3 |
| dirname | n | 0 | 64 | 96 | 0, 25, 3, 16, 64, 30 | platform.mbt:115:3 |
| le64_of | i | 0 | 8 | 45 | 0, 1, 2, 3, 4, 5, 6, 7, 8 | chacha20poly1305.mbt:468:3 |
| relpath | n | 0 | 3 | 8 | 0, 3 | platform.mbt:163:3 |
| ascii_at | i | 0 | 0 | 17 | 0 | runtime/mem.mbt:239:3 |
| basename | i | -1 | 63 | 137 | -1, 2, 15, 63, 1, 0, 14, 13, 12, 11, 10, 9 | runtime/vfs.mbt:274:3 |
| basename | n | 0 | 64 | 4 | 0, 3, 16, 64 | platform.mbt:146:3 |
| build_pe | i | 0 | 3 | 32 | 0, 1, 2, 3 | LunaPack_wbtest.mbt:1061:3 |
| bytes_at | i | 0 | 64 | 554 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | pe.mbt:421:3 |
| ed_clamp | i | 0 | 32 | 759 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | ed25519.mbt:297:3 |
| ed_slice | i | -1 | 64 | 1407 | -1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 | ed25519.mbt:71:3 |
| fit_line | w | 1 | 72 | 138 | 72, 1, 2, 5 | progress.mbt:114:3 |
| flag_has | f | -1 | 0 | 22 | -1, 0 | cli.mbt:98:3-102:4 |
| img_cstr | i | 0 | 0 | 8 | 0 | runtime/mapper.mbt:174:3 |
| is_ascii | i | 0 | 0 | 12 | 0 | progress.mbt:62:3 |
| is_magic | i | 0 | 0 | 4614 | 0 | runtime/bundle.mbt:303:3 |
| parse_pe | i | 0 | 64 | 3055 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | pe.mbt:81:3 |
| same_hex | i | 0 | 0 | 2 | 0 | signature.mbt:110:3 |
| slice_of | i | -1 | 5 | 21 | -1, 0, 1, 2, 3, 4, 5 | LunaPack_test.mbt:43:3 |
| tl_digit | v | -1 | 5 | 5 | -1, 0, 1, 2, 5 | runtime/typelib.mbt:225:3 |
| tlw_guid | i | 0 | 8 | 99 | 0, 1, 2, 3, 4, 5, 6, 7, 8 | runtime/runtime_wbtest.mbt:998:3 |
| xxhash32 | h | 374761392 | 374761398 | 21 | 374761392, 374761393, 374761394, 374761395, 3... | lz4.mbt:71:3-89:4 |
| xxhash32 | p | -1 | 2 | 50 | -1, 0, 1, 2 | lz4.mbt:68:3 |
| big_to_le | i | 0 | 5 | 17 | 0, 1, 2, 3, 4, 5 | x25519.mbt:47:3 |
| build_pe | at | 564 | 684 | 24 | 564, 596, 597, 660, 661, 662, 663, 628, 629, ... | LunaPack_wbtest.mbt:1060:3 |
| cstr_at | end | -1 | 69 | 520 | -1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 | pe.mbt:408:3 |
| ed_encode | i | 0 | 32 | 165 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | ed25519.mbt:254:3 |
| entry_aad | n | -1 | 0 | 8 | -1, 0 | encrypt.mbt:153:3 |
| hex_bytes | i | 0 | 64 | 146 | 0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22 | runtime/bundle.mbt:146:3 |
| hex_digit | v | -1 | 5 | 5 | -1, 0, 1, 2, 5 | runtime/bundle.mbt:127:3 |
| hex_equal | i | 0 | 0 | 2 | 0 | license.mbt:276:3 |
| img_cstr | at | -1 | 0 | 4 | -1, 0 | runtime/mapper.mbt:176:5 |
| img_slice | n | 0 | 1 | 2 | 0, 1 | runtime/mapper.mbt:162:3 |
| owned | <ret> | 1 | 1 | 4 | true | runtime/vfs.mbt:633:1-645:2 |
| string_in | i | 0 | 0 | 16 | 0 | runtime/state.mbt:412:3 |
| tlw_ascii | i | 0 | 64 | 225 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | runtime/runtime_wbtest.mbt:976:3 |
| with_byte | i | 0 | 64 | 520 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | integrity_test.mbt:46:3 |
| block_part | i | -1 | 72 | 2760 | -1, 0, 1, 2, 3, 4, 5, 8, 9, 10, 11, 12 | unpack.mbt:58:3 |
| build_pe | opt | 88 | 88 | 8 | 88 | LunaPack_wbtest.mbt:1007:3 |
| bytes_at | len | -1 | 64 | 24 | -1, 0, 1, 2, 5, 64 | pe.mbt:419:3 |
| env_get | nptr | 0 | 0 | 74 | 0 | runtime/proc.mbt:126:3 |
| flag_pairs | i | 1 | 3 | 16 | 1, 2, 3 | studio/backend/core/startup.mbt:38:3 |
| flag_value | f | -1 | 0 | 86 | -1, 0 | cli.mbt:83:3-87:4 |
| i64_to_le8 | i | 0 | 8 | 2241 | 0, 1, 2, 3, 4, 5, 6, 7, 8 | LunaPack.mbt:810:3 |
| iid_is | <ret> | 1 | 1 | 8 | true | runtime/oleaut.mbt:183:1-185:2 |
| key_header | i | 0 | 16 | 312 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | keystore.mbt:242:3 |
| key_header | n | -1 | -1 | 8 | -1 | keystore.mbt:249:3 |
| le8_to_i64 | i | 0 | 8 | 1278 | 0, 1, 2, 3, 4, 5, 6, 7, 8 | LunaPack.mbt:822:3 |
| le8_to_i64 | v | 0 | 0 | 142 | 0 | LunaPack.mbt:821:3 |
| parent_dir | i | -1 | 63 | 11 | -1, 2, 15, 63 | runtime/vfs.mbt:262:3 |
| refuse | <ret> | 1 | 1 | 4 | 1 | runtime/bundle.mbt:654:1-657:2 |
| repetitive | i | 0 | 5 | 13 | 0, 1, 2, 3, 4, 5 | lz4_test.mbt:27:3 |
| rotl32 | <ret> | -1 | 0 | 8 | -1, 0 | chacha20poly1305.mbt:23:1-25:2 |
| rotr64 | <ret> | -1 | 0 | 8 | -1, 0 | sha512.mbt:55:1-57:2 |
| select | <ret> | -2 | 0 | 8 | -1, -2, 0 | x25519.mbt:60:1-62:2 |
| sha256_hex | a | 1779033703 | 1779033703 | 5 | 1779033703 | sha256.mbt:124:5 |
| sha256_hex | b | 1779033703 | 1779033703 | 5 | 1779033703 | sha256.mbt:146:7 |
| sha256_hex | c | 1013904242 | 1779033703 | 10 | 1013904242, 1779033703 | sha256.mbt:126:5 |
| sha256_hex | d | 1013904242 | 1779033703 | 10 | 1013904242, 1779033703 | sha256.mbt:144:7 |
| sha256_hex | e | 1359893119 | 1359893119 | 5 | 1359893119 | sha256.mbt:128:5 |
| sha256_hex | f | 1359893119 | 1359893119 | 5 | 1359893119 | sha256.mbt:142:7 |
| sha256_hex | g | 528734635 | 1359893119 | 10 | 528734635, 1359893119 | sha256.mbt:130:5 |
| sha256_hex | i | 0 | 64 | 325 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | sha256.mbt:88:3 |
| sha256_hex | j | 0 | 8 | 45 | 0, 1, 2, 3, 4, 5, 6, 7, 8 | sha256.mbt:97:3 |
| sha256_hex | t | 0 | 64 | 515 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | sha256.mbt:106:5 |
| text_lines | i | 0 | 64 | 1301 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | LunaPack.mbt:83:3 |
| tl_u16 | <ret> | 0 | 0 | 2 | 0 | runtime/typelib.mbt:73:1-78:2 |
| wide_units | n | 0 | 0 | 9 | 0 | runtime/proc.mbt:148:3 |
| Md5::finish | j | 0 | 8 | 9 | 0, 1, 2, 3, 4, 5, 6, 7, 8 | md5.mbt:171:3 |
| Md5::update | i | 0 | 64 | 325 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | md5.mbt:148:3 |
| arr_has | <ret> | 0 | 1 | 8 | false, true | runtime/state.mbt:167:1-176:2 |
| big_from_le | i | 0 | 64 | 6045 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | x25519.mbt:34:3 |
| bytes_slice | n | -1 | 10 | 15 | 1, 0, 2, 3, 6, -1, 4, 10 | runtime/vfs.mbt:158:3 |
| data_dir | base | 0 | 0 | 2 | 0 | pe.mbt:377:3 |
| decimal | <ret> | 0 | 0 | 1 | 0 | studio.mbt:225:1-236:2 |
| dir_entries | i | 0 | 64 | 1560 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | pe.mbt:126:3 |
| do_info | total | 0 | 0 | 2 | 0 | cli.mbt:1259:5 |
| hmac_sha512 | i | 0 | 64 | 31521 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | sha512.mbt:231:3 |
| img_u16 | <ret> | 0 | 0 | 2 | 0 | runtime/mapper.mbt:133:1-138:2 |
| img_u32 | <ret> | 0 | 0 | 2 | 0 | runtime/mapper.mbt:141:1-146:2 |
| img_u64 | <ret> | 0 | 0 | 2 | 0 | runtime/mapper.mbt:149:1-154:2 |
| is_all_zero | i | 0 | 0 | 5 | 0 | x25519.mbt:167:3 |
| json_escape | i | 0 | 64 | 2377 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | LunaPack.mbt:412:3 |
| noise_bytes | i | 0 | 5 | 13 | 0, 1, 2, 3, 4, 5 | LunaPack_wbtest.mbt:110:3 |
| noise_bytes | j | 0 | 5 | 11 | 0, 1, 2, 3, 4, 5 | LunaPack_wbtest.mbt:113:5 |
| norm_path | unc | 0 | 1 | 147 | false, true | runtime/vfs.mbt:240:3 |
| parse_flags | i | -1 | 5 | 68 | -1, 0, 1, 2, 5, 3 | cli.mbt:46:3 |
| record_salt | i | 0 | 64 | 4290 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | encrypt.mbt:132:3 |
| record_salt | n | -1 | 5 | 66 | -1, 0, 1, 2, 5 | encrypt.mbt:137:3 |
| sha256_hex | hh | 528734635 | 1541459225 | 15 | 1541459225, 528734635, 1359893119 | sha256.mbt:131:5 |
| tl_name_at | at | 8 | 9 | 2 | 8, 9 | runtime/typelib.mbt:142:3 |
| trim_line | end | 0 | 64 | 4 | 0, 3, 16, 64 | launcher.mbt:482:3 |
| Vfs::resolve | i | 0 | 0 | 4 | 0 | runtime/vfs.mbt:532:7 |
| bytes_at | start | -1 | 5 | 24 | -1, 0, 1, 2, 5 | pe.mbt:418:3 |
| bytes_concat | i | 0 | 64 | 32073 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | hex.mbt:109:3 |
| bytes_concat | j | 0 | 64 | 31973 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | hex.mbt:114:3 |
| bytes_to_hex | i | 0 | 51 | 936 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | hex.mbt:34:3 |
| chacha20_xor | c | -1 | 1 | 32 | -1, 0, 1 | chacha20poly1305.mbt:122:3 |
| chacha20_xor | i | 0 | 64 | 1040 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | chacha20poly1305.mbt:127:5 |
| clamp_scalar | i | 0 | 32 | 1452 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | x25519.mbt:68:3 |
| decode_point | i | 0 | 32 | 1452 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | x25519.mbt:88:3 |
| dir_seen | <ret> | 0 | 1 | 8 | false, true | pack.mbt:9:1-16:2 |
| do_info | stored | 0 | 0 | 2 | 0 | cli.mbt:1260:5 |
| ed_big_to_le | i | 0 | 32 | 182 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | ed25519.mbt:96:3 |
| file_dirs_of | f | -1 | 1 | 12 | -1, 0, 1 | cli.mbt:127:3-131:4 |
| flag_has | <ret> | 0 | 1 | 8 | false, true | cli.mbt:97:1-104:2 |
| hex_to_bytes | i | 0 | 32 | 612 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | hex.mbt:89:3 |
| hex_to_bytes | n | 0 | 64 | 93 | 0, 3, 16, 64 | hex.mbt:84:3 |
| host_map | <ret> | 0 | 0 | 5 | 0 | runtime/host_api.mbt:137:5-139:2 |
| host_run | <ret> | -1 | -1 | 5 | -1 | runtime/host_api.mbt:172:5-195:2 |
| host_run | entry | 0 | 0 | 5 | 0 | runtime/host_api.mbt:173:3 |
| is_ascii | <ret> | 0 | 1 | 4 | true, false | progress.mbt:61:1-70:2 |
| is_magic | <ret> | 0 | 0 | 8 | false | runtime/bundle.mbt:298:1-311:2 |
| le8_for_test | i | 0 | 8 | 189 | 0, 1, 2, 3, 4, 5, 6, 7, 8 | runtime/runtime_wbtest.mbt:1173:3 |
| le8_for_test | x | -1 | 8 | 117 | -1, 0, 1, 2, 5, 8 | runtime/runtime_wbtest.mbt:1172:3 |
| lookup_thunk | i | 0 | 0 | 12 | 0 | runtime/state.mbt:364:3 |
| mkdir_parent | i | -1 | 63 | 8 | -1, 2, 15, 63 | unpack.mbt:892:3 |
| ov_event | <ret> | 0 | 0 | 1 | 0 | runtime/mem.mbt:128:1-133:2 |
| progress_bar | i | 0 | 24 | 3568 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | progress.mbt:47:3 |
| progress_bar | p | 0 | 100 | 154 | 0, 100 | progress.mbt:44:3 |
| put_for_test | i | 0 | 64 | 2224 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | runtime/runtime_wbtest.mbt:1184:3 |
| random_bytes | i | 0 | 32 | 86 | 0, 8, 16, 24, 32 | encrypt.mbt:115:3 |
| random_bytes | j | 0 | 8 | 483 | 0, 1, 2, 3, 4, 5, 6, 7, 8 | encrypt.mbt:118:5 |
| run_child | step | 1 | 1 | 14 | 1 | runtime/bundle.mbt:684:3 |
| same_hex | <ret> | 0 | 1 | 8 | true, false | signature.mbt:106:1-122:2 |
| sha256_hex | off | 0 | 0 | 5 | 0 | sha256.mbt:103:3 |
| short_name | dot | 0 | 64 | 7 | 0, 3, 16, 64 | runtime/vfs.mbt:405:3 |
| tlw_library | co | 432 | 432 | 1 | 432 | runtime/runtime_wbtest.mbt:1047:3 |
| tlw_library | ti | 332 | 332 | 1 | 332 | runtime/runtime_wbtest.mbt:1010:3 |
| utf16_string | i | 0 | 0 | 11 | 0 | runtime/bundle.mbt:83:3 |
| with_text_at | i | 0 | 64 | 1200 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | integrity_test.mbt:61:3 |
| with_text_at | j | 0 | 64 | 9704 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | integrity_test.mbt:71:5 |
| xxh_rotl | <ret> | -1 | 0 | 8 | -1, 0 | lz4.mbt:48:1-50:2 |
| Md5::finish | off | 0 | 4096 | 65 | 0, 64, 128, 192, 256, 320, 384, 448, 512, 576... | md5.mbt:176:3 |
| append_file | off | 0 | 0 | 48 | 0 | pack.mbt:392:3 |
| build_pe | pe_off | 64 | 64 | 8 | 64 | LunaPack_wbtest.mbt:1006:3 |
| build_test_pe | r | 512 | 512 | 1 | 512 | LunaPack_test.mbt:628:3 |
| chacha20_xor | at | 0 | 0 | 16 | 0 | chacha20poly1305.mbt:121:3 |
| copy_icon | <ret> | 0 | 0 | 16 | false | icon.mbt:42:11-75:2 |
| download_line | p | 0 | 100 | 146 | 0, 100 | studio.mbt:400:5 |
| has_key_press | i | 0 | 0 | 8 | 0 | launcher.mbt:287:3 |
| has_marker_at | i | 0 | 0 | 75 | 0 | unpack.mbt:72:3 |
| hex_equal | <ret> | 0 | 1 | 8 | true, false | license.mbt:272:1-288:2 |
| ordinal_thunk | i | 0 | 0 | 8 | 0 | runtime/state.mbt:497:3 |
| ov_offset | <ret> | 0 | 0 | 1 | 0 | runtime/mem.mbt:107:1-114:2 |
| parse_decimal | i | 0 | 64 | 107 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | runtime/exports.mbt:167:3 |
| parse_decimal | v | 0 | 0 | 3 | 0 | runtime/exports.mbt:166:3 |
| pbkdf2_sha512 | i | 0 | 64 | 2779 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | hkdf.mbt:98:5 |
| pseudo_random | i | 0 | 0 | 8 | 0 | lz4_test.mbt:14:3 |
| reference_aad | i | 0 | 64 | 520 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | reference_test.mbt:82:3 |
| reference_aad | n | -1 | 5 | 8 | -1, 0, 1, 2, 5 | reference_test.mbt:87:3 |
| same_name | <ret> | 0 | 0 | 8 | false | deps.mbt:208:1-222:2 |
| split_program | i | 0 | 65 | 1541 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | runtime/proc.mbt:309:3 |
| split_program | n | 0 | 64 | 6 | 0, 3, 16, 64 | runtime/proc.mbt:308:3 |
| string_in | <ret> | 0 | 1 | 8 | false, true | runtime/state.mbt:411:1-420:2 |
| tl_string_at | at | 0 | 1 | 2 | 0, 1 | runtime/typelib.mbt:245:3 |
| tlw_library | str | 648 | 648 | 1 | 648 | runtime/runtime_wbtest.mbt:1013:3 |
| trim_line | start | 0 | 0 | 9 | 0 | launcher.mbt:481:3 |
| unknown_flags | f | -1 | 1 | 24 | -1, 0, 1 | cli.mbt:169:3-173:4 |
| wants_gui | <ret> | 0 | 1 | 4 | false, true | studio.mbt:37:5-44:2 |
| Sha512::finish | j | -1 | 8 | 18 | 0, 1, 2, 3, 4, 5, 6, 7, 8, -1 | sha512.mbt:180:3 |
| Sha512::update | i | 0 | 64 | 325 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | sha512.mbt:158:3 |
| Vfs::close | <ret> | 0 | 0 | 5 | false | runtime/vfs.mbt:1045:5-1053:2 |
| chacha20_block | i | 0 | 16 | 1448 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | chacha20poly1305.mbt:69:3 |
| download_to | done | 0 | 0 | 12 | 0 | studio.mbt:429:3 |
| download_to | last | -1 | -1 | 12 | -1 | studio.mbt:430:3 |
| ed_big_from_le | i | 0 | 64 | 2225 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | ed25519.mbt:83:3 |
| emit_full_path | n | 0 | 0 | 8 | 0 | runtime/thunks.mbt:926:3 |
| gzip_inflate | pos | 0 | 0 | 8 | 0 | compress.mbt:175:3 |
| has_marker | <ret> | 0 | 0 | 5 | false | unpack.mbt:84:1-86:2 |
| nibble_char | code | 47 | 53 | 5 | 47, 48, 49, 50, 53 | runtime/bundle.mbt:109:3 |
| patch_slot | <ret> | 0 | 0 | 8 | false | runtime/iat.mbt:14:1-28:2 |
| path_file_part | i | -1 | 63 | 87 | -1, 2, 1, 0, 15, 14, 13, 12, 11, 10, 9, 8 | runtime/thunks.mbt:733:3 |
| split_features | i | 0 | 64 | 87 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | license.mbt:348:3 |
| split_segments | i | 0 | 64 | 2686 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | runtime/vfs.mbt:192:3 |
| split_segments | n | 0 | 64 | 4 | 0, 3, 16, 64 | runtime/vfs.mbt:190:3 |
| synthetic_pe | opt | 152 | 152 | 1 | 152 | runtime/runtime_wbtest.mbt:488:3 |
| synthetic_pe | sec | 392 | 392 | 1 | 392 | runtime/runtime_wbtest.mbt:497:3 |
| text_lines | start | 0 | 64 | 1301 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | LunaPack.mbt:82:3 |
| tl_add_ref | <ret> | 0 | 0 | 1 | 0 | runtime/oleaut.mbt:215:5-222:2 |
| tl_is_name | <ret> | -2147467261 | 0 | 8 | 0, -2147467261 | runtime/oleaut.mbt:436:5-450:2 |
| tl_release | <ret> | 0 | 0 | 1 | 0 | runtime/oleaut.mbt:226:5-240:2 |
| tl_res_child | dir | -2 | -1 | 8 | -2, -1 | runtime/typelib.mbt:354:3 |
| tl_res_first | dir | -2 | 4 | 8 | -2, -1, 0, 1, 4 | runtime/typelib.mbt:376:3 |
| tlw_library | guid | 532 | 532 | 1 | 532 | runtime/runtime_wbtest.mbt:1011:3 |
| tlw_library | name | 580 | 580 | 1 | 580 | runtime/runtime_wbtest.mbt:1012:3 |
| tlw_library | size | 676 | 676 | 1 | 676 | runtime/runtime_wbtest.mbt:1014:3 |
| total_bytes_of | e | -1 | 1 | 6 | -1, 0, 1 | progress.mbt:129:3-131:4 |
| truncate_bytes | i | 0 | 64 | 1040 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | encrypt.mbt:263:3 |
| wide_exact | units | 0 | 2 | 3 | 0, 1, 2 | runtime/mem.mbt:275:3 |
| wide_units | <ret> | 0 | 0 | 5 | 0 | runtime/proc.mbt:147:1-156:2 |
| append_file | chunk | 1048576 | 1048576 | 48 | 1048576 | pack.mbt:391:3 |
| build_child_env | p | -1 | -1 | 8 | -1 | runtime/proc.mbt:196:5 |
| build_pe | data_off | 512 | 512 | 8 | 512 | LunaPack_wbtest.mbt:1009:3 |
| build_pe | dir_size | 20 | 40 | 8 | 20, 40 | LunaPack_wbtest.mbt:1013:3 |
| build_pe | name_len | 0 | 0 | 8 | 0 | LunaPack_wbtest.mbt:1017:3 |
| build_pe | rva_base | 4096 | 4096 | 8 | 4096 | LunaPack_wbtest.mbt:1010:3 |
| build_test_pe | dir | 200 | 200 | 1 | 200 | LunaPack_test.mbt:613:3 |
| build_test_pe | opt | 88 | 88 | 1 | 88 | LunaPack_test.mbt:611:3 |
| build_test_pe | sec | 328 | 328 | 1 | 328 | LunaPack_test.mbt:617:3 |
| bytes_write | <ret> | -1 | -1 | 5 | -1 | runtime/vfs.mbt:169:1-183:2 |
| civil_from_days | d | 1 | 31 | 5 | 31, 1, 2, 3, 6 | LunaPack.mbt:865:3 |
| civil_from_days | m | 1 | 12 | 5 | 12, 1 | LunaPack.mbt:866:3 |
| civil_from_days | y | 1969 | 1970 | 10 | 1969, 1970 | LunaPack.mbt:862:3 |
| civil_from_days | z | 719467 | 719473 | 5 | 719467, 719468, 719469, 719470, 719473 | LunaPack.mbt:858:3 |
| find_footer | <ret> | -1 | -1 | 5 | -1 | runtime/bundle.mbt:421:1-440:2 |
| forwarder_parts | i | 0 | 64 | 104 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | runtime/exports.mbt:33:3 |
| hmac_sha512 | block | 128 | 128 | 273 | 128 | sha512.mbt:227:3 |
| is_absolute | <ret> | 1 | 1 | 8 | true | runtime/vfs.mbt:225:1-230:2 |
| is_all_zero | <ret> | 0 | 0 | 5 | false | x25519.mbt:166:5-175:2 |
| is_gui_flag | <ret> | 0 | 0 | 4 | false | studio.mbt:19:1-32:2 |
| lp_nt_close | <ret> | 0 | 0 | 5 | 0 | runtime/ntdll.mbt:334:5-350:2 |
| publish_blob | nptr | 0 | 0 | 6 | 0 | runtime/proc.mbt:249:3 |
| takes_value | <ret> | 1 | 1 | 4 | true | studio/backend/core/startup.mbt:30:1-32:2 |
| verbose_run | <ret> | 1 | 1 | 1 | true | runtime/bundle.mbt:643:1-649:2 |
| wants_write | <ret> | 0 | 1 | 5 | true, false | runtime/vfs.mbt:648:1-653:2 |
| wide_terminated | i | 0 | 64 | 260 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | launcher.mbt:760:3 |
| with_text_at | same | 0 | 1 | 9712 | true, false | integrity_test.mbt:70:5 |
| Poly1305::finish | i | 0 | 64 | 65 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | chacha20poly1305.mbt:298:5 |
| Poly1305::update | i | 0 | 64 | 3770 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | chacha20poly1305.mbt:272:5 |
| Poly1305::update | k | 0 | 16 | 935 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | chacha20poly1305.mbt:280:7 |
| Sha512::finish | off | 0 | 8192 | 65 | 0, 128, 256, 384, 512, 640, 768, 896, 1024, 1... | sha512.mbt:190:3 |
| build_pe | body_size | 52 | 52 | 1 | 52 | LunaPack_wbtest.mbt:1024:3 |
| build_pe | sec_table | 328 | 328 | 8 | 328 | LunaPack_wbtest.mbt:1008:3 |
| call_address | <ret> | -1 | -1 | 8 | -1 | runtime/host_api.mbt:294:5-311:2 |
| civil_from_days | mp | 9 | 10 | 5 | 9, 10 | LunaPack.mbt:864:3 |
| claimed_path | <ret> | 0 | 0 | 4 | false | runtime/registry.mbt:367:1-374:2 |
| is_known_dll | <ret> | 0 | 0 | 4 | false | deps.mbt:147:5-154:2 |
| is_safe_path | <ret> | 0 | 0 | 4 | false | unpack.mbt:257:1-286:2 |
| lp_get_entry | <ret> | 0 | 0 | 5 | 0 | runtime/mapper.mbt:595:5-606:2 |
| lp_map_image | <ret> | 0 | 0 | 8 | 0 | runtime/mapper.mbt:523:5-529:2 |
| lp_reg_stats | <ret> | -1 | -1 | 8 | -1 | runtime/registry_api.mbt:475:5-494:2 |
| open_download | hops | 0 | 6 | 112 | 0, 1, 2, 3, 4, 5, 6 | studio.mbt:356:3 |
| pbkdf2_sha512 | take | 1 | 32 | 11 | 1, 2, 5, 32 | hkdf.mbt:113:5-117:6 |
| pe_subsystem | <ret> | 0 | 0 | 5 | 0 | pe.mbt:305:5-323:2 |
| percent_done | <ret> | 0 | 100 | 8 | 100, 0 | progress.mbt:12:1-24:2 |
| scratch_wide | <ret> | 0 | 0 | 4 | 0 | runtime/proc.mbt:113:1-121:2 |
| split_program | rest | 0 | 66 | 28 | 0, 3, 16, 64, 66 | runtime/proc.mbt:328:3 |
| tl_find_name | <ret> | -2147467263 | -2147467263 | 8 | -2147467263 | runtime/oleaut.mbt:415:5-432:2 |
| tl_type_comp | <ret> | -2147467263 | -2147467261 | 8 | -2147467263, -2147467261 | runtime/oleaut.mbt:454:5-461:2 |
| tlw_library | segdir | 92 | 92 | 1 | 92 | runtime/runtime_wbtest.mbt:1009:3 |
| writable_dir | <ret> | 0 | 0 | 4 | false | launcher.mbt:917:7-924:2 |
| Poly1305::update | at | 0 | 0 | 5 | 0 | chacha20poly1305.mbt:267:3 |
| apply_protections | i | 0 | 64 | 325 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | runtime/mapper.mbt:411:3 |
| build_child_env | src | -1 | -1 | 8 | -1 | runtime/proc.mbt:193:3 |
| build_pe | delay_size | 32 | 128 | 8 | 32, 64, 128, 96 | LunaPack_wbtest.mbt:1015:3 |
| bundled_arguments | i | 1 | 65 | 65 | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 | launcher.mbt:1331:3 |
| civil_from_days | doe | 135079 | 135085 | 5 | 135079, 135080, 135081, 135082, 135085 | LunaPack.mbt:860:3 |
| civil_from_days | doy | 305 | 311 | 5 | 305, 306, 307, 308, 311 | LunaPack.mbt:863:3 |
| civil_from_days | era | 4 | 4 | 5 | 4 | LunaPack.mbt:859:3 |
| civil_from_days | yoe | 369 | 369 | 5 | 369 | LunaPack.mbt:861:3 |
| compressible_text | i | 0 | 64 | 130 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | LunaPack_test.mbt:256:3 |
| data_dir_base | <ret> | 0 | 0 | 5 | 0 | pe.mbt:341:1-357:2 |
| data_dir_count | base | 0 | 0 | 13 | 0 | pe.mbt:362:3 |
| emit_full_path | need | 1 | 1 | 8 | 1 | runtime/thunks.mbt:927:3 |
| forwarder_parts | dot | -1 | 63 | 104 | -1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 | runtime/exports.mbt:32:3 |
| has_key_press | <ret> | 0 | 0 | 8 | false | launcher.mbt:286:1-302:2 |
| has_marker_at | <ret> | 0 | 0 | 8 | false | unpack.mbt:68:1-80:2 |
| host_seed_reg | <ret> | 0 | 0 | 8 | false | runtime/host_api.mbt:111:5-130:2 |
| install_hooks | <ret> | 0 | 0 | 6 | 0 | runtime/iat.mbt:204:1-226:2 |
| install_iat_hooks | n | 0 | 0 | 2 | 0 | runtime/iat.mbt:235:3 |
| is_crt_module | <ret> | 1 | 1 | 4 | true | runtime/state.mbt:433:1-435:2 |
| lp_get_export | <ret> | 0 | 0 | 8 | 0 | runtime/mapper.mbt:541:5-546:2 |
| lp_nt_open_file | raw | 0 | 0 | 8 | 0 | runtime/ntdll.mbt:233:7 |
| lp_nt_open_key | root | 0 | 0 | 2 | 0 | runtime/registry_nt.mbt:85:3 |
| lp_proc_stats | <ret> | -1 | -1 | 8 | -1 | runtime/proc.mbt:603:5-612:2 |
| lp_vfs_export | <ret> | -1 | -1 | 8 | -1 | runtime/vfs_io.mbt:437:5-447:2 |
| lp_vfs_import | <ret> | 2 | 2 | 5 | 2 | runtime/vfs_io.mbt:453:5-462:2 |
| lp_virt_stats | <ret> | -1 | -1 | 8 | -1 | runtime/thunks.mbt:1426:5-1452:2 |
| normalize_key | start | 0 | 64 | 93 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | studio/backend/core/startup.mbt:20:3 |
| own_module_path | cap | 32768 | 32768 | 8 | 32768 | runtime/bundle.mbt:216:3 |
| parse_decimal | <ret> | -1 | -1 | 1 | -1 | runtime/exports.mbt:162:1-177:2 |
| parse_decimal | value | 0 | 0 | 2 | 0 | license.mbt:174:3 |
| patch_imports | <ret> | 0 | 0 | 5 | 0 | runtime/iat.mbt:118:1-120:2 |
| pseudo_random | state | -1 | 5 | 8 | -1, 1, 3, 5 | lz4_test.mbt:13:3 |
| safe_zip_name | <ret> | 0 | 0 | 4 | false | studio_zip.mbt:91:1-106:2 |
| split_program | start | 0 | 1 | 53 | 0, 1 | runtime/proc.mbt:313:3 |
| split_search_path | i | 0 | 64 | 90 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | runtime/vfs.mbt:289:3 |
| thunk_address | thunk | 0 | 0 | 8 | 0 | runtime/state.mbt:460:5 |
| write_entries | index | 0 | 0 | 8 | 0 | unpack.mbt:583:3 |
| write_module_path | n | 2 | 10 | 6 | 2, 4, 10 | runtime/thunks.mbt:1252:5 |
| carries_marker | <ret> | 0 | 0 | 1 | false | unpack.mbt:152:7-157:2 |
| chacha20_block | round | 0 | 10 | 320 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 | chacha20poly1305.mbt:85:3 |
| data_dir_count | <ret> | 0 | 0 | 5 | 0 | pe.mbt:361:1-367:2 |
| detach_missing | <ret> | 0 | 0 | 5 | false | runtime/state.mbt:198:1-202:2 |
| ed25519_verify | <ret> | 0 | 0 | 8 | false | ed25519.mbt:357:5-387:2 |
| emit_full_path | <ret> | 1 | 1 | 8 | 1 | runtime/thunks.mbt:919:1-952:2 |
| emit_value | requested | 0 | 0 | 6 | 0 | runtime/registry_api.mbt:137:3 |
| export_address | <ret> | 0 | 0 | 8 | 0 | runtime/mapper.mbt:552:1-589:2 |
| hkdf_expand_sha512 | i | 0 | 32 | 1675 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | hkdf.mbt:42:5 |
| host_call_sync | <ret> | -1 | -1 | 8 | -1 | runtime/host_api.mbt:251:5-291:2 |
| is_api_set_dll | <ret> | 0 | 0 | 4 | false | deps.mbt:136:5-139:2 |
| lp_reg_log_get | <ret> | -1 | -1 | 8 | -1 | runtime/registry_api.mbt:525:5-534:2 |
| lp_register_eh | <ret> | 0 | 0 | 5 | 0 | runtime/pe_features.mbt:212:5-236:2 |
| lp_unmap_image | <ret> | 0 | 0 | 1 | 0 | runtime/mapper.mbt:674:5-682:2 |
| lz4_compress_block | n | -1 | 6 | 8 | 0, 1, 2, 3, 6, -1 | lz4.mbt:225:3 |
| lz4_compress_frame | i | 0 | 64 | 2535 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | lz4.mbt:436:7 |
| lz4_write_sequence | i | 0 | 64 | 2985 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | lz4.mbt:189:3 |
| lz4_write_sequence | p | 0 | 130 | 6379 | 0, 2, 1, 3, 4, 5, 6, 7, 8, 9, 10, 11 | lz4.mbt:178:3 |
| path_file_part | <ret> | 0 | 0 | 4 | 0 | runtime/thunks.mbt:732:1-741:2 |
| proxy_bypassed | <ret> | 1 | 1 | 4 | true | studio.mbt:285:1-318:2 |
| split_features | start | 0 | 64 | 87 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | license.mbt:347:3 |
| split_program | quoted | 0 | 1 | 53 | false, true | runtime/proc.mbt:314:3 |
| total_bytes_of | <ret> | 0 | 0 | 1 | 0 | progress.mbt:127:1-133:2 |
| total_bytes_of | total | 0 | 0 | 28 | 0 | progress.mbt:128:3 |
| typelib_vtable | <ret> | 0 | 0 | 1 | 0 | runtime/oleaut.mbt:120:1-145:2 |
| verify_entries | <ret> | 1 | 1 | 1 | true | unpack.mbt:614:7-637:2 |
| verify_entries | index | 0 | 0 | 1 | 0 | unpack.mbt:619:3 |
| Vfs::close_find | <ret> | 0 | 0 | 5 | false | runtime/vfs.mbt:1056:5-1063:2 |
| Vfs::search_virtual | i | 0 | 1 | 5 | 0, 1 | runtime/vfs.mbt:360:3 |
| build_child_env | <ret> | 0 | 0 | 2 | 0 | runtime/proc.mbt:186:1-237:2 |
| console_is_ours | <ret> | 0 | 1 | 8 | false, true | launcher.mbt:198:1-203:2 |
| emit_wide_string | need | 0 | 0 | 8 | 0 | runtime/registry_api.mbt:156:3 |
| gzip_inflate | finished | 0 | 0 | 8 | false | compress.mbt:177:3 |
| gzip_inflate | produced | 0 | 0 | 8 | 0 | compress.mbt:176:3 |
| is_loopback_url | <ret> | 0 | 0 | 4 | false | studio.mbt:250:5-280:2 |
| is_mapped_image | <ret> | 1 | 1 | 5 | true | runtime/state.mbt:241:1-243:2 |
| item_path_taken | <ret> | 0 | 1 | 8 | false, true | pack.mbt:24:1-31:2 |
| lp_nt_create_file | raw | 0 | 0 | 8 | 0 | runtime/ntdll.mbt:187:7 |
| lp_nt_open_file | <ret> | -1073741823 | -1073741823 | 8 | -1073741823 | runtime/ntdll.mbt:211:5-258:2 |
| lp_nt_read_file | <ret> | -1073741823 | -1073741823 | 5 | -1073741823 | runtime/ntdll.mbt:265:5-329:2 |
| lp_virt_get_reg | <ret> | -1 | -1 | 8 | -1 | runtime/thunks.mbt:1377:5-1402:2 |
| lp_virt_set_cwd | <ret> | 0 | 0 | 5 | 0 | runtime/thunks.mbt:1480:5-1483:2 |
| lz4_write_sequence | ll | -1 | 6 | 16 | -1, 0, 1, 2, 3, 6 | lz4.mbt:169:3 |
| lz4_write_sequence | ml | 0 | 5 | 68 | 0, 1, 2, 5 | lz4.mbt:170:3-176:4 |
| map_image_bytes | <ret> | 0 | 0 | 5 | 0 | runtime/mapper.mbt:441:1-514:2 |
| megabytes_text | tenths | 0 | 0 | 11 | 0 | progress.mbt:33:3 |
| nt_wide_scratch | <ret> | 0 | 0 | 4 | 0 | runtime/ntdll.mbt:138:1-146:2 |
| parse_flags | key_start | 0 | 64 | 130 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | cli.mbt:53:7 |
| patch_loaded_module | n | 0 | 0 | 31 | 0 | runtime/iat.mbt:248:3 |
| pbkdf2_sha512 | written | 0 | 32 | 35 | 0, 1, 2, 5, 32 | hkdf.mbt:87:3 |
| pe_subsystem_of | <ret> | 0 | 0 | 4 | 0 | pe.mbt:327:11-330:2 |
| program_matches | <ret> | 0 | 0 | 4 | false | launcher.mbt:970:7-982:2 |
| progress_line | percent | 100 | 100 | 8 | 100 | progress.mbt:82:3 |
| quoted_command_line | i | 0 | 3 | 20 | 0, 1, 2, 3 | launcher.mbt:746:3 |
| redirect_launch | <ret> | -1 | -1 | 8 | -1 | runtime/proc.mbt:393:1-464:2 |
| resolve_imports | <ret> | 0 | 0 | 5 | 0 | runtime/mapper.mbt:339:1-399:2 |
| run_entry_point | <ret> | -1 | 0 | 8 | -1, 0 | runtime/entry.mbt:77:1-104:2 |
| tl_get_lib_attr | <ret> | -2147467261 | -2147024882 | 8 | -2147024882, -2147467261 | runtime/oleaut.mbt:278:5-307:2 |
| unregister_here | <ret> | 0 | 0 | 8 | false | runtime/oleaut.mbt:563:1-586:2 |
| windows_exe_path | size | 1024 | 1024 | 36 | 1024 | launcher.mbt:105:3 |
| Vfs::delete_file | <ret> | 0 | 0 | 4 | false | runtime/vfs.mbt:982:5-991:2 |
| Vfs::import_blob | <ret> | 0 | 0 | 5 | false | runtime/vfs_io.mbt:202:5-423:2 |
| Vfs::rename_file | <ret> | 0 | 0 | 8 | false | runtime/vfs.mbt:995:5-1020:2 |
| emit_wide_string | <ret> | 87 | 234 | 8 | 234, 87 | runtime/registry_api.mbt:155:1-169:2 |
| has_pe_signature | <ret> | 0 | 0 | 8 | false | pe.mbt:40:1-49:2 |
| is_forwarder_rva | <ret> | 0 | 1 | 8 | false, true | runtime/exports.mbt:49:1-55:2 |
| is_launcher_auto | <ret> | 0 | 0 | 4 | false | launcher_fetch.mbt:75:1-81:2 |
| is_native_target | <ret> | 0 | 1 | 3 | true, false | launcher.mbt:14:5-16:2 |
| is_one_of_our_thunks | i | 0 | 64 | 69 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | runtime/fallback.mbt:45:3 |
| iso8601_utc | epoch_secs | 0 | 4294967 | 5 | 4294967, 0 | LunaPack.mbt:875:3 |
| lp_mapped_attach | <ret> | 0 | 0 | 5 | 0 | runtime/mapper.mbt:612:5-615:2 |
| lp_mapped_detach | <ret> | 0 | 0 | 5 | 0 | runtime/mapper.mbt:636:5-639:2 |
| lp_patch_crt_iat | <ret> | 0 | 0 | 1 | 0 | runtime/iat.mbt:157:5-159:2 |
| lp_typelib_stats | <ret> | -1 | -1 | 8 | -1 | runtime/oleaut.mbt:758:5-773:2 |
| lp_unregister_eh | <ret> | 0 | 0 | 5 | 0 | runtime/pe_features.mbt:241:5-249:2 |
| lp_virt_add_file | <ret> | 0 | 0 | 8 | 0 | runtime/thunks.mbt:1339:5-1344:2 |
| lz4_compress_frame | pos | 0 | 0 | 13 | 0 | lz4.mbt:418:3 |
| set_pe_subsystem | <ret> | 0 | 0 | 8 | false | pe.mbt:513:11-536:2 |
| stdin_is_console | <ret> | 0 | 0 | 1 | false | launcher.mbt:325:1-327:2 |
| tl_get_type_info | <ret> | -2147467263 | -2147467261 | 8 | -2147467263, -2147467261 | runtime/oleaut.mbt:365:5-373:2 |
| apply_relocations | <ret> | 4 | 4 | 8 | 4 | runtime/mapper.mbt:297:1-336:2 |
| ask_install_or_run | left | 15 | 15 | 1 | 15 | launcher.mbt:550:3 |
| block_starts_with | <ret> | 0 | 0 | 8 | false | integrity.mbt:170:1-183:2 |
| count_thunk_slots | <ret> | -1 | -1 | 5 | -1 | runtime/fallback.mbt:59:1-116:2 |
| has_tls_directory | <ret> | 1 | 1 | 1 | true | runtime/pe_features.mbt:71:1-74:2 |
| hkdf_expand_sha512 | take | 1 | 32 | 61 | 1, 2, 5, 32, 12 | hkdf.mbt:37:5-41:6 |
| host_attach_image | <ret> | 0 | 0 | 5 | 0 | runtime/host_api.mbt:237:5-239:2 |
| host_image_export | <ret> | 0 | 0 | 8 | 0 | runtime/host_api.mbt:212:5-214:2 |
| install_iat_hooks | <ret> | 0 | 0 | 1 | 0 | runtime/iat.mbt:234:5-240:2 |
| lp_nt_create_file | <ret> | -1073741823 | -1073741823 | 8 | -1073741823 | runtime/ntdll.mbt:154:5-206:2 |
| lp_nt_read_file | written | 7 | 7 | 8 | 7 | runtime/ntdll.mbt:295:7 |
| lp_virt_add_alias | <ret> | 0 | 0 | 8 | 0 | runtime/thunks.mbt:1488:5-1491:2 |
| lz4_compress_block | room | 15 | 22 | 8 | 16, 17, 18, 19, 22, 15 | lz4.mbt:226:3 |
| patch_crt_modules | <ret> | 0 | 0 | 1 | 0 | runtime/iat.mbt:128:1-149:2 |
| pbkdf2_sha512 | iteration | 1 | 3 | 39 | 1, 2, 3 | hkdf.mbt:103:5 |
| reference_record_salt | i | 0 | 64 | 520 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | reference_test.mbt:64:3 |
| reference_record_salt | n | -1 | 5 | 8 | -1, 0, 1, 2, 5 | reference_test.mbt:69:3 |
| resolve_forwarder | <ret> | 0 | 0 | 8 | 0 | runtime/exports.mbt:182:1-206:2 |
| split_search_path | start | 0 | 17 | 7 | 0, 1, 4, 17 | runtime/vfs.mbt:288:3 |
| tl_get_type_info_type | i | -1 | 0 | 6 | -1, 0 | runtime/oleaut.mbt:265:7 |
| verify_extracted_dir | ok | 1 | 1 | 8 | true | unpack.mbt:824:3 |
| write_module_path | <ret> | 0 | 5 | 8 | 0, 1, 2, 5 | runtime/thunks.mbt:1245:1-1259:2 |
| ask_install_or_run | <ret> | 0 | 0 | 1 | false | launcher.mbt:569:1-571:2 |
| build_child_env | src_wide | 0 | 1 | 8 | false, true | runtime/proc.mbt:195:5 |
| bundle_with_files | single | 0 | 1 | 24 | false, true | pack.mbt:471:3 |
| delay_import_count | <ret> | 0 | 0 | 1 | 0 | runtime/pe_features.mbt:41:1-67:2 |
| eligible_for_patch | <ret> | 0 | 1 | 8 | true, false | runtime/iat.mbt:169:1-197:2 |
| followable_program | <ret> | 1 | 1 | 4 | true | runtime/proc.mbt:375:1-387:2 |
| is_integrity_block | <ret> | 0 | 0 | 5 | false | integrity.mbt:187:5-189:2 |
| lp_set_module_path | <ret> | -1 | 0 | 8 | 0, -1 | runtime/mapper.mbt:624:5-630:2 |
| lz4_write_sequence | <ret> | 0 | 2 | 8 | 0, 2 | lz4.mbt:160:1-212:2 |
| new_typelib_object | <ret> | 0 | 0 | 1 | 0 | runtime/oleaut.mbt:152:1-164:2 |
| ordinal_from_thunk | <ret> | 0 | 65535 | 5 | 65535, 0, 1, 2, 5 | runtime/exports.mbt:22:1-24:2 |
| studio_arguments | has_cli | 0 | 0 | 4 | false | studio.mbt:75:3 |
| thunk_load_reg_typelib | i | 0 | 0 | 6 | 0 | runtime/oleaut.mbt:642:3 |
| thunk_load_typelib | <ret> | -2147467261 | -2147467261 | 2 | -2147467261 | runtime/oleaut.mbt:505:5-517:2 |
| tl_query_interface | <ret> | -2147467262 | -2147467261 | 8 | -2147467262, -2147467261 | runtime/oleaut.mbt:189:5-211:2 |
| tl_release_tl_attr | <ret> | 0 | 0 | 8 | 0 | runtime/oleaut.mbt:465:5-471:2 |
| write_entries | done_bytes | 0 | 0 | 8 | 0 | unpack.mbt:585:3 |
| apply_protections | protect | 64 | 64 | 320 | 64 | runtime/mapper.mbt:422:7-430:8 |
| license_has_feature | <ret> | 0 | 0 | 4 | false | license.mbt:370:5-375:2 |
| load_image_from_vfs | <ret> | 0 | 0 | 8 | 0 | runtime/thunks.mbt:1124:1-1156:2 |
| patch_loaded_module | <ret> | 0 | 0 | 5 | 0 | runtime/iat.mbt:247:1-253:2 |
| pbkdf2_sha512 | block_index | 1 | 2 | 35 | 1, 2 | hkdf.mbt:88:3 |
| synthetic_pe_features | opt | 152 | 152 | 1 | 152 | runtime/runtime_wbtest.mbt:668:3 |
| thunk_reg_enum_value_w | st | 234 | 234 | 8 | 234 | runtime/registry_api.mbt:414:7 |
| bootstrap_configured | <ret> | 0 | 0 | 1 | false | runtime/proc.mbt:295:1-297:2 |
| export_by_name_depth | <ret> | 0 | 0 | 8 | 0 | runtime/exports.mbt:127:1-158:2 |
| gzip_decompress_into | <ret> | -1 | 0 | 8 | -1, 0 | compress.mbt:99:1-137:2 |
| hkdf_expand_sha512 | counter | 1 | 2 | 147 | 1, 2 | hkdf.mbt:29:3 |
| hkdf_expand_sha512 | written | 0 | 32 | 147 | 0, 1, 2, 5, 32, 12 | hkdf.mbt:28:3 |
| is_one_of_our_thunks | <ret> | 0 | 1 | 5 | true, false | runtime/fallback.mbt:43:1-54:2 |
| lp_get_tls_callbacks | <ret> | 0 | 0 | 5 | 0 | runtime/pe_features.mbt:182:5-204:2 |
| lz4_decompress_frame | <ret> | -1 | 0 | 8 | -1, 0 | lz4.mbt:457:5-539:2 |
| own_console_at_start | <ret> | 0 | 0 | 2 | false | launcher.mbt:354:1-368:2 |
| own_console_at_start | slots | 16 | 16 | 9 | 16 | launcher.mbt:355:3 |
| thunk_load_reg_typelib | obj | 0 | 0 | 6 | 0 | runtime/oleaut.mbt:648:7 |
| tl_get_documentation | <ret> | -2147467263 | -2147467263 | 8 | -2147467263 | runtime/oleaut.mbt:393:5-411:2 |
| verify_extracted_dir | <ret> | 1 | 1 | 8 | true | unpack.mbt:816:11-853:2 |
| verify_extracted_md5 | <ret> | 0 | 0 | 4 | 0 | unpack.mbt:680:7-710:2 |
| is_protected_key_file | <ret> | 0 | 0 | 4 | false | keystore.mbt:269:11-286:2 |
| lp_set_bootstrap_path | <ret> | 0 | 0 | 5 | 0 | runtime/proc.mbt:530:5-555:2 |
| lp_virt_set_temp_path | <ret> | 0 | 0 | 5 | 0 | runtime/thunks.mbt:1066:5-1070:2 |
| resolve_delay_imports | <ret> | 0 | 0 | 5 | 0 | runtime/pe_features.mbt:94:1-174:2 |
| thunk_load_typelib_ex | <ret> | -2147467261 | -2147467261 | 2 | -2147467261 | runtime/oleaut.mbt:475:5-501:2 |
| tl_get_type_info_type | <ret> | -2147467261 | -2147352565 | 6 | -2147352565, -2147467261 | runtime/oleaut.mbt:259:5-274:2 |
| verify_package_digest | <ret> | 0 | 0 | 8 | false | signature.mbt:204:11-218:2 |
| console_take_key_press | <ret> | 0 | 0 | 5 | false | launcher.mbt:409:1-426:2 |
| console_take_key_press | slots | 16 | 16 | 5 | 16 | launcher.mbt:410:3 |
| lp_create_process_a | launched | -1 | -1 | 8 | -1 | runtime/proc.mbt:513:5-515:6 |
| lp_create_process_w | launched | -1 | -1 | 8 | -1 | runtime/proc.mbt:483:5-485:6 |
| lp_virt_fallback_audit | <ret> | -1 | -1 | 8 | -1 | runtime/fallback.mbt:126:5-156:2 |
| patch_imports_filtered | <ret> | 0 | 0 | 8 | 0 | runtime/iat.mbt:35:1-114:2 |
| resolve_import_ordinal | <ret> | 0 | 0 | 8 | 0 | runtime/exports.mbt:211:1-213:2 |
| thunk_get_proc_address | <ret> | 0 | 0 | 8 | 0 | runtime/thunks.mbt:1076:5-1114:2 |
| thunk_load_reg_typelib | <ret> | -2147467261 | -2147024882 | 8 | -2147024882, -2147467261 | runtime/oleaut.mbt:627:5-659:2 |
| thunk_reg_delete_key_a | <ret> | 0 | 0 | 8 | 0 | runtime/registry_api.mbt:341:5-352:2 |
| thunk_reg_delete_key_w | <ret> | 0 | 0 | 8 | 0 | runtime/registry_api.mbt:325:5-337:2 |
| thunk_reg_enum_value_w | <ret> | 234 | 234 | 8 | 234 | runtime/registry_api.mbt:400:5-427:2 |
| tl_get_type_info_count | <ret> | -2147467261 | -2147467261 | 2 | -2147467261 | runtime/oleaut.mbt:244:5-255:2 |
| verify_extracted_dir | checked | 0 | 0 | 8 | 0 | unpack.mbt:825:3 |
| verify_extracted_md5 | checked | 0 | 0 | 4 | 0 | unpack.mbt:682:3 |
| VirtualRegistry::info | max_key | 0 | 0 | 5 | 0 | runtime/registry.mbt:535:7 |
| bundle_with_files | icon_copied | 0 | 0 | 24 | false | pack.mbt:503:3 |
| cache_matches_reporting | <ret> | 1 | 1 | 8 | true | launcher.mbt:937:7-962:2 |
| cache_matches_reporting | index | 0 | 0 | 16 | 0 | launcher.mbt:944:3 |
| export_by_ordinal_depth | <ret> | 0 | 0 | 8 | 0 | runtime/exports.mbt:97:1-123:2 |
| lp_virt_lifecycle_stats | <ret> | -1 | -1 | 8 | -1 | runtime/mapper.mbt:648:5-666:2 |
| lp_virt_post_completion | <ret> | 0 | 0 | 8 | 0 | runtime/thunks.mbt:1497:5-1504:2 |
| parse_startup_args | no_virtual | 0 | 0 | 4 | false | studio/backend/core/startup.mbt:98:3 |
| thunk_load_library_a | from_vfs | 0 | 0 | 5 | 0 | runtime/thunks.mbt:1166:3 |
| thunk_load_library_w | from_vfs | 0 | 0 | 5 | 0 | runtime/thunks.mbt:1182:3 |
| VirtualRegistry::info | max_data | 0 | 0 | 5 | 0 | runtime/registry.mbt:547:7 |
| VirtualRegistry::info | max_name | 0 | 0 | 5 | 0 | runtime/registry.mbt:541:7 |
| synthetic_pe_features | dir_base | 264 | 264 | 1 | 264 | runtime/runtime_wbtest.mbt:675:3 |
| thunk_reg_delete_value_w | <ret> | 0 | 0 | 8 | 0 | runtime/registry_api.mbt:356:5-366:2 |
| tl_get_type_info_of_guid | <ret> | -2147467263 | -2147467261 | 8 | -2147467263, -2147467261 | runtime/oleaut.mbt:377:5-389:2 |
| verify_package_signature | <ret> | 0 | 0 | 8 | false | signature.mbt:168:11-197:2 |
| build_child_env | inherited_owned | 0 | 0 | 8 | false | runtime/proc.mbt:192:3 |
| lp_import_inherited_state | <ret> | 1 | 1 | 1 | 1 | runtime/proc.mbt:565:5-597:2 |
| starts_with_ignoring_case | <ret> | 0 | 0 | 8 | false | deps.mbt:226:1-240:2 |
| verify_extracted_md5 | mismatches | 0 | 0 | 4 | 0 | unpack.mbt:681:3 |
| VirtualRegistry::close_key | <ret> | 0 | 0 | 5 | false | runtime/registry.mbt:346:5-352:2 |
| VirtualRegistry::set_value | <ret> | 0 | 0 | 8 | false | runtime/registry.mbt:319:5-335:2 |
| thunk_load_library_ex_a | from_vfs | 0 | 0 | 8 | 0 | runtime/thunks.mbt:1199:3 |
| thunk_load_library_ex_w | from_vfs | 0 | 0 | 8 | 0 | runtime/thunks.mbt:1216:3 |
| try_launch_self_extracting | <ret> | 0 | 0 | 1 | false | launcher.mbt:1188:11-1320:2 |
| VirtualRegistry::delete_key | <ret> | 0 | 0 | 8 | false | runtime/registry.mbt:565:5-594:2 |
| bundle_with_files | self_extracting | 0 | 1 | 40 | true, false | pack.mbt:552:3 |
| thunk_load_reg_typelib | want_major | 65535 | 65535 | 6 | 65535 | runtime/oleaut.mbt:640:3 |
| thunk_load_reg_typelib | want_minor | 65535 | 65535 | 6 | 65535 | runtime/oleaut.mbt:641:3 |
| cache_matches_reporting | done_bytes | 0 | 0 | 16 | 0 | launcher.mbt:943:3 |
| is_integrity_block_encrypted | <ret> | 0 | 0 | 5 | false | integrity.mbt:193:5-195:2 |
| VirtualRegistry::delete_value | <ret> | 0 | 0 | 8 | false | runtime/registry.mbt:597:5-613:2 |

### 6.3 Abstract may-ranges (L2)

These intervals are the abstract interpreter's fixpoint approximation at widening, not observed samples; they cover the whole input abstraction and therefore over-approximate.

| Function | Variable | May-range | Observations |
| --- | --- | --- | --- |
| at | i | [0, 1000001] | 6 |
| cut | i | [-2147483648, 2147483647] | 2 |
| le32 | i | [0, 4] | 12 |
| le32 | v | [0, 0] | 2 |
| pad2 | n | [-2147483648, 2147483647] | 1 |
| pad4 | n | [-2147483648, 2147483647] | 1 |
| cut | end | [-2147483648, 2147483647] | 1 |
| le32 | at | [-2147483648, 2147483647] | 2 |
| put16 | v | [-2147483648, 2147483647] | 2 |
| put32 | v | [-2147483648, 2147483647] | 2 |
| put | off | [-2147483648, 2147483647] | 2 |
| shr32 | n | [-2147483648, 2147483647] | 2 |
| tlw_8 | v | [-2147483648, 2147483647] | 1 |
| at | count | [-2147483648, 2147483647] | 1 |
| at | start | [-2147483648, 2147483647] | 1 |
| ed_mul | i | [-1, 255] | 6 |
| i64_at | i | [-1, 7] | 12 |
| i64_at | v | [0, 0] | 2 |
| le_u64 | i | [-1, 7] | 6 |
| le_u64 | v | [0, 0] | 1 |
| rotl32 | n | [-2147483648, 2147483647] | 2 |
| rotr32 | n | [-2147483648, 2147483647] | 2 |
| rotr64 | n | [-2147483648, 2147483647] | 2 |
| tl_hex | i | [-2147483648, 2147483646] | 7 |
| tl_hex | v | [-2147483648, 2147483647] | 2 |
| tlw_16 | v | [-2147483648, 2147483647] | 1 |
| tlw_32 | v | [-2147483648, 2147483647] | 1 |
| u64_at | i | [-1, 7] | 6 |
| u64_at | v | [0, 0] | 1 |
| x25519 | t | [-1, 254] | 6 |
| arr_has | i | [0, 1000001] | 6 |
| cut | start | [-2147483648, 2147483647] | 1 |
| decimal | n | [0, 0] | 1 |
| i64_at | at | [-2147483648, 2147483647] | 2 |
| le64_of | i | [0, 8] | 6 |
| put16 | off | [-2147483648, 2147483647] | 2 |
| put32 | off | [-2147483648, 2147483647] | 1 |
| tlw_8 | off | [-2147483648, 2147483647] | 1 |
| u64_at | at | [-2147483648, 2147483647] | 1 |
| ascii_at | i | [0, 1000001] | 12 |
| build_pe | i | [0, 1000001] | 12 |
| bytes_at | i | [0, 1000001] | 7 |
| char_str | i | [-2147483648, 2147483647] | 2 |
| ed_clamp | i | [0, 32] | 6 |
| ed_slice | i | [-2147483648, 2147483647] | 8 |
| fit_line | w | [1, 2147483647] | 2 |
| hex_char | n | [-2147483648, 2147483647] | 2 |
| img_cstr | i | [0, 1000001] | 6 |
| is_ascii | i | [0, 1000001] | 6 |
| is_magic | i | [0, 8] | 6 |
| le_u16 | off | [-2147483648, 2147483647] | 1 |
| le_u32 | off | [-2147483648, 2147483647] | 1 |
| le_u64 | off | [-2147483648, 2147483647] | 1 |
| parse_pe | i | [0, 1000001] | 7 |
| pe_put16 | v | [-2147483648, 2147483647] | 2 |
| pe_put32 | v | [-2147483648, 2147483647] | 2 |
| same_hex | i | [0, 1000001] | 6 |
| slice_of | i | [-2147483648, 2147483647] | 2 |
| str_take | n | [-2147483648, 2147483647] | 1 |
| tl_i32 | off | [-2147483648, 2147483647] | 1 |
| tl_u16 | off | [-2147483648, 2147483647] | 1 |
| tl_u32 | off | [-2147483648, 2147483647] | 1 |
| tlw_16 | off | [-2147483648, 2147483647] | 1 |
| tlw_32 | off | [-2147483648, 2147483647] | 1 |
| tlw_guid | i | [0, 8] | 12 |
| utf16_z | lo | [56320, 57343] | 6 |
| xxh_rotl | n | [-2147483648, 2147483647] | 2 |
| xxhash32 | p | [-2147483648, 2147483647] | 11 |
| big_to_le | i | [0, 1000001] | 12 |
| build_pe | at | [564, 2147483647] | 21 |
| ed_decode | i | [0, 32] | 6 |
| ed_encode | i | [0, 32] | 6 |
| entry_aad | n | [-2147483648, 2147483647] | 1 |
| env_get | cap | [8192, 8192] | 1 |
| hex_bytes | i | [0, 1000002] | 6 |
| hex_digit | n | [-2147483648, 2147483647] | 1 |
| hex_equal | i | [0, 1000001] | 6 |
| is_magic | at | [-2147483648, 2147483647] | 1 |
| same_name | i | [0, 1000001] | 6 |
| slice_of | to | [-2147483648, 2147483647] | 1 |
| string_in | i | [0, 1000001] | 6 |
| tl_guid | off | [-2147483648, 2147483647] | 1 |
| tlw_ascii | i | [0, 1000001] | 12 |
| tlw_guid | d1 | [-2147483648, 2147483647] | 2 |
| tlw_guid | d2 | [-2147483648, 2147483647] | 2 |
| tlw_guid | d3 | [-2147483648, 2147483647] | 2 |
| unit_char | v | [-2147483648, 2147483647] | 1 |
| with_byte | i | [0, 1000001] | 6 |
| zip_u16 | off | [-2147483648, 2147483647] | 1 |
| zip_u32 | off | [-2147483648, 2147483647] | 1 |
| ascii_at | max | [-2147483648, 2147483647] | 2 |
| block_part | i | [-2147483648, 2147483647] | 8 |
| build_pe | opt | [88, 88] | 1 |
| ed_slice | end | [-2147483648, 2147483647] | 2 |
| flag_pairs | i | [1, 1000003] | 25 |
| guid_bytes | i | [1, 37] | 7 |
| i64_to_le8 | i | [0, 8] | 7 |
| key_header | i | [0, 1000001] | 36 |
| key_header | n | [-2147483648, 2147483647] | 2 |
| le8_to_i64 | i | [0, 8] | 6 |
| le8_to_i64 | v | [0, 0] | 1 |
| lower_byte | b | [0, 255] | 1 |
| md5_rotl32 | n | [-2147483648, 2147483647] | 1 |
| parse_msft | i | [0, 1000001] | 7 |
| pe_put16 | off | [-2147483648, 2147483647] | 2 |
| pe_put32 | off | [-2147483648, 2147483647] | 2 |
| peek_bytes | n | [-2147483648, 2147483647] | 1 |
| poke_bytes | n | [-2147483648, 2147483647] | 1 |
| repetitive | i | [0, 1000001] | 6 |
| repetitive | n | [-2147483648, 2147483647] | 1 |
| sha256_hex | i | [0, 1000001] | 7 |
| sha256_hex | j | [0, 8] | 7 |
| sha256_hex | s | [0, 4] | 30 |
| sha256_hex | t | [0, 64] | 100 |
| text_lines | i | [0, 1000001] | 7 |
| tlw_guid | off | [-2147483648, 2147483647] | 2 |
| verify | index | [0, 1000001] | 6 |
| wide_units | n | [0, 1000001] | 6 |
| xxhash32 | end | [-2147483648, 2147483647] | 1 |
| Md5::finish | j | [0, 8] | 6 |
| Md5::update | i | [0, 1000001] | 6 |
| big_from_le | i | [0, 1000001] | 6 |
| bytes_slice | n | [-2147483648, 2147483647] | 1 |
| dir_entries | i | [0, 1000001] | 7 |
| do_info | total | [0, 0] | 1 |
| hex_char_of | n | [-2147483648, 2147483647] | 1 |
| hmac_sha512 | i | [0, 1000001] | 12 |
| is_all_zero | i | [0, 1000001] | 6 |
| json_escape | i | [0, 1000001] | 6 |
| le64_of | value | [-2147483648, 2147483647] | 1 |
| nibble_char | v | [-2147483648, 2147483647] | 1 |
| noise_bytes | i | [0, 1000004] | 11 |
| noise_bytes | j | [0, 64] | 12 |
| noise_bytes | n | [-2147483648, 2147483647] | 1 |
| parse_flags | i | [-2147483648, 2147483647] | 50 |
| read_le32 | pos | [-2147483648, 2147483647] | 1 |
| record_salt | i | [0, 1000001] | 6 |
| record_salt | n | [-2147483648, 2147483647] | 1 |
| rva_to_file | i | [0, 1000001] | 6 |
| slice_of | from | [-2147483648, 2147483647] | 1 |
| str_slice | end | [-2147483648, 2147483647] | 1 |
| tl_hex | digits | [-2147483648, 2147483647] | 2 |
| tl_name_at | at | [8, 2147483647] | 1 |
| tlw_ascii | off | [-2147483648, 2147483647] | 2 |
| with_byte | pos | [-2147483648, 2147483647] | 1 |
| Vfs::resolve | i | [0, 0] | 1 |
| block_part | end | [-2147483648, 2147483647] | 2 |
| bytes_concat | i | [0, 1000001] | 6 |
| bytes_concat | j | [0, 1000001] | 6 |
| bytes_to_hex | i | [0, 1000001] | 6 |
| chacha20_xor | i | [0, 1000001] | 12 |
| clamp_scalar | i | [0, 32] | 6 |
| data_dir | index | [-2147483648, 2147483647] | 2 |
| decode_point | i | [0, 32] | 6 |
| do_info | stored | [0, 0] | 1 |
| ed_big_to_le | i | [0, 1000001] | 12 |
| ed_slice | start | [-2147483648, 2147483647] | 2 |
| exit_with | code | [-2147483648, 2147483647] | 2 |
| extract_icon | i | [0, 1000001] | 7 |
| fit_line | width | [-2147483648, 2147483647] | 2 |
| hex_to_bytes | i | [0, 1000001] | 6 |
| hex_value | code | [-2147483648, 2147483647] | 1 |
| host_exit | code | [-2147483648, 2147483647] | 1 |
| is_safe_path | i | [0, 1000001] | 6 |
| iso8601_utc | mm | [-59, 59] | 1 |
| iso8601_utc | ss | [-59, 59] | 1 |
| le32_at | offset | [-2147483648, 2147483647] | 1 |
| le8_for_test | i | [0, 8] | 6 |
| lookup_thunk | i | [0, 1000001] | 6 |
| lp_reg_stats | n | [6, 6] | 1 |
| md5_compress | k | [0, 64] | 28 |
| progress_bar | i | [0, 1000001] | 6 |
| progress_bar | p | [0, 100] | 1 |
| put_for_test | i | [0, 1000001] | 6 |
| random_bytes | i | [0, 1000008] | 6 |
| random_bytes | j | [0, 8] | 30 |
| sha256_hex | idx | [0, 8] | 6 |
| sha256_hex | off | [0, 1000064] | 6 |
| short_name | dot | [0, 0] | 1 |
| tl_name_at | rel | [-2147483648, 2147483647] | 1 |
| tl_res_child | e | [-2147483632, 2147483647] | 10 |
| tl_res_child | i | [0, 1000001] | 12 |
| tlw_library | co | [432, 432] | 1 |
| tlw_library | ti | [332, 332] | 1 |
| utf16_string | i | [0, 1000002] | 6 |
| with_text_at | i | [0, 1000001] | 12 |
| with_text_at | j | [0, 1000001] | 60 |
| write_wide | cap | [-2147483648, 2147483647] | 1 |
| xxhash32 | start | [-2147483648, 2147483647] | 1 |
| Md5::finish | off | [0, 1000064] | 6 |
| append_file | off | [0, 0] | 1 |
| blob_push_u32 | v | [-2147483648, 2147483647] | 1 |
| build_pe | pe_off | [64, 64] | 1 |
| build_test_pe | r | [512, 512] | 1 |
| bytes_slice | end | [-2147483648, 2147483647] | 1 |
| bytes_write | off | [-2147483648, 2147483647] | 1 |
| chacha20_xor | at | [0, 0] | 1 |
| dir_entry | index | [-2147483648, 2147483647] | 2 |
| entry_aad | index | [-2147483648, 2147483647] | 1 |
| entry_key | index | [-2147483648, 2147483647] | 1 |
| gzip_inflate | to | [-2147483648, 2147483647] | 2 |
| has_key_press | i | [0, 1000001] | 6 |
| has_marker_at | i | [0, 8] | 6 |
| lp_virt_stats | n | [6, 13] | 1 |
| number_at | start | [-2147483648, 2147483647] | 1 |
| ordinal_thunk | i | [0, 1000001] | 12 |
| parse_decimal | i | [0, 1000001] | 12 |
| parse_decimal | v | [0, 0] | 1 |
| parse_msft | kind | [0, 15] | 6 |
| pbkdf2_sha512 | i | [0, 1000001] | 210 |
| proc_poke_u32 | v | [-2147483648, 2147483647] | 1 |
| pseudo_random | i | [0, 1000001] | 6 |
| pseudo_random | n | [-2147483648, 2147483647] | 1 |
| put_for_test | at | [-2147483648, 2147483647] | 1 |
| quarter_round | a | [-2147483648, 2147483647] | 2 |
| quarter_round | b | [-2147483648, 2147483647] | 2 |
| quarter_round | c | [-2147483648, 2147483647] | 2 |
| quarter_round | d | [-2147483648, 2147483647] | 2 |
| reference_aad | i | [0, 1000001] | 6 |
| reference_aad | n | [-2147483648, 2147483647] | 1 |
| sha256_hex | byte | [0, 255] | 25 |
| split_program | i | [0, 1000005] | 17 |
| str_slice | start | [-2147483648, 2147483647] | 1 |
| tl_is_name | hash | [-2147483648, 2147483647] | 1 |
| tl_res_child | id | [-2147483648, 2147483647] | 2 |
| tl_string_at | at | [0, 2147483647] | 1 |
| tlw_library | str | [648, 648] | 1 |
| trim_line | start | [0, 1000001] | 6 |
| with_byte | value | [0, 255] | 1 |
| Md5::finish | byte | [0, 255] | 10 |
| Sha512::finish | b | [-1, 7] | 42 |
| Sha512::finish | j | [-1, 8] | 12 |
| Sha512::update | i | [0, 1000001] | 6 |
| Vfs::seek | method | [-2147483648, 2147483647] | 1 |
| big_to_le | length | [-2147483648, 2147483647] | 2 |
| block_part | start | [-2147483648, 2147483647] | 2 |
| chacha20_block | i | [0, 16] | 18 |
| dir_entries | name | [0, 2147483647] | 6 |
| download_to | done | [0, 0] | 1 |
| download_to | last | [-1, -1] | 1 |
| ed_big_from_le | i | [0, 1000001] | 6 |
| export_address | i | [0, 1000001] | 6 |
| gzip_inflate | pos | [0, 0] | 2 |
| has_marker_at | at | [-2147483648, 2147483647] | 1 |
| hive_dword | value | [-2147483648, 2147483647] | 1 |
| le8_to_i64 | start | [-2147483648, 2147483647] | 1 |
| lp_map_image | len | [-2147483648, 2147483647] | 1 |
| lp_reg_log_get | i | [-2147483648, 2147483647] | 1 |
| lp_reg_stats | cap | [-2147483648, 2147483647] | 1 |
| md5_compress | off | [-2147483648, 2147483647] | 2 |
| nibble_char | code | [-2147483600, 2147483647] | 1 |
| nt_disposition | d | [-2147483648, 2147483647] | 1 |
| open_entry | index | [-2147483648, 2147483647] | 1 |
| seal_entry | index | [-2147483648, 2147483647] | 1 |
| split_features | i | [0, 1000001] | 7 |
| split_segments | i | [0, 1000001] | 7 |
| synthetic_pe | opt | [152, 152] | 1 |
| synthetic_pe | sec | [392, 392] | 1 |
| text_lines | start | [0, 1000001] | 7 |
| tl_name_at | table | [-2147483648, 2147483647] | 1 |
| tl_res_child | dir | [-2147483648, 2147483647] | 2 |
| tl_res_first | dir | [-2147483648, 2147483647] | 1 |
| tl_string_at | rel | [-2147483648, 2147483647] | 1 |
| tlw_library | guid | [532, 532] | 1 |
| tlw_library | name | [580, 580] | 1 |
| tlw_library | size | [676, 676] | 1 |
| truncate_bytes | i | [0, 1000001] | 6 |
| typelib_vtable | i | [0, 1000001] | 6 |
| wide_exact | units | [0, 1073741823] | 1 |
| with_text_at | pos | [-2147483648, 2147483647] | 1 |
| zero_bytes | count | [-2147483648, 2147483647] | 1 |
| Vfs::read | max_len | [-2147483648, 2147483647] | 1 |
| append_file | chunk | [1048576, 1048576] | 1 |
| build_pe | data_off | [512, 512] | 1 |
| build_pe | dir_size | [20, 2147483647] | 1 |
| build_pe | name_len | [0, 0] | 1 |
| build_pe | rva_base | [4096, 4096] | 1 |
| build_test_pe | dir | [200, 200] | 1 |
| build_test_pe | opt | [88, 88] | 1 |
| build_test_pe | sec | [328, 328] | 1 |
| bytes_slice | start | [-2147483648, 2147483647] | 1 |
| entry_nonce | index | [-2147483648, 2147483647] | 1 |
| forwarder_parts | i | [0, 1000001] | 6 |
| gzip_inflate | from | [-2147483648, 2147483647] | 2 |
| gzip_inflate | size | [-2147483648, 2147483647] | 2 |
| hmac_sha512 | block | [128, 128] | 1 |
| load_secret_key | i | [0, 1000001] | 24 |
| lp_proc_stats | cap | [-2147483648, 2147483647] | 1 |
| lp_register_eh | ok | [0, 255] | 1 |
| lp_vfs_export | cap | [-2147483648, 2147483647] | 1 |
| lp_vfs_import | len | [-2147483648, 2147483647] | 1 |
| lp_virt_stats | cap | [-2147483648, 2147483647] | 1 |
| map_image_bytes | i | [0, 1000001] | 6 |
| parse_flags | start | [-2147483648, 2147483647] | 2 |
| read_from | max_len | [-2147483648, 2147483647] | 1 |
| record_salt | index | [-2147483648, 2147483647] | 1 |
| resolve_imports | d | [0, 256] | 6 |
| resolve_imports | i | [0, 1000001] | 30 |
| run_bundle | seeded | [0, 1000001] | 6 |
| sha512_compress | b | [0, 8] | 60 |
| sha512_compress | t | [0, 80] | 36 |
| sha512_compress | v | [0, 0] | 10 |
| tl_find_name | hash | [-2147483648, 2147483647] | 1 |
| tl_res_child | base | [-2147483648, 2147483647] | 2 |
| tl_res_first | base | [-2147483648, 2147483647] | 1 |
| virtual_to_json | i | [0, 1000001] | 6 |
| virtual_to_json | j | [0, 1000001] | 6 |
| wide_terminated | i | [0, 1000001] | 7 |
| Poly1305::finish | i | [0, 1000001] | 6 |
| Poly1305::update | i | [0, 1000001] | 18 |
| Poly1305::update | k | [0, 16] | 18 |
| Sha512::finish | off | [0, 1000128] | 6 |
| build_pe | sec_table | [328, 328] | 1 |
| dir_entries | target | [0, 2147483647] | 6 |
| hkdf_sha512 | length | [-2147483648, 2147483647] | 1 |
| is_safe_path | start | [0, 1000001] | 6 |
| lp_reg_log_get | cap | [-2147483648, 2147483647] | 1 |
| lp_typelib_stats | n | [4, 4] | 1 |
| manifest_to_json | i | [0, 1000001] | 6 |
| nt_from_win32 | code | [-2147483648, 2147483647] | 1 |
| open_download | hops | [0, 6] | 6 |
| pbkdf2_sha512 | take | [-2147483648, 2147483647] | 5 |
| progress_bar | width | [-2147483648, 2147483647] | 1 |
| pseudo_random | seed | [-2147483648, 2147483647] | 1 |
| random_bytes | count | [-2147483648, 2147483647] | 1 |
| split_program | rest | [0, 1000001] | 1 |
| tl_string_at | table | [-2147483648, 2147483647] | 1 |
| tlw_library | segdir | [92, 92] | 1 |
| wants_write | access | [-2147483648, 2147483647] | 1 |
| BlobReader::bytes | n | [-2147483648, 2147483647] | 1 |
| Poly1305::finish | g0 | [0, 67108863] | 2 |
| Poly1305::finish | g1 | [0, 67108863] | 2 |
| Poly1305::finish | g2 | [0, 67108863] | 2 |
| Poly1305::finish | g3 | [0, 67108863] | 2 |
| Poly1305::update | at | [0, 0] | 1 |
| Vfs::set_meta | attrs | [-2147483648, 2147483647] | 1 |
| apply_protections | i | [0, 1000001] | 6 |
| apply_relocations | j | [0, 1000001] | 12 |
| block_starts_with | i | [0, 1000001] | 12 |
| build_pe | delay_size | [32, 2147483647] | 1 |
| bundled_arguments | i | [1, 1000001] | 7 |
| compressible_text | i | [0, 200] | 14 |
| count_thunk_slots | i | [0, 4096] | 12 |
| ed_big_to_le | length | [-2147483648, 2147483647] | 2 |
| entry_payload | index | [-2147483648, 2147483647] | 2 |
| forwarder_parts | dot | [-1, 1000000] | 6 |
| has_key_press | count | [-2147483648, 2147483647] | 1 |
| lp_unregister_eh | ok | [0, 255] | 1 |
| lp_virt_get_reg | cap | [-2147483648, 2147483647] | 1 |
| lp_virt_set_reg | len | [-2147483648, 2147483647] | 1 |
| lp_virt_set_reg | typ | [-2147483648, 2147483647] | 1 |
| new_reg_seed | number | [-2147483648, 2147483647] | 1 |
| normalize_key | start | [0, 1000001] | 6 |
| own_module_path | cap | [32768, 32768] | 1 |
| parse_decimal | value | [0, 0] | 1 |
| patch_crt_modules | i | [0, 1000001] | 6 |
| patch_slot | ptr_size | [-2147483648, 2147483647] | 2 |
| progress_line | width | [-2147483648, 2147483647] | 1 |
| pseudo_random | state | [0, 2147483647] | 5 |
| reference_aad | index | [-2147483648, 2147483647] | 1 |
| seed_payload | number | [-2147483648, 2147483647] | 1 |
| sha512_compress | off | [-2147483648, 2147483647] | 2 |
| split_program | start | [0, 1000001] | 2 |
| split_search_path | i | [0, 1000001] | 7 |
| thunk_read_file | len | [-2147483648, 2147483647] | 1 |
| wide_exact | byte_len | [-2147483648, 2147483647] | 1 |
| wide_from_bytes | off | [-2147483648, 2147483647] | 1 |
| write_entries | index | [0, 1000001] | 6 |
| write_module_path | n | [2, 2147483647] | 1 |
| Md5::finish | byte_idx | [0, 4] | 12 |
| Vfs::read_at | max_len | [-2147483648, 2147483647] | 1 |
| chacha20_block | round | [0, 10] | 6 |
| delay_import_count | n | [0, 1000001] | 6 |
| hkdf_expand_sha512 | i | [0, 1000001] | 30 |
| host_seed_reg | number | [-2147483648, 2147483647] | 1 |
| lp_typelib_stats | cap | [-2147483648, 2147483647] | 1 |
| lp_virt_add_file | len | [-2147483648, 2147483647] | 1 |
| lz4_compress_block | m | [-2147483648, 2147483634] | 4 |
| lz4_compress_block | n | [-2147483648, 2147483647] | 1 |
| lz4_compress_frame | i | [0, 1000001] | 42 |
| lz4_write_sequence | i | [0, 1000001] | 12 |
| lz4_write_sequence | p | [-2147483647, 2147483647] | 22 |
| nt_emit_value | length | [-2147483648, 2147483647] | 1 |
| pbkdf2_sha512 | length | [-2147483648, 2147483647] | 1 |
| progress_bar | percent | [-2147483648, 2147483647] | 1 |
| set_permissions | mode | [-2147483648, 2147483647] | 1 |
| split_features | start | [0, 1000001] | 7 |
| thunk_write_file | len | [-2147483648, 2147483647] | 1 |
| tl_res_child | dir_rel | [-2147483648, 2147483647] | 2 |
| tl_res_first | dir_rel | [-2147483648, 2147483647] | 1 |
| total_bytes_of | total | [0, 0] | 1 |
| truncate_bytes | count | [-2147483648, 2147483647] | 1 |
| verify_entries | index | [0, 1000001] | 6 |
| Vfs::create_file | disp | [-2147483648, 2147483647] | 1 |
| Vfs::search_virtual | i | [0, 1000001] | 6 |
| apply_relocations | typ | [0, 15] | 10 |
| archive_for_test | tail | [-2147483648, 2147483647] | 1 |
| gzip_inflate | produced | [0, 0] | 2 |
| key_header | iterations | [-2147483648, 2147483647] | 2 |
| lp_nt_open_key | access | [-2147483648, 2147483647] | 1 |
| lz4_compress_block | ip | [-2147483648, 2147483647] | 5 |
| lz4_compress_block | op | [0, 0] | 1 |
| lz4_compress_frame | hc | [0, 255] | 1 |
| lz4_write_sequence | ll | [-2147483648, 15] | 2 |
| lz4_write_sequence | ml | [0, 15] | 2 |
| lz4_write_sequence | op | [-2147483648, 2147483647] | 2 |
| ordinal_thunk | ordinal | [-2147483648, 2147483647] | 2 |
| parse_flags | key_start | [0, 1000001] | 72 |
| pbkdf2_sha512 | written | [-2147483648, 2147483647] | 6 |
| quoted_command_line | i | [0, 1000001] | 6 |
| redirect_launch | flags | [-2147483648, 2147483647] | 1 |
| unregister_here | major | [-2147483648, 2147483647] | 1 |
| unregister_here | minor | [-2147483648, 2147483647] | 1 |
| windows_exe_path | size | [1024, 1024] | 1 |
| write_module_path | cap | [-2147483648, 2147483647] | 1 |
| count_thunk_slots | hits | [0, 1000004] | 11 |
| export_by_name_depth | i | [0, 1000001] | 6 |
| gzip_entry_size | stored | [-2147483648, 2147483647] | 1 |
| is_one_of_our_thunks | i | [0, 1000001] | 6 |
| lp_nt_query_key | length | [-2147483648, 2147483647] | 1 |
| lp_nt_read_file | length | [-2147483648, 2147483647] | 1 |
| lp_virt_set_meta | attrs | [-2147483648, 2147483647] | 1 |
| lz4_compress_block | end | [-2147483648, 2147483647] | 1 |
| lz4_compress_frame | pos | [0, 0] | 1 |
| lz4_decompress_block | i | [0, 1000001] | 24 |
| lz4_decompress_block | k | [0, 1000001] | 24 |
| lz4_decompress_frame | i | [0, 1000001] | 12 |
| lz4_decompress_frame | p | [6, 2147483647] | 10 |
| own_console_at_start | i | [0, 16] | 7 |
| remove_folder_at | index | [-2147483648, 2147483647] | 1 |
| tl_get_type_info | index | [-2147483648, 2147483647] | 1 |
| write_file_atomic | mode | [-2147483648, 2147483647] | 1 |
| Vfs::create_file | access | [-2147483648, 2147483647] | 1 |
| ask_install_or_run | left | [0, 15] | 6 |
| block_starts_with | count | [-2147483648, 2147483647] | 2 |
| chacha20poly1305_open | i | [0, 1000001] | 6 |
| console_is_ours | own_pid | [-2147483648, 2147483647] | 1 |
| emit_full_path | n_buffer | [-2147483648, 2147483647] | 1 |
| hkdf_expand_sha512 | take | [-2147483648, 2147483647] | 5 |
| is_protected_key_file | i | [0, 8] | 6 |
| lz4_compress_block | room | [-2147483632, 2147483647] | 1 |
| lz4_decompress_block | ip | [0, 2147483647] | 46 |
| lz4_decompress_block | op | [0, 2147483647] | 42 |
| lz4_write_sequence | from | [-2147483648, 2147483647] | 2 |
| lz4_write_sequence | rest | [0, 2147483632] | 8 |
| patch_crt_modules | total | [0, 0] | 1 |
| pbkdf2_sha512 | iteration | [1, 1000001] | 30 |
| reference_record_salt | i | [0, 1000001] | 6 |
| reference_record_salt | n | [-2147483648, 2147483647] | 1 |
| replace_folder_at | index | [-2147483648, 2147483647] | 1 |
| replace_manifest_text | i | [0, 1000001] | 12 |
| resolve_delay_imports | i | [0, 1000001] | 30 |
| resolve_forwarder | depth | [-2147483648, 2147483647] | 2 |
| split_search_path | start | [0, 1000001] | 7 |
| thunk_exit_process | code | [-2147483648, 2147483647] | 1 |
| tl_get_type_info_type | i | [-2147483648, 2147483647] | 1 |
| lp_virt_fallback_audit | i | [0, 1000001] | 6 |
| lz4_compress_block | start | [-2147483648, 2147483647] | 1 |
| lz4_decompress_block | end | [-2147483648, 2147483647] | 2 |
| lz4_decompress_frame | len | [0, 2147483647] | 2 |
| nt_emit_value | info_class | [-2147483648, 2147483647] | 1 |
| patch_imports_filtered | i | [0, 4096] | 12 |
| pbkdf2_sha512 | iterations | [-2147483648, 2147483647] | 1 |
| progress_line | done_files | [-2147483648, 2147483647] | 1 |
| thunk_create_file_a | disp | [-2147483648, 2147483647] | 1 |
| thunk_create_file_w | disp | [-2147483648, 2147483647] | 1 |
| thunk_load_reg_typelib | i | [0, 1000001] | 6 |
| wide_from_bytes | byte_len | [-2147483648, 2147483647] | 1 |
| write_entries | done_bytes | [0, 0] | 1 |
| apply_protections | protect | [2, 64] | 5 |
| gzip_decompress_into | size | [-2147483648, 2147483647] | 1 |
| hkdf_expand_sha512 | length | [-2147483648, 2147483647] | 1 |
| lp_create_process_a | flags | [-2147483648, 2147483647] | 1 |
| lp_create_process_w | flags | [-2147483648, 2147483647] | 1 |
| lp_virt_lifecycle_stats | n | [5, 7] | 1 |
| lz4_compress_block | anchor | [-2147483648, 2147483647] | 3 |
| lz4_decompress_frame | size | [-2147483648, 2147483647] | 1 |
| new_encryption | iterations | [-2147483648, 2147483647] | 1 |
| patch_crt_modules | matched | [0, 1000001] | 6 |
| pbkdf2_sha512 | block_index | [1, 1000001] | 6 |
| progress_line | total_files | [-2147483648, 2147483647] | 1 |
| synthetic_pe_features | opt | [152, 152] | 1 |
| synthetic_pe_features | sec | [392, 392] | 1 |
| thunk_create_file_a | flags | [-2147483648, 2147483647] | 1 |
| thunk_create_file_a | share | [-2147483648, 2147483647] | 1 |
| thunk_create_file_w | flags | [-2147483648, 2147483647] | 1 |
| thunk_create_file_w | share | [-2147483648, 2147483647] | 1 |
| thunk_get_temp_path_w | len | [-2147483648, 2147483647] | 1 |
| chacha20poly1305_open | diff | [0, 0] | 1 |
| count_thunk_slots | ptr_size | [4, 8] | 1 |
| do_license_issue | not_after | [0, 0] | 1 |
| export_by_name_depth | depth | [-2147483648, 2147483647] | 1 |
| hkdf_expand_sha512 | counter | [1, 1000001] | 6 |
| hkdf_expand_sha512 | written | [-2147483648, 2147483647] | 6 |
| lp_nt_query_key | info_class | [-2147483648, 2147483647] | 1 |
| lp_virt_fallback_audit | cap | [-2147483648, 2147483647] | 1 |
| lz4_compress_block | lit_len | [-2147483648, 2147483647] | 2 |
| lz4_compress_block | mflimit | [-2147483648, 2147483635] | 1 |
| lz4_decompress_block | start | [-2147483648, 2147483647] | 2 |
| lz4_write_sequence | lit_len | [-2147483648, 2147483647] | 2 |
| own_console_at_start | slots | [16, 16] | 1 |
| set_pe_subsystem | subsystem | [-2147483648, 2147483647] | 1 |
| thunk_create_file_a | access | [-2147483648, 2147483647] | 1 |
| thunk_create_file_w | access | [-2147483648, 2147483647] | 1 |
| thunk_move_file_ex_a | flags | [-2147483648, 2147483647] | 1 |
| thunk_move_file_ex_w | flags | [-2147483648, 2147483647] | 1 |
| tl_get_documentation | index | [-2147483648, 2147483647] | 1 |
| VirtualRegistry::enum_key | i | [-2147483648, 2147483647] | 1 |
| lp_nt_create_file | ea_length | [-2147483648, 2147483647] | 1 |
| lp_virt_lifecycle_stats | cap | [-2147483648, 2147483647] | 1 |
| lz4_write_sequence | distance | [-2147483648, 2147483647] | 2 |
| reference_record_salt | index | [-2147483648, 2147483647] | 1 |
| starts_with_ignoring_case | i | [0, 1000001] | 6 |
| thunk_load_reg_typelib | lcid | [-2147483648, 2147483647] | 1 |
| thunk_reg_get_value_w | flags | [-2147483648, 2147483647] | 1 |
| thunk_reg_open_key_ex_a | sam | [-2147483648, 2147483647] | 1 |
| thunk_reg_open_key_ex_w | sam | [-2147483648, 2147483647] | 1 |
| tl_get_type_info_type | index | [-2147483648, 2147483647] | 1 |
| console_take_key_press | slots | [16, 16] | 1 |
| lp_nt_open_file | open_options | [-2147483648, 2147483647] | 1 |
| lp_nt_open_file | share_access | [-2147483648, 2147483647] | 1 |
| lp_nt_query_value_key | length | [-2147483648, 2147483647] | 1 |
| lz4_compress_block | match_len | [4, 1000001] | 12 |
| lz4_decompress_block | out_len | [-2147483648, 2147483647] | 2 |
| lz4_decompress_frame | written | [0, 1000004] | 11 |
| passphrase_secret | iterations | [-2147483648, 2147483647] | 1 |
| read_console_line | timeout_ms | [-2147483648, 2147483647] | 1 |
| thunk_load_reg_typelib | major | [-2147483648, 2147483647] | 1 |
| thunk_load_reg_typelib | minor | [-2147483648, 2147483647] | 1 |
| thunk_reg_enum_value_w | index | [-2147483648, 2147483647] | 1 |
| thunk_reg_set_value_ex_w | len | [-2147483648, 2147483647] | 1 |
| thunk_reg_set_value_ex_w | typ | [-2147483648, 2147483647] | 1 |
| thunk_search_path_a | n_buffer | [-2147483648, 2147483647] | 1 |
| thunk_search_path_w | n_buffer | [-2147483648, 2147483647] | 1 |
| verify_extracted_dir | checked | [0, 1000001] | 6 |
| verify_extracted_md5 | checked | [0, 1000001] | 6 |
| VirtualRegistry::info | max_key | [0, 0] | 1 |
| cache_matches_reporting | index | [0, 1000001] | 6 |
| export_by_ordinal_depth | depth | [-2147483648, 2147483647] | 1 |
| lz4_compress_block | matchlimit | [-2147483648, 2147483642] | 1 |
| lz4_write_sequence | match_code | [-2147483648, 2147483647] | 2 |
| progress_reporter | total_files | [-2147483648, 2147483647] | 1 |
| read_console_line | _timeout_ms | [-2147483648, 2147483647] | 1 |
| thunk_load_library_ex_a | flags | [-2147483648, 2147483647] | 1 |
| thunk_load_library_ex_w | flags | [-2147483648, 2147483647] | 1 |
| thunk_load_typelib_ex | regkind | [-2147483648, 2147483647] | 1 |
| thunk_reg_create_key_ex_a | sam | [-2147483648, 2147483647] | 1 |
| thunk_reg_create_key_ex_w | sam | [-2147483648, 2147483647] | 1 |
| thunk_reg_enum_key_ex_w | index | [-2147483648, 2147483647] | 1 |
| thunk_unregister_typelib | lcid | [-2147483648, 2147483647] | 1 |
| VirtualRegistry::info | max_data | [0, 0] | 1 |
| VirtualRegistry::info | max_name | [0, 0] | 1 |
| VirtualRegistry::set_value | typ | [-2147483648, 2147483647] | 1 |
| lp_nt_create_file | share_access | [-2147483648, 2147483647] | 1 |
| lp_nt_open_file | desired_access | [-2147483648, 2147483647] | 1 |
| lz4_decompress_block | match_len | [0, 15] | 4 |
| patch_imports_filtered | patched | [0, 1000004] | 11 |
| resolve_import_ordinal | ordinal | [-2147483648, 2147483647] | 1 |
| synthetic_pe_features | dir_base | [264, 264] | 1 |
| thunk_unregister_typelib | major | [-2147483648, 2147483647] | 1 |
| thunk_unregister_typelib | minor | [-2147483648, 2147483647] | 1 |
| export_by_ordinal_depth | ordinal | [-2147483648, 2147483647] | 1 |
| lp_virt_fallback_audit | resolved | [0, 1000001] | 6 |
| patch_imports_filtered | ptr_size | [4, 8] | 1 |
| redirect_launch | inherit_handles | [-2147483648, 2147483647] | 1 |
| thunk_reg_open_key_ex_a | options | [-2147483648, 2147483647] | 1 |
| thunk_reg_open_key_ex_w | options | [-2147483648, 2147483647] | 1 |
| verify_extracted_md5 | mismatches | [0, 1000002] | 11 |
| VirtualRegistry::enum_value_at | i | [-2147483648, 2147483647] | 1 |
| lp_nt_create_file | create_options | [-2147483648, 2147483647] | 1 |
| lp_nt_create_file | desired_access | [-2147483648, 2147483647] | 1 |
| lp_nt_query_value_key | info_class | [-2147483648, 2147483647] | 1 |
| thunk_find_first_file_ex_w | flags | [-2147483648, 2147483647] | 1 |
| thunk_find_first_file_ex_w | level | [-2147483648, 2147483647] | 1 |
| thunk_get_module_file_name_w | cap | [-2147483648, 2147483647] | 1 |
| thunk_set_file_pointer_ex | method | [-2147483648, 2147483647] | 1 |
| thunk_unregister_typelib | syskind | [-2147483648, 2147483647] | 1 |
| lp_nt_create_file | file_attributes | [-2147483648, 2147483647] | 1 |
| lp_virt_fallback_audit | unresolved | [0, 1000001] | 6 |
| new_encryption_options | iterations | [-2147483648, 2147483647] | 1 |
| resolve_delay_imports | descriptors | [0, 1000001] | 6 |
| thunk_load_reg_typelib | want_major | [0, 65535] | 1 |
| thunk_load_reg_typelib | want_minor | [0, 65535] | 1 |
| thunk_reg_create_key_ex_a | options | [-2147483648, 2147483647] | 1 |
| thunk_reg_create_key_ex_w | options | [-2147483648, 2147483647] | 1 |
| cache_matches_reporting | done_bytes | [0, 0] | 1 |
| thunk_reg_create_key_ex_a | reserved | [-2147483648, 2147483647] | 1 |
| thunk_reg_create_key_ex_w | reserved | [-2147483648, 2147483647] | 1 |
| lp_create_process_a | inherit_handles | [-2147483648, 2147483647] | 1 |
| lp_create_process_w | inherit_handles | [-2147483648, 2147483647] | 1 |
| thunk_get_full_path_name_a | n_buffer | [-2147483648, 2147483647] | 1 |
| thunk_get_full_path_name_w | n_buffer | [-2147483648, 2147483647] | 1 |
| lp_nt_create_file | create_disposition | [-2147483648, 2147483647] | 1 |
| thunk_find_first_file_ex_w | search_op | [-2147483648, 2147483647] | 1 |
| thunk_get_file_attributes_ex_a | level | [-2147483648, 2147483647] | 1 |
| thunk_get_file_attributes_ex_w | level | [-2147483648, 2147483647] | 1 |
| thunk_unregister_typelib_for_user | lcid | [-2147483648, 2147483647] | 1 |
| thunk_unregister_typelib_for_user | major | [-2147483648, 2147483647] | 1 |
| thunk_unregister_typelib_for_user | minor | [-2147483648, 2147483647] | 1 |
| thunk_unregister_typelib_for_user | syskind | [-2147483648, 2147483647] | 1 |
| thunk_get_queued_completion_status | timeout | [-2147483648, 2147483647] | 1 |

## 7. Program slicing

_No slice requested._

## 8. Contracts and verification conditions (L3)

Deductive verification is WP-style: each contract becomes verification conditions (postconditions at every `return`, plus safety obligations for every index, allocation size, division and assertion). A condition is `proved` only when the preconditions entail it by interval reasoning; otherwise it is `failed` or `unknown`. This is not a substitute for an SMT-backed WP: `unknown` is an honest third state.

| Metric | Value |
| --- | --- |
| Functions with a contract | 0 |
| Functions checked | 0 |
| VCs proved | 0 |
| VCs failed | 0 |
| VCs unknown | 0 |

_No verification condition generated._

Specification gaps (escalated, no `//@ requires`/`//@ ensures`): `update (studio/frontend/main/main.mbt:279)`, `parse_flags (cli.mbt:44)`, `check_flags (cli.mbt:204)`, `require_output (cli.mbt:216)`, `package_key (cli.mbt:292)`, `bundle_program (cli.mbt:522)`, `decimal_flag (cli.mbt:1320)`, `bytes_to_hex (hex.mbt:32)`, `hex_to_bytes (hex.mbt:83)`, `bytes_concat (hex.mbt:107)`, `zero_bytes (hex.mbt:124)`, `xxhash32 (lz4.mbt:62)`, `read_le32 (lz4.mbt:110)`, `lz4_write_sequence (lz4.mbt:160)`, `lz4_compress_block (lz4.mbt:220)`, `lz4_decompress_block (lz4.mbt:297)`, `lz4_compress_frame (lz4.mbt:401)`, `lz4_decompress_frame (lz4.mbt:457)`, `md5_rotl32 (md5.mbt:54)`, `md5_compress (md5.mbt:84)`, `le_u16 (runtime/mem.mbt:159)`, `le_u32 (runtime/mem.mbt:164)`, `le_u64 (runtime/mem.mbt:172)`, `cstring (runtime/mem.mbt:226)`, `wide_from_bytes (runtime/mem.mbt:287)`, `utf16le_no_nul (runtime/mem.mbt:298)`, `ascii_bytes (runtime/mem.mbt:317)`, `utf16le (runtime/mem.mbt:327)`, `str_slice (runtime/vfs.mbt:131)`, `char_str (runtime/vfs.mbt:149)`, `bytes_slice (runtime/vfs.mbt:157)`, `bytes_write (runtime/vfs.mbt:169)`, `Vfs::search_virtual (runtime/vfs.mbt:334)`, `Vfs::resolve (runtime/vfs.mbt:517)`, `Vfs::add_alias (runtime/vfs.mbt:555)`, `register_dirs (runtime/vfs.mbt:574)`, `Vfs::add_file (runtime/vfs.mbt:587)`, `Vfs::find_first (runtime/vfs.mbt:1082)`, `build_child_env (runtime/proc.mbt:186)`, `utf16z (runtime/bundle.mbt:60)`, `u64_at (runtime/bundle.mbt:97)`, `nibble_char (runtime/bundle.mbt:108)`, `hex_bytes (runtime/bundle.mbt:141)`, `sha256_hex (runtime/bundle.mbt:196)`, `is_magic (runtime/bundle.mbt:298)`, `entry_bytes (runtime/bundle.mbt:558)`, `img_slice (runtime/mapper.mbt:158)`, `img_cstr (runtime/mapper.mbt:172)`, `tl_get_type_info_type (runtime/oleaut.mbt:259)`, `write_module_path (runtime/thunks.mbt:1245)`, `blob_str (runtime/vfs_io.mbt:26)`, `blob_to_bytes (runtime/vfs_io.mbt:53)`, `Vfs::export_blob (runtime/vfs_io.mbt:116)`, `tl_u16 (runtime/typelib.mbt:73)`, `tl_u32 (runtime/typelib.mbt:81)`, `tl_hex (runtime/typelib.mbt:94)`, `tl_guid (runtime/typelib.mbt:111)`, `tl_name_at (runtime/typelib.mbt:138)`, `tl_string_at (runtime/typelib.mbt:241)`, `tl_res_child (runtime/typelib.mbt:353)`, `tl_res_first (runtime/typelib.mbt:375)`, `add_key_ancestors (runtime/registry.mbt:93)`, `VirtualRegistry::enum_key (runtime/registry.mbt:479)`, `VirtualRegistry::enum_value_at (runtime/registry.mbt:498)`, `synthetic_pe (runtime/runtime_wbtest.mbt:478)`, `synthetic_pe_features (runtime/runtime_wbtest.mbt:658)`, `tlw_16 (runtime/runtime_wbtest.mbt:963)`, `tlw_32 (runtime/runtime_wbtest.mbt:969)`, `archive_for_test (runtime/runtime_wbtest.mbt:1195)`, `hkdf_expand_sha512 (hkdf.mbt:26)`, `pbkdf2_sha512 (hkdf.mbt:80)`, `bundle (pack.mbt:425)`, `bundle_with_files (pack.mbt:455)`, `run_interpreter (script.mbt:87)`, `sha256_hex (sha256.mbt:77)`, `sha512_compress (sha512.mbt:78)`, `sha512_hex (sha512.mbt:217)`, `hmac_sha512 (sha512.mbt:226)`, `open_download (studio.mbt:352)`, `download_to (studio.mbt:424)`, `install_studio (studio.mbt:460)`, `block_part (unpack.mbt:56)`, `has_marker_at (unpack.mbt:68)`, `check_entry_paths (unpack.mbt:295)`, `verify_integrity (unpack.mbt:331)`, `entry_payload (unpack.mbt:481)`, `verify_written_file (unpack.mbt:529)`, `write_entries (unpack.mbt:575)`, `extract_to (unpack.mbt:644)`, `extract_to_reporting (unpack.mbt:654)`, `unpack (unpack.mbt:717)`, `unpack_reporting (unpack.mbt:732)`, `verify (unpack.mbt:857)`, `big_from_le (x25519.mbt:32)`, `big_to_le (x25519.mbt:44)`, `x25519 (x25519.mbt:103)`, `x25519_public_key (x25519.mbt:155)`, `ed_slice (ed25519.mbt:69)`, `ed_big_from_le (ed25519.mbt:81)`, `ed_big_to_le (ed25519.mbt:93)`, `ed_mul (ed25519.mbt:219)`, `ed25519_public_key (ed25519.mbt:320)`, `ed25519_sign (ed25519.mbt:333)`, `random_bytes (encrypt.mbt:112)`, `record_salt (encrypt.mbt:130)`, `seal_entry (encrypt.mbt:207)`, `open_entry (encrypt.mbt:226)`, `truncate_bytes (encrypt.mbt:261)`, `seal_to_public_key (encrypt.mbt:303)`, `shared_with_secret_key (encrypt.mbt:317)`, `passphrase_secret (encrypt.mbt:323)`, `establish_encryption (encrypt.mbt:369)`, `recover_encryption (encrypt.mbt:415)`, `license_sign (license.mbt:127)`, `encryption_to_json (LunaPack.mbt:453)`, `virtual_to_json (LunaPack.mbt:479)`, `manifest_to_json (LunaPack.mbt:525)`, `le8_to_i64 (LunaPack.mbt:820)`, `gzip_inflate (compress.mbt:168)`, `le32_at (compress.mbt:210)`, `compress_with (compress.mbt:226)`, `save_public_key_pair (keystore.mbt:123)`, `save_secret_key (keystore.mbt:207)`, `load_secret_key (keystore.mbt:293)`, `install_and_start (launcher.mbt:594)`, `install_and_start (launcher.mbt:653)`, `package_tag (launcher.mbt:810)`, `complete_cache (launcher.mbt:990)`, `extract_to_cache (launcher.mbt:1002)`, `pseudo_random (lz4_test.mbt:11)`, `repetitive (lz4_test.mbt:25)`, `fit_line (progress.mbt:110)`, `manifest_mac (integrity.mbt:124)`, `integrity_block_encrypted (integrity.mbt:153)`, `sign_package (signature.mbt:71)`, `zip_u16 (studio_zip.mbt:23)`, `zip_u32 (studio_zip.mbt:28)`, `extract_zip (studio_zip.mbt:110)`, `hex_bytes (crypto_test.mbt:9)`, `cut (ed25519_test.mbt:9)`, `slice_of (LunaPack_test.mbt:41)`, `build_test_pe (LunaPack_test.mbt:597)`, `at (integrity_test.mbt:14)`, `with_byte (integrity_test.mbt:44)`, `with_text_at (integrity_test.mbt:59)`, `replace_manifest_text (integrity_test.mbt:96)`, `reference_record_salt (reference_test.mbt:62)`, `reference_aad (reference_test.mbt:80)`, `noise_bytes (LunaPack_wbtest.mbt:107)`, `build_pe (LunaPack_wbtest.mbt:1005)`, `license_public (LunaPack_wbtest.mbt:1316)`, `signed_license (LunaPack_wbtest.mbt:1324)`, `signed_with (LunaPack_wbtest.mbt:1333)`, `license_lines (LunaPack_wbtest.mbt:1453)`, `quarter_round (chacha20poly1305.mbt:41)`, `chacha20_xor (chacha20poly1305.mbt:113)`, `Poly1305::update (chacha20poly1305.mbt:265)`, `Poly1305::finish (chacha20poly1305.mbt:293)`, `chacha20poly1305_seal (chacha20poly1305.mbt:399)`

## 9. Method summary

| Capability | Engine | Precision statement |
| --- | --- | --- |
| CFG + dead/unreachable | static (syntax-directed) | sound relative to the parsed subset; parser gaps are reported |
| Path coverage | dynamic (trace) | exact for executed trials; no guarantee for unexecuted paths |
| Taint (L1) | dynamic + symbolic labels | flow-sensitive within a trial; container field sensitivity is coarse |
| Taint (L2) | abstract interpretation | may-analysis over the input abstraction; loop widening loses precision |
| Ranges (L1) | dynamic sampling | union of observed values; not a proof |
| Ranges (L2) | interval / value-set domain | over-approximation at widening; sound relative to the abstract semantics |
| Contracts (L3) | WP-style VC + interval decision | `proved` only from entailed preconditions; `unknown` when facts are insufficient |
| Evolved value analysis (L2-EVA) | the same fixpoint, asking what a value is USED FOR | may-analysis; a hit means the abstract state cannot exclude the defect, and the classes MoonBit cannot express are RESERVED and never fire |
| Foreign address space (L2-FFI) | static model of the C boundary | the C side is invisible; the checks are about the MoonBit side of the contract, and the report says which ones cannot be checked at all |
| Memory layout (L2-memory) | static model of the module's globals | a collection that only grows is reported when the analyzer can PROVE the growth is unbounded: a loop it cannot bound, and no removal anywhere in the module |
| Concurrency (L2-CONC) | interleaving model over the tasks | MoonBit tasks run on one thread (measured), so the defect class is interleaving sensitivity; a hit means the read-modify-write is not atomic with its read |
| Slicing | dynamic dependence graph | exact for the recorded trace; not a static closure |

## 10. Reproduction

```text
LunaFlow analyze local/module@latest --funnel
```

The findings tables above are bounded, so this report may not carry every finding. The ones it does not carry are in the `_findings.jsonl` sidecar beside this file -- one JSON object per finding, with the family, the severity, the function, the file, the line, the scope, the message, the method, the confidence, and the cluster key (`cluster_message`, `cluster_evidence`, `cluster_id`, `cluster_size`). The sidecar holds EVERY finding the report rendered, so nothing is lost to the bound.

### 10.1 Which code the findings are about

A module's tree can hold a copy of somebody else's code: the toolchain writes a module's vendored dependencies into `.mooncakes`, `moon fetch` writes the modules it fetched into `.repos`, and a project may keep its own checked-in copy under `.ref` -- `riantr/moonbit_openssl` keeps `moonbitlang/core` there, and that directory carries its own `moon.mod`. A finding is the **project's** when its file is not under one of those directories and is not a test file, a **test's** when it is the module's own `*_test.mbt` / `*_wbtest.mbt`, and a **dependency's** when it is under one of those directories. The rule is the FIRST segment of the path, so `md/digest.mbt` is the project's and `md/vendor/digest.mbt` is too; tests are a separate scope so their assertions do not inflate the project total.

| Scope | Findings |
| --- | ---: |
| project | 353 |
| test | 0 |
| dependency | 0 |
| **total** | 353 |

Test-scope findings excluded from the tables above (the default; pass `--include-tests` to include them): **54**.

| Family | Project findings | Test findings | Dependency findings | Total |
| --- | ---: | ---: | ---: | ---: |
| INTEGER-OVERFLOW | 89 | 0 | 0 | 89 |
| BUDGET-EXCEEDED | 56 | 0 | 0 | 56 |
| TAINT-INDEX | 55 | 0 | 0 | 55 |
| INDEX-OOB | 52 | 0 | 0 | 52 |
| TAINT-ALLOC | 50 | 0 | 0 | 50 |
| TAINT-ABORT | 26 | 0 | 0 | 26 |
| RANGE-VIOLATION | 8 | 0 | 0 | 8 |
| FFI-ADDRESS-UNKNOWN | 7 | 0 | 0 | 7 |
| FFI-SIGNATURE-CONFLICT | 6 | 0 | 0 | 6 |
| UNREACHABLE | 2 | 0 | 0 | 2 |
| INFINITE-LOOP | 1 | 0 | 0 | 1 |
| FFI-ADDRESS-CONFLICT | 1 | 0 | 0 | 1 |

The counts are the DISTINCT findings -- a finding two layers both reported is one row, exactly as the sidecar has it -- and they are the whole set the tables above rendered, not a sample of it.

Each finding's `_findings.jsonl` row also carries `entry`: where the claim entered -- `public_entry` (a `pub` function run as an entry point), `test_entry` (a function in a test file), or `standalone_synthesized` (a private helper entered on its own with synthesized parameters). A dynamic claim witnessed only through a standalone synthesized entry is reported as undecided, not certain.

The same row carries `precondition` (what the entry assumes about callers: `no precondition stated here; the callers are not modelled` for a standalone synthesized entry, `public entry: callers are not modelled` for a public entry, and empty otherwise), `modality` (one word per row: `witnessed` for a violation a concrete execution observed, `proven` for a claim decided statically, `may` for a claim over the modelled input space), and `range` (the modelled interval or observed value the evidence names, such as `observed index -1 (modelled); array length unknown`, or empty when the family carries no interval).

Each row also carries the cluster key of section 0: `cluster_message`, `cluster_evidence`, `cluster_id` (the `Cluster` column there) and `cluster_size` (the number of findings in that cluster across every scope).
Full method description, comparison with Frama-C/TIS, Joern, CodeQL, SVF and Soot, and the acceptance tests are in `docs/design.md`.
