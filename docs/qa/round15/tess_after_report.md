# LunaFlow analysis report — riantr/tesseract@0.1.22

> Trace-driven (dynamic-first) control-flow, data-flow, value-range and slicing analysis for a mooncakes.io module.

## 0. Finding clusters

Every distinct finding (the same set as section 10.1 and the `_findings.jsonl` sidecar), grouped by the rule, the stable reason code, the message shape and the evidence shape. This is the shape of the finding set in one place; the detail is in the sections below. Each row's `Cluster` id is the `cluster_id` on every `_findings.jsonl` row, and the row's `cluster_message`, `cluster_evidence` and `cluster_size` (the cluster's total across all scopes) are there too, so the table and the sidecar join row by row. Project and test findings are in the first table; dependency findings are listed separately.

**Coverage limit, not defects:** 52 of the 124 findings are `BUDGET-EXCEEDED` coverage reports (per-function step budget `max_steps=2000`: 44 row(s); recursion depth `max_depth=6`: 8 row(s); abstract step budget: 0 row(s); other step cap: 0 row(s); package step budget `400000`: 0 package(s) stopped by budget; the budget rows come from 48 function(s)); `findings_actionable` = 72.

### 0.1 Project and test findings (124)

The table holds 124 distinct row(s); the `_findings.jsonl` sidecar holds 124 row(s) across all scopes; the packages reported 269 observation(s) before de-duplication.

| Cluster | Rule | Reason code | Message shape | Evidence shape | Project | Test | Total |
| --- | --- | --- | --- | --- | ---: | ---: | ---: |
| C1 | BUDGET-EXCEEDED | BUDGET-EXCEEDED.function-steps | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | function step budget max_steps=N | 44 | 0 | 44 |
| C2 | INTEGER-OVERFLOW | INTEGER-OVERFLOW.may-overflow | the result may leave the range of its integer type, and MoonBit wraps it silently | result [-N,N] vs type [-N,N] | 31 | 0 | 31 |
| C3 | INDEX-OOB | INDEX-OOB.may-out-of-bounds | index may be out of bounds on some inputs | index [N,N] vs length [N,N] | 11 | 0 | 11 |
| C4 | TAINT-INDEX | TAINT-INDEX.unwitnessed | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | synthesized input | 8 | 0 | 8 |
| C5 | TAINT-INDEX | TAINT-INDEX.unwitnessed | tainted value reaches an array index / buffer offset | synthesized input; parameter array (length as modelled, observed index negative) | 4 | 0 | 4 |
| C6 | INDEX-OOB | INDEX-OOB.may-out-of-bounds | index may be out of bounds on some inputs | index [-N,N] vs length [N,N] | 3 | 0 | 3 |
| C7 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | d[top] | 3 | 0 | 3 |
| C8 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | keys[[-N,N]] | 2 | 0 | 2 |
| C9 | NONE-DEREF | NONE-DEREF.unknown | the unwrapped Option may be None, and the runtime turns that into a panic | position_filter | 1 | 0 | 1 |
| C10 | TAINT-INDEX | TAINT-INDEX.unwitnessed | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | synthesized input; parameter array (length as modelled) | 1 | 0 | 1 |
| C11 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | digits[top] | 1 | 0 | 1 |
| C12 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | idx[[-N,N]] | 1 | 0 | 1 |
| C13 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | rows[top] | 1 | 0 | 1 |
| C14 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | items[top] | 1 | 0 | 1 |
| C15 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | counts[top] | 1 | 0 | 1 |
| C16 | UNREACHABLE | UNREACHABLE.certain | else-branch is unreachable for the abstract input set | (partial == N) | 1 | 0 | 1 |
| C17 | UNREACHABLE | UNREACHABLE.certain | then-branch is unreachable for the abstract input set | hit | 1 | 0 | 1 |
| C18 | UNREACHABLE | UNREACHABLE.certain | then-branch is unreachable for the abstract input set | saw_null | 1 | 0 | 1 |
| C19 | BUDGET-EXCEEDED | BUDGET-EXCEEDED.depth | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | max_depth=N depth=N call=eq_ci | 1 | 0 | 1 |
| C20 | BUDGET-EXCEEDED | BUDGET-EXCEEDED.depth | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | max_depth=N depth=N call=render | 1 | 0 | 1 |
| C21 | BUDGET-EXCEEDED | BUDGET-EXCEEDED.depth | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | max_depth=N depth=N call=at_punct | 1 | 0 | 1 |
| C22 | BUDGET-EXCEEDED | BUDGET-EXCEEDED.depth | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | max_depth=N depth=N call=eval_bool | 1 | 0 | 1 |
| C23 | BUDGET-EXCEEDED | BUDGET-EXCEEDED.depth | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | max_depth=N depth=N call=err_response | 1 | 0 | 1 |
| C24 | BUDGET-EXCEEDED | BUDGET-EXCEEDED.depth | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | max_depth=N depth=N call=is_aggregate | 1 | 0 | 1 |
| C25 | BUDGET-EXCEEDED | BUDGET-EXCEEDED.depth | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | max_depth=N depth=N call=collect_paths | 1 | 0 | 1 |
| C26 | BUDGET-EXCEEDED | BUDGET-EXCEEDED.depth | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | max_depth=N depth=N call=is_high_surrogate | 1 | 0 | 1 |

### 0.2 Dependency findings (0)

_No dependency findings._


## 1. Acquisition and version pinning

| Item | Value |
| --- | --- |
| Requested coordinate | `riantr/tesseract` |
| Resolved version | `0.1.22` |
| Analyzer | LunaFlow 0.1.54 |
| Analyzer command | `D:\src\MiniMax\Projects\MoonBit\moonbit_LunaFlow\_build\native\debug\build\src\cli\cli.exe analyze --dir D:\src\MiniMax\Projects\tesseract\tesseract --out D:\src\MiniMax\Projects\MoonBit\moonbit_LunaFlow\_build\qa\r15-tess-0154 --funnel --metrics` |
| Source tree digest | `2b4751bf2c751271` (poly60 over the parsed paths and lines) |
| Per-function step budget | `max_steps=2000` |
| Recursion depth budget | `max_depth=6` |
| Per-package step budget | `400000` steps |
| Pinning strategy | explicit local directory; no registry resolution performed |
| Source root | `D:\src\MiniMax\Projects\tesseract\tesseract` |
| Declared target | `wasm` |
| Direct dependencies | moonbit-community/proton@0.11.5, moonbit-community/proton_contract@0.11.5, moonbit-community/sqlite3@0.2.5, moonbitlang/async@0.22.11, moonbitlang/x@0.5.10, riantr/moonbit_doubleML@0.164.71 |

## 2. Ingestion statistics

| Metric | Value |
| --- | --- |
| Source files parsed | 80 |
| Functions extracted | 1440 |
| Statements understood | 10682 |
| Statements unsupported | 78 |
| Frontend coverage | 99.2% |
| Parse issues | 0 |
| CFG functions | 926 of 926 — every function |
| Budget-undecided functions | 48: plane_cells, execute, char_at, run_stmt, filter_rows, validate_filter, eval_column, check_columns, check_columns_with, check_columns_in_list, as_int, eval_value and 36 more |
| Trace events | 851579 |
| Interpreted steps | 146808 |
| Observed functions | 926 |
| Entry selection | every function was entered, PACKAGE BY PACKAGE: each of the 16 packages had its own step budget for the WHOLE package (400000 steps) and none of them was reached; 926 functions were entered |

### 2.1 The packages

The scan ran package by package, and each package was a run of its own with its own step budget. The table says what each one cost. The `Finding observations` column counts every finding the package's executions reported, BEFORE de-duplication across trials and layers -- it is a measure of how much the scan observed, not the number of distinct findings. The distinct count is the family table (§5.11 / §10.1) and the `_findings.jsonl` sidecar; the two are different quantities and are not comparable.

| Package | Functions entered | Functions skipped | Steps | Trace events | Finding observations | Its own package step budget |
| --- | --- | --- | --- | --- | --- | --- |
| `qa/fuzz` | 9 | 0 | 557 | 1172 | 4 | not reached |
| `qa/contract_probe` | 14 | 0 | 79 | 622 | 0 | not reached |
| `cmd/sa` | 11 | 0 | 97 | 454 | 0 | not reached |
| `cmd/gui` | 27 | 0 | 3647 | 29815 | 1 | not reached |
| `cmd/main` | 14 | 0 | 2265 | 3998 | 0 | not reached |
| `cmd/memory` | 2 | 0 | 10 | 16 | 0 | not reached |
| `cmd/persist` | 9 | 0 | 89 | 260 | 0 | not reached |
| `cmd/memory_db` | 6 | 0 | 625 | 1334 | 0 | not reached |
| `src/tesseract` | 325 | 0 | 103946 | 494480 | 259 | not reached |
| `src/tesseract_sa` | 42 | 0 | 7285 | 86048 | 0 | not reached |
| `src/tesseract_dgp` | 18 | 0 | 4048 | 15944 | 1 | not reached |
| `src/tesseract_memory` | 251 | 0 | 17461 | 173980 | 4 | not reached |
| `src/tesseract_sqlite` | 19 | 0 | 998 | 5611 | 0 | not reached |
| `src/tesseract_memory_db` | 107 | 0 | 1242 | 6075 | 0 | not reached |
| `src/tesseract_memory_cli` | 40 | 0 | 2755 | 14908 | 0 | not reached |
| `src/tesseract_memory_index` | 32 | 0 | 1704 | 16862 | 0 | not reached |

| Wall time (analyzer) | 2205 ms |
| Selected level | L3 (funnel: L1 → L2 → L3) |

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
  L1["L1 concrete: 67 findings"]:::l1
  L2["L2 abstract: 61 findings, 57 new"]:::l2
  L3["L3 contracts: 2 proved / 0 failed / 0 unknown"]:::l3
  L1 -->|"dedup, escalate"| L2
  L2 -->|"critical functions"| L3
```

| Level | Checks | New vs previous | Functions / VCs | Note |
| --- | --- | --- | --- | --- |
| L1 concrete | 67 findings | — | 926 functions | observed facts |
| L2 abstract | 61 findings | 57 | 926 functions, 114389 steps | exhaustive over the input abstraction |
| L3 contracts | 2 VCs | 0 failed, 0 unknown | 81 critical functions | specs required |

### 3.3 Escalation and specification gaps

Escalated functions (have at least one L1/L2 finding or a contract): `Rng::pick`, `plane_cells`, `execute`, `char_at`, `run_stmt`, `filter_rows`, `validate_filter`, `eval_column`, `check_columns`, `check_columns_with`, `check_columns_in_list`, `as_int`, `eval_value`, `eval_bool`, `eval_binary`, `comparable`, `arithmetic`, `eval_like`, `eval_in`, `scalar1`, `run_update`, `run_delete`, `label_of`, `has_aggregate`, `run_select`, `group_key`, `sort_indices`, `index_before`, `slice_array`, `slice_rows`, `format_response`, `parse_coords_raw`, `parse_coords`, `syntax_here`, `cur`, `at_eof`, `at_punct`, `at_kw`, `ident_name`, `cmp_op`, `parse_unary`, `parse_signed_int`, `slab_violations`, `is_solution`, `all_slabs`, `json_escape`, `export_tsr`, `resolve_import_position`, `unescape_markdown`, `export_markdown`, `import_markdown`, `export_sql`, `split_statements`, `import_sql`, `render_lattice`, `rows_from`, `similarity_score`, `collect_paths`, `score_entry`, `list_files`, `take_format`, `Tesseract::delete`, `geometry_predicate`, `run_insert`, `order_rows`, `slice`, `read_escape`, `scan_text`, `skip_line_comment`, `skip_block_comment`, `scan_int`, `digit_at`, `cell_insert_statement`, `line_violations`, `json_path_bracket`, `assert_identical`, `join_body`, `command`, `branch_of`, `same_rows`, `floor_div`

Functions escalated without any contract (spec gap at L3): `Rng::pick (qa/fuzz/fuzz.mbt:62)`, `list_files (cmd/sa/main.mbt:140)`, `plane_cells (cmd/gui/state.mbt:246)`, `take_format (cmd/memory_db/main.mbt:115)`, `Tesseract::delete (src/tesseract/db.mbt:707)`, `execute (src/tesseract/exec.mbt:46)`, `run_stmt (src/tesseract/exec.mbt:80)`, `filter_rows (src/tesseract/exec.mbt:122)`, `validate_filter (src/tesseract/exec.mbt:176)`, `check_columns (src/tesseract/exec.mbt:237)`, `check_columns_with (src/tesseract/exec.mbt:242)`, `check_columns_in_list (src/tesseract/exec.mbt:278)`, `as_int (src/tesseract/exec.mbt:323)`, `eval_value (src/tesseract/exec.mbt:341)`, `eval_bool (src/tesseract/exec.mbt:393)`, `eval_column (src/tesseract/exec.mbt:433)`, `eval_binary (src/tesseract/exec.mbt:475)`, `comparable (src/tesseract/exec.mbt:521)`, `arithmetic (src/tesseract/exec.mbt:543)`, `eval_like (src/tesseract/exec.mbt:618)`, `eval_in (src/tesseract/exec.mbt:649)`, `scalar1 (src/tesseract/exec.mbt:757)`, `geometry_predicate (src/tesseract/exec.mbt:875)`, `run_insert (src/tesseract/exec.mbt:1114)`, `run_update (src/tesseract/exec.mbt:1208)`, `run_delete (src/tesseract/exec.mbt:1304)`, `label_of (src/tesseract/exec.mbt:1342)`, `has_aggregate (src/tesseract/exec.mbt:1388)`, `run_select (src/tesseract/exec.mbt:1482)`, `group_key (src/tesseract/exec.mbt:1636)`, `order_rows (src/tesseract/exec.mbt:1720)`, `sort_indices (src/tesseract/exec.mbt:1755)`, `index_before (src/tesseract/exec.mbt:1815)`, `slice_array (src/tesseract/exec.mbt:1844)`, `slice_rows (src/tesseract/exec.mbt:1883)`, `char_at (src/tesseract/text.mbt:71)`, `slice (src/tesseract/text.mbt:135)`, `read_escape (src/tesseract/lexer.mbt:183)`, `scan_text (src/tesseract/lexer.mbt:205)`, `skip_line_comment (src/tesseract/lexer.mbt:242)`, `skip_block_comment (src/tesseract/lexer.mbt:264)`, `scan_int (src/tesseract/lexer.mbt:287)`, `format_response (src/tesseract/types.mbt:179)`, `parse_coords_raw (src/tesseract/coords.mbt:352)`, `parse_coords (src/tesseract/coords.mbt:381)`, `syntax_here (src/tesseract/parser.mbt:110)`, `cur (src/tesseract/parser.mbt:141)`, `at_eof (src/tesseract/parser.mbt:147)`, `at_punct (src/tesseract/parser.mbt:170)`, `at_kw (src/tesseract/parser.mbt:179)`, `ident_name (src/tesseract/parser.mbt:213)`, `cmp_op (src/tesseract/parser.mbt:330)`, `parse_unary (src/tesseract/parser.mbt:512)`, `parse_signed_int (src/tesseract/parser.mbt:631)`, `digit_at (src/tesseract/sudoku.mbt:44)`, `cell_insert_statement (src/tesseract/sudoku.mbt:98)`, `line_violations (src/tesseract/sudoku.mbt:117)`, `slab_violations (src/tesseract/sudoku.mbt:156)`, `is_solution (src/tesseract/sudoku.mbt:230)`, `all_slabs (src/tesseract/lattice.mbt:148)`, `json_path_bracket (src/tesseract/jsonpath.mbt:86)`, `json_escape (src/tesseract/serialize.mbt:19)`, `export_tsr (src/tesseract/serialize.mbt:52)`, `resolve_import_position (src/tesseract/serialize.mbt:139)`, `unescape_markdown (src/tesseract/serialize.mbt:302)`, `export_markdown (src/tesseract/serialize.mbt:379)`, `import_markdown (src/tesseract/serialize.mbt:458)`, `export_sql (src/tesseract/serialize.mbt:600)`, `split_statements (src/tesseract/serialize.mbt:628)`, `import_sql (src/tesseract/serialize.mbt:722)`, `render_lattice (src/tesseract/serialize.mbt:826)`, `rows_from (src/tesseract_dgp/dgp.mbt:18)`, `assert_identical (src/tesseract_dgp/record_test.mbt:39)`, `similarity_score (src/tesseract_memory/score.mbt:82)`, `collect_paths (src/tesseract_memory/score.mbt:194)`, `score_entry (src/tesseract_memory/search.mbt:390)`, `join_body (src/tesseract_memory_db/markdown.mbt:509)`, `command (src/tesseract_memory_cli/cli.mbt:636)`, `branch_of (src/tesseract_memory_cli/cli.mbt:1017)`, `same_rows (src/tesseract_memory_index/index_test.mbt:95)`

## 4. Control-flow analysis

CFG nodes are built from the parsed statement tree; execution paths come from the concrete-execution trace engine. Dead/unreachable detection is static; path coverage and budget findings are dynamic. See `docs/design.md` §5 for the mapping rules.

### 4.1 CFG diagrams (top 8 by cyclomatic complexity)

#### `command` (src/tesseract_memory_cli/cli.mbt)

_Diagram omitted: 155 nodes exceeds the readability cap (90). Findings for this function are listed below._

#### `put` (src/tesseract_memory_cli/cli.mbt)

_Diagram omitted: 94 nodes exceeds the readability cap (90). Findings for this function are listed below._

#### `parse_markdown` (src/tesseract_memory_db/markdown.mbt)

_Diagram omitted: 106 nodes exceeds the readability cap (90). Findings for this function are listed below._

#### `handle_dot` (cmd/main/main.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry handle_dot"]):::entryNode
  n1(["exit"]):::exitNode
  n2{"if ((line.length() == 0) &#124;&#124; (line.at(0) != #quot;.#quot;))"}:::branchNode
  n3["return false"]:::stmtNode
  n4("merge"):::mergeNode
  n5{"if (line == #quot;.status#quot;)"}:::branchNode
  n6["print_status(db)"]:::stmtNode
  n7["return true"]:::stmtNode
  n8("merge"):::mergeNode
  n9{"if (line == #quot;.grid#quot;)"}:::branchNode
  n10["let cursor = @tesseract.Tesseract::status(db).current_position"]:::stmtNode
  n11["out(@tesseract.render_lattice(db, cursor))"]:::stmtNode
  n12["return true"]:::stmtNode
  n13("merge"):::mergeNode
  n14{"if @tesseract.starts_with(line, #quot;.pos #quot;)"}:::branchNode
  n15["move_cursor( db, @tesseract.trim_ws(@tesseract.slice(line, 5, line.length())),)"]:::stmtNode
  n16["return true"]:::stmtNode
  n17("merge"):::mergeNode
  n18{"if @tesseract.starts_with(line, #quot;.neighbours #quot;)"}:::branchNode
  n19["let arg = @tesseract.trim_ws(@tesseract.slice(line, 12, line.length()))"]:::stmtNode
  n20{"match @tesseract.parse_int(arg)"}:::branchNode
  n21["out( @tesseract.format_response( @tesseract.Tesseract::peer_query(db, p.to_int64()),),)"]:::stmtNode
  n22["out(expected a position)"]:::stmtNode
  n23("merge"):::mergeNode
  n24["return true"]:::stmtNode
  n25("merge"):::mergeNode
  n26{"if (line == #quot;.solve#quot;)"}:::branchNode
  n27["solve(db)"]:::stmtNode
  n28["return true"]:::stmtNode
  n29("merge"):::mergeNode
  n30{"if (line == #quot;.verify#quot;)"}:::branchNode
  n31["verify(db)"]:::stmtNode
  n32["return true"]:::stmtNode
  n33("merge"):::mergeNode
  n34{"if (line == #quot;.demo#quot;)"}:::branchNode
  n35["run_demo(db)"]:::stmtNode
  n36["return true"]:::stmtNode
  n37("merge"):::mergeNode
  n38{"if @tesseract.starts_with(line, #quot;.export#quot;)"}:::branchNode
  n39["let what = @tesseract.trim_ws(@tesseract.slice(line, 7, line.length()))"]:::stmtNode
  n40{"if ((what == #quot;md#quot;) &#124;&#124; (what == #quot;markdown#quot;))"}:::branchNode
  n41["println(@tesseract.export_markdown(db))"]:::stmtNode
  n42{"if (what == #quot;sql#quot;)"}:::branchNode
  n43["println(@tesseract.export_sql(db))"]:::stmtNode
  n44{"if (((what == #quot;#quot;) &#124;&#124; (what == #quot;tsr#quot;)) &#124;&#124; (what ..."}:::branchNode
  n45["println(@tesseract.export_tsr(db))"]:::stmtNode
  n46["warn(unknown export format ' + what + '; use tsr, md or sql)"]:::stmtNode
  n47["return true"]:::stmtNode
  n48("merge"):::mergeNode
  n49("merge"):::mergeNode
  n50("merge"):::mergeNode
  n51["return true"]:::stmtNode
  n52("merge"):::mergeNode
  n53{"if ((line == #quot;.quit#quot;) &#124;&#124; (line == #quot;.exit#quot;))"}:::branchNode
  n54["cli.quit = true"]:::stmtNode
  n55["return true"]:::stmtNode
  n56("merge"):::mergeNode
  n57{"if (((line == #quot;.help#quot;) &#124;&#124; (line == #quot;-h#quot;)) &#124;&#124; (l..."}:::branchNode
  n58["print_help()"]:::stmtNode
  n59["return true"]:::stmtNode
  n60("merge"):::mergeNode
  n61["out(unknown command:  + line +  (try .help))"]:::stmtNode
  n62["true"]:::stmtNode
  n0 --> n2
  n3 --> n1
  n2 -->|true| n3
  n2 -->|false| n4
  n4 --> n5
  n6 --> n7
  n7 --> n1
  n5 -->|true| n6
  n5 -->|false| n8
  n8 --> n9
  n10 --> n11
  n11 --> n12
  n12 --> n1
  n9 -->|true| n10
  n9 -->|false| n13
  n13 --> n14
  n15 --> n16
  n16 --> n1
  n14 -->|true| n15
  n14 -->|false| n17
  n17 --> n18
  n19 --> n20
  n20 -->|true| n21
  n20 -->|true| n22
  n21 --> n23
  n22 --> n23
  n23 --> n24
  n24 --> n1
  n18 -->|true| n19
  n18 -->|false| n25
  n25 --> n26
  n27 --> n28
  n28 --> n1
  n26 -->|true| n27
  n26 -->|false| n29
  n29 --> n30
  n31 --> n32
  n32 --> n1
  n30 -->|true| n31
  n30 -->|false| n33
  n33 --> n34
  n35 --> n36
  n36 --> n1
  n34 -->|true| n35
  n34 -->|false| n37
  n37 --> n38
  n39 --> n40
  n46 --> n47
  n47 --> n1
  n44 -->|true| n45
  n44 -->|false| n46
  n45 --> n48
  n42 -->|true| n43
  n42 -->|false| n44
  n43 --> n49
  n48 --> n49
  n40 -->|true| n41
  n40 -->|false| n42
  n41 --> n50
  n49 --> n50
  n50 --> n51
  n51 --> n1
  n38 -->|true| n39
  n38 -->|false| n52
  n52 --> n53
  n54 --> n55
  n55 --> n1
  n53 -->|true| n54
  n53 -->|false| n56
  n56 --> n57
  n58 --> n59
  n59 --> n1
  n57 -->|true| n58
  n57 -->|false| n60
  n60 --> n61
  n61 --> n62
  n62 --> n1
```

Observed path (trial 0, first 8 events): `cond@265` -> `ret@266` -> `def@264` -> `cond@134` -> `cond@138` -> `call@139` -> `ret@140` -> `def@133`

#### `parse_select_stmt` (src/tesseract/parser.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry parse_select_stmt"]):::entryNode
  n1(["exit"]):::exitNode
  n2["p.pos = p.pos + 1"]:::stmtNode
  n3["let mut distinct = false"]:::stmtNode
  n4{"if at_kw(p, #quot;DISTINCT#quot;)"}:::branchNode
  n5["distinct = true"]:::stmtNode
  n6["p.pos = p.pos + 1"]:::stmtNode
  n7("merge"):::mergeNode
  n8["let(star, columns) = match parse_select_list(p) { Ok(v) =#gt; v Err(e) =#gt; return Err..."]:::stmtNode
  n9{"match want_kw(p, #quot;FROM#quot;)"}:::branchNode
  n10["()"]:::stmtNode
  n11["return Err(e)"]:::stmtNode
  n12("merge"):::mergeNode
  n13{"match expect_table(p)"}:::branchNode
  n14["()"]:::stmtNode
  n15["return Err(e)"]:::stmtNode
  n16("merge"):::mergeNode
  n17["let mut filter : Expr ? = None"]:::stmtNode
  n18{"if at_kw(p, #quot;WHERE#quot;)"}:::branchNode
  n19["p.pos = p.pos + 1"]:::stmtNode
  n20{"match parse_expr(p)"}:::branchNode
  n21["filter"]:::stmtNode
  n22["return Err(e)"]:::stmtNode
  n23("merge"):::mergeNode
  n24("merge"):::mergeNode
  n25["let group_by : Array[Expr] =[]"]:::stmtNode
  n26{"if at_kw(p, #quot;GROUP#quot;)"}:::branchNode
  n27["p.pos = p.pos + 1"]:::stmtNode
  n28{"match want_kw(p, #quot;BY#quot;)"}:::branchNode
  n29["()"]:::stmtNode
  n30["return Err(e)"]:::stmtNode
  n31("merge"):::mergeNode
  n32{{"while true"}}:::loopNode
  n33["let e = match parse_expr(p) { Ok(v) =#gt; v Err(e) =#gt; return Err(e)}"]:::stmtNode
  n34["group_by.push(e)"]:::stmtNode
  n35{"if at_punct(p, #quot;,#quot;)"}:::branchNode
  n36["p.pos = p.pos + 1"]:::stmtNode
  n37["continue"]:::stmtNode
  n38("merge"):::mergeNode
  n39["break"]:::stmtNode
  n40("after-loop"):::mergeNode
  n41("merge"):::mergeNode
  n42["let order_by : Array[OrderTerm] =[]"]:::stmtNode
  n43{"if at_kw(p, #quot;ORDER#quot;)"}:::branchNode
  n44["p.pos = p.pos + 1"]:::stmtNode
  n45{"match want_kw(p, #quot;BY#quot;)"}:::branchNode
  n46["()"]:::stmtNode
  n47["return Err(e)"]:::stmtNode
  n48("merge"):::mergeNode
  n49{{"while true"}}:::loopNode
  n50["let t = match parse_order_term(p) { Ok(v) =#gt; v Err(e) =#gt; return Err(e)}"]:::stmtNode
  n51["order_by.push(t)"]:::stmtNode
  n52{"if at_punct(p, #quot;,#quot;)"}:::branchNode
  n53["p.pos = p.pos + 1"]:::stmtNode
  n54["continue"]:::stmtNode
  n55("merge"):::mergeNode
  n56["break"]:::stmtNode
  n57("after-loop"):::mergeNode
  n58("merge"):::mergeNode
  n59["let mut limit : Expr ? = None"]:::stmtNode
  n60{"if at_kw(p, #quot;LIMIT#quot;)"}:::branchNode
  n61["p.pos = p.pos + 1"]:::stmtNode
  n62{"match parse_expr(p)"}:::branchNode
  n63["limit"]:::stmtNode
  n64["return Err(e)"]:::stmtNode
  n65("merge"):::mergeNode
  n66("merge"):::mergeNode
  n67["let mut offset : Expr ? = None"]:::stmtNode
  n68{"if at_kw(p, #quot;OFFSET#quot;)"}:::branchNode
  n69["p.pos = p.pos + 1"]:::stmtNode
  n70{"match parse_expr(p)"}:::branchNode
  n71["offset"]:::stmtNode
  n72["return Err(e)"]:::stmtNode
  n73("merge"):::mergeNode
  n74("merge"):::mergeNode
  n75["let spec = { star, distinct, columns, filter, group_by, order_by, limit, offset,}"]:::stmtNode
  n76["Ok(Select(spec))"]:::stmtNode
  n0 --> n2
  n2 --> n3
  n3 --> n4
  n5 --> n6
  n4 -->|true| n5
  n6 --> n7
  n4 -->|false| n7
  n7 --> n8
  n8 --> n9
  n9 -->|true| n10
  n11 --> n1
  n9 -->|true| n11
  n10 --> n12
  n12 --> n13
  n13 -->|true| n14
  n15 --> n1
  n13 -->|true| n15
  n14 --> n16
  n16 --> n17
  n17 --> n18
  n19 --> n20
  n20 -->|true| n21
  n22 --> n1
  n20 -->|true| n22
  n21 --> n23
  n18 -->|true| n19
  n23 --> n24
  n18 -->|false| n24
  n24 --> n25
  n25 --> n26
  n27 --> n28
  n28 -->|true| n29
  n30 --> n1
  n28 -->|true| n30
  n29 --> n31
  n31 --> n32
  n33 --> n34
  n34 --> n35
  n36 --> n37
  n35 -->|true| n36
  n35 -->|false| n38
  n38 --> n39
  n32 -->|true| n33
  n39 -.->|back| n32
  n32 -->|false| n40
  n26 -->|true| n27
  n40 --> n41
  n26 -->|false| n41
  n41 --> n42
  n42 --> n43
  n44 --> n45
  n45 -->|true| n46
  n47 --> n1
  n45 -->|true| n47
  n46 --> n48
  n48 --> n49
  n50 --> n51
  n51 --> n52
  n53 --> n54
  n52 -->|true| n53
  n52 -->|false| n55
  n55 --> n56
  n49 -->|true| n50
  n56 -.->|back| n49
  n49 -->|false| n57
  n43 -->|true| n44
  n57 --> n58
  n43 -->|false| n58
  n58 --> n59
  n59 --> n60
  n61 --> n62
  n62 -->|true| n63
  n64 --> n1
  n62 -->|true| n64
  n63 --> n65
  n60 -->|true| n61
  n65 --> n66
  n60 -->|false| n66
  n66 --> n67
  n67 --> n68
  n69 --> n70
  n70 -->|true| n71
  n72 --> n1
  n70 -->|true| n72
  n71 --> n73
  n68 -->|true| n69
  n73 --> n74
  n68 -->|false| n74
  n74 --> n75
  n75 --> n76
  n76 --> n1
```

Observed path (trial 0, first 17 events): `def@935` -> `call@936` -> `cond@936` -> `def@937` -> `call@940` -> `call@942` -> `ret@942` -> `def@940` -> `def@933` -> `def@935` -> `call@936` -> `cond@936` -> `def@937` -> `call@940` -> `call@942` -> `ret@942` -> `def@940`

#### `parse_float` (src/tesseract/text.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry parse_float"]):::entryNode
  n1(["exit"]):::exitNode
  n2["let t = trim_ws(s)"]:::stmtNode
  n3["let n = t.length()"]:::stmtNode
  n4{"if (n == 0)"}:::branchNode
  n5["return None"]:::stmtNode
  n6("merge"):::mergeNode
  n7["let mut i = 0"]:::stmtNode
  n8["let mut negative = false"]:::stmtNode
  n9["let first = t.at(0).to_int()"]:::stmtNode
  n10{"if (first == 45)"}:::branchNode
  n11["negative = true"]:::stmtNode
  n12["i = 1"]:::stmtNode
  n13{"if (first == 43)"}:::branchNode
  n14["i = 1"]:::stmtNode
  n15("merge"):::mergeNode
  n16("merge"):::mergeNode
  n17{"if (i #gt;= n)"}:::branchNode
  n18["return None"]:::stmtNode
  n19("merge"):::mergeNode
  n20["let mut mantissa : Int64 = 0L"]:::stmtNode
  n21["let mut digits = 0"]:::stmtNode
  n22{{"while (i #lt; n)"}}:::loopNode
  n23["let c = t.at(i).to_int()"]:::stmtNode
  n24{"if ((c #lt; 48) &#124;&#124; (c #gt; 57))"}:::branchNode
  n25["break"]:::stmtNode
  n26("merge"):::mergeNode
  n27["mantissa = mantissa * 10L +(c - 48).to_int64()"]:::stmtNode
  n28["digits = digits + 1"]:::stmtNode
  n29{"if (digits #gt; 15)"}:::branchNode
  n30["return None"]:::stmtNode
  n31("merge"):::mergeNode
  n32["i = i + 1"]:::stmtNode
  n33("after-loop"):::mergeNode
  n34["let mut scale = 0"]:::stmtNode
  n35{"if ((i #lt; n) && (t.at(i).to_int() == 46))"}:::branchNode
  n36["i = i + 1"]:::stmtNode
  n37["let mut fraction = 0"]:::stmtNode
  n38{{"while (i #lt; n)"}}:::loopNode
  n39["let c = t.at(i).to_int()"]:::stmtNode
  n40{"if ((c #lt; 48) &#124;&#124; (c #gt; 57))"}:::branchNode
  n41["break"]:::stmtNode
  n42("merge"):::mergeNode
  n43["mantissa = mantissa * 10L +(c - 48).to_int64()"]:::stmtNode
  n44["scale = scale + 1"]:::stmtNode
  n45["fraction = fraction + 1"]:::stmtNode
  n46{"if ((digits + fraction) #gt; 15)"}:::branchNode
  n47["return None"]:::stmtNode
  n48("merge"):::mergeNode
  n49["i = i + 1"]:::stmtNode
  n50("after-loop"):::mergeNode
  n51{"if ((fraction == 0) && (digits == 0))"}:::branchNode
  n52["return None"]:::stmtNode
  n53("merge"):::mergeNode
  n54("merge"):::mergeNode
  n55{"if ((digits == 0) && (scale == 0))"}:::branchNode
  n56["return None"]:::stmtNode
  n57("merge"):::mergeNode
  n58{"if (i != n)"}:::branchNode
  n59["return None"]:::stmtNode
  n60("merge"):::mergeNode
  n61["let mut divisor = 1.0"]:::stmtNode
  n62["let mut k = 0"]:::stmtNode
  n63{{"while (k #lt; scale)"}}:::loopNode
  n64["divisor = divisor * 10.0"]:::stmtNode
  n65["k = k + 1"]:::stmtNode
  n66("after-loop"):::mergeNode
  n67["let value = mantissa.to_double() / divisor"]:::stmtNode
  n68{"if negative"}:::branchNode
  n69["Some(- value)"]:::stmtNode
  n70["Some(value)"]:::stmtNode
  n71("merge"):::mergeNode
  n0 --> n2
  n2 --> n3
  n3 --> n4
  n5 --> n1
  n4 -->|true| n5
  n4 -->|false| n6
  n6 --> n7
  n7 --> n8
  n8 --> n9
  n9 --> n10
  n11 --> n12
  n13 -->|true| n14
  n14 --> n15
  n13 -->|false| n15
  n10 -->|true| n11
  n10 -->|false| n13
  n12 --> n16
  n15 --> n16
  n16 --> n17
  n18 --> n1
  n17 -->|true| n18
  n17 -->|false| n19
  n19 --> n20
  n20 --> n21
  n21 --> n22
  n23 --> n24
  n24 -->|true| n25
  n24 -->|false| n26
  n26 --> n27
  n27 --> n28
  n28 --> n29
  n30 --> n1
  n29 -->|true| n30
  n29 -->|false| n31
  n31 --> n32
  n22 -->|true| n23
  n32 -.->|back| n22
  n22 -->|false| n33
  n33 --> n34
  n34 --> n35
  n36 --> n37
  n37 --> n38
  n39 --> n40
  n40 -->|true| n41
  n40 -->|false| n42
  n42 --> n43
  n43 --> n44
  n44 --> n45
  n45 --> n46
  n47 --> n1
  n46 -->|true| n47
  n46 -->|false| n48
  n48 --> n49
  n38 -->|true| n39
  n49 -.->|back| n38
  n38 -->|false| n50
  n50 --> n51
  n52 --> n1
  n51 -->|true| n52
  n51 -->|false| n53
  n35 -->|true| n36
  n53 --> n54
  n35 -->|false| n54
  n54 --> n55
  n56 --> n1
  n55 -->|true| n56
  n55 -->|false| n57
  n57 --> n58
  n59 --> n1
  n58 -->|true| n59
  n58 -->|false| n60
  n60 --> n61
  n61 --> n62
  n62 --> n63
  n64 --> n65
  n63 -->|true| n64
  n65 -.->|back| n63
  n63 -->|false| n66
  n66 --> n67
  n67 --> n68
  n68 -->|true| n69
  n68 -->|false| n70
  n69 --> n71
  n70 --> n71
  n71 --> n1
```

Observed path (trial 0, first 6 events): `call@301` -> `def@301` -> `def@302` -> `cond@303` -> `ret@304` -> `def@300`

#### `parse_insert_stmt` (src/tesseract/parser.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry parse_insert_stmt"]):::entryNode
  n1(["exit"]):::exitNode
  n2["p.pos = p.pos + 1"]:::stmtNode
  n3{"match want_kw(p, #quot;INTO#quot;)"}:::branchNode
  n4["()"]:::stmtNode
  n5["return Err(e)"]:::stmtNode
  n6("merge"):::mergeNode
  n7{"match expect_table(p)"}:::branchNode
  n8["()"]:::stmtNode
  n9["return Err(e)"]:::stmtNode
  n10("merge"):::mergeNode
  n11{"match want_punct(p, #quot;(#quot;)"}:::branchNode
  n12["()"]:::stmtNode
  n13["return Err(e)"]:::stmtNode
  n14("merge"):::mergeNode
  n15["let columns : Array[String] =[]"]:::stmtNode
  n16{{"while true"}}:::loopNode
  n17["let t = cur(p)"]:::stmtNode
  n18{"if at_punct(p, #quot;)#quot;)"}:::branchNode
  n19["return Err(syntax_at(t, #quot;expected a column name before `)`#quot;))"]:::stmtNode
  n20("merge"):::mergeNode
  n21["let name = match ident_name(p, expected a column name) { Ok(v) =#gt; v Err(e) =#gt; ret..."]:::stmtNode
  n22["columns.push(name)"]:::stmtNode
  n23{"if at_punct(p, #quot;,#quot;)"}:::branchNode
  n24["p.pos = p.pos + 1"]:::stmtNode
  n25["continue"]:::stmtNode
  n26("merge"):::mergeNode
  n27["break"]:::stmtNode
  n28("after-loop"):::mergeNode
  n29{"match want_punct(p, #quot;)#quot;)"}:::branchNode
  n30["()"]:::stmtNode
  n31["return Err(e)"]:::stmtNode
  n32("merge"):::mergeNode
  n33{"match want_kw(p, #quot;VALUES#quot;)"}:::branchNode
  n34["()"]:::stmtNode
  n35["return Err(e)"]:::stmtNode
  n36("merge"):::mergeNode
  n37{"match want_punct(p, #quot;(#quot;)"}:::branchNode
  n38["()"]:::stmtNode
  n39["return Err(e)"]:::stmtNode
  n40("merge"):::mergeNode
  n41["let values : Array[Expr] =[]"]:::stmtNode
  n42{{"while true"}}:::loopNode
  n43["let t = cur(p)"]:::stmtNode
  n44{"if at_punct(p, #quot;)#quot;)"}:::branchNode
  n45["return Err(syntax_at(t, #quot;expected a value before `)`#quot;))"]:::stmtNode
  n46("merge"):::mergeNode
  n47["let e = match parse_expr(p) { Ok(e) =#gt; e Err(err) =#gt; return Err(err)}"]:::stmtNode
  n48["values.push(e)"]:::stmtNode
  n49{"if at_punct(p, #quot;,#quot;)"}:::branchNode
  n50["p.pos = p.pos + 1"]:::stmtNode
  n51["continue"]:::stmtNode
  n52("merge"):::mergeNode
  n53["break"]:::stmtNode
  n54("after-loop"):::mergeNode
  n55{"match want_punct(p, #quot;)#quot;)"}:::branchNode
  n56["()"]:::stmtNode
  n57["return Err(e)"]:::stmtNode
  n58("merge"):::mergeNode
  n59{"if (columns.length() != values.length())"}:::branchNode
  n60["return Err(struct literal)"]:::stmtNode
  n61("merge"):::mergeNode
  n62["let mut target = Target::None"]:::stmtNode
  n63{"if at_kw(p, #quot;AT#quot;)"}:::branchNode
  n64["p.pos = p.pos + 1"]:::stmtNode
  n65{"match parse_target(p)"}:::branchNode
  n66["target"]:::stmtNode
  n67["return Err(e)"]:::stmtNode
  n68("merge"):::mergeNode
  n69("merge"):::mergeNode
  n70["Ok(Insert(columns, values, target))"]:::stmtNode
  n0 --> n2
  n2 --> n3
  n3 -->|true| n4
  n5 --> n1
  n3 -->|true| n5
  n4 --> n6
  n6 --> n7
  n7 -->|true| n8
  n9 --> n1
  n7 -->|true| n9
  n8 --> n10
  n10 --> n11
  n11 -->|true| n12
  n13 --> n1
  n11 -->|true| n13
  n12 --> n14
  n14 --> n15
  n15 --> n16
  n17 --> n18
  n19 --> n1
  n18 -->|true| n19
  n18 -->|false| n20
  n20 --> n21
  n21 --> n22
  n22 --> n23
  n24 --> n25
  n23 -->|true| n24
  n23 -->|false| n26
  n26 --> n27
  n16 -->|true| n17
  n27 -.->|back| n16
  n16 -->|false| n28
  n28 --> n29
  n29 -->|true| n30
  n31 --> n1
  n29 -->|true| n31
  n30 --> n32
  n32 --> n33
  n33 -->|true| n34
  n35 --> n1
  n33 -->|true| n35
  n34 --> n36
  n36 --> n37
  n37 -->|true| n38
  n39 --> n1
  n37 -->|true| n39
  n38 --> n40
  n40 --> n41
  n41 --> n42
  n43 --> n44
  n45 --> n1
  n44 -->|true| n45
  n44 -->|false| n46
  n46 --> n47
  n47 --> n48
  n48 --> n49
  n50 --> n51
  n49 -->|true| n50
  n49 -->|false| n52
  n52 --> n53
  n42 -->|true| n43
  n53 -.->|back| n42
  n42 -->|false| n54
  n54 --> n55
  n55 -->|true| n56
  n57 --> n1
  n55 -->|true| n57
  n56 --> n58
  n58 --> n59
  n60 --> n1
  n59 -->|true| n60
  n59 -->|false| n61
  n61 --> n62
  n62 --> n63
  n64 --> n65
  n65 -->|true| n66
  n67 --> n1
  n65 -->|true| n67
  n66 --> n68
  n63 -->|true| n64
  n68 --> n69
  n63 -->|false| n69
  n69 --> n70
  n70 --> n1
```

Observed path (trial 0, first 4 events): `call@717` -> `call@719` -> `ret@719` -> `def@715`

#### `label_of` (src/tesseract/exec.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry label_of"]):::entryNode
  n1(["exit"]):::exitNode
  n2{"match e"}:::branchNode
  n3["render(v)"]:::stmtNode
  n4["*"]:::stmtNode
  n5["name"]:::stmtNode
  n6["- + label_of(inner)"]:::stmtNode
  n7["NOT  + label_of(inner)"]:::stmtNode
  n8["(+ label_of(a) +   + op +   + label_of(b) +)"]:::stmtNode
  n9["label_of(a) +  LIKE  + label_of(b)"]:::stmtNode
  n10["let b = StringBuilder::StringBuilder()"]:::stmtNode
  n11["b.write_string(label_of(a))"]:::stmtNode
  n12["b.write_string( IN ()"]:::stmtNode
  n13["let mut i = 0"]:::stmtNode
  n14{{"while (i #lt; list.length())"}}:::loopNode
  n15{"if (i #gt; 0)"}:::branchNode
  n16["b.write_string(, )"]:::stmtNode
  n17("merge"):::mergeNode
  n18["b.write_string(label_of(list[i]))"]:::stmtNode
  n19["i = i + 1"]:::stmtNode
  n20("after-loop"):::mergeNode
  n21["b.write_string())"]:::stmtNode
  n22["b.to_string()"]:::stmtNode
  n23["label_of(a) +(if negated {  IS NOT NULL} else {  IS NULL})"]:::stmtNode
  n24["let b = StringBuilder::StringBuilder()"]:::stmtNode
  n25["b.write_string(name)"]:::stmtNode
  n26["b.write_string(()"]:::stmtNode
  n27["let mut i = 0"]:::stmtNode
  n28{{"while (i #lt; args.length())"}}:::loopNode
  n29{"if (i #gt; 0)"}:::branchNode
  n30["b.write_string(, )"]:::stmtNode
  n31("merge"):::mergeNode
  n32["b.write_string(label_of(args[i]))"]:::stmtNode
  n33["i = i + 1"]:::stmtNode
  n34("after-loop"):::mergeNode
  n35["b.write_string())"]:::stmtNode
  n36["b.to_string()"]:::stmtNode
  n37("merge"):::mergeNode
  n0 --> n2
  n2 -->|true| n3
  n2 -->|true| n4
  n2 -->|true| n5
  n2 -->|true| n6
  n2 -->|true| n7
  n2 -->|true| n8
  n2 -->|true| n9
  n10 --> n11
  n11 --> n12
  n12 --> n13
  n13 --> n14
  n15 -->|true| n16
  n16 --> n17
  n15 -->|false| n17
  n17 --> n18
  n18 --> n19
  n14 -->|true| n15
  n19 -.->|back| n14
  n14 -->|false| n20
  n20 --> n21
  n21 --> n22
  n2 -->|true| n10
  n2 -->|true| n23
  n24 --> n25
  n25 --> n26
  n26 --> n27
  n27 --> n28
  n29 -->|true| n30
  n30 --> n31
  n29 -->|false| n31
  n31 --> n32
  n32 --> n33
  n28 -->|true| n29
  n33 -.->|back| n28
  n28 -->|false| n34
  n34 --> n35
  n35 --> n36
  n2 -->|true| n24
  n3 --> n37
  n4 --> n37
  n5 --> n37
  n6 --> n37
  n7 --> n37
  n8 --> n37
  n9 --> n37
  n22 --> n37
  n23 --> n37
  n36 --> n37
  n37 --> n1
```

Observed path (trial 0, first 24 events): `call@1344` -> `call@1347` -> `call@1344` -> `call@1347` -> `call@1344` -> `call@1347` -> `call@1344` -> `call@1347` -> `call@1344` -> `call@1347` -> `call@1344` -> `call@1347` -> `call@1344` -> `budget@1344` -> `call@1347` -> `call@1348` -> `call@1349` -> `call@1349` -> `call@1350` -> `call@1350` -> `call@1352` -> `def@1352` -> `call@1353` -> `call@1353`

### 4.2 CFG findings

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| BUDGET-EXCEEDED | warning | unknown | plane_cells | cmd/gui/state.mbt:246 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | execute | src/tesseract/exec.mbt:46 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | char_at | src/tesseract/text.mbt:73 | project | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | run_stmt | src/tesseract/exec.mbt:80 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | filter_rows | src/tesseract/exec.mbt:122 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | validate_filter | src/tesseract/exec.mbt:176 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | eval_column | src/tesseract/exec.mbt:437 | project | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | check_columns | src/tesseract/exec.mbt:237 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | check_columns_with | src/tesseract/exec.mbt:242 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | check_columns_in_list | src/tesseract/exec.mbt:278 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | as_int | src/tesseract/exec.mbt:323 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | eval_value | src/tesseract/exec.mbt:341 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | eval_bool | src/tesseract/exec.mbt:401 | project | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | eval_bool | src/tesseract/exec.mbt:393 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | eval_binary | src/tesseract/exec.mbt:475 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | comparable | src/tesseract/exec.mbt:521 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | arithmetic | src/tesseract/exec.mbt:543 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | eval_like | src/tesseract/exec.mbt:618 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | eval_in | src/tesseract/exec.mbt:649 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | scalar1 | src/tesseract/exec.mbt:757 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | run_update | src/tesseract/exec.mbt:1208 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | run_delete | src/tesseract/exec.mbt:1304 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | label_of | src/tesseract/exec.mbt:1344 | project | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | label_of | src/tesseract/exec.mbt:1342 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | has_aggregate | src/tesseract/exec.mbt:1391 | project | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | has_aggregate | src/tesseract/exec.mbt:1388 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | run_select | src/tesseract/exec.mbt:1482 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | group_key | src/tesseract/exec.mbt:1636 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | slice_rows | src/tesseract/exec.mbt:1883 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | format_response | src/tesseract/types.mbt:179 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | parse_coords_raw | src/tesseract/coords.mbt:352 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | parse_coords | src/tesseract/coords.mbt:381 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | at_kw | src/tesseract/parser.mbt:181 | project | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | parse_unary | src/tesseract/parser.mbt:513 | project | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | slab_violations | src/tesseract/sudoku.mbt:156 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | is_solution | src/tesseract/sudoku.mbt:230 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | all_slabs | src/tesseract/lattice.mbt:148 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | json_escape | src/tesseract/serialize.mbt:19 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | export_tsr | src/tesseract/serialize.mbt:52 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | resolve_import_position | src/tesseract/serialize.mbt:139 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | unescape_markdown | src/tesseract/serialize.mbt:302 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | export_markdown | src/tesseract/serialize.mbt:379 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | import_markdown | src/tesseract/serialize.mbt:458 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | export_sql | src/tesseract/serialize.mbt:600 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | split_statements | src/tesseract/serialize.mbt:628 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | import_sql | src/tesseract/serialize.mbt:722 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | render_lattice | src/tesseract/serialize.mbt:826 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | rows_from | src/tesseract_dgp/dgp.mbt:18 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | similarity_score | src/tesseract_memory/score.mbt:82 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | collect_paths | src/tesseract_memory/score.mbt:203 | project | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | collect_paths | src/tesseract_memory/score.mbt:194 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | score_entry | src/tesseract_memory/search.mbt:390 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |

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
  t0["source: value"]:::src
  t1["source: value"]:::src
  t2["source: value"]:::src
  t3["source: value"]:::src
  t4["source: value"]:::src
  t5["source: self"]:::src
  t6["x = ?"]:::step
  t7["x = ?"]:::step
  t8["x = ?"]:::step
  t9["x = ?"]:::step
  t10["#lt;ret#gt; = ?"]:::step
  t11["source: self"]:::src
  t12["source: n"]:::src
  t13["v = ?"]:::step
  t14["source: self"]:::src
  t15["source: n"]:::src
  t16["v = ?"]:::step
  t17["source: self"]:::src
  t18["source: n"]:::src
  t19["v = ?"]:::step
  t20["source: self"]:::src
  t21["source: n"]:::src
  t22["v = ?"]:::step
  t23["source: self"]:::src
  t24["source: n"]:::src
  t25["v = ?"]:::step
  t26["source: self"]:::src
  t27["source: items"]:::src
  t28[["index: items[?]"]]:::sink
  t29["#lt;ret#gt; = ?"]:::step
  t30["source: self"]:::src
  t31["source: items"]:::src
  t32[["index: items[?]"]]:::sink
  t33["#lt;ret#gt; = ?"]:::step
  t34["source: self"]:::src
  t35["source: items"]:::src
  t36[["index: items[?]"]]:::sink
  t37["#lt;ret#gt; = ?"]:::step
  t38["source: self"]:::src
  t39["source: items"]:::src
  t5 -->|propagates| t6
  t7 -->|propagates| t7
  t8 -->|propagates| t8
  t9 -->|propagates| t9
  t9 -->|propagates| t10
  t11 -->|propagates| t13
  t12 -->|propagates| t13
  t14 -->|propagates| t16
  t15 -->|propagates| t16
  t17 -->|propagates| t19
  t18 -->|propagates| t19
  t20 -->|propagates| t22
  t21 -->|propagates| t22
  t23 -->|propagates| t25
  t24 -->|propagates| t25
  t27 -->|reaches-sink| t28
  t26 -->|reaches-sink| t28
  t27 -->|propagates| t29
  t26 -->|propagates| t29
  t31 -->|reaches-sink| t32
  t30 -->|reaches-sink| t32
  t31 -->|propagates| t33
  t30 -->|propagates| t33
  t35 -->|reaches-sink| t36
  t34 -->|reaches-sink| t36
  t35 -->|propagates| t37
  t34 -->|propagates| t37
```

### 5.1 Taint sinks

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| TAINT-INDEX | warning | unknown | Rng::pick | qa/fuzz/fuzz.mbt:63 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | sort_indices | src/tesseract/exec.mbt:1766 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | index_before | src/tesseract/exec.mbt:1823 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | index_before | src/tesseract/exec.mbt:1824 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | slice_array | src/tesseract/exec.mbt:1848 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | syntax_here | src/tesseract/parser.mbt:111 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | cur | src/tesseract/parser.mbt:142 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | at_eof | src/tesseract/parser.mbt:148 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | at_punct | src/tesseract/parser.mbt:171 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | at_kw | src/tesseract/parser.mbt:180 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | ident_name | src/tesseract/parser.mbt:214 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | cmp_op | src/tesseract/parser.mbt:331 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | parse_signed_int | src/tesseract/parser.mbt:639 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |

### 5.2 L2 abstract findings (may-analysis)

Abstract interpretation joins all paths and widens loops, so these alarms are *may* properties: a hit means the abstract state cannot exclude the defect, not that a concrete input was observed. Three rules keep the may-analysis from crying wolf. A branch that is unreachable in ONE iteration of a loop is not reported, because the loop's state changes between the iterations. A tainted index is only claimed when the container is known to be an array: the analyzer cannot see the type of a struct's field, and a Map's key is not an offset that untrusted input chose. And an allocation size that is PROVABLY CONSTANT is not claimed as one that untrusted input chose: no tainted value controls a size that is the same on every input.

**Scope.** The abstract layer analysed 926 of 926 — every function the abstract layer can analyse, in 114389 steps.

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| TAINT-INDEX | error | unknown | Rng::pick | qa/fuzz/fuzz.mbt:63 | project | tainted value from parameters `self` and `items` may reach an array index / buffer offset | L2-abstract | 0.6 |
| UNREACHABLE | info | certain | list_files | cmd/sa/main.mbt:187 | project | else-branch is unreachable for the abstract input set | L2-abstract | 0.8 |
| UNREACHABLE | info | certain | eval_in | src/tesseract/exec.mbt:676 | project | then-branch is unreachable for the abstract input set | L2-abstract | 0.8 |
| UNREACHABLE | info | certain | eval_in | src/tesseract/exec.mbt:682 | project | then-branch is unreachable for the abstract input set | L2-abstract | 0.8 |
| TAINT-INDEX | error | unknown | order_rows | src/tesseract/exec.mbt:1748 | project | tainted value from parameters `rows` and `terms` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | sort_indices | src/tesseract/exec.mbt:1766 | project | tainted value from parameter `lo` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | index_before | src/tesseract/exec.mbt:1823 | project | tainted value from parameter `a` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | index_before | src/tesseract/exec.mbt:1824 | project | tainted value from parameter `b` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | digit_at | src/tesseract/sudoku.mbt:48 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | cell_insert_statement | src/tesseract/sudoku.mbt:105 | project | tainted value from parameter `p` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | line_violations | src/tesseract/sudoku.mbt:124 | project | tainted value from parameter `lat` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | slab_violations | src/tesseract/sudoku.mbt:181 | project | tainted value from parameter `lat` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | slab_violations | src/tesseract/sudoku.mbt:183 | project | tainted value from parameters `d` and `lat` may reach an array index / buffer offset | L2-abstract | 0.6 |

### 5.3 EVA findings (evolved value analysis)

The evolved value analysis rides on the same fixpoint and asks the second question about a value: not *what is its range* but *what happens when it is used*. These are the memory-safety and undefined-behaviour classes, mapped onto what MoonBit actually does — MoonBit's integer arithmetic WRAPS instead of trapping, so an overflow here is a silent wrong value and not a crash.

The index class is proved by the interval the abstract domain already computes — the array's length and the index's range are both known, so the comparison covers the whole input abstraction — and it is filed here because an index is a value USED to address storage.

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| INDEX-OOB | error | unknown | take_format | cmd/memory_db/main.mbt:125 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| NONE-DEREF | error | unknown | Tesseract::delete | src/tesseract/db.mbt:749 | project | the unwrapped Option may be None, and the runtime turns that into a panic | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | geometry_predicate | src/tesseract/exec.mbt:903 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | geometry_predicate | src/tesseract/exec.mbt:913 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | run_insert | src/tesseract/exec.mbt:1141 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | sort_indices | src/tesseract/exec.mbt:1762 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | sort_indices | src/tesseract/exec.mbt:1766 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | sort_indices | src/tesseract/exec.mbt:1771 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | index_before | src/tesseract/exec.mbt:1823 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | index_before | src/tesseract/exec.mbt:1824 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | char_at | src/tesseract/text.mbt:73 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | char_at | src/tesseract/text.mbt:74 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | char_at | src/tesseract/text.mbt:78 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | char_at | src/tesseract/text.mbt:84 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | char_at | src/tesseract/text.mbt:85 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | slice | src/tesseract/text.mbt:141 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | slice | src/tesseract/text.mbt:147 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | read_escape | src/tesseract/lexer.mbt:184 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | read_escape | src/tesseract/lexer.mbt:186 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | read_escape | src/tesseract/lexer.mbt:188 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | read_escape | src/tesseract/lexer.mbt:190 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | read_escape | src/tesseract/lexer.mbt:192 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | scan_text | src/tesseract/lexer.mbt:207 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | scan_text | src/tesseract/lexer.mbt:213 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | skip_line_comment | src/tesseract/lexer.mbt:243 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | skip_line_comment | src/tesseract/lexer.mbt:249 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | skip_block_comment | src/tesseract/lexer.mbt:265 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | skip_block_comment | src/tesseract/lexer.mbt:266 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | skip_block_comment | src/tesseract/lexer.mbt:267 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | skip_block_comment | src/tesseract/lexer.mbt:268 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | skip_block_comment | src/tesseract/lexer.mbt:270 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | scan_int | src/tesseract/lexer.mbt:298 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | parse_coords_raw | src/tesseract/coords.mbt:372 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | slab_violations | src/tesseract/sudoku.mbt:198 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | slab_violations | src/tesseract/sudoku.mbt:215 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | json_path_bracket | src/tesseract/jsonpath.mbt:91 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | json_path_bracket | src/tesseract/jsonpath.mbt:98 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | json_path_bracket | src/tesseract/jsonpath.mbt:101 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | json_path_bracket | src/tesseract/jsonpath.mbt:107 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | json_path_bracket | src/tesseract/jsonpath.mbt:111 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | json_path_bracket | src/tesseract/jsonpath.mbt:119 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | json_path_bracket | src/tesseract/jsonpath.mbt:129 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | rows_from | src/tesseract_dgp/dgp.mbt:31 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | join_body | src/tesseract_memory_db/markdown.mbt:525 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | command | src/tesseract_memory_cli/cli.mbt:642 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | branch_of | src/tesseract_memory_cli/cli.mbt:1035 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |

### 5.4 The global region

MoonBit resolves top-level bindings by DEPENDENCY, not by file order: a global may read a global declared later in the file. The analyzer evaluates the global region once, in dependency order, outside the trials -- so a global's value does not depend on the input the analyzer happened to sample.

A top-level binding is IMMUTABLE in MoonBit: `let mut` at the top level is a parse error, so a global is a constant of the module. The analyzer still leaves a global unknown when the module assigns to it, because the analyzer does not compile the target and cannot know that the assignment is an error.

| Global | Type | Value | Location | State |
| --- | --- | --- | --- | --- |
| `db` | @tesseract.Tesseract | ? | cmd/gui/state.mbt:54 | resolved in dependency order |
| `DIM` | Int64 | 4 | src/tesseract/coords.mbt:41 | resolved in dependency order |
| `cli` | Cli | ? | cmd/main/main.mbt:47 | resolved in dependency order |
| `PAGE` | String | "cmd/gui/web/index.html" | cmd/gui/main.mbt:12 | resolved in dependency order |
| `nasty` | Array[String] | ["'", """, "`", ";", ",", "(", ")", "*", "-", "/", "%", "=", "<", ">", ".", "?", ":", "!", "&", "|", "^", "~", "$", "@", "#", "\", "{", "}", "[", "]", "
", "	", "", " ", "0", "9", "x", "SELECT", "FROM", "苹果", "🍎 ", "?{a0}", "?{2028}", "?{feff}"] | qa/fuzz/fuzz.mbt:101 | resolved in dependency order |
| `ROUNDS` | Int32 | 3000 | qa/fuzz/fuzz_test.mbt:36 | resolved in dependency order |
| `LOG_TAIL` | Int32 | 40 | cmd/gui/state.mbt:71 | resolved in dependency order |
| `MAX_LOGS` | Int32 | 100 | src/tesseract/logger.mbt:14 | resolved in dependency order |
| `MAX_SIDE` | Int64 | 215 | src/tesseract/coords.mbt:55 | resolved in dependency order |
| `META_DDL` | String | "CREATE TABLE IF NOT EXISTS sudoku_met..." | src/tesseract_sqlite/store.mbt:72 | resolved in dependency order |
| `NO_DIGIT` | Int64 | 0 | src/tesseract/coords.mbt:62 | resolved in dependency order |
| `RUNS_DDL` | String | "CREATE TABLE IF NOT EXISTS sa_runs (i..." | src/tesseract_sa/store.mbt:15 | resolved in dependency order |
| `CELLS_DDL` | String | "CREATE TABLE IF NOT EXISTS sudoku_cel..." | src/tesseract_sqlite/store.mbt:68 | resolved in dependency order |
| `DEBUG_ENV` | String | "TESSERACT_DEBUG" | cmd/gui/main.mbt:21 | resolved in dependency order |
| `FILES_DDL` | String | "CREATE TABLE IF NOT EXISTS sa_files (..." | src/tesseract_sa/store.mbt:18 | resolved in dependency order |
| `INDEX_DDL` | String | "CREATE TABLE IF NOT EXISTS tesseract_..." | src/tesseract_memory_index/index.mbt:57 | resolved in dependency order |
| `INT64_MAX` | Int64 | ? | src/tesseract/lexer.mbt:278 | resolved in dependency order |
| `PROBE_NOW` | Int64 | ? | qa/contract_probe/probe.mbt:69 | resolved in dependency order |
| `cmd_query` | @proton_contract.Command[QueryReq, QueryResp] | ? | cmd/gui/commands.mbt:198 | resolved in dependency order |
| `cmd_state` | @proton_contract.Command[StateReq, StateResp] | ? | cmd/gui/commands.mbt:180 | resolved in dependency order |
| `cmd_write` | @proton_contract.Command[WriteReq, WriteResp] | ? | cmd/gui/commands.mbt:192 | resolved in dependency order |
| `templates` | Array[String] | ["SELECT * FROM tesseract;", "SELECT * FROM tesseract WHERE key = 'a';", "SELECT key, value FROM tesseract WHER...", "SELECT count(*) FROM tesseract;", "SELECT json_extract(value, '$.a') FRO...", "INSERT INTO tesseract (key,value) VAL...", "INSERT INTO tesseract (key,value,digi...", "UPDATE tesseract SET value = 'x' WHER...", "DELETE FROM tesseract WHERE key = 'k';", "BEGIN;", "COMMIT;", "ROLLBACK;", "SAVEPOINT s1;", "ROLLBACK TO s1;", "RELEASE s1;", "CREATE DATABASE t;"] | qa/fuzz/fuzz.mbt:83 | resolved in dependency order |
| `BYKIND_DDL` | String | "CREATE TABLE IF NOT EXISTS sa_by_kind..." | src/tesseract_sa/store.mbt:27 | resolved in dependency order |
| `HEADER_KEY` | String | "tesseract-memory" | src/tesseract_memory_db/format.mbt:26 | resolved in dependency order |
| `KIND_LABEL` | String | "kind" | src/tesseract_memory/metadata.mbt:44 | resolved in dependency order |
| `MD_TRAILER` | String | "<!-- tesseract-memory: end -->" | src/tesseract_memory_db/markdown.mbt:81 | resolved in dependency order |
| `cmd_export` | @proton_contract.Command[ExportReq, ExportResp] | ? | cmd/gui/commands.mbt:210 | resolved in dependency order |
| `cmd_import` | @proton_contract.Command[ImportReq, ImportResp] | ? | cmd/gui/commands.mbt:216 | resolved in dependency order |
| `store_lock` | @async.Mutex | ? | cmd/gui/commands.mbt:228 | resolved in dependency order |
| `vocabulary` | Array[String] | ["SELECT", "INSERT", "INTO", "UPDATE", "DELETE", "CREATE", "DROP", "TABLE", "tesseract", "WHERE", "SET", "VALUES", "KEY", "VALUE", "DIGIT", "POSITION", "AND", "OR", "NOT", "NULL", "IS", "LIKE", "BETWEEN", "IN", "EXISTS", "LIMIT", "OFFSET", "ORDER", "BY", "GROUP", "HAVING", "ASC", "DESC", "AT", "COORDS", "BEGIN", "COMMIT", "ROLLBACK", "SAVEPOINT", "RELEASE", "TO", "TRUE", "FALSE", "json_extract", "count", "sum", "min", "max", "avg", "line", "slab", "peers", "left", "right", "structure", "json", "'a'", "'b'", "'k'", "0", "1", "2", "3", "42", "-1", "1.5", "x", "=", "==", "!=", "<", ">", "<=", ">=", "+", "-", "*", "/", "%", "(", ")", ",", ";", ".", "?", ":", "'", """, "`", " "] | qa/fuzz/fuzz.mbt:68 | resolved in dependency order |
| `MAX_INSTANT` | Int64 | ? | src/tesseract_memory/ttl.mbt:100 | resolved in dependency order |
| `cmd_lattice` | @proton_contract.Command[LatticeReq, LatticeResp] | ? | cmd/gui/commands.mbt:186 | resolved in dependency order |
| `FINDINGS_DDL` | String | "CREATE TABLE IF NOT EXISTS sa_finding..." | src/tesseract_sa/store.mbt:21 | resolved in dependency order |
| `HAND_WRITTEN` | String | "---
tesseract-memory: markdown-1
cloc..." | src/tesseract_memory_db/markdown_test.mbt:37 | resolved in dependency order |
| `MD_FORMAT_ID` | String | "markdown-2" | src/tesseract_memory_db/markdown.mbt:77 | resolved in dependency order |
| `UNPARSED_DDL` | String | "CREATE TABLE IF NOT EXISTS sa_unparse..." | src/tesseract_sa/store.mbt:24 | resolved in dependency order |
| `cmd_geometry` | @proton_contract.Command[GeometryReq, GeometryResp] | ? | cmd/gui/commands.mbt:204 | resolved in dependency order |
| `parser_codes` | Array[String] | ["INVALID_SYNTAX", "EMPTY_SQL", "UNSUPPORTED_SQL", "INVALID_COLUMNS"] | qa/fuzz/fuzz_test.mbt:30 | resolved in dependency order |
| `NEVER_EXPIRES` | Int64 | ? | src/tesseract_memory/memory.mbt:70 | resolved in dependency order |
| `allowed_codes` | Array[String] | ["INVALID_INPUT", "INVALID_DIGIT", "INVALID_POSITION", "INVALID_COLUMNS", "INVALID_SYNTAX", "KEY_NOT_FOUND", "POSITION_NOT_FOUND", "POSITION_EMPTY", "POSITION_OUT_OF_RANGE", "SUDOKU_CONFLICT", "UNSUPPORTED_SQL", "EMPTY_SQL"] | qa/fuzz/fuzz_test.mbt:22 | resolved in dependency order |
| `FORMAT_VERSION` | Int64 | 1 | src/tesseract_memory_db/format.mbt:34 | resolved in dependency order |
| `ENTRY_INDEX_DDL` | String | "CREATE INDEX IF NOT EXISTS tesseract_..." | src/tesseract_memory_index/index.mbt:62 | resolved in dependency order |
| `VERSION_RING_DEPTH` | Int32 | 4 | src/tesseract_memory/entry.mbt:15 | resolved in dependency order |
| `CHECKPOINT_MAX_SIDE` | Int64 | 10 | src/tesseract_memory_db/store.mbt:137 | resolved in dependency order |
| `CHECKPOINT_MIN_SIDE` | Int64 | 4 | src/tesseract_memory_db/store.mbt:120 | resolved in dependency order |


### 5.5 Where the allocations live

MoonBit has no addresses: there is no pointer type, no address arithmetic and no address space, so a hardware memory model -- frames at fixed addresses, a heap, MMIO registers -- has nothing to model here. What there IS to model is placement. A **global** binding lives in the module's global region. An allocation that does not **escape** the function that made it could live in that function's frame. An allocation that **escapes** -- returned, stored into another object, handed to a call the analyzer cannot see into -- outlives the frame, so it is heap-allocated. A value from **outside** the analysed module has a region the analyzer cannot name.

The classification is STATIC: it is computed over the AST, so it does not depend on which inputs a run sampled.

Allocation sites: 163 — HEAP 107, FRAME 51, GLOBAL 5.

| Allocation | Kind | Region | Location | Why |
| --- | --- | --- | --- | --- |
| <global> | array literal | **GLOBAL** — global region | qa/fuzz/fuzz.mbt:68 | bound to the top-level name vocabulary |
| <global> | array literal | **GLOBAL** — global region | qa/fuzz/fuzz.mbt:83 | bound to the top-level name templates |
| <global> | array literal | **GLOBAL** — global region | qa/fuzz/fuzz.mbt:101 | bound to the top-level name nasty |
| <global> | array literal | **GLOBAL** — global region | qa/fuzz/fuzz_test.mbt:22 | bound to the top-level name allowed_codes |
| <global> | array literal | **GLOBAL** — global region | qa/fuzz/fuzz_test.mbt:30 | bound to the top-level name parser_codes |
| token_soup | array literal | **HEAP** — heap (escapes the frame) | qa/fuzz/fuzz.mbt:112 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| mutated | array literal | **HEAP** — heap (escapes the frame) | qa/fuzz/fuzz.mbt:135 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| mutated | array literal | **HEAP** — heap (escapes the frame) | qa/fuzz/fuzz.mbt:155 | returned, so it outlives the frame |
| noise | array literal | **HEAP** — heap (escapes the frame) | qa/fuzz/fuzz.mbt:170 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| plane_cells | array literal | **HEAP** — heap (escapes the frame) | cmd/gui/state.mbt:248 | returned as the last expression of the function, so it outlives the frame |
| log_views | array literal | **HEAP** — heap (escapes the frame) | cmd/gui/state.mbt:283 | returned as the last expression of the function, so it outlives the frame |
| demo_response | array literal | **FRAME** — frame (does not escape) | cmd/gui/commands.mbt:517 | bound to the local steps and never leaves the frame |
| parse_side_option | array literal | **FRAME** — frame (does not escape) | cmd/main/main.mbt:91 | bound to the local rest and never leaves the frame |
| take_index | array literal | **FRAME** — frame (does not escape) | cmd/memory_db/main.mbt:90 | bound to the local rest and never leaves the frame |
| take_format | array literal | **FRAME** — frame (does not escape) | cmd/memory_db/main.mbt:117 | bound to the local rest and never leaves the frame |
| new_db | array literal | **FRAME** — frame (does not escape) | src/tesseract/db.mbt:106 | bound to the local cells and never leaves the frame |
| Tesseract::set_side | array literal | **FRAME** — frame (does not escape) | src/tesseract/db.mbt:155 | bound to the local carried and never leaves the frame |
| Tesseract::set_side | array literal | **HEAP** — heap (escapes the frame) | src/tesseract/db.mbt:182 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| Tesseract::select | array literal | **FRAME** — frame (does not escape) | src/tesseract/db.mbt:508 | bound to the local rows and never leaves the frame |
| find_all_by_key | array literal | **HEAP** — heap (escapes the frame) | src/tesseract/db.mbt:687 | returned, so it outlives the frame |
| Tesseract::line_query | array literal | **FRAME** — frame (does not escape) | src/tesseract/db.mbt:801 | bound to the local rows and never leaves the frame |
| Tesseract::slab_query | array literal | **FRAME** — frame (does not escape) | src/tesseract/db.mbt:838 | bound to the local rows and never leaves the frame |
| Tesseract::peer_query | array literal | **FRAME** — frame (does not escape) | src/tesseract/db.mbt:871 | bound to the local rows and never leaves the frame |
| truncate_to | array literal | **HEAP** — heap (escapes the frame) | src/tesseract/txn.mbt:159 | stored into another object, so it outlives the frame |
| Tesseract::rollback_to | array literal | **HEAP** — heap (escapes the frame) | src/tesseract/txn.mbt:296 | stored into another object, so it outlives the frame |
| Tesseract::release_savepoint | array literal | **HEAP** — heap (escapes the frame) | src/tesseract/txn.mbt:322 | stored into another object, so it outlives the frame |
| all_rows | array literal | **HEAP** — heap (escapes the frame) | src/tesseract/exec.mbt:103 | returned as the last expression of the function, so it outlives the frame |
| filter_rows | array literal | **FRAME** — frame (does not escape) | src/tesseract/exec.mbt:135 | bound to the local kept and never leaves the frame |
| run_select | array literal | **FRAME** — frame (does not escape) | src/tesseract/exec.mbt:1507 | bound to the local out and never leaves the frame |
| group_rows | array literal | **FRAME** — frame (does not escape) | src/tesseract/exec.mbt:1562 | bound to the local keys and never leaves the frame |
| group_rows | array literal | **HEAP** — heap (escapes the frame) | src/tesseract/exec.mbt:1563 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| group_rows | array literal | **FRAME** — frame (does not escape) | src/tesseract/exec.mbt:1581 | bound to the local out and never leaves the frame |
| group_rows | array literal | **FRAME** — frame (does not escape) | src/tesseract/exec.mbt:1586 | bound to the local computed and never leaves the frame |
| group_rows | array literal | **FRAME** — frame (does not escape) | src/tesseract/exec.mbt:1603 | bound to the local wanted and never leaves the frame |
| group_rows | array literal | **FRAME** — frame (does not escape) | src/tesseract/exec.mbt:1605 | bound to the local all and never leaves the frame |
| apply_columns | array literal | **FRAME** — frame (does not escape) | src/tesseract/exec.mbt:1673 | bound to the local wanted and never leaves the frame |
| apply_columns | array literal | **FRAME** — frame (does not escape) | src/tesseract/exec.mbt:1674 | bound to the local derived and never leaves the frame |
| apply_columns | array literal | **FRAME** — frame (does not escape) | src/tesseract/exec.mbt:1684 | bound to the local out and never leaves the frame |
| apply_columns | array literal | **FRAME** — frame (does not escape) | src/tesseract/exec.mbt:1686 | bound to the local computed and never leaves the frame |
| order_rows | array literal | **FRAME** — frame (does not escape) | src/tesseract/exec.mbt:1728 | bound to the local keys and never leaves the frame |

_Showing the first 40 of 163 allocation sites._


#### 5.5.1 A collection that only grows

MoonBit's type system makes the MEMORY-LEAK class inexpressible in safe code: there is no `free`, and every allocation is the garbage collector's business. One shape survives that, and this check reports it. A **module-level** collection -- a top-level `let`, which lives for as long as the module does -- that is only ever **added** to: nothing in the module ever removes an element from it, and nothing ever replaces it with a fresh one; and that is added to inside a **loop whose trip count the analyzer cannot bound**. The loop can run any number of times, every iteration adds an element, and nothing ever takes one away, so the collection grows without bound.

What is NOT claimed: a collection filled once at start-up, or once per call -- the analyzer cannot see how often the module is called; a collection that is trimmed somewhere; and a **local** collection, which dies with the function that made it.

_No collection grows without bound._


### 5.6 Layout stability: does the conclusion depend on the run?

_The stability self-check was not run._ Pass `--stability` to re-sample the analysis and compare the findings.


### 5.7 The foreign address space

MoonBit has no pointer type, no address arithmetic and no address space: nothing in the language IS an address. The C boundary is where an address appears, and it appears on the **other** side of it. There are two spaces here, and the analysis is about the boundary between them: the **MoonBit** space (the reference-counted heap, the global region, the frame) and the **foreign** space (what the C code owns, plus the payload of an `#external` object).

Every claim below rests on a measurement against the toolchain, not on a reading of a document. `extern "C" fn name(args) -> Ret = "c_symbol"` is the only C form and the `= "c_symbol"` part is required; the wasm backend REJECTS `extern "C"` (E4156) and native REJECTS a module import, so the two forms are not interchangeable; a `String` crosses as `uint16_t *` and a `Bytes` as `uint8_t *`, so the C side receives the ADDRESS of a MoonBit heap object while the scalars cross by value; the toolchain refuses a pointer-typed parameter without an ownership annotation (E0055) and says the current default will change; and the toolchain does NOT enforce that annotation and does NOT notice two declarations claiming the same C symbol with different signatures -- those last two are this analyzer's own checks.

_This module declares no foreign function._ There is no C boundary to model, and no address space on the other side of it.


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
| `read` | `-` | yes | - | `src/tesseract_memory/memory.mbt:299` |
| `write` | `self` | yes | - | `src/tesseract_memory/memory.mbt:861` |
| `write` | `self` | yes | - | `src/tesseract_memory/memory.mbt:935` |
| `write` | `self` | yes | - | `src/tesseract_memory/memory.mbt:954` |
| `write` | `self` | yes | - | `src/tesseract_memory/memory.mbt:975` |
| `write` | `self` | yes | - | `src/tesseract_memory/memory.mbt:993` |
| `read` | `-` | no | `now` | `src/tesseract_memory/memory.mbt:1152` |
| `read` | `clock` | no | `doc` | `src/tesseract_memory_db/store.mbt:245` |
| `read` | `clock` | no | - | `src/tesseract_memory_db/format.mbt:43` |
| `read` | `clock` | no | - | `src/tesseract_memory_db/markdown.mbt:212` |
| `read` | `-` | no | `doc` | `src/tesseract_memory_db/markdown.mbt:547` |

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

121 claim(s) could not be decided. They are listed here rather than being absent: an absent claim and a claim that was decided and found clean are NOT the same thing, and only the second is good news.

| Family | Severity | Function | Location | What could not be decided |
| --- | --- | --- | --- | --- |
| BUDGET-EXCEEDED | warning | plane_cells | cmd/gui/state.mbt:246 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | execute | src/tesseract/exec.mbt:46 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | char_at | src/tesseract/text.mbt:73 | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided |
| BUDGET-EXCEEDED | warning | run_stmt | src/tesseract/exec.mbt:80 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | filter_rows | src/tesseract/exec.mbt:122 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | validate_filter | src/tesseract/exec.mbt:176 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | eval_column | src/tesseract/exec.mbt:437 | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided |
| BUDGET-EXCEEDED | warning | check_columns | src/tesseract/exec.mbt:237 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | check_columns_with | src/tesseract/exec.mbt:242 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | check_columns_in_list | src/tesseract/exec.mbt:278 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | as_int | src/tesseract/exec.mbt:323 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | eval_value | src/tesseract/exec.mbt:341 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | eval_bool | src/tesseract/exec.mbt:401 | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided |
| BUDGET-EXCEEDED | warning | eval_bool | src/tesseract/exec.mbt:393 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | eval_binary | src/tesseract/exec.mbt:475 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | comparable | src/tesseract/exec.mbt:521 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | arithmetic | src/tesseract/exec.mbt:543 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | eval_like | src/tesseract/exec.mbt:618 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | eval_in | src/tesseract/exec.mbt:649 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | scalar1 | src/tesseract/exec.mbt:757 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | run_update | src/tesseract/exec.mbt:1208 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | run_delete | src/tesseract/exec.mbt:1304 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | label_of | src/tesseract/exec.mbt:1344 | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided |
| BUDGET-EXCEEDED | warning | label_of | src/tesseract/exec.mbt:1342 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | has_aggregate | src/tesseract/exec.mbt:1391 | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided |
| BUDGET-EXCEEDED | warning | has_aggregate | src/tesseract/exec.mbt:1388 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | run_select | src/tesseract/exec.mbt:1482 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | group_key | src/tesseract/exec.mbt:1636 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | slice_rows | src/tesseract/exec.mbt:1883 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | format_response | src/tesseract/types.mbt:179 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | parse_coords_raw | src/tesseract/coords.mbt:352 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | parse_coords | src/tesseract/coords.mbt:381 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | at_kw | src/tesseract/parser.mbt:181 | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided |
| BUDGET-EXCEEDED | warning | parse_unary | src/tesseract/parser.mbt:513 | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided |
| BUDGET-EXCEEDED | warning | slab_violations | src/tesseract/sudoku.mbt:156 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | is_solution | src/tesseract/sudoku.mbt:230 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | all_slabs | src/tesseract/lattice.mbt:148 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | json_escape | src/tesseract/serialize.mbt:19 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | export_tsr | src/tesseract/serialize.mbt:52 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | resolve_import_position | src/tesseract/serialize.mbt:139 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | unescape_markdown | src/tesseract/serialize.mbt:302 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | export_markdown | src/tesseract/serialize.mbt:379 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | import_markdown | src/tesseract/serialize.mbt:458 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | export_sql | src/tesseract/serialize.mbt:600 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | split_statements | src/tesseract/serialize.mbt:628 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | import_sql | src/tesseract/serialize.mbt:722 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | render_lattice | src/tesseract/serialize.mbt:826 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | rows_from | src/tesseract_dgp/dgp.mbt:18 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | similarity_score | src/tesseract_memory/score.mbt:82 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | collect_paths | src/tesseract_memory/score.mbt:203 | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided |
| BUDGET-EXCEEDED | warning | collect_paths | src/tesseract_memory/score.mbt:194 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | score_entry | src/tesseract_memory/search.mbt:390 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| TAINT-INDEX | warning | Rng::pick | qa/fuzz/fuzz.mbt:63 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | warning | sort_indices | src/tesseract/exec.mbt:1766 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | warning | index_before | src/tesseract/exec.mbt:1823 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | warning | index_before | src/tesseract/exec.mbt:1824 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | warning | slice_array | src/tesseract/exec.mbt:1848 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | warning | syntax_here | src/tesseract/parser.mbt:111 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | warning | cur | src/tesseract/parser.mbt:142 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | warning | at_eof | src/tesseract/parser.mbt:148 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | warning | at_punct | src/tesseract/parser.mbt:171 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | warning | at_kw | src/tesseract/parser.mbt:180 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | warning | ident_name | src/tesseract/parser.mbt:214 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | warning | cmp_op | src/tesseract/parser.mbt:331 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | warning | parse_signed_int | src/tesseract/parser.mbt:639 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | Rng::pick | qa/fuzz/fuzz.mbt:63 | tainted value from parameters `self` and `items` may reach an array index / buffer offset |
| TAINT-INDEX | error | order_rows | src/tesseract/exec.mbt:1748 | tainted value from parameters `rows` and `terms` may reach an array index / buffer offset |
| TAINT-INDEX | error | sort_indices | src/tesseract/exec.mbt:1766 | tainted value from parameter `lo` may reach an array index / buffer offset |
| TAINT-INDEX | error | index_before | src/tesseract/exec.mbt:1823 | tainted value from parameter `a` may reach an array index / buffer offset |
| TAINT-INDEX | error | index_before | src/tesseract/exec.mbt:1824 | tainted value from parameter `b` may reach an array index / buffer offset |
| TAINT-INDEX | error | digit_at | src/tesseract/sudoku.mbt:48 | tainted value from parameter `position` may reach an array index / buffer offset |
| TAINT-INDEX | error | cell_insert_statement | src/tesseract/sudoku.mbt:105 | tainted value from parameter `p` may reach an array index / buffer offset |
| TAINT-INDEX | error | line_violations | src/tesseract/sudoku.mbt:124 | tainted value from parameter `lat` may reach an array index / buffer offset |
| TAINT-INDEX | error | slab_violations | src/tesseract/sudoku.mbt:181 | tainted value from parameter `lat` may reach an array index / buffer offset |
| TAINT-INDEX | error | slab_violations | src/tesseract/sudoku.mbt:183 | tainted value from parameters `d` and `lat` may reach an array index / buffer offset |
| INDEX-OOB | error | take_format | cmd/memory_db/main.mbt:125 | index may be out of bounds on some inputs |
| NONE-DEREF | error | Tesseract::delete | src/tesseract/db.mbt:749 | the unwrapped Option may be None, and the runtime turns that into a panic |
| INDEX-OOB | error | geometry_predicate | src/tesseract/exec.mbt:903 | index may be out of bounds on some inputs |
| INDEX-OOB | error | geometry_predicate | src/tesseract/exec.mbt:913 | index may be out of bounds on some inputs |
| INDEX-OOB | error | run_insert | src/tesseract/exec.mbt:1141 | index may be out of bounds on some inputs |
| INTEGER-OVERFLOW | error | sort_indices | src/tesseract/exec.mbt:1762 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INDEX-OOB | error | sort_indices | src/tesseract/exec.mbt:1766 | index may be out of bounds on some inputs |
| INTEGER-OVERFLOW | error | sort_indices | src/tesseract/exec.mbt:1771 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INDEX-OOB | error | index_before | src/tesseract/exec.mbt:1823 | index may be out of bounds on some inputs |
| INDEX-OOB | error | index_before | src/tesseract/exec.mbt:1824 | index may be out of bounds on some inputs |
| INTEGER-OVERFLOW | error | char_at | src/tesseract/text.mbt:73 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | char_at | src/tesseract/text.mbt:74 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | char_at | src/tesseract/text.mbt:78 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | char_at | src/tesseract/text.mbt:84 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | char_at | src/tesseract/text.mbt:85 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | slice | src/tesseract/text.mbt:141 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | slice | src/tesseract/text.mbt:147 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | read_escape | src/tesseract/lexer.mbt:184 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | read_escape | src/tesseract/lexer.mbt:186 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | read_escape | src/tesseract/lexer.mbt:188 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | read_escape | src/tesseract/lexer.mbt:190 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | read_escape | src/tesseract/lexer.mbt:192 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | scan_text | src/tesseract/lexer.mbt:207 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | scan_text | src/tesseract/lexer.mbt:213 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | skip_line_comment | src/tesseract/lexer.mbt:243 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | skip_line_comment | src/tesseract/lexer.mbt:249 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | skip_block_comment | src/tesseract/lexer.mbt:265 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | skip_block_comment | src/tesseract/lexer.mbt:266 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | skip_block_comment | src/tesseract/lexer.mbt:267 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | skip_block_comment | src/tesseract/lexer.mbt:268 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | skip_block_comment | src/tesseract/lexer.mbt:270 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | scan_int | src/tesseract/lexer.mbt:298 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INDEX-OOB | error | parse_coords_raw | src/tesseract/coords.mbt:372 | index may be out of bounds on some inputs |
| INDEX-OOB | error | slab_violations | src/tesseract/sudoku.mbt:198 | index may be out of bounds on some inputs |
| INDEX-OOB | error | slab_violations | src/tesseract/sudoku.mbt:215 | index may be out of bounds on some inputs |
| INTEGER-OVERFLOW | error | json_path_bracket | src/tesseract/jsonpath.mbt:91 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | json_path_bracket | src/tesseract/jsonpath.mbt:98 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | json_path_bracket | src/tesseract/jsonpath.mbt:101 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | json_path_bracket | src/tesseract/jsonpath.mbt:107 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | json_path_bracket | src/tesseract/jsonpath.mbt:111 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | json_path_bracket | src/tesseract/jsonpath.mbt:119 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | json_path_bracket | src/tesseract/jsonpath.mbt:129 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INDEX-OOB | error | rows_from | src/tesseract_dgp/dgp.mbt:31 | index may be out of bounds on some inputs |
| INDEX-OOB | error | join_body | src/tesseract_memory_db/markdown.mbt:525 | index may be out of bounds on some inputs |
| INDEX-OOB | error | command | src/tesseract_memory_cli/cli.mbt:642 | index may be out of bounds on some inputs |
| INDEX-OOB | error | branch_of | src/tesseract_memory_cli/cli.mbt:1035 | index may be out of bounds on some inputs |


### 5.11 Which dimension found which rule

| Family | dynamic | L2-EVA | L2-abstract | dynamic+symbolic | Total |
| --- | ---: | ---: | ---: | ---: | ---: |
| BUDGET-EXCEEDED | 52 | · | · | · | 52 |
| INTEGER-OVERFLOW | · | 31 | · | · | 31 |
| TAINT-INDEX | · | · | 10 | 13 | 23 |
| INDEX-OOB | · | 14 | · | · | 14 |
| UNREACHABLE | · | · | 3 | · | 3 |
| NONE-DEREF | · | 1 | · | · | 1 |
| **Total** | **52** | **46** | **13** | **13** | **124** |

6 families over 4 method(s); 1 of them were found by MORE THAN ONE method and so rest on more than one kind of evidence: TAINT-INDEX.


### 5.12 Counterexamples: the smallest input that reproduces each finding

_The counterexample minimisation was not run._ Pass `--counterexamples` to re-run each finding an execution produced on its own input, and to shrink that input to the smallest one that still reproduces it.


## 6. Value ranges

Ranges are the union of concrete samples across synthesized input trials. They are *observed* intervals, not abstract-interpretation fixpoints: a missing input can hide a wider interval.

### 6.1 Per-program-point observations

Every definition event is keyed by function, source line and variable, so a value can be inspected at the exact program point that produced it (the full stream is in the JSONL trace).

| Function | Line | Variable | Observed values |
| --- | --- | --- | --- |
| lex | 320 | i | 0 |
| lex | 322 | c | () |
| lex | 324 | i | 1, 2, 3, 4, 5, 6 |
| put | 855 | i | 2 |
| put | 896 | i | 3 |
| join | 485 | b | ? |
| join | 486 | i | 0 |
| join | 492 | i | 1, 2, 3 |
| save | 83 | id | ? |
| at | 50 | steps | ? |
| demo | 1352 | s | ? |
| eq_ci | 272 | i | 0 |
| lex | 319 | out | [] |
| lower | 197 | b | ? |
| lower | 198 | i | 0 |
| lower | 200 | c | ? |
| lower | 203 | i | 1, ? |
| lower | 207 | i | ? |
| main | 76 | all | ? |
| noise | 169 | n | ? |
| noise | 171 | i | 0 |
| noise | 174 | i | 1, 2, 3, 4, 5, 6 |
| pad | 274 | out | "", "abc", "../../etc/passwd", "0000000000000000000000000... |
| put | 847 | key | "x", "" |
| put | 899 | ttl | ? |
| rows | 70 | out | [] |
| rows | 74 | key | ? |
| run | 56 | stmt | ? |
| run | 81 | stmt | ? |
| sample | 44 | m | () |
| slice | 137 | b | ? |
| slice | 138 | i | 1, 0, 3, 16, 64, -1 |
| slice | 144 | i | ? |
| slice | 147 | i | 2, 0, 1, 3 |
| slice | 152 | i | ? |
| solve | 396 | p | ? |
| solve | 402 | r | ? |
| solve | 413 | p | ? |
| split | 452 | n | 0, 3, 16, 64, 1 |
| split | 458 | i | 0 |
| split | 461 | j | 0 |
| split | 475 | i | 1, 2, 3, 4, 5, 6 |
| upper | 175 | b | ? |
| upper | 176 | i | 0 |
| upper | 178 | c | ? |
| upper | 181 | i | 1, ? |
| upper | 185 | i | ? |
| char_at | 72 | c | ? |
| encode | 140 | d | ? |
| keys_of | 43 | r | () |
| load | 252 | lat | ? |
| main | 153 | all | ? |
| main | 188 | all | ? |
| main | 210 | all | ? |
| main | 327 | all | ? |
| main | 77 | argv | ? |
| new_db | 107 | i | ? |
| new_db | 110 | i | ? |
| put | 850 | kind | ? |
| record | 233 | i | 0 |
| report | 446 | i | 0 |
| report | 449 | i | 1, 2, 3, 4, 5, 6 |
| rows | 64 | conn | ? |
| rows | 66 | stmt | ? |
| run | 299 | stmt | ? |
| save | 79 | conn | ? |
| seeded | 37 | db | () |
| slice | 136 | hi | 2, 15, 63, 0, ?, 3 |
| solve | 397 | ok | 0 |
| solve | 404 | ok | 1, 2, 3, 4, 5, 6 |
| verify | 424 | p | ? |
| verify | 430 | p | ? |
| char_at | 76 | cp | ? |
| cosine | 119 | ta | () |
| cosine | 120 | tb | () |
| edit | 112 | conn | ? |
| edit | 114 | stmt | ? |
| example | 255 | b | ? |
| jaccard | 99 | sa | () |
| load | 253 | conn | ? |
| load | 256 | rows | () |
| load | 296 | conn | ? |
| load | 299 | head | ? |
| main | 155 | argv | ? |
| main | 189 | args | ? |
| main | 211 | argv | ? |
| main | 25 | debug | ? |
| main | 328 | args | ? |
| open | 71 | index | ? |
| parse | 294 | pct | "" |
| peers | 228 | out | [] |
| rows | 72 | token | ? |
| rows | 73 | scope | ? |
| save | 103 | conn | ? |
| save | 106 | rows | ? |
| solve | 389 | lat | ? |
| split | 451 | out | [] |
| split | 462 | hit | true |
| split | 465 | hit | false |
| tokenize | 24 | n | ? |
| tokenize | 27 | i | 0 |
| tokenize | 29 | c | ? |
| tokenize | 45 | i | ? |
| undo_to | 133 | i | ? |
| undo_to | 152 | i | ? |
| verify | 432 | lv | ? |
| verify | 433 | sv | ? |
| <global> | 54 | db | ? |
| Rng::next | 41 | x | ? |
| Rng::next | 42 | x | ? |
| Rng::next | 43 | x | ? |
| Rng::next | 44 | x | ? |
| add_row | 77 | ins | ? |
| all_rows | 104 | i | 0 |
| all_rows | 109 | i | 1, 2, 3, 4, 5, 6 |
| char_at | 74 | low | ? |
| cosine | 121 | dot | 0 |
| eval_in | 656 | lv | ? |
| jaccard | 100 | sb | () |
| line_key | 205 | i | 0 |
| line_key | 208 | i | 1, 2, 3 |
| line_key | 210 | j | 0 |
| line_key | 213 | t | () |
| line_key | 217 | j | 1, 2 |
| pad_left | 513 | b | ? |
| pad_left | 514 | i | 0, 3 |
| pad_left | 517 | i | 1, 2, 3, 4, 5 |
| parse | 284 | text | ? |
| parse | 291 | root | "" |
| peers | 229 | axis | 0 |
| peers | 236 | axis | 1, 2, 3, 4 |
| put | 849 | pinned | false |
| put | 860 | pinned | true |
| read_int | 287 | v | ? |
| record | 229 | lat | ? |
| same_rows | 99 | i | 0 |
| scan_int | 288 | j | -1, 0, 1, 2, 5 |
| scan_int | 292 | d | ? |
| scan_int | 298 | j | 0, 1, 2, 3 |
| set_digit | 60 | d | [] |
| show | 81 | run_id | ? |
| split_ws | 270 | i | 0 |
| split_ws | 274 | i | ? |
| store | 291 | text | ? |
| strip_cr | 190 | n | 0, 3, 16, 64 |
| to_sql | 279 | out | ? |
| verify | 105 | lat | ? |
| verify | 106 | all | ? |
| verify | 422 | lat | ? |
| <global> | 41 | DIM | 4 |
| <global> | 47 | cli | ? |
| Rng::below | 52 | v | ? |
| add_row | 75 | conn | ? |
| all_slabs | 153 | v | 0 |
| all_slabs | 156 | v | 1, 2, 3, 4, 5, 6 |
| demo | 1322 | small | ? |
| eval_bool | 401 | x | ?, () |
| eval_bool | 402 | y | ?, () |
| eval_bool | 412 | x | ?, () |
| eval_bool | 413 | y | ?, () |
| execute | 47 | text | () |
| execute | 49 | text | () |
| export_tsr | 53 | b | ? |
| floor_div | 146 | q | ?, 0, 1, -1, 4 |
| floor_div | 147 | r | ?, -1, 0, 1, 2, 5 |
| join_body | 518 | b | ? |
| join_body | 519 | i | 0, 1, 3, 2 |
| json_walk | 166 | i | 0 |
| label_of | 1352 | b | ? |
| label_of | 1355 | i | 0 |
| label_of | 1361 | i | 1, 2, 3, 4, 5, 6 |
| label_of | 1369 | b | ? |
| label_of | 1372 | i | 0 |
| label_of | 1378 | i | 1, 2, 3, 4, 5, 6 |
| load | 257 | cursor | ? |
| load | 259 | loaded | 0 |
| log_views | 285 | i | ? |
| log_views | 287 | e | ? |
| log_views | 295 | i | ? |
| md_column | 443 | i | 0 |
| md_column | 448 | i | 1 |
| noise | 170 | parts | [] |
| pad_right | 500 | b | ? |
| pad_right | 502 | i | 0, 3, 1 |
| pad_right | 505 | i | 1, 2, 3, 4, 5, 6 |
| parse_int | 233 | t | () |
| parse | 289 | lines | ? |
| parse | 300 | total | 0 |
| punct2_of | 156 | x | () |
| punct2_of | 157 | y | () |
| put | 848 | sliding | false |
| put | 858 | sliding | true |
| read_text | 280 | v | ? |
| row_text | 83 | out | [] |
| scan_text | 206 | b | ? |
| scan_text | 207 | i | 0, 1, 2, 3, 6 |
| scan_text | 209 | c | () |
| scan_text | 219 | i | ? |
| split | 457 | start | 0 |
| split | 459 | limit | -3, -16, -64, 0, -13, -61 |
| starts_ci | 399 | i | 0 |
| take_index | 91 | i | 0 |
| take_index | 93 | a | "", "x", ? |
| take_index | 96 | i | 2, 4, 6, 8, 10, 12 |
| tokenize | 25 | out | [] |
| trim_ws | 217 | end | 0, ?, 3, 16, 64, 1 |
| trim_ws | 222 | end | ? |
| utf8_bytes | 20 | n | 0, 3, 16, 64, ? |
| utf8_bytes | 22 | i | 0 |
| utf8_bytes | 35 | i | ? |
| <global> | 12 | PAGE | "cmd/gui/web/index.html" |
| all_coords | 319 | i | ? |
| all_coords | 322 | i | ? |
| arithmetic | 547 | m | ? |
| command | 642 | verb | ?, "", "x" |
| compare_op | 570 | c | ? |
| compare_op | 571 | r | ? |
| copy_digits | 34 | i | 0 |
| copy_digits | 37 | i | 1, 2, 3 |
| entries | 1157 | now | ? |
| eval_like | 625 | lv | ? |
| export_sql | 601 | b | ? |
| export_sql | 604 | s | ? |
| export_sql | 609 | i | 0 |
| export_sql | 611 | r | ? |
| file_keys | 66 | out | [] |
| file_keys | 68 | key | ? |
| group_key | 1640 | b | ? |
| group_key | 1641 | i | 0 |
| iso8601_ms | 111 | b | ? |
| json_escape | 20 | b | ? |
| json_escape | 21 | i | 0 |
| json_escape | 23 | c | ? |
| json_escape | 42 | i | ? |
| json_rows | 644 | db | () |
| keys_of | 44 | parts | [] |
| new_db | 106 | cells | [] |
| pad_number | 191 | s | "?", "-1", "0" |
| pad_number | 195 | b | ? |
| pad_number | 196 | i | 1, 2 |
| pad_number | 199 | i | 2, 3, 4, 5 |
| parse_call | 598 | e | ? |
| parse_or | 261 | lhs | ? |
| parse | 290 | target | "" |
| parse | 293 | parsed | 0 |
| round_trip | 27 | db | () |
| rows_from | 25 | out | [] |
| rows_from | 27 | row | [] |
| scan_int | 289 | acc | 0 |
| scan_int | 296 | acc | ? |
| search | 1087 | hits | ? |
| solve | 395 | digits | ? |
| split_ws | 269 | out | [] |
| store | 296 | report | ? |
| take_index | 100 | i | 1, 3 |
| three_rows | 28 | db | () |
| token_set | 68 | out | [] |
| token_soup | 111 | n | ? |
| token_soup | 113 | i | 0 |
| token_soup | 116 | i | 1, 2, 3, 4, 5, 6 |
| undo_to | 141 | slot | () |
| utf8_bytes | 25 | cp | ? |
| verify | 120 | lines | ? |
| verify | 121 | slabs | ? |
| all_lines | 133 | out | [] |
| all_rows | 103 | rows | [] |
| all_slabs | 149 | out | [] |
| cosine | 122 | norm_a | 0 |
| cosine | 123 | norm_b | 0 |
| decode | 187 | parsed | ? |
| empty_digits | 21 | d | [] |
| empty_digits | 22 | i | ? |
| empty_digits | 25 | i | ? |
| entries | 1153 | list | ? |
| field_value | 139 | f | "" |
| file_keys | 62 | conn | ? |
| file_keys | 64 | stmt | ? |
| full_memory | 209 | m | ? |
| group_rows | 1567 | i | 0 |
| group_rows | 1572 | i | 1 |
| group_rows | 1582 | g | 0 |
| group_rows | 1608 | c | "key", "value", "position", "digit", "timestamp", "x" |
| group_rows | 1629 | g | 1 |
| index_of_ci | 412 | n | ?, 0, 3, 16, 64 |
| index_of_ci | 420 | i | 0 |
| index_of_ci | 422 | j | 0 |
| index_of_ci | 434 | i | 1 |
| insert_run | 118 | id | ? |
| insert_run | 99 | ins | ? |
| json_walk | 165 | cur | ? |
| latest_run | 229 | id | ? |
| lattice_of | 146 | s2 | 1, 4, 25, 9 |
| lattice_of | 147 | s3 | 1, 8, 125, 27 |
| list_runs | 247 | sel | ? |
| load | 260 | rejected | 0 |
| log_views | 280 | all | ? |
| log_views | 283 | out | [] |
| markdown_of | 205 | b | ? |
| mutated | 129 | chars | ? |
| parse_add | 457 | lhs | ? |
| ... | ... | ... | (truncated at 300 rows) |

### 6.2 Function-level range union (L1)

| Function | Variable | Min | Max | Samples | Observed values | First site |
| --- | --- | --- | --- | --- | --- | --- |
| lex | i | 0 | 64 | 174 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tesseract/lexer.mbt:320:3 |
| put | i | 2 | 3 | 3 | 2, 3 | src/tesseract_memory_cli/cli.mbt:855:3 |
| join | i | 0 | 3 | 22 | 0, 1, 2, 3 | src/tesseract/text.mbt:486:3 |
| eq_ci | i | 0 | 0 | 4 | 0 | src/tesseract/text.mbt:272:3 |
| lower | i | 0 | 1 | 215 | 0, 1 | src/tesseract/text.mbt:198:3 |
| noise | i | 0 | 64 | 130 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | qa/fuzz/fuzz.mbt:171:3 |
| slice | i | -1 | 64 | 99 | 1, 2, 0, 3, 16, 64, -1 | src/tesseract/text.mbt:138:3 |
| split | i | 0 | 64 | 236 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tesseract/text.mbt:458:3 |
| split | j | 0 | 0 | 226 | 0 | src/tesseract/text.mbt:461:5 |
| split | n | 0 | 64 | 20 | 0, 3, 16, 64, 1 | src/tesseract/text.mbt:452:3 |
| upper | i | 0 | 1 | 7 | 0, 1 | src/tesseract/text.mbt:176:3 |
| record | i | 0 | 0 | 1 | 0 | src/tesseract_dgp/record.mbt:233:3 |
| report | i | 0 | 64 | 140 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | cmd/main/main.mbt:446:3 |
| slice | hi | -1 | 64 | 65 | 2, 15, 63, 0, 3, 16, 64, -1, 1 | src/tesseract/text.mbt:136:3 |
| solve | ok | 0 | 64 | 65 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | cmd/main/main.mbt:397:3 |
| split | hit | 0 | 1 | 445 | true, false | src/tesseract/text.mbt:462:5 |
| all_rows | i | 0 | 64 | 325 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tesseract/exec.mbt:104:3 |
| cosine | dot | 0 | 0 | 8 | 0 | src/tesseract_memory/score.mbt:121:3 |
| label_of | i | 0 | 64 | 471 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tesseract/exec.mbt:1355:7 |
| line_key | i | 0 | 3 | 10 | 0, 1, 2, 3 | src/tesseract/lattice.mbt:205:3 |
| line_key | j | 0 | 2 | 7 | 0, 1, 2 | src/tesseract/lattice.mbt:210:3 |
| pad_left | i | 0 | 5 | 16 | 0, 1, 2, 3, 4, 5 | src/tesseract/text.mbt:514:3 |
| peers | axis | 0 | 4 | 45 | 0, 1, 2, 3, 4 | src/tesseract/lattice.mbt:229:3 |
| put | pinned | 0 | 1 | 3 | false, true | src/tesseract_memory_cli/cli.mbt:849:3 |
| scan_int | j | -1 | 5 | 18 | -1, 0, 1, 2, 5, 3 | src/tesseract/lexer.mbt:288:3 |
| split_ws | i | 0 | 0 | 20 | 0 | src/tesseract_memory_cli/cli.mbt:270:3 |
| strip_cr | n | 0 | 64 | 4 | 0, 3, 16, 64 | src/tesseract_memory_db/markdown.mbt:190:3 |
| tokenize | i | 0 | 0 | 108 | 0 | src/tesseract_memory/score.mbt:27:3 |
| all_slabs | v | 0 | 64 | 119 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tesseract/lattice.mbt:153:5 |
| eq_ci | <ret> | 0 | 1 | 8 | true, false | src/tesseract/text.mbt:268:5-280:2 |
| floor_div | q | -1 | 4 | 16 | 0, 1, -1, 4 | src/tesseract/clock.mbt:146:3 |
| floor_div | r | -1 | 135085 | 16 | -1, 0, 1, 2, 5, 135079, 135080, 135081, 13508... | src/tesseract/clock.mbt:147:3 |
| group_key | i | 0 | 0 | 3 | 0 | src/tesseract/exec.mbt:1641:3 |
| join_body | i | 0 | 3 | 4 | 0, 1, 3, 2 | src/tesseract_memory_db/markdown.mbt:519:3 |
| json_walk | i | 0 | 0 | 4 | 0 | src/tesseract/jsonpath.mbt:166:3 |
| load | loaded | 0 | 0 | 4 | 0 | src/tesseract_sqlite/store.mbt:259:3 |
| md_column | i | 0 | 1 | 11 | 0, 1 | src/tesseract/serialize.mbt:443:3 |
| pad_right | i | 0 | 8 | 1616 | 0, 1, 2, 3, 4, 5, 6, 7, 8 | src/tesseract/text.mbt:502:3 |
| parse | total | 0 | 0 | 4 | 0 | src/tesseract_sa/parse.mbt:300:3 |
| put | sliding | 0 | 1 | 3 | false, true | src/tesseract_memory_cli/cli.mbt:848:3 |
| same_rows | i | 0 | 0 | 2 | 0 | src/tesseract_memory_index/index_test.mbt:99:3 |
| scan_text | i | 0 | 6 | 8 | 0, 1, 2, 3, 6 | src/tesseract/lexer.mbt:207:3 |
| split | limit | -64 | 63 | 10 | -3, -16, -64, 0, -13, -61, -1, 2, 15, 63 | src/tesseract/text.mbt:459:3 |
| split | start | 0 | 0 | 18 | 0 | src/tesseract/text.mbt:457:3 |
| starts_ci | i | 0 | 0 | 3 | 0 | src/tesseract/text.mbt:399:3 |
| trim_ws | end | 0 | 64 | 28 | 0, 3, 16, 64, 1 | src/tesseract/text.mbt:217:3 |
| cosine | <ret> | 0 | 0 | 8 | 0 | src/tesseract_memory/score.mbt:118:5-136:2 |
| export_sql | i | 0 | 0 | 1 | 0 | src/tesseract/serialize.mbt:609:3 |
| group_rows | g | 0 | 1 | 7 | 0, 1 | src/tesseract/exec.mbt:1582:3 |
| group_rows | i | 0 | 1 | 9 | 0, 1 | src/tesseract/exec.mbt:1567:5 |
| pad_number | i | 1 | 5 | 429 | 1, 2, 3, 4, 5 | src/tesseract/clock.mbt:196:3 |
| parse | parsed | 0 | 0 | 4 | 0 | src/tesseract_sa/parse.mbt:293:3 |
| run_update | i | 0 | 0 | 5 | 0 | src/tesseract/exec.mbt:1218:3 |
| scan_int | acc | 0 | 0 | 8 | 0 | src/tesseract/lexer.mbt:289:3 |
| take_index | i | 0 | 128 | 73 | 0, 1, 2, 3, 4, 6, 8, 10, 12, 14, 16, 18 | cmd/memory_db/main.mbt:91:3 |
| token_soup | i | 0 | 64 | 130 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | qa/fuzz/fuzz.mbt:113:3 |
| utf8_bytes | i | 0 | 0 | 33 | 0 | src/tesseract_memory/size.mbt:22:3 |
| utf8_bytes | n | 0 | 64 | 4 | 0, 3, 16, 64 | src/tesseract_memory/size.mbt:20:3 |
| aggregate | row | -1 | 1 | 12 | -1, 0, 1 | src/tesseract/exec.mbt:1004:3-1037:4 |
| aggregate | sum | 0 | 0 | 8 | 0 | src/tesseract/exec.mbt:1002:3 |
| copy_digits | i | 0 | 3 | 10 | 0, 1, 2, 3 | src/tesseract/sudoku.mbt:34:3 |
| cosine | norm_a | 0 | 0 | 8 | 0 | src/tesseract_memory/score.mbt:122:3 |
| cosine | norm_b | 0 | 0 | 8 | 0 | src/tesseract_memory/score.mbt:123:3 |
| index_of_ci | i | 0 | 1 | 4 | 0, 1 | src/tesseract/text.mbt:420:3 |
| index_of_ci | j | 0 | 0 | 2 | 0 | src/tesseract/text.mbt:422:5 |
| index_of_ci | n | 0 | 64 | 16 | 0, 3, 16, 64 | src/tesseract/text.mbt:412:3 |
| is_demo | <ret> | 1 | 1 | 4 | true | src/tesseract_memory_cli/cli.mbt:1251:5-1254:2 |
| jaccard | <ret> | 0 | 0 | 8 | 0 | src/tesseract_memory/score.mbt:98:5-111:2 |
| json_escape | i | 0 | 0 | 5 | 0 | src/tesseract/serialize.mbt:21:3 |
| lattice_of | s2 | 1 | 25 | 7 | 1, 4, 25, 9 | src/tesseract/coords.mbt:146:3 |
| lattice_of | s3 | 1 | 125 | 7 | 1, 8, 125, 27 | src/tesseract/coords.mbt:147:3 |
| load | rejected | 0 | 0 | 4 | 0 | src/tesseract_sqlite/store.mbt:260:3 |
| parse | notices | 0 | 0 | 4 | 0 | src/tesseract_sa/parse.mbt:297:3 |
| parse | scanned | 0 | 0 | 4 | 0 | src/tesseract_sa/parse.mbt:292:3 |
| slice_array | i | -1 | 0 | 12 | -1, 0 | src/tesseract/exec.mbt:1846:3 |
| slot_of | <ret> | -2 | 4 | 5 | -2, -1, 0, 1, 4 | src/tesseract/coords.mbt:181:5-183:2 |
| starts_with | i | 0 | 0 | 3 | 0 | src/tesseract/text.mbt:383:3 |
| take_format | i | 0 | 128 | 73 | 0, 1, 2, 3, 4, 6, 8, 10, 12, 14, 16, 18 | cmd/memory_db/main.mbt:118:3 |
| trim_ws | start | 0 | 64 | 2148 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tesseract/text.mbt:216:3 |
| truncate_to | i | 0 | 5 | 39 | 0, 1, 2, 3, 4, 5 | src/tesseract/txn.mbt:160:3 |
| all_lines | axis | 0 | 4 | 45 | 0, 1, 2, 3, 4 | src/tesseract/lattice.mbt:134:3 |
| all_slabs | axis | 0 | 1 | 2 | 0, 1 | src/tesseract/lattice.mbt:151:3 |
| compare_text | i | 0 | 0 | 8 | 0 | src/tesseract/text.mbt:104:3 |
| compare_text | j | 0 | 0 | 8 | 0 | src/tesseract/text.mbt:105:3 |
| digit_at | <ret> | 0 | 0 | 8 | 0 | src/tesseract/sudoku.mbt:44:5-49:2 |
| free_axis_of | i | 1 | 3 | 20 | 1, 2, 3 | src/tesseract/lattice.mbt:185:5 |
| group_rows | row | -1 | 1 | 6 | -1, 0, 1 | src/tesseract/exec.mbt:1564:3-1580:4 |
| index_before | c | 0 | 0 | 12 | 0 | src/tesseract/exec.mbt:1825:5-1833:6 |
| index_before | t | 0 | 3 | 86 | 0, 1, 2, 3 | src/tesseract/exec.mbt:1821:3 |
| is_digit | <ret> | 0 | 0 | 5 | false | src/tesseract/lexer.mbt:123:1-125:2 |
| is_space | <ret> | 0 | 0 | 5 | false | src/tesseract/text.mbt:13:5-15:2 |
| join_body | last | -1 | 2 | 4 | -1, 0, 2, 1 | src/tesseract_memory_db/markdown.mbt:514:3 |
| parse | withheld | 0 | 0 | 4 | 0 | src/tesseract_sa/parse.mbt:299:3 |
| sort_indices | k | -1 | 4 | 20 | -1, 0, 1, 2, 3, 4 | src/tesseract/exec.mbt:1764:5 |
| tokenize | start | -1 | 0 | 6472 | -1, 0 | src/tesseract_memory/score.mbt:26:3 |
| write_quoted | i | -1 | 0 | 8 | -1, 0 | src/tesseract_memory_cli/cli.mbt:345:3 |
| backtrack | <ret> | 1 | 1 | 8 | true | src/tesseract/sudoku.mbt:258:1-292:2 |
| closing_quote | i | -1 | 5 | 8 | -1, 0, 1, 2, 5 | src/tesseract_memory_cli/cli.mbt:312:3 |
| collect_paths | i | 0 | 64 | 7752 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tesseract_memory/score.mbt:201:7 |
| demo_response | i | 0 | 10 | 22 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 | cmd/gui/commands.mbt:527:3 |
| format_record | i | 0 | 64 | 429 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tesseract/types.mbt:151:3 |
| group_rows | head | -1 | 0 | 3 | -1, 0 | src/tesseract/exec.mbt:1585:5 |
| index_of_ci | hit | 0 | 1 | 4 | true, false | src/tesseract/text.mbt:423:5 |
| is_branch | <ret> | 0 | 0 | 4 | false | src/tesseract_memory_cli/cli.mbt:535:5-541:2 |
| is_table_rule | i | 0 | 1 | 5 | 0, 1 | src/tesseract/serialize.mbt:424:3 |
| is_table_rule | j | 0 | 0 | 4 | 0 | src/tesseract/serialize.mbt:427:5 |
| join_body | first | 0 | 3 | 10 | 0, 1, 2, 3 | src/tesseract_memory_db/markdown.mbt:510:3 |
| join_body | wrote | 0 | 0 | 4 | false | src/tesseract_memory_db/markdown.mbt:520:3 |
| last_index_of | i | -64 | 3 | 16 | 0, -3, -16, -64, 3, -13, -61 | src/tesseract_sa/parse.mbt:52:3 |
| md_column | <ret> | -1 | 0 | 8 | -1, 0 | src/tesseract/serialize.mbt:442:1-451:2 |
| merge_indices | i | 0 | 128 | 147 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tesseract/exec.mbt:1786:3 |
| merge_indices | j | 0 | 128 | 338 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tesseract/exec.mbt:1787:3 |
| parse_session | i | 0 | 3 | 8 | 0, 1, 2, 3 | src/tesseract_memory_cli/cli.mbt:150:3 |
| plane_cells | col | 0 | 64 | 2680 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | cmd/gui/state.mbt:251:5 |
| plane_cells | row | 0 | 5 | 48 | 0, 1, 2, 3, 4, 5 | cmd/gui/state.mbt:249:3 |
| record | recorded | 0 | 0 | 1 | 0 | src/tesseract_dgp/record.mbt:230:3 |
| record | rejected | 0 | 0 | 1 | 0 | src/tesseract_dgp/record.mbt:231:3 |
| same_rows | <ret> | 0 | 1 | 8 | true, false | src/tesseract_memory_index/index_test.mbt:95:1-107:2 |
| starts_ci | <ret> | 0 | 1 | 8 | true, false | src/tesseract/text.mbt:395:5-407:2 |
| write_cells | row | -1 | 1 | 6 | -1, 0, 1 | src/tesseract_sqlite/store.mbt:133:3-144:4 |
| compare_values | i | 0 | 0 | 5 | 0 | src/tesseract/exec.mbt:596:7 |
| find_entry | entry | -1 | -1 | 4 | -1 | src/tesseract_memory_db/markdown_test.mbt:27:3-31:4 |
| find_savepoint | i | 0 | 0 | 4 | 0 | src/tesseract/txn.mbt:261:3 |
| format_details | i | 0 | 0 | 44 | 0 | src/tesseract/logger.mbt:56:3 |
| format_details | k | 0 | 0 | 44 | 0 | src/tesseract/logger.mbt:70:3 |
| group_rows | found | -1 | 0 | 9 | -1, 0 | src/tesseract/exec.mbt:1566:5 |
| handle_dot | <ret> | 0 | 1 | 8 | false, true | cmd/main/main.mbt:264:1-337:2 |
| index_of_ci | last | 0 | 0 | 2 | 0 | src/tesseract/text.mbt:419:3 |
| index_of_equal | i | 0 | 0 | 16 | 0 | src/tesseract_memory_cli/cli.mbt:368:3 |
| index_of_equal | n | 0 | 64 | 16 | 0, 3, 16, 64 | src/tesseract_memory_cli/cli.mbt:367:3 |
| index_of_token | i | 0 | 0 | 16 | 0 | src/tesseract_memory/score.mbt:242:3 |
| insert_files | row | -1 | 1 | 12 | -1, 0, 1 | src/tesseract_sa/store.mbt:134:3-146:4 |
| key_and_value | at | 0 | 0 | 9 | 0 | src/tesseract_memory_cli/cli.mbt:384:3 |
| kind_counts | last | 0 | 0 | 3 | 0 | src/tesseract_memory/memory.mbt:1121:7 |
| lattice_of | total | 1 | 625 | 7 | 1, 16, 625, 81 | src/tesseract/coords.mbt:148:3 |
| parse | actionable | 0 | 0 | 4 | 0 | src/tesseract_sa/parse.mbt:296:3 |
| parse | unreliable | 0 | 0 | 4 | 0 | src/tesseract_sa/parse.mbt:298:3 |
| parse_markdown | i | 0 | 0 | 12 | 0 | src/tesseract_memory_db/markdown.mbt:319:3 |
| render_lattice | w | 0 | 40 | 205 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tesseract/serialize.mbt:838:9 |
| render_lattice | x | 0 | 0 | 5 | 0 | src/tesseract/serialize.mbt:829:3 |
| render_lattice | y | 0 | 0 | 5 | 0 | src/tesseract/serialize.mbt:834:5 |
| render_lattice | z | 0 | 0 | 5 | 0 | src/tesseract/serialize.mbt:836:7 |
| save_fails | <ret> | 1 | 1 | 4 | true | src/tesseract_sqlite/store_test.mbt:59:1-64:2 |
| shares_line | same | 0 | 4 | 5 | 0, 1, 2, 3, 4 | src/tesseract/coords.mbt:420:3 |
| slice_rows | count | 0 | 3 | 4 | 0, 1, 3, 2 | src/tesseract/exec.mbt:1890:3 |
| slice_rows | start | 0 | 3 | 12 | 0, 1, 3, 2 | src/tesseract/exec.mbt:1889:3 |
| sort_indices | mid | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/tesseract/exec.mbt:1771:3 |
| utf8_bytes | <ret> | 0 | 640 | 4 | 0, 640 | src/tesseract_memory/size.mbt:19:5-38:2 |
| utf8_bytes | bytes | 0 | 640 | 8225 | 0, 1, 3, 6, 10, 11, 13, 16, 20, 21, 23, 26 | src/tesseract_memory/size.mbt:21:3 |
| aggregate | counted | 0 | 3 | 20 | 0, 1, 2, 3 | src/tesseract/exec.mbt:1001:3 |
| civil_from_days | z | 719467 | 719473 | 5 | 719467, 719468, 719469, 719470, 719473 | src/tesseract/clock.mbt:171:3 |
| compare_text | left | 0 | 3 | 5 | 0, 3 | src/tesseract/text.mbt:117:3 |
| containment | <ret> | 0 | 0 | 8 | 0 | src/tesseract_memory/score.mbt:145:5-152:2 |
| distinct_rows | row | -1 | 1 | 6 | -1, 0, 1 | src/tesseract/exec.mbt:1858:3-1868:4 |
| escape_markdown | i | 0 | 0 | 6 | 0 | src/tesseract/serialize.mbt:270:3 |
| export_markdown | i | 0 | 0 | 1 | 0 | src/tesseract/serialize.mbt:393:3 |
| format_response | i | 0 | 5 | 6 | 0, 1, 2, 3, 4, 5 | src/tesseract/types.mbt:208:7 |
| free_axis_of | axis | 0 | 4 | 10 | 0, 1, 2, 3, 4 | src/tesseract/lattice.mbt:181:3 |
| free_axis_of | best | 0 | 0 | 4 | 0 | src/tesseract/lattice.mbt:179:3 |
| import_markdown | i | 0 | 0 | 3 | 0 | src/tesseract/serialize.mbt:462:3 |
| is_solution | <ret> | 1 | 1 | 4 | true | src/tesseract/sudoku.mbt:230:5-232:2 |
| iso8601_ms | day_ms | 86400000 | 86400000 | 25 | 86400000 | src/tesseract/clock.mbt:106:3 |
| json_path_index | i | 0 | 3 | 4 | 0, 1, 2, 3 | src/tesseract/jsonpath.mbt:146:3 |
| json_path_index | n | 0 | 64 | 4 | 0, 3, 16, 64 | src/tesseract/jsonpath.mbt:141:3 |
| json_path_parse | n | 0 | 64 | 4 | 0, 3, 16, 64 | src/tesseract/jsonpath.mbt:42:3 |
| kind_counts | entry | -1 | 1 | 6 | -1, 0, 1 | src/tesseract_memory/memory.mbt:1111:3-1116:4 |
| meta_hit_keys | hit | -1 | 1 | 6 | -1, 0, 1 | src/tesseract_memory/metadata_test.mbt:50:3-52:4 |
| next_is_eof | <ret> | 1 | 1 | 1 | true | src/tesseract/parser.mbt:158:1-166:2 |
| record | stopped_at | 0 | 0 | 1 | 0 | src/tesseract_dgp/record.mbt:232:3 |
| same_except_one | a | 0 | 1 | 6 | 0, 1 | src/tesseract/exec.mbt:969:3 |
| same_record | <ret> | 1 | 1 | 1 | true | src/tesseract/exec.mbt:1873:1-1879:2 |
| scan_int | overflow | 0 | 1 | 18 | false, true | src/tesseract/lexer.mbt:290:3 |
| shares_line | <ret> | 1 | 1 | 1 | true | src/tesseract/coords.mbt:419:5-434:2 |
| slab_violations | i | 0 | 0 | 20 | 0 | src/tesseract/sudoku.mbt:179:7 |
| slab_violations | k | 1 | 65 | 2080 | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 | src/tesseract/sudoku.mbt:195:9 |
| slab_violations | v | 0 | 3 | 24 | 0, 1, 2, 3 | src/tesseract/sudoku.mbt:161:5 |
| starts_with | <ret> | 0 | 1 | 8 | true, false | src/tesseract/text.mbt:379:5-391:2 |
| total_bytes | <ret> | 0 | 0 | 1 | 0 | src/tesseract_memory_db/store.mbt:1261:1-1269:2 |
| total_bytes | entry | -1 | 1 | 6 | -1, 0, 1 | src/tesseract_memory_db/store.mbt:1263:3-1267:4 |
| total_bytes | total | 0 | 0 | 4 | 0 | src/tesseract_memory_db/store.mbt:1262:3 |
| Memory::fork | <ret> | 0 | 0 | 4 | false | src/tesseract_memory/branch.mbt:128:5-142:2 |
| assert_identical | g | -1 | 0 | 87 | -1, 0 | src/tesseract_dgp/record_test.mbt:46:5 |
| assert_identical | w | -1 | -1 | 116 | -1 | src/tesseract_dgp/record_test.mbt:45:5 |
| compare_text | right | 0 | 64 | 5 | 0, 3, 16, 64 | src/tesseract/text.mbt:118:3 |
| count_shared | <ret> | 0 | 1 | 8 | 0, 1 | src/tesseract_memory/score.mbt:213:1-221:2 |
| distinct_rows | kept | -1 | 0 | 3 | -1, 0 | src/tesseract/exec.mbt:1860:5-1864:6 |
| distinct_rows | seen | 0 | 1 | 9 | false, true | src/tesseract/exec.mbt:1859:5 |
| earlier_peers | axis | 0 | 4 | 5 | 0, 1, 2, 3, 4 | src/tesseract/sudoku.mbt:244:3 |
| free_axis_of | <ret> | 0 | 0 | 4 | 0 | src/tesseract/lattice.mbt:174:5-199:2 |
| free_axis_of | agree | 0 | 2 | 20 | 0, 1, 2 | src/tesseract/lattice.mbt:184:5 |
| index_before | <ret> | 0 | 0 | 8 | false | src/tesseract/exec.mbt:1815:1-1840:2 |
| insert_by_kind | row | -1 | 1 | 12 | -1, 0, 1 | src/tesseract_sa/store.mbt:208:3-217:4 |
| is_aggregate | <ret> | 0 | 0 | 4 | false | src/tesseract/exec.mbt:690:1-696:2 |
| parse | seen_summary | 0 | 0 | 4 | false | src/tesseract_sa/parse.mbt:301:3 |
| puzzle_view | placed | 0 | 64 | 65 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | cmd/gui/state.mbt:313:3 |
| slab_violations | ci | 0 | 64 | 1396 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tesseract/sudoku.mbt:173:7 |
| split_statements | i | 0 | 2 | 20 | 0, 1, 2 | src/tesseract/serialize.mbt:631:3 |
| Memory::ancestors | i | -1 | -1 | 4 | -1 | src/tesseract_memory/branch.mbt:211:3 |
| Metadata::has | <ret> | 0 | 0 | 4 | false | src/tesseract_memory/metadata.mbt:134:5-141:2 |
| Tesseract::select | i | 0 | 64 | 520 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tesseract/db.mbt:509:3 |
| Ttl::is_valid | <ret> | 0 | 0 | 1 | false | src/tesseract_memory/ttl.mbt:67:5-71:2 |
| count_shared | shared | 0 | 1 | 12 | 0, 1 | src/tesseract_memory/score.mbt:214:3 |
| free_axis_of | anchor | -1 | 0 | 2 | -1, 0 | src/tesseract/lattice.mbt:178:3 |
| has_aggregate | found | 0 | 0 | 179 | false | src/tesseract/exec.mbt:1394:9 |
| insert_findings | row | -1 | 0 | 384 | -1, 0 | src/tesseract_sa/store.mbt:160:5 |
| insert_unparsed | row | -1 | 1 | 12 | -1, 0, 1 | src/tesseract_sa/store.mbt:185:3-195:4 |
| is_ascii_word | <ret> | 0 | 0 | 5 | false | src/tesseract_memory/score.mbt:61:1-63:2 |
| is_ident_char | <ret> | 0 | 0 | 5 | false | src/tesseract/lexer.mbt:117:1-119:2 |
| is_table_rule | <ret> | 0 | 1 | 4 | false, true | src/tesseract/serialize.mbt:420:1-438:2 |
| json_path_bracket | i | 0 | 6 | 14 | 0, 1, 2, 3, 6 | src/tesseract/jsonpath.mbt:91:3 |
| json_path_bracket | n | 0 | 3 | 8 | 0, 3 | src/tesseract/jsonpath.mbt:90:3 |
| json_path_index | acc | 0 | 0 | 1 | 0 | src/tesseract/jsonpath.mbt:145:3 |
| json_whole_number | i | 0 | 19 | 41 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tesseract/jsonpath.mbt:209:3 |
| json_whole_number | n | 0 | 64 | 4 | 0, 3, 16, 64 | src/tesseract/jsonpath.mbt:205:3 |
| leading_count | <ret> | 0 | 0 | 4 | 0 | src/tesseract_sa/parse.mbt:158:1-175:2 |
| parse | partial_files | 0 | 0 | 4 | 0 | src/tesseract_sa/parse.mbt:295:3 |
| parse_file_header | i | 1 | 2 | 3 | 1, 2 | src/tesseract_sa/parse.mbt:239:3 |
| parse_side_option | i | 0 | 128 | 149 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | cmd/main/main.mbt:94:3 |
| rebuild_index | added | 0 | 0 | 4 | 0 | src/tesseract_memory_index/index.mbt:467:3 |
| skip_line_comment | i | 1 | 7 | 11 | 1, 2, 3, 4, 7 | src/tesseract/lexer.mbt:243:3 |
| unescape_markdown | i | 0 | 64 | 45 | 0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22 | src/tesseract/serialize.mbt:304:3 |
| Memory::put_in | <ret> | 0 | 0 | 8 | false | src/tesseract_memory/memory.mbt:831:1-881:2 |
| escape_sql_literal | i | 0 | 0 | 6 | 0 | src/tesseract/serialize.mbt:572:3 |
| filter_matches | <ret> | 0 | 0 | 1 | false | src/tesseract/db.mbt:45:5-59:2 |
| find_savepoint | <ret> | 0 | 0 | 4 | 0 | src/tesseract/txn.mbt:260:1-269:2 |
| index_of_equal | <ret> | -1 | 0 | 4 | -1, 0 | src/tesseract_memory_cli/cli.mbt:366:1-376:2 |
| is_ident_start | <ret> | 0 | 0 | 5 | false | src/tesseract/lexer.mbt:111:1-113:2 |
| is_reason_line | <ret> | 0 | 0 | 1 | false | src/tesseract_sa/parse.mbt:182:1-190:2 |
| parse_session | manual | 1 | 1 | 2 | true | src/tesseract_memory_cli/cli.mbt:192:7 |
| parse_signed_int | neg | 0 | 1 | 10 | false, true | src/tesseract/parser.mbt:632:3 |
| query_filter_and_k | i | 1 | 3 | 24 | 1, 2, 3 | src/tesseract_memory_cli/cli.mbt:1212:3 |
| query_filter_and_k | k | 3 | 3 | 12 | 3 | src/tesseract_memory_cli/cli.mbt:1209:3 |
| skip_block_comment | i | 1 | 7 | 8 | 1, 2, 3, 4, 7 | src/tesseract/lexer.mbt:265:3 |
| slab_violations | axis | 0 | 0 | 8 | 0 | src/tesseract/sudoku.mbt:159:3 |
| split_markdown_row | i | 1 | 1 | 4 | 1 | src/tesseract/serialize.mbt:350:3 |
| strip_sql_comments | i | 0 | 2 | 10 | 0, 1, 2 | src/tesseract/serialize.mbt:666:3 |
| Memory::advance | <ret> | 0 | 0 | 5 | false | src/tesseract_memory/memory.mbt:318:5-332:2 |
| Metadata::bytes | <ret> | 0 | 0 | 1 | 0 | src/tesseract_memory/metadata.mbt:206:5-212:2 |
| Metadata::bytes | total | 0 | 0 | 1 | 0 | src/tesseract_memory/metadata.mbt:207:3 |
| coord_in_bounds | <ret> | 0 | 1 | 8 | false, true | src/tesseract/coords.mbt:214:1-216:2 |
| demo_response | applied | 0 | 10 | 22 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 | cmd/gui/commands.mbt:525:3 |
| json_whole_number | acc | 0 | 0 | 3 | 0 | src/tesseract/jsonpath.mbt:216:3 |
| rebuild_index | changed | 0 | 0 | 4 | 0 | src/tesseract_memory_index/index.mbt:466:3 |
| rebuild_index | removed | 0 | 0 | 4 | 0 | src/tesseract_memory_index/index.mbt:468:3 |
| same_except_one | <ret> | 0 | 0 | 5 | false | src/tesseract/exec.mbt:968:1-977:2 |
| solve_response | filled | 0 | 64 | 130 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | cmd/gui/commands.mbt:476:3 |
| Config::is_valid | <ret> | 1 | 1 | 1 | true | src/tesseract_memory/memory.mbt:147:5-149:2 |
| Tesseract::occupancy | i | 0 | 64 | 65 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tesseract/db.mbt:222:3 |
| Tesseract::occupancy | n | 0 | 64 | 65 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tesseract/db.mbt:221:3 |
| TesseractLogger::add | i | 1 | 65 | 520 | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 | src/tesseract/logger.mbt:167:5 |
| coords_in_bounds | <ret> | 1 | 1 | 1 | true | src/tesseract/coords.mbt:220:5-225:2 |
| drift_of_nothing | added | 0 | 0 | 9 | 0 | src/tesseract_memory_index/index.mbt:271:3 |
| filters_all_hold | <ret> | 0 | 1 | 4 | true, false | src/tesseract_memory/metadata.mbt:308:1-318:2 |
| filters_any_hold | <ret> | 0 | 1 | 4 | false, true | src/tesseract_memory/metadata.mbt:322:1-332:2 |
| import_markdown | loaded | 0 | 0 | 3 | 0 | src/tesseract/serialize.mbt:461:3 |
| is_low_surrogate | <ret> | 0 | 0 | 5 | false | src/tesseract/text.mbt:54:1-56:2 |
| slab_violations | filled | 0 | 0 | 20 | 0 | src/tesseract/sudoku.mbt:178:7 |
| split_statements | start | 0 | 0 | 8 | 0 | src/tesseract/serialize.mbt:630:3 |
| Memory::ancestors | steps | 0 | 0 | 4 | 0 | src/tesseract_memory/branch.mbt:196:3 |
| Memory::expire_due | gone | 0 | 0 | 1 | 0 | src/tesseract_memory/memory.mbt:1161:3 |
| Memory::make_room | <ret> | 0 | 0 | 8 | false | src/tesseract_memory/memory.mbt:482:1-506:2 |
| Scope::size_bytes | <ret> | 0 | 0 | 1 | 0 | src/tesseract_memory/scope.mbt:255:5-262:2 |
| Scope::size_bytes | bytes | 0 | 0 | 1 | 0 | src/tesseract_memory/scope.mbt:257:3 |
| check_columns_in_list | i | 0 | 0 | 94 | 0 | src/tesseract/exec.mbt:283:3 |
| describe_filters | filter | -1 | -1 | 4 | -1 | src/tesseract_memory/metadata.mbt:354:3-356:4 |
| filters_all_hold | filter | -1 | 0 | 3 | -1, 0 | src/tesseract_memory/metadata.mbt:312:3-316:4 |
| filters_any_hold | filter | -1 | 0 | 3 | -1, 0 | src/tesseract_memory/metadata.mbt:326:3-330:4 |
| free_axis_of | best_agree | 1 | 4 | 4 | 4, 2, 1 | src/tesseract/lattice.mbt:180:3 |
| is_high_surrogate | <ret> | 0 | 0 | 5 | false | src/tesseract/text.mbt:48:1-50:2 |
| lattice_shape_text | axis | 0 | 4 | 20 | 0, 1, 2, 3, 4 | src/tesseract/serialize.mbt:795:3 |
| skip_line_comment | <ret> | 1 | 7 | 8 | 1, 2, 3, 4, 7 | src/tesseract/lexer.mbt:242:1-252:2 |
| split_statements | escape | 0 | 1 | 26 | false, true | src/tesseract/serialize.mbt:633:3 |
| Memory::expire_due | <ret> | 0 | 0 | 1 | 0 | src/tesseract_memory/memory.mbt:1151:1-1169:2 |
| Memory::set_config | <ret> | 0 | 0 | 1 | false | src/tesseract_memory/memory.mbt:274:5-283:2 |
| Metadata::is_valid | <ret> | 1 | 1 | 1 | true | src/tesseract_memory/metadata.mbt:123:5-130:2 |
| Tesseract::digit_count | i | 0 | 64 | 65 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tesseract/db.mbt:236:3 |
| Tesseract::digit_count | n | 0 | 64 | 65 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tesseract/db.mbt:235:3 |
| checkpoint_side_for | side | 4 | 4 | 9 | 4 | src/tesseract_memory_db/store.mbt:161:3 |
| json_whole_number | digits | 0 | 19 | 39 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tesseract/jsonpath.mbt:217:3 |
| position_in_bounds | <ret> | 1 | 1 | 5 | true | src/tesseract/coords.mbt:229:5-231:2 |
| EntrySpec::is_valid | <ret> | 1 | 1 | 1 | true | src/tesseract_memory/spec.mbt:109:5-114:2 |
| Memory::entry_count | <ret> | 0 | 0 | 1 | 0 | src/tesseract_memory/memory.mbt:632:1-638:2 |
| Memory::entry_count | total | 0 | 0 | 1 | 0 | src/tesseract_memory/memory.mbt:633:3 |
| Memory::search_in_where | i | 0 | 0 | 4 | 0 | src/tesseract_memory/search.mbt:258:3 |
| Metadata::has_value | <ret> | 0 | 0 | 8 | false | src/tesseract_memory/metadata.mbt:149:5-160:2 |
| checkpoint_capacity | <ret> | -1 | 624 | 5 | 0, -1, 15, 624 | src/tesseract_memory_db/store.mbt:150:1-152:2 |
| is_lossless_heading | <ret> | 1 | 1 | 4 | true | src/tesseract_memory_db/markdown.mbt:176:1-180:2 |
| parse_file_header | defects | 0 | 0 | 4 | 0 | src/tesseract_sa/parse.mbt:235:3 |
| parse_file_header | notices | 0 | 0 | 3 | 0 | src/tesseract_sa/parse.mbt:236:3 |
| parse_side_option | missing | 0 | 1 | 77 | false, true | cmd/main/main.mbt:93:3 |
| read_entry_cells | position | 2 | 66 | 65 | 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13 | src/tesseract_memory_db/store.mbt:1244:3 |
| split_statements | in_quote | 0 | 1 | 20 | false, true | src/tesseract/serialize.mbt:632:3 |
| strip_sql_comments | escape | 0 | 1 | 193 | false, true | src/tesseract/serialize.mbt:668:3 |
| Memory::search_all_where | i | 0 | 0 | 4 | 0 | src/tesseract_memory/search.mbt:321:3 |
| Tesseract::delete | affected | 0 | 0 | 8 | 0 | src/tesseract/db.mbt:713:3 |
| Tesseract::occupancy | <ret> | 64 | 64 | 1 | 64 | src/tesseract/db.mbt:220:5-230:2 |
| TesseractLogger::entries | i | 0 | 64 | 65 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tesseract/logger.mbt:132:3 |
| json_whole_number | negative | 0 | 1 | 6 | false, true | src/tesseract/jsonpath.mbt:210:3 |
| parse_select_stmt | distinct | 0 | 1 | 4 | false, true | src/tesseract/parser.mbt:935:3 |
| parse_side_option | consumed | 0 | 1 | 216 | false, true | cmd/main/main.mbt:100:5 |
| slab_violations | imbalanced | 0 | 1 | 1040 | false, true | src/tesseract/sudoku.mbt:196:9 |
| structure_similarity | <ret> | 0 | 0 | 8 | 0 | src/tesseract_memory/score.mbt:165:5-178:2 |
| Memory::can_make_room | <ret> | 0 | 0 | 8 | false | src/tesseract_memory/memory.mbt:519:1-560:2 |
| Memory::restore_entry | <ret> | 0 | 0 | 1 | false | src/tesseract_memory/memory.mbt:907:5-941:2 |
| Memory::switch_branch | <ret> | 0 | 0 | 4 | false | src/tesseract_memory/branch.mbt:166:5-181:2 |
| json_path_bracket | num_start | 0 | 2 | 3 | 0, 1, 2 | src/tesseract/jsonpath.mbt:113:3 |
| json_whole_number | int_start | 1 | 1 | 3 | 1 | src/tesseract/jsonpath.mbt:215:3 |
| parse_file_header | not_shown | 0 | 0 | 2 | 0 | src/tesseract_sa/parse.mbt:238:3 |
| strip_sql_comments | in_quote | 0 | 1 | 7 | false, true | src/tesseract/serialize.mbt:667:3 |
| Tesseract::digit_count | <ret> | 64 | 64 | 1 | 64 | src/tesseract/db.mbt:234:5-244:2 |
| parse_file_header | read_up_to | 0 | 0 | 2 | 0 | src/tesseract_sa/parse.mbt:237:3 |
| Memory::pick_victim | best_rank | 0 | 0 | 8 | 0 | src/tesseract_memory/memory.mbt:1193:3 |
| strip_sql_comments | line_start | 0 | 1 | 7 | true, false | src/tesseract/serialize.mbt:669:3 |
| Memory::can_make_room | evictable | 0 | 0 | 8 | 0 | src/tesseract_memory/memory.mbt:526:3 |
| Tesseract::delete | first_position | 0 | 0 | 8 | 0 | src/tesseract/db.mbt:714:3 |
| Memory::over_capacity_after | <ret> | 1 | 1 | 8 | true | src/tesseract_memory/memory.mbt:569:1-589:2 |
| Memory::can_make_room | evictable_bytes | 0 | 0 | 8 | 0 | src/tesseract_memory/memory.mbt:527:3 |

### 6.3 Abstract may-ranges (L2)

These intervals are the abstract interpreter's fixpoint approximation at widening, not observed samples; they cover the whole input abstraction and therefore over-approximate.

| Function | Variable | May-range | Observations |
| --- | --- | --- | --- |
| lex | i | [0, 1] | 2 |
| put | i | [2, 1000002] | 31 |
| join | i | [0, 1000001] | 6 |
| main | i | [0, 1000003] | 58 |
| main | k | [0, 1000001] | 23 |
| cu_at | i | [-2147483648, 2147483647] | 1 |
| eq_ci | i | [0, 1000001] | 6 |
| lower | i | [0, 1] | 2 |
| noise | i | [0, 1000001] | 7 |
| slice | i | [-2147483648, 2147483647] | 2 |
| split | i | [0, 1] | 2 |
| split | j | [0, 1000001] | 36 |
| upper | i | [0, 1] | 2 |
| record | i | [0, 1000001] | 6 |
| report | i | [0, 1000001] | 6 |
| solve | ok | [0, 1000001] | 6 |
| char_at | i | [-2147483648, 2147483647] | 1 |
| cu_char | c | [-2147483648, 2147483647] | 1 |
| is_eof | at | [-2147483648, 2147483647] | 1 |
| mutated | i | [0, 1000001] | 7 |
| mutated | j | [0, 1000001] | 7 |
| pad | width | [-2147483648, 2147483647] | 2 |
| slice | end | [-2147483648, 2147483647] | 1 |
| all_rows | i | [0, 1000001] | 7 |
| cosine | dot | [0, 0] | 1 |
| cu_lower | c | [-2147483648, 2147483647] | 1 |
| cu_upper | c | [-2147483648, 2147483647] | 1 |
| hit_keys | k | [-2147483648, 2147483647] | 1 |
| is_digit | c | [-2147483648, 2147483647] | 1 |
| is_space | c | [-2147483648, 2147483647] | 1 |
| label_of | i | [0, 1000001] | 12 |
| line_key | i | [0, 1000001] | 7 |
| line_key | j | [0, 1000001] | 6 |
| pad_left | w | [-2147483648, 2147483647] | 1 |
| parse | last | [0, 5] | 12 |
| peers | axis | [0, 1000001] | 7 |
| scan_int | i | [-2147483648, 2147483647] | 1 |
| scan_int | j | [-2147483648, 2147483647] | 3 |
| score_of | s | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| split_ws | i | [0, 0] | 1 |
| tokenize | i | [0, 0] | 1 |
| write_cu | c | [-2147483648, 2147483647] | 1 |
| all_slabs | v | [0, 1000001] | 42 |
| ellipsize | w | [-2147483648, 2147483647] | 1 |
| group_key | i | [0, 1000001] | 6 |
| is_punct | at | [-2147483648, 2147483647] | 1 |
| join_body | i | [0, 1000004] | 6 |
| json_walk | i | [0, 1000001] | 6 |
| load | loaded | [0, 1000001] | 6 |
| load | run_id | [-2147483648, 2147483647] | 1 |
| md_column | i | [0, 1000001] | 6 |
| pad_right | w | [-2147483648, 2147483647] | 1 |
| parse | total | [0, 0] | 1 |
| parse_i64 | i | [0, 1000001] | 6 |
| parse_int | i | [0, 1000001] | 8 |
| punct1_of | c | [-2147483648, 2147483647] | 1 |
| punct2_of | a | [-2147483648, 2147483647] | 1 |
| punct2_of | b | [-2147483648, 2147483647] | 1 |
| same_rows | i | [0, 1000001] | 6 |
| scan_text | i | [-2147483647, 2147483647] | 1 |
| slice | start | [-2147483648, 2147483647] | 1 |
| split | start | [0, 0] | 1 |
| starts_ci | i | [0, 1000001] | 6 |
| Rng::below | n | [-2147483648, 2147483647] | 1 |
| export_sql | i | [0, 1000001] | 6 |
| export_tsr | i | [0, 1000001] | 6 |
| group_rows | g | [0, 1000001] | 7 |
| group_rows | i | [0, 1000001] | 31 |
| import_sql | i | [0, 1000001] | 6 |
| import_tsr | i | [0, 1000001] | 6 |
| order_rows | i | [0, 1000001] | 7 |
| parse | parsed | [0, 0] | 1 |
| run_insert | i | [0, 1000001] | 6 |
| run_update | i | [0, 1000001] | 36 |
| scan_int | acc | [0, 0] | 1 |
| state_resp | x | [-2147483648, 2147483647] | 1 |
| state_resp | y | [-2147483648, 2147483647] | 1 |
| take_index | i | [0, 1000003] | 13 |
| token_soup | i | [0, 1000001] | 7 |
| undo_to | mark | [-2147483648, 2147483647] | 1 |
| utf8_bytes | i | [0, 0] | 1 |
| add_row | digit | [-2147483648, 2147483647] | 1 |
| aggregate | sum | [0, 0] | 1 |
| copy_digits | i | [0, 1000001] | 7 |
| cosine | norm_a | [0, 0] | 1 |
| cosine | norm_b | [0, 0] | 1 |
| find_by_key | i | [0, 1000001] | 6 |
| import_sql | ok | [0, 1000001] | 6 |
| index_of_ci | i | [0, 1000001] | 6 |
| index_of_ci | j | [0, 1000001] | 30 |
| json_escape | i | [0, 0] | 1 |
| load | rejected | [0, 1000001] | 6 |
| parse | notices | [0, 0] | 1 |
| parse | scanned | [0, 0] | 1 |
| parse_float | i | [0, 1000005] | 14 |
| parse_float | k | [0, 1000000] | 6 |
| parse_int | acc | [0, 0] | 1 |
| read_escape | i | [-2147483648, 2147483647] | 1 |
| slice_array | i | [-2147483648, 2147483647] | 14 |
| starts_with | i | [0, 1000001] | 6 |
| take_format | i | [0, 1000003] | 13 |
| trim_ws | start | [0, 1000001] | 6 |
| truncate_to | i | [0, 1000001] | 7 |
| all_lines | axis | [0, 1000001] | 7 |
| all_slabs | axis | [0, 1000001] | 7 |
| compare_text | i | [0, 0] | 1 |
| compare_text | j | [0, 0] | 1 |
| free_axis_of | i | [1, 1000001] | 30 |
| index_before | a | [-2147483648, 2147483647] | 1 |
| index_before | b | [-2147483648, 2147483647] | 1 |
| index_before | t | [0, 1000001] | 6 |
| join_body | last | [-1, 2147483646] | 2 |
| line_through | v | [0, 1000001] | 7 |
| parse | withheld | [0, 0] | 1 |
| read_int | index | [-2147483648, 2147483647] | 2 |
| scan_text | open | [-2147483648, 2147483647] | 1 |
| slice_array | to | [-2147483648, 2147483647] | 2 |
| sort_indices | k | [-2147483648, 2147483647] | 7 |
| tokenize | start | [-1, 0] | 12 |
| write_quoted | i | [-2147483648, 2147483647] | 1 |
| Scope::search | k | [-2147483648, 2147483647] | 1 |
| backtrack | digit | [1, 1000001] | 6 |
| closing_quote | i | [-2147483648, 2147483647] | 1 |
| collect_paths | i | [0, 1000001] | 6 |
| config | capacity | [-2147483648, 2147483647] | 1 |
| demo_response | i | [0, 1000001] | 6 |
| encode_number | d | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| format_record | i | [0, 1000001] | 6 |
| is_ascii_word | c | [-2147483648, 2147483647] | 1 |
| is_ident_char | c | [-2147483648, 2147483647] | 1 |
| is_int_token | at | [-2147483648, 2147483647] | 1 |
| is_table_rule | i | [0, 1000001] | 6 |
| is_table_rule | j | [0, 1000001] | 30 |
| join_body | first | [0, 1000001] | 6 |
| memory | capacity | [-2147483648, 2147483647] | 2 |
| merge_indices | i | [0, 1000004] | 13 |
| merge_indices | j | [0, 1000004] | 13 |
| meta_score_of | s | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| parse_i64 | value | [0, 0] | 1 |
| parse_session | i | [0, 1000018] | 61 |
| plane_cells | col | [0, 1000001] | 42 |
| plane_cells | row | [0, 1000001] | 7 |
| read_text | index | [-2147483648, 2147483647] | 2 |
| record | recorded | [0, 1000001] | 6 |
| record | rejected | [0, 1000002] | 11 |
| rows_from | n_obs | [-2147483648, 2147483647] | 1 |
| slice_rows | room | [0, 2147483647] | 1 |
| sort_indices | hi | [-2147483648, 2147483647] | 1 |
| sort_indices | lo | [-2147483648, 2147483647] | 1 |
| spec_score_of | s | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| write_quoted | to | [-2147483648, 2147483647] | 1 |
| Clock::stamp | seq | [-2147483648, 2147483647] | 1 |
| Memory::search | k | [-2147483648, 2147483647] | 1 |
| add_row | position | [-2147483648, 2147483647] | 1 |
| compare_values | i | [0, 1000001] | 6 |
| find_savepoint | i | [0, 1000001] | 6 |
| format_details | i | [0, 1000001] | 6 |
| format_details | j | [0, 1000001] | 30 |
| format_details | k | [0, 1000001] | 6 |
| group_rows | found | [-1, 1000000] | 31 |
| index_of_equal | i | [0, 1000001] | 6 |
| index_of_token | i | [0, 1000001] | 6 |
| irm_dataset | seed | [-2147483648, 2147483647] | 1 |
| is_bad_number | at | [-2147483648, 2147483647] | 1 |
| is_ident_start | c | [-2147483648, 2147483647] | 1 |
| is_text_token | at | [-2147483648, 2147483647] | 1 |
| is_unexpected | at | [-2147483648, 2147483647] | 1 |
| kind_counts | last | [0, 4] | 5 |
| open_at | capacity | [-2147483648, 2147483647] | 1 |
| pad_number | width | [-2147483648, 2147483647] | 1 |
| parse | actionable | [0, 0] | 1 |
| parse | unreliable | [0, 0] | 1 |
| parse_int | digits | [0, 1000001] | 6 |
| parse_markdown | i | [0, 1000009] | 29 |
| plr_dataset | seed | [-2147483648, 2147483647] | 1 |
| render_lattice | w | [0, 1000001] | 750 |
| render_lattice | x | [0, 1000001] | 6 |
| render_lattice | y | [0, 1000001] | 30 |
| render_lattice | z | [0, 1000001] | 150 |
| run_insert | digit | [0, 0] | 1 |
| shares_line | same | [0, 4] | 5 |
| slice_array | from | [-2147483648, 2147483647] | 2 |
| slice_rows | count | [0, 2147483647] | 3 |
| slice_rows | start | [0, 2147483647] | 3 |
| sort_indices | mid | [-2147483648, 2147483647] | 1 |
| truncate_to | mark | [-2147483648, 2147483647] | 1 |
| utf8_bytes | bytes | [0, 1000004] | 21 |
| ByKind::new | files | [-2147483648, 2147483647] | 1 |
| Finding::new | line | [-2147483648, 2147483647] | 1 |
| aggregate | counted | [0, 1000002] | 11 |
| escape_markdown | i | [0, 0] | 1 |
| export_markdown | i | [0, 1000001] | 6 |
| format_response | i | [0, 1000001] | 6 |
| free_axis_of | axis | [0, 1000001] | 6 |
| free_axis_of | best | [0, 1000000] | 6 |
| import_markdown | i | [0, 1000005] | 26 |
| import_sql | failed | [0, 1000001] | 6 |
| import_tsr | loaded | [0, 1000001] | 6 |
| irm_dataset | dim_x | [-2147483648, 2147483647] | 1 |
| irm_dataset | n_obs | [-2147483648, 2147483647] | 1 |
| irm_dataset | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| is_ident_token | at | [-2147483648, 2147483647] | 1 |
| iso8601_ms | day_ms | [86400000, 86400000] | 1 |
| json_path_index | i | [0, 1000001] | 6 |
| json_path_parse | i | [1, 1000001] | 7 |
| lattice_cell | room | [5, 6] | 1 |
| line_violations | i | [0, 1000002] | 78 |
| parse_float | scale | [0, 1000001] | 6 |
| plr_dataset | dim_x | [-2147483648, 2147483647] | 1 |
| plr_dataset | n_obs | [-2147483648, 2147483647] | 1 |
| plr_dataset | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| read_files | run_id | [-2147483648, 2147483647] | 1 |
| record | stopped_at | [0, 0] | 1 |
| same_except_one | a | [0, 1000001] | 6 |
| slab_violations | i | [0, 1000001] | 216 |
| slab_violations | k | [1, 1000001] | 432 |
| slab_violations | v | [0, 1000001] | 42 |
| total_bytes | total | [0, 0] | 1 |
| write_quoted | from | [-2147483648, 2147483647] | 1 |
| ByKind::new | parsed | [-2147483648, 2147483647] | 1 |
| Dataset::new | dim_x | [-2147483648, 2147483647] | 1 |
| Dataset::new | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Observation::new | d | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Observation::new | y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| RunSummary::new | id | [-2147483648, 2147483647] | 1 |
| closing_quote | from | [-2147483648, 2147483647] | 1 |
| earlier_peers | axis | [0, 1000001] | 7 |
| format_score | score | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| free_axis_of | agree | [0, 1000001] | 30 |
| is_low_surrogate | c | [-2147483648, 2147483647] | 1 |
| is_unterminated | at | [-2147483648, 2147483647] | 1 |
| list_files | partial | [0, 0] | 1 |
| parse_coords_raw | i | [0, 1000001] | 7 |
| parse_float | digits | [0, 1000001] | 6 |
| puzzle_view | placed | [0, 1] | 3 |
| set_stamp | position | [-2147483648, 2147483647] | 1 |
| slab_violations | ci | [0, 1000001] | 252 |
| split_statements | i | [0, 1000001] | 7 |
| ByKind::new | defects | [-2147483648, 2147483647] | 1 |
| ByKind::new | notices | [-2147483648, 2147483647] | 1 |
| Finding::new | column | [-2147483648, 2147483647] | 1 |
| Memory::ancestors | i | [-1, 5] | 7 |
| Memory::search_in | k | [-2147483648, 2147483647] | 1 |
| Tesseract::delete | i | [0, 1000001] | 12 |
| Tesseract::select | i | [0, 1000003] | 19 |
| count_shared | shared | [0, 1000001] | 6 |
| insert_files | run_id | [-2147483648, 2147483647] | 1 |
| is_high_surrogate | c | [-2147483648, 2147483647] | 1 |
| is_path_name_char | c | [-2147483648, 2147483647] | 1 |
| json_path_bracket | i | [-2147483647, 2147483647] | 6 |
| json_path_index | acc | [0, 0] | 1 |
| json_whole_number | i | [0, 1000005] | 13 |
| new_memory | capacity | [-2147483648, 2147483647] | 1 |
| parse | partial_files | [0, 0] | 1 |
| parse_file_header | i | [1, 1000001] | 6 |
| parse_float | divisor | [-10000000, 10000000] | 6 |
| parse_side_option | i | [0, 1000002] | 13 |
| read_by_kind | run_id | [-2147483648, 2147483647] | 1 |
| rebuild_index | added | [0, 0] | 1 |
| run_delete | affected | [0, 1000001] | 6 |
| run_update | affected | [0, 1000001] | 6 |
| skip_line_comment | i | [-2147483646, 2147483647] | 3 |
| unescape_markdown | i | [0, 2] | 4 |
| Memory::search_all | k | [-2147483648, 2147483647] | 1 |
| Scope::search_keys | k | [-2147483648, 2147483647] | 1 |
| escape_sql_literal | i | [0, 0] | 1 |
| full_memory | capacity | [-2147483648, 2147483647] | 1 |
| parse_float | fraction | [0, 1000001] | 6 |
| parse_float | mantissa | [0, 0] | 1 |
| query_filter_and_k | i | [1, 1000002] | 31 |
| query_filter_and_k | k | [3, 3] | 1 |
| read_findings | run_id | [-2147483648, 2147483647] | 1 |
| read_unparsed | run_id | [-2147483648, 2147483647] | 1 |
| skip_block_comment | i | [-2147483646, 2147483647] | 2 |
| slab_violations | axis | [0, 1000001] | 7 |
| split_markdown_row | i | [1, 1] | 1 |
| strip_sql_comments | i | [0, 1000001] | 7 |
| Clock::cell_stamp | seq | [-2147483648, 2147483647] | 1 |
| FileResult::new | shown | [-2147483648, 2147483647] | 1 |
| Memory::search_keys | k | [-2147483648, 2147483647] | 1 |
| Metadata::bytes | total | [0, 0] | 1 |
| RunSummary::new | files | [-2147483648, 2147483647] | 1 |
| RunSummary::new | total | [-2147483648, 2147483647] | 1 |
| ScanReport::new | files | [-2147483648, 2147483647] | 1 |
| ScanReport::new | total | [-2147483648, 2147483647] | 1 |
| Tesseract::set_side | i | [0, 1000001] | 6 |
| demo_response | applied | [0, 1000001] | 6 |
| insert_by_kind | run_id | [-2147483648, 2147483647] | 1 |
| json_path_parse | start | [2, 2] | 1 |
| json_whole_number | acc | [0, 0] | 1 |
| list_files | read_whole | [0, 0] | 1 |
| observation_key | index | [-2147483648, 2147483647] | 1 |
| rebuild_index | changed | [0, 1000004] | 12 |
| rebuild_index | removed | [0, 0] | 1 |
| solve_response | filled | [0, 1000001] | 6 |
| DurableScope::search | k | [-2147483648, 2147483647] | 1 |
| Entry::make | importance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Observation::new | index | [-2147483648, 2147483647] | 1 |
| RunSummary::new | parsed | [-2147483648, 2147483647] | 1 |
| ScanReport::new | parsed | [-2147483648, 2147483647] | 1 |
| Tesseract::occupancy | i | [0, 1000001] | 6 |
| Tesseract::occupancy | n | [0, 1000001] | 6 |
| Tesseract::savepoint | i | [0, 1000001] | 6 |
| TesseractLogger::add | i | [1, 1000001] | 7 |
| drift_of_nothing | added | [0, 0] | 1 |
| import_markdown | loaded | [0, 1000001] | 6 |
| import_markdown | target | [0, 0] | 5 |
| insert_findings | run_id | [-2147483648, 2147483647] | 1 |
| insert_unparsed | run_id | [-2147483648, 2147483647] | 1 |
| skip_line_comment | from | [-2147483648, 2147483647] | 1 |
| slab_violations | filled | [0, 1000001] | 216 |
| split_statements | start | [0, 1000001] | 7 |
| DurableMemory::search | k | [-2147483648, 2147483647] | 1 |
| FileResult::new | defects | [-2147483648, 2147483647] | 1 |
| FileResult::new | notices | [-2147483648, 2147483647] | 1 |
| Memory::ancestors | steps | [0, 64] | 7 |
| Memory::expire_due | gone | [0, 1000001] | 6 |
| RunSummary::new | notices | [-2147483648, 2147483647] | 1 |
| ScanReport::new | notices | [-2147483648, 2147483647] | 1 |
| Scope::size_bytes | bytes | [0, 0] | 1 |
| check_columns_in_list | i | [0, 1000001] | 6 |
| free_axis_of | best_agree | [0, 4] | 6 |
| geometry_predicate | axis | [0, 0] | 1 |
| json_path_bracket | start | [-2147483648, 2147483647] | 1 |
| lattice_shape_text | axis | [0, 1000001] | 6 |
| skip_block_comment | open | [-2147483648, 2147483647] | 1 |
| Memory::search_keys_in | k | [-2147483648, 2147483647] | 1 |
| RunSummary::new | withheld | [-2147483648, 2147483647] | 1 |
| ScanReport::new | withheld | [-2147483648, 2147483647] | 1 |
| Scope::search_filtered | k | [-2147483648, 2147483647] | 1 |
| Tesseract::digit_count | i | [0, 1000001] | 6 |
| Tesseract::digit_count | n | [0, 1000001] | 6 |
| Tesseract::rollback_to | i | [0, 1000001] | 7 |
| Tesseract::set_side | kept | [0, 1] | 6 |
| UnparsedGroup::new | count | [-2147483648, 2147483647] | 1 |
| checkpoint_side_for | side | [4, 1000001] | 12 |
| is_unexpected | code_point | [-2147483648, 2147483647] | 1 |
| json_whole_number | digits | [0, 1000001] | 6 |
| pin_memory_with | capacity | [-2147483648, 2147483647] | 1 |
| FileResult::new | not_shown | [-2147483648, 2147483647] | 1 |
| Memory::entry_count | total | [0, 0] | 1 |
| Memory::search_all_keys | k | [-2147483648, 2147483647] | 1 |
| Memory::search_filtered | k | [-2147483648, 2147483647] | 1 |
| Memory::search_in_where | i | [0, 0] | 1 |
| Memory::search_in_where | k | [-2147483648, 2147483647] | 1 |
| parse_file_header | defects | [0, 0] | 1 |
| parse_file_header | notices | [0, 0] | 1 |
| read_entry_cells | position | [2, 1000001] | 6 |
| write_checkpoint | position | [2, 1000001] | 6 |
| FileResult::new | read_up_to | [-2147483648, 2147483647] | 1 |
| Memory::search_all_where | i | [0, 1000001] | 7 |
| Memory::search_all_where | k | [-2147483648, 2147483647] | 1 |
| RunSummary::new | actionable | [-2147483648, 2147483647] | 1 |
| RunSummary::new | unreliable | [-2147483648, 2147483647] | 1 |
| ScanReport::new | actionable | [-2147483648, 2147483647] | 1 |
| ScanReport::new | unreliable | [-2147483648, 2147483647] | 1 |
| Tesseract::delete | affected | [0, 1000001] | 7 |
| TesseractLogger::entries | i | [0, 1000001] | 7 |
| Tesseract::set_side | dropped | [0, 1] | 6 |
| checkpoint_side_for | entries | [-2147483648, 2147483647] | 2 |
| json_path_bracket | num_start | [-2147483647, 2147483647] | 1 |
| json_whole_number | int_start | [0, 1] | 1 |
| parse_file_header | not_shown | [0, 0] | 1 |
| json_path_bracket | name_start | [-2147483646, 2147483647] | 1 |
| json_whole_number | frac_start | [1, 1000001] | 1 |
| parse_file_header | read_up_to | [0, 0] | 1 |
| Memory::pick_victim | best_rank | [0, 0] | 1 |
| Memory::search_all_filtered | k | [-2147483648, 2147483647] | 1 |
| RunSummary::new | partial_files | [-2147483648, 2147483647] | 1 |
| ScanReport::new | partial_files | [-2147483648, 2147483647] | 1 |
| Scope::search_filtered_keys | k | [-2147483648, 2147483647] | 1 |
| Config::with_capacity | capacity | [-2147483648, 2147483647] | 1 |
| Memory::search_filtered_keys | k | [-2147483648, 2147483647] | 1 |
| Memory::search_keys_in_where | k | [-2147483648, 2147483647] | 1 |
| Tesseract::release_savepoint | i | [0, 1000001] | 7 |
| Memory::can_make_room | evictable | [0, 1000004] | 11 |
| Memory::search_all_keys_where | k | [-2147483648, 2147483647] | 1 |
| Tesseract::statement_abort | mark | [-2147483648, 2147483647] | 1 |
| resolve_import_position | ordinal | [-2147483648, 2147483647] | 2 |
| DurableMemory::search_filtered | k | [-2147483648, 2147483647] | 1 |
| Tesseract::delete | first_position | [0, 0] | 1 |
| Tesseract::statement_commit | mark | [-2147483648, 2147483647] | 1 |
| Memory::search_all_filtered_keys | k | [-2147483648, 2147483647] | 1 |
| EntrySpec::with_importance | importance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Memory::can_make_room | evictable_bytes | [0, 0] | 1 |

## 7. Program slicing

_No slice requested._

## 8. Contracts and verification conditions (L3)

Deductive verification is WP-style: each contract becomes verification conditions (postconditions at every `return`, plus safety obligations for every index, allocation size, division and assertion). A condition is `proved` only when the preconditions entail it by interval reasoning; otherwise it is `failed` or `unknown`. This is not a substitute for an SMT-backed WP: `unknown` is an honest third state.

| Metric | Value |
| --- | --- |
| Functions with a contract | 1 |
| Functions checked | 1 |
| VCs proved | 2 |
| VCs failed | 0 |
| VCs unknown | 0 |

| Function | VC kind | Location | Status | Goal | Detail |
| --- | --- | --- | --- | --- | --- |
| floor_div | div-nonzero | src/tesseract/clock.mbt:146 | proved | `(b != 0)` | entailed by preconditions or interval arithmetic |
| floor_div | div-nonzero | src/tesseract/clock.mbt:147 | proved | `(b != 0)` | entailed by preconditions or interval arithmetic |

Specification gaps (escalated, no `//@ requires`/`//@ ensures`): `Rng::pick (qa/fuzz/fuzz.mbt:62)`, `list_files (cmd/sa/main.mbt:140)`, `plane_cells (cmd/gui/state.mbt:246)`, `take_format (cmd/memory_db/main.mbt:115)`, `Tesseract::delete (src/tesseract/db.mbt:707)`, `execute (src/tesseract/exec.mbt:46)`, `run_stmt (src/tesseract/exec.mbt:80)`, `filter_rows (src/tesseract/exec.mbt:122)`, `validate_filter (src/tesseract/exec.mbt:176)`, `check_columns (src/tesseract/exec.mbt:237)`, `check_columns_with (src/tesseract/exec.mbt:242)`, `check_columns_in_list (src/tesseract/exec.mbt:278)`, `as_int (src/tesseract/exec.mbt:323)`, `eval_value (src/tesseract/exec.mbt:341)`, `eval_bool (src/tesseract/exec.mbt:393)`, `eval_column (src/tesseract/exec.mbt:433)`, `eval_binary (src/tesseract/exec.mbt:475)`, `comparable (src/tesseract/exec.mbt:521)`, `arithmetic (src/tesseract/exec.mbt:543)`, `eval_like (src/tesseract/exec.mbt:618)`, `eval_in (src/tesseract/exec.mbt:649)`, `scalar1 (src/tesseract/exec.mbt:757)`, `geometry_predicate (src/tesseract/exec.mbt:875)`, `run_insert (src/tesseract/exec.mbt:1114)`, `run_update (src/tesseract/exec.mbt:1208)`, `run_delete (src/tesseract/exec.mbt:1304)`, `label_of (src/tesseract/exec.mbt:1342)`, `has_aggregate (src/tesseract/exec.mbt:1388)`, `run_select (src/tesseract/exec.mbt:1482)`, `group_key (src/tesseract/exec.mbt:1636)`, `order_rows (src/tesseract/exec.mbt:1720)`, `sort_indices (src/tesseract/exec.mbt:1755)`, `index_before (src/tesseract/exec.mbt:1815)`, `slice_array (src/tesseract/exec.mbt:1844)`, `slice_rows (src/tesseract/exec.mbt:1883)`, `char_at (src/tesseract/text.mbt:71)`, `slice (src/tesseract/text.mbt:135)`, `read_escape (src/tesseract/lexer.mbt:183)`, `scan_text (src/tesseract/lexer.mbt:205)`, `skip_line_comment (src/tesseract/lexer.mbt:242)`, `skip_block_comment (src/tesseract/lexer.mbt:264)`, `scan_int (src/tesseract/lexer.mbt:287)`, `format_response (src/tesseract/types.mbt:179)`, `parse_coords_raw (src/tesseract/coords.mbt:352)`, `parse_coords (src/tesseract/coords.mbt:381)`, `syntax_here (src/tesseract/parser.mbt:110)`, `cur (src/tesseract/parser.mbt:141)`, `at_eof (src/tesseract/parser.mbt:147)`, `at_punct (src/tesseract/parser.mbt:170)`, `at_kw (src/tesseract/parser.mbt:179)`, `ident_name (src/tesseract/parser.mbt:213)`, `cmp_op (src/tesseract/parser.mbt:330)`, `parse_unary (src/tesseract/parser.mbt:512)`, `parse_signed_int (src/tesseract/parser.mbt:631)`, `digit_at (src/tesseract/sudoku.mbt:44)`, `cell_insert_statement (src/tesseract/sudoku.mbt:98)`, `line_violations (src/tesseract/sudoku.mbt:117)`, `slab_violations (src/tesseract/sudoku.mbt:156)`, `is_solution (src/tesseract/sudoku.mbt:230)`, `all_slabs (src/tesseract/lattice.mbt:148)`, `json_path_bracket (src/tesseract/jsonpath.mbt:86)`, `json_escape (src/tesseract/serialize.mbt:19)`, `export_tsr (src/tesseract/serialize.mbt:52)`, `resolve_import_position (src/tesseract/serialize.mbt:139)`, `unescape_markdown (src/tesseract/serialize.mbt:302)`, `export_markdown (src/tesseract/serialize.mbt:379)`, `import_markdown (src/tesseract/serialize.mbt:458)`, `export_sql (src/tesseract/serialize.mbt:600)`, `split_statements (src/tesseract/serialize.mbt:628)`, `import_sql (src/tesseract/serialize.mbt:722)`, `render_lattice (src/tesseract/serialize.mbt:826)`, `rows_from (src/tesseract_dgp/dgp.mbt:18)`, `assert_identical (src/tesseract_dgp/record_test.mbt:39)`, `similarity_score (src/tesseract_memory/score.mbt:82)`, `collect_paths (src/tesseract_memory/score.mbt:194)`, `score_entry (src/tesseract_memory/search.mbt:390)`, `join_body (src/tesseract_memory_db/markdown.mbt:509)`, `command (src/tesseract_memory_cli/cli.mbt:636)`, `branch_of (src/tesseract_memory_cli/cli.mbt:1017)`, `same_rows (src/tesseract_memory_index/index_test.mbt:95)`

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
LunaFlow analyze riantr/tesseract@latest --funnel
```

The findings tables above are bounded, so this report may not carry every finding. The ones it does not carry are in the `_findings.jsonl` sidecar beside this file -- one JSON object per finding, with the family, the severity, the function, the file, the line, the scope, the message, the method, the confidence, and the cluster key (`cluster_message`, `cluster_evidence`, `cluster_id`, `cluster_size`). The sidecar holds EVERY finding the report rendered, so nothing is lost to the bound.

### 10.1 Which code the findings are about

A module's tree can hold a copy of somebody else's code: the toolchain writes a module's vendored dependencies into `.mooncakes`, `moon fetch` writes the modules it fetched into `.repos`, and a project may keep its own checked-in copy under `.ref` -- `riantr/moonbit_openssl` keeps `moonbitlang/core` there, and that directory carries its own `moon.mod`. A finding is the **project's** when its file is not under one of those directories and is not a test file, a **test's** when it is the module's own `*_test.mbt` / `*_wbtest.mbt`, and a **dependency's** when it is under one of those directories. The rule is the FIRST segment of the path, so `md/digest.mbt` is the project's and `md/vendor/digest.mbt` is too; tests are a separate scope so their assertions do not inflate the project total.

| Scope | Findings |
| --- | ---: |
| project | 124 |
| test | 0 |
| dependency | 0 |
| **total** | 124 |

Test-scope findings excluded from the tables above (the default; pass `--include-tests` to include them): **2**.

| Family | Project findings | Test findings | Dependency findings | Total |
| --- | ---: | ---: | ---: | ---: |
| BUDGET-EXCEEDED | 52 | 0 | 0 | 52 |
| INTEGER-OVERFLOW | 31 | 0 | 0 | 31 |
| TAINT-INDEX | 23 | 0 | 0 | 23 |
| INDEX-OOB | 14 | 0 | 0 | 14 |
| UNREACHABLE | 3 | 0 | 0 | 3 |
| NONE-DEREF | 1 | 0 | 0 | 1 |

The counts are the DISTINCT findings -- a finding two layers both reported is one row, exactly as the sidecar has it -- and they are the whole set the tables above rendered, not a sample of it.

Each finding's `_findings.jsonl` row also carries `entry`: where the claim entered -- `public_entry` (a `pub` function run as an entry point), `test_entry` (a function in a test file), or `standalone_synthesized` (a private helper entered on its own with synthesized parameters). A dynamic claim witnessed only through a standalone synthesized entry is reported as undecided, not certain.

The same row carries `precondition` (what the entry assumes about callers: `no precondition stated here; the callers are not modelled` for a standalone synthesized entry, `public entry: callers are not modelled` for a public entry, and empty otherwise), `modality` (one word per row: `witnessed` for a violation a concrete execution observed, `proven` for a claim decided statically, `may` for a claim over the modelled input space), and `range` (the modelled interval or observed value the evidence names, such as `observed index -1 (modelled); array length unknown`, or empty when the family carries no interval).

Each row also carries the cluster key of section 0: `cluster_message`, `cluster_evidence`, `cluster_id` (the `Cluster` column there) and `cluster_size` (the number of findings in that cluster across every scope).
Full method description, comparison with Frama-C/TIS, Joern, CodeQL, SVF and Soot, and the acceptance tests are in `docs/design.md`.
