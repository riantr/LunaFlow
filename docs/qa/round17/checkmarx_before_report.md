# LunaFlow analysis report — local/checkmoonbit@0.1.0

> Trace-driven (dynamic-first) control-flow, data-flow, value-range and slicing analysis for a mooncakes.io module.

## 0. Finding clusters

Every distinct finding (the same set as section 10.1 and the `_findings.jsonl` sidecar), grouped by the rule, the stable reason code, the message shape and the evidence shape. This is the shape of the finding set in one place; the detail is in the sections below. Each row's `Cluster` id is the `cluster_id` on every `_findings.jsonl` row, and the row's `cluster_message`, `cluster_evidence` and `cluster_size` (the cluster's total across all scopes) are there too, so the table and the sidecar join row by row. Project and test findings are in the first table; dependency findings are listed separately.

**Coverage limit, not defects:** 6 of the 46 findings are `BUDGET-EXCEEDED` coverage reports (per-function step budget `max_steps=2000`: 5 row(s); recursion depth `max_depth=6`: 1 row(s); abstract step budget: 0 row(s); other step cap: 0 row(s); package step budget `400000`: 0 package(s) stopped by budget; the budget rows come from 6 function(s)); `findings_actionable` = 40.

### 0.1 Project and test findings (46)

The table holds 46 distinct row(s); the `_findings.jsonl` sidecar holds 46 row(s) across all scopes; the packages reported 66 observation(s) before de-duplication.

| Cluster | Rule | Reason code | Message shape | Evidence shape | Project | Test | Total |
| --- | --- | --- | --- | --- | ---: | ---: | ---: |
| C1 | INDEX-OOB | INDEX-OOB.may-out-of-bounds | index may be out of bounds on some inputs | index [-N,N] vs length [N,N] | 11 | 0 | 11 |
| C2 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | lines[[-N,N]] | 11 | 0 | 11 |
| C3 | INTEGER-OVERFLOW | INTEGER-OVERFLOW.may-overflow | the result may leave the range of its integer type, and MoonBit wraps it silently | result [-N,N] vs type [-N,N] | 11 | 0 | 11 |
| C4 | BUDGET-EXCEEDED | BUDGET-EXCEEDED.function-steps | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | function step budget max_steps=N | 5 | 0 | 5 |
| C5 | TAINT-INDEX | TAINT-INDEX.unwitnessed | tainted value reaches an array index / buffer offset | synthesized input; parameter array (length as modelled, observed index negative) | 4 | 0 | 4 |
| C6 | TAINT-INDEX | TAINT-INDEX.witnessed | tainted value reaches an array index / buffer offset | synthesized input; parameter array (length as modelled, observed index negative) | 2 | 0 | 2 |
| C7 | INDEX-OOB | INDEX-OOB.may-out-of-bounds | index may be out of bounds on some inputs | index [N,N] vs length [N,N] | 1 | 0 | 1 |
| C8 | BUDGET-EXCEEDED | BUDGET-EXCEEDED.depth | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | max_depth=N depth=N call=is_ident_char | 1 | 0 | 1 |

### 0.2 Dependency findings (0)

_No dependency findings._


## 1. Acquisition and version pinning

| Item | Value |
| --- | --- |
| Requested coordinate | `local/checkmoonbit` |
| Resolved version | `0.1.0` |
| Analyzer | LunaFlow 0.1.55 |
| Analyzer command | `D:\src\MiniMax\Projects\MoonBit\moonbit_LunaFlow\_build\native\debug\build\src\cli\cli.exe analyze --dir D:\src\WorkBuddy\moonbit_Checkmarx --out D:\src\MiniMax\Projects\MoonBit\moonbit_LunaFlow\_build\qa\r17-moonbit_Checkmarx --funnel --metrics` |
| Source tree digest | `19599e9b25f6fa0c` (poly60 over the parsed paths and lines) |
| Per-function step budget | `max_steps=2000` |
| Recursion depth budget | `max_depth=6` |
| Per-package step budget | `400000` steps |
| Pinning strategy | explicit local directory; no registry resolution performed |
| Source root | `D:\src\WorkBuddy\moonbit_Checkmarx` |
| Declared target | `native` |
| Direct dependencies | (none) |

## 2. Ingestion statistics

| Metric | Value |
| --- | --- |
| Source files parsed | 19 |
| Functions extracted | 200 |
| Statements understood | 1731 |
| Statements unsupported | 0 |
| Frontend coverage | 100.0% |
| Parse issues | 0 |
| CFG functions | 174 of 174 — every function |
| Budget-undecided functions | 6: run_scan, run_cli, call_args_from, type_safe_lines, computed_call, build_summary |
| Trace events | 138754 |
| Interpreted steps | 19365 |
| Observed functions | 174 |
| Entry selection | every function was entered, PACKAGE BY PACKAGE: each of the 2 packages had its own step budget for the WHOLE package (400000 steps) and none of them was reached; 174 functions were entered |

### 2.1 The packages

The scan ran package by package, and each package was a run of its own with its own step budget. The table says what each one cost. The `Finding observations` column counts every finding the package's executions reported, BEFORE de-duplication across trials and layers -- it is a measure of how much the scan observed, not the number of distinct findings. The distinct count is the family table (§5.11 / §10.1) and the `_findings.jsonl` sidecar; the two are different quantities and are not comparable.

| Package | Functions entered | Functions skipped | Steps | Trace events | Finding observations | Its own package step budget |
| --- | --- | --- | --- | --- | --- | --- |
| `cmd/main` | 1 | 0 | 4 | 7 | 0 | not reached |
| `` | 173 | 0 | 19361 | 138747 | 66 | not reached |

| Wall time (analyzer) | 300 ms |
| Selected level | L3 (funnel: L1 → L2 → L3) |

### 2.2 Coverage and analysis state

| Item | Value |
| --- | --- |
| Coverage complete | **no** |
| CFG functions covered | 174 of 174 |
| Functions with unsupported statements or expressions | 47 |
| Analysis-state rows (BUDGET-EXCEEDED + UNSUPPORTED) | 6 (BUDGET-EXCEEDED 6, UNSUPPORTED 0) |
| Findings after excluding analysis state | 40 of 46 |
| Module manifests (`moon.mod`) seen | 1 |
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
  L1["L1 concrete: 15 findings"]:::l1
  L2["L2 abstract: 34 findings, 29 new"]:::l2
  L3["L3 contracts: 0 proved / 0 failed / 0 unknown"]:::l3
  L1 -->|"dedup, escalate"| L2
  L2 -->|"critical functions"| L3
```

| Level | Checks | New vs previous | Functions / VCs | Note |
| --- | --- | --- | --- | --- |
| L1 concrete | 15 findings | — | 174 functions | observed facts |
| L2 abstract | 34 findings | 29 | 174 functions, 57839 steps | exhaustive over the input abstraction |
| L3 contracts | 0 VCs | 0 failed, 0 unknown | 17 critical functions | specs required |

### 3.3 Escalation and specification gaps

Escalated functions (have at least one L1/L2 finding or a contract): `run_scan`, `need_value`, `run_cli`, `call_args_from`, `brace_block_end`, `indent_block_end`, `branch_header`, `else_header`, `type_safe_lines`, `body_end`, `computed_call`, `build_summary`, `flow_findings`, `dispatch_findings`, `scan_project`, `parse_args`, `args_after_paren`

Functions escalated without any contract (spec gap at L3): `run_scan (app.mbt:37)`, `need_value (cli.mbt:35)`, `parse_args (cli.mbt:65)`, `run_cli (cli.mbt:225)`, `brace_block_end (flow.mbt:309)`, `indent_block_end (flow.mbt:345)`, `branch_header (flow.mbt:364)`, `else_header (flow.mbt:415)`, `type_safe_lines (flow.mbt:526)`, `call_args_from (taint.mbt:298)`, `body_end (interproc.mbt:112)`, `args_after_paren (interproc.mbt:598)`, `computed_call (interproc.mbt:614)`, `build_summary (interproc.mbt:637)`, `flow_findings (flow_wbtest.mbt:2)`, `dispatch_findings (dispatch_wbtest.mbt:2)`, `scan_project (interproc_wbtest.mbt:2)`

## 4. Control-flow analysis

CFG nodes are built from the parsed statement tree; execution paths come from the concrete-execution trace engine. Dead/unreachable detection is static; path coverage and budget findings are dynamic. See `docs/design.md` §5 for the mapping rules.

### 4.1 CFG diagrams (top 8 by cyclomatic complexity)

#### `scan_taint` (taint.mbt)

_Diagram omitted: 144 nodes exceeds the readability cap (90). Findings for this function are listed below._

#### `parse_args` (cli.mbt)

_Diagram omitted: 102 nodes exceeds the readability cap (90). Findings for this function are listed below._

#### `analyze_function` (interproc.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry analyze_function"]):::entryNode
  n1(["exit"]):::exitNode
  n2["let aliases = empty_alias_state()"]:::stmtNode
  n3{{"for param in info.params"}}:::loopNode
  n4["mark_tainted(aliases, param.name, param.name)"]:::stmtNode
  n5("after-loop"):::mergeNode
  n6["let mut returns_tainted = false"]:::stmtNode
  n7["let updated : FuncInfo = { name : info.name, file : info.file, body_start : info.body_s..."]:::stmtNode
  n8{{"for i in info.body_start..#lt;info.body_end"}}:::loopNode
  n9["let raw = info.file_lines[i]"]:::stmtNode
  n10["let line = ascii_lower(raw)"]:::stmtNode
  n11{"match assignment(line)"}:::branchNode
  n12["let mut summary_taint = false"]:::stmtNode
  n13{{"for function in summary.functions"}}:::loopNode
  n14{"if (function.returns_tainted && rhs.contains(#quot;/{function.name}(#quot;))"}:::branchNode
  n15["summary_taint = true"]:::stmtNode
  n16("merge"):::mergeNode
  n17("after-loop"):::mergeNode
  n18["let _ = assign_alias_extra(aliases, lhs, rhs, summary_taint)"]:::stmtNode
  n19["()"]:::stmtNode
  n20("merge"):::mergeNode
  n21{"match line.find(#quot;return #quot;)"}:::branchNode
  n22["let expr = line[index + 7 :].to_owned()"]:::stmtNode
  n23{"if (expr_tainted(aliases, expr) &#124;&#124; return_is_tainted(expr, [], summary))"}:::branchNode
  n24["returns_tainted = true"]:::stmtNode
  n25("merge"):::mergeNode
  n26["()"]:::stmtNode
  n27("merge"):::mergeNode
  n28["let is_definition = line.contains(function ) &#124;&#124; line.contains(def ) &#124;&#1..."]:::stmtNode
  n29["let command_position = if is_definition { None} else { match earliest_sink(line, comman..."]:::stmtNode
  n30["let sql_position = if is_definition { None} else { earliest_sink(line, sql_sinks())}"]:::stmtNode
  n31{{"for variable in aliases.tainted"}}:::loopNode
  n32{"if !aliases.active.get(variable).unwrap_or(false)"}:::branchNode
  n33["continue"]:::stmtNode
  n34("merge"):::mergeNode
  n35["let origin = aliases.origins.get(variable).unwrap_or()"]:::stmtNode
  n36{"if origin.is_empty()"}:::branchNode
  n37["continue"]:::stmtNode
  n38("merge"):::mergeNode
  n39["let mut param_index = - 1"]:::stmtNode
  n40{{"for j in 0..#lt;updated.params.length()"}}:::loopNode
  n41{"if (updated.params[j].name == origin)"}:::branchNode
  n42["param_index = j"]:::stmtNode
  n43("merge"):::mergeNode
  n44("after-loop"):::mergeNode
  n45{"if (param_index #lt; 0)"}:::branchNode
  n46["continue"]:::stmtNode
  n47("merge"):::mergeNode
  n48{"match command_position"}:::branchNode
  n49["match find_word(line, variable, position) { Some(_) =#gt; add_site(updated.params[param..."]:::stmtNode
  n50["match sql_position { Some(position) =#gt; match find_word(line, variable, position) { S..."]:::stmtNode
  n51("merge"):::mergeNode
  n52("after-loop"):::mergeNode
  n53{{"for function in summary.functions"}}:::loopNode
  n54{"if (function.name == info.name)"}:::branchNode
  n55["continue"]:::stmtNode
  n56("merge"):::mergeNode
  n57{"match call_args(line, function.name)"}:::branchNode
  n58["for"]:::stmtNode
  n59["()"]:::stmtNode
  n60("merge"):::mergeNode
  n61("after-loop"):::mergeNode
  n62{{"for param in info.params"}}:::loopNode
  n63{"match call_args(line, param.name)"}:::branchNode
  n64["for"]:::stmtNode
  n65["()"]:::stmtNode
  n66("merge"):::mergeNode
  n67("after-loop"):::mergeNode
  n68("after-loop"):::mergeNode
  n69["updated.returns_tainted = returns_tainted"]:::stmtNode
  n70["updated"]:::stmtNode
  n0 --> n2
  n2 --> n3
  n3 -->|true| n4
  n4 -.->|back| n3
  n3 -->|false| n5
  n5 --> n6
  n6 --> n7
  n7 --> n8
  n9 --> n10
  n10 --> n11
  n12 --> n13
  n14 -->|true| n15
  n15 --> n16
  n14 -->|false| n16
  n13 -->|true| n14
  n16 -.->|back| n13
  n13 -->|false| n17
  n17 --> n18
  n11 -->|true| n12
  n11 -->|true| n19
  n18 --> n20
  n19 --> n20
  n20 --> n21
  n22 --> n23
  n23 -->|true| n24
  n24 --> n25
  n23 -->|false| n25
  n21 -->|true| n22
  n21 -->|true| n26
  n25 --> n27
  n26 --> n27
  n27 --> n28
  n28 --> n29
  n29 --> n30
  n30 --> n31
  n32 -->|true| n33
  n32 -->|false| n34
  n34 --> n35
  n35 --> n36
  n36 -->|true| n37
  n36 -->|false| n38
  n38 --> n39
  n39 --> n40
  n41 -->|true| n42
  n42 --> n43
  n41 -->|false| n43
  n40 -->|true| n41
  n43 -.->|back| n40
  n40 -->|false| n44
  n44 --> n45
  n45 -->|true| n46
  n45 -->|false| n47
  n47 --> n48
  n48 -->|true| n49
  n48 -->|true| n50
  n49 --> n51
  n50 --> n51
  n31 -->|true| n32
  n51 -.->|back| n31
  n31 -->|false| n52
  n52 --> n53
  n54 -->|true| n55
  n54 -->|false| n56
  n56 --> n57
  n57 -->|true| n58
  n57 -->|true| n59
  n58 --> n60
  n59 --> n60
  n53 -->|true| n54
  n60 -.->|back| n53
  n53 -->|false| n61
  n61 --> n62
  n63 -->|true| n64
  n63 -->|true| n65
  n64 --> n66
  n65 --> n66
  n62 -->|true| n63
  n66 -.->|back| n62
  n62 -->|false| n67
  n8 -->|true| n9
  n8 -.->|back| n8
  n8 -->|false| n68
  n68 --> n69
  n69 --> n70
  n70 --> n1
```

Observed path (trial 0, first 7 events): `call@285` -> `def@285` -> `gap@286` -> `def@289` -> `def@290` -> `gap@300` -> `def@284`

#### `type_safe_lines` (flow.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry type_safe_lines"]):::entryNode
  n1(["exit"]):::exitNode
  n2["let aliases = empty_alias_state()"]:::stmtNode
  n3["let result : Array[Int32] =[]"]:::stmtNode
  n4{{"for i in 0..#lt;lines.length()"}}:::loopNode
  n5["let line = ascii_lower(lines[i])"]:::stmtNode
  n6{"if ((is_injection_line(line) && has_numeric_cast(line)) && external_expr(line))"}:::branchNode
  n7["result.push(i + 1)"]:::stmtNode
  n8("merge"):::mergeNode
  n9{"match assignment(line)"}:::branchNode
  n10["let _ = assign_alias_extra(aliases, lhs, rhs, false)"]:::stmtNode
  n11["()"]:::stmtNode
  n12("merge"):::mergeNode
  n13{"if is_injection_line(line)"}:::branchNode
  n14["let mut found = false"]:::stmtNode
  n15["let mut all_safe = true"]:::stmtNode
  n16{{"for name in aliases.narrowed"}}:::loopNode
  n17{"match find_word(line, name, 0)"}:::branchNode
  n18["found = true"]:::stmtNode
  n19{"if !safe_scalar(value_type(aliases, name))"}:::branchNode
  n20["all_safe = false"]:::stmtNode
  n21("merge"):::mergeNode
  n22["()"]:::stmtNode
  n23("merge"):::mergeNode
  n24("after-loop"):::mergeNode
  n25{{"for name in aliases.tainted"}}:::loopNode
  n26{"if !aliases.active.get(name).unwrap_or(false)"}:::branchNode
  n27["continue"]:::stmtNode
  n28("merge"):::mergeNode
  n29{"match find_word(line, name, 0)"}:::branchNode
  n30["found = true"]:::stmtNode
  n31{"if !safe_scalar(value_type(aliases, name))"}:::branchNode
  n32["all_safe = false"]:::stmtNode
  n33("merge"):::mergeNode
  n34["()"]:::stmtNode
  n35("merge"):::mergeNode
  n36("after-loop"):::mergeNode
  n37{"if (external_expr(line) && !has_numeric_cast(line))"}:::branchNode
  n38["all_safe = false"]:::stmtNode
  n39("merge"):::mergeNode
  n40{"if (found && all_safe)"}:::branchNode
  n41["result.push(i + 1)"]:::stmtNode
  n42("merge"):::mergeNode
  n43("merge"):::mergeNode
  n44("after-loop"):::mergeNode
  n45["result"]:::stmtNode
  n0 --> n2
  n2 --> n3
  n3 --> n4
  n5 --> n6
  n6 -->|true| n7
  n7 --> n8
  n6 -->|false| n8
  n8 --> n9
  n9 -->|true| n10
  n9 -->|true| n11
  n10 --> n12
  n11 --> n12
  n12 --> n13
  n14 --> n15
  n15 --> n16
  n18 --> n19
  n19 -->|true| n20
  n20 --> n21
  n19 -->|false| n21
  n17 -->|true| n18
  n17 -->|true| n22
  n21 --> n23
  n22 --> n23
  n16 -->|true| n17
  n23 -.->|back| n16
  n16 -->|false| n24
  n24 --> n25
  n26 -->|true| n27
  n26 -->|false| n28
  n28 --> n29
  n30 --> n31
  n31 -->|true| n32
  n32 --> n33
  n31 -->|false| n33
  n29 -->|true| n30
  n29 -->|true| n34
  n33 --> n35
  n34 --> n35
  n25 -->|true| n26
  n35 -.->|back| n25
  n25 -->|false| n36
  n36 --> n37
  n37 -->|true| n38
  n38 --> n39
  n37 -->|false| n39
  n39 --> n40
  n40 -->|true| n41
  n41 --> n42
  n40 -->|false| n42
  n13 -->|true| n14
  n42 --> n43
  n13 -->|false| n43
  n4 -->|true| n5
  n43 -.->|back| n4
  n4 -->|false| n44
  n44 --> n45
  n45 --> n1
```

Observed path (trial 0, first 19 events): `call@527` -> `def@527` -> `def@528` -> `def@526` -> `call@527` -> `def@527` -> `def@528` -> `call@527` -> `def@527` -> `def@528` -> `call@527` -> `def@527` -> `def@528` -> `call@527` -> `def@527` -> `def@528` -> `call@527` -> `def@527` -> `def@528`

#### `run_cli` (cli.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry run_cli"]):::entryNode
  n1(["exit"]):::exitNode
  n2["let action = parse_args(args)"]:::stmtNode
  n3{"match action"}:::branchNode
  n4["println(help_text())"]:::stmtNode
  n5["println(Json(default_rulebook()).stringify(indent = 2))"]:::stmtNode
  n6["println(Json(list_tasks()).stringify(indent = 2))"]:::stmtNode
  n7["println(Json(list_suppressions()).stringify(indent = 2))"]:::stmtNode
  n8["let report = run_scan(path, name, config)"]:::stmtNode
  n9{"if (format == #quot;summary#quot;)"}:::branchNode
  n10["println(summary_line(report))"]:::stmtNode
  n11["emit(report_content(report, format), output)"]:::stmtNode
  n12("merge"):::mergeNode
  n13["emit(report_content(show_report(id), format), output)"]:::stmtNode
  n14["let findings = query_findings(filter)"]:::stmtNode
  n15{"if (format == #quot;json#quot;)"}:::branchNode
  n16["println(findings_json(findings))"]:::stmtNode
  n17["let task : ScanTask = { id : query, name : query, root :., status : query, created_at :..."]:::stmtNode
  n18["let report : ScanReport = { task, rule_count : 0, findings, suppressed_findings :[], su..."]:::stmtNode
  n19["println(render_markdown(report))"]:::stmtNode
  n20("merge"):::mergeNode
  n21["let item = add_suppression(kind, value, reason, task)"]:::stmtNode
  n22["println(Json(item).stringify(indent = 2))"]:::stmtNode
  n23["remove_suppression(id)"]:::stmtNode
  n24["println(removed /{id})"]:::stmtNode
  n25("merge"):::mergeNode
  n0 --> n2
  n2 --> n3
  n3 -->|true| n4
  n3 -->|true| n5
  n3 -->|true| n6
  n3 -->|true| n7
  n8 --> n9
  n9 -->|true| n10
  n9 -->|false| n11
  n10 --> n12
  n11 --> n12
  n3 -->|true| n8
  n3 -->|true| n13
  n14 --> n15
  n17 --> n18
  n18 --> n19
  n15 -->|true| n16
  n15 -->|false| n17
  n16 --> n20
  n19 --> n20
  n3 -->|true| n14
  n21 --> n22
  n3 -->|true| n21
  n23 --> n24
  n3 -->|true| n23
  n4 --> n25
  n5 --> n25
  n6 --> n25
  n7 --> n25
  n12 --> n25
  n13 --> n25
  n20 --> n25
  n22 --> n25
  n24 --> n25
  n25 --> n1
```

Observed path (trial 0, first 16 events): `call@226` -> `def@226` -> `call@228` -> `call@229` -> `call@229` -> `call@229` -> `call@230` -> `call@230` -> `call@230` -> `call@231` -> `call@231` -> `call@231` -> `call@233` -> `budget@225` -> `def@233` -> `def@225`

#### `scan_text_with_summaries` (scan.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry scan_text_with_summaries"]):::entryNode
  n1(["exit"]):::exitNode
  n2["let views = text.split( ).to_array()"]:::stmtNode
  n3["let lines : Array[String] =[]"]:::stmtNode
  n4{{"for view in views"}}:::loopNode
  n5["lines.push(view.to_owned())"]:::stmtNode
  n6("after-loop"):::mergeNode
  n7["let findings : Array[Finding] =[]"]:::stmtNode
  n8["let seen : Map[String, Bool] = Map([])"]:::stmtNode
  n9["let guarded = guarded_lines(lines, extension_of(path))"]:::stmtNode
  n10["let type_safe = type_safe_lines(lines)"]:::stmtNode
  n11{{"for entry in compiled"}}:::loopNode
  n12["let rule = entry.rule"]:::stmtNode
  n13{{"for i in 0..#lt;lines.length()"}}:::loopNode
  n14["let raw = lines[i]"]:::stmtNode
  n15["let line = ascii_lower(raw)"]:::stmtNode
  n16["let mut skipped = false"]:::stmtNode
  n17{{"for negative in entry.negative"}}:::loopNode
  n18{"if has_match(negative, line)"}:::branchNode
  n19["skipped = true"]:::stmtNode
  n20("merge"):::mergeNode
  n21("after-loop"):::mergeNode
  n22{"if skipped"}:::branchNode
  n23["continue"]:::stmtNode
  n24("merge"):::mergeNode
  n25["let mut hits = 0"]:::stmtNode
  n26["let mut first_column = 1"]:::stmtNode
  n27["let mut first_pattern = "]:::stmtNode
  n28{{"for j in 0..#lt;entry.positive.length()"}}:::loopNode
  n29{"match entry.positive[j].execute(line)"}:::branchNode
  n30{"if (hits == 0)"}:::branchNode
  n31["first_column = result.before().char_length() + 1"]:::stmtNode
  n32["first_pattern = rule.patterns[j]"]:::stmtNode
  n33("merge"):::mergeNode
  n34["hits = hits + 1"]:::stmtNode
  n35["()"]:::stmtNode
  n36("merge"):::mergeNode
  n37("after-loop"):::mergeNode
  n38["let matched = if rule.match_all { hits == entry.positive.length() && hits #gt; 0} else ..."]:::stmtNode
  n39{"if !matched"}:::branchNode
  n40["continue"]:::stmtNode
  n41("merge"):::mergeNode
  n42["let pattern_text = if rule.match_all { join_patterns(rule.patterns)} else { first_pattern}"]:::stmtNode
  n43["let line_number = i + 1"]:::stmtNode
  n44["let fingerprint = /{rule.id}@/{path}#/{line_number}:/{first_column}"]:::stmtNode
  n45["let finding : Finding = { fingerprint, rule_id : rule.id, rule_title : rule.title, cate..."]:::stmtNode
  n46{"if filtered_by_flow(guarded, type_safe, finding)"}:::branchNode
  n47["continue"]:::stmtNode
  n48("merge"):::mergeNode
  n49{"if seen.contains(fingerprint)"}:::branchNode
  n50["continue"]:::stmtNode
  n51("merge"):::mergeNode
  n52["seen.set(fingerprint, true)"]:::stmtNode
  n53["findings.push(finding)"]:::stmtNode
  n54("after-loop"):::mergeNode
  n55("after-loop"):::mergeNode
  n56{{"for finding in scan_taint(compiled, path, text, summary)"}}:::loopNode
  n57{"if filtered_by_flow(guarded, type_safe, finding)"}:::branchNode
  n58["continue"]:::stmtNode
  n59("merge"):::mergeNode
  n60{"if !seen.contains(finding.fingerprint)"}:::branchNode
  n61["seen.set(finding.fingerprint, true)"]:::stmtNode
  n62["findings.push(finding)"]:::stmtNode
  n63("merge"):::mergeNode
  n64("after-loop"):::mergeNode
  n65["findings"]:::stmtNode
  n0 --> n2
  n2 --> n3
  n3 --> n4
  n4 -->|true| n5
  n5 -.->|back| n4
  n4 -->|false| n6
  n6 --> n7
  n7 --> n8
  n8 --> n9
  n9 --> n10
  n10 --> n11
  n12 --> n13
  n14 --> n15
  n15 --> n16
  n16 --> n17
  n18 -->|true| n19
  n19 --> n20
  n18 -->|false| n20
  n17 -->|true| n18
  n20 -.->|back| n17
  n17 -->|false| n21
  n21 --> n22
  n22 -->|true| n23
  n22 -->|false| n24
  n24 --> n25
  n25 --> n26
  n26 --> n27
  n27 --> n28
  n31 --> n32
  n30 -->|true| n31
  n32 --> n33
  n30 -->|false| n33
  n33 --> n34
  n29 -->|true| n30
  n29 -->|true| n35
  n34 --> n36
  n35 --> n36
  n28 -->|true| n29
  n36 -.->|back| n28
  n28 -->|false| n37
  n37 --> n38
  n38 --> n39
  n39 -->|true| n40
  n39 -->|false| n41
  n41 --> n42
  n42 --> n43
  n43 --> n44
  n44 --> n45
  n45 --> n46
  n46 -->|true| n47
  n46 -->|false| n48
  n48 --> n49
  n49 -->|true| n50
  n49 -->|false| n51
  n51 --> n52
  n52 --> n53
  n13 -->|true| n14
  n53 -.->|back| n13
  n13 -->|false| n54
  n11 -->|true| n12
  n11 -.->|back| n11
  n11 -->|false| n55
  n55 --> n56
  n57 -->|true| n58
  n57 -->|false| n59
  n59 --> n60
  n61 --> n62
  n60 -->|true| n61
  n62 --> n63
  n60 -->|false| n63
  n56 -->|true| n57
  n63 -.->|back| n56
  n56 -->|false| n64
  n64 --> n65
  n65 --> n1
```

Observed path (trial 0, first 24 events): `call@180` -> `def@180` -> `def@181` -> `gap@182` -> `def@185` -> `call@186` -> `def@186` -> `call@187` -> `call@187` -> `def@187` -> `call@188` -> `def@188` -> `call@256` -> `def@174` -> `call@180` -> `def@180` -> `def@181` -> `gap@182` -> `def@185` -> `call@186` -> `def@186` -> `call@187` -> `call@187` -> `def@187`

#### `infer_value_type` (flow.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry infer_value_type"]):::entryNode
  n1(["exit"]):::exitNode
  n2["let rhs = ascii_lower(rhs0)"]:::stmtNode
  n3{"if is_sanitized(rhs)"}:::branchNode
  n4["return Safe"]:::stmtNode
  n5("merge"):::mergeNode
  n6{"if ((((((has_call(rhs, #quot;parseint#quot;) &#124;&#124; has_call(rhs, #quot;number#qu..."}:::branchNode
  n7["return Num"]:::stmtNode
  n8("merge"):::mergeNode
  n9{"if (((((has_call(rhs, #quot;bool#quot;) &#124;&#124; has_call(rhs, #quot;boolean#quot;)..."}:::branchNode
  n10["return Bool"]:::stmtNode
  n11("merge"):::mergeNode
  n12{"if (rhs.contains(#quot;json.parse(#quot;) &#124;&#124; rhs.contains(#quot;json.loads(#q..."}:::branchNode
  n13["return Obj"]:::stmtNode
  n14("merge"):::mergeNode
  n15["let trimmed = rhs.trim().to_owned()"]:::stmtNode
  n16{"if ((trimmed.has_prefix(#quot;[#quot;) &#124;&#124; has_call(rhs, #quot;array#quot;)) &..."}:::branchNode
  n17["return Arr"]:::stmtNode
  n18("merge"):::mergeNode
  n19{"if ((trimmed.has_prefix(#quot;{#quot;) &#124;&#124; trimmed.has_prefix(#quot;new #quot;..."}:::branchNode
  n20["return Fun"]:::stmtNode
  n21("merge"):::mergeNode
  n22{"if ((((rhs.contains(#quot;#quot;#quot;) &#124;&#124; rhs.contains(#quot;'#quot;)) &#124..."}:::branchNode
  n23["return Str"]:::stmtNode
  n24("merge"):::mergeNode
  n25["let source = tainted_hit(state, rhs)"]:::stmtNode
  n26{"if !source.is_empty()"}:::branchNode
  n27["let inferred = value_type(state, source)"]:::stmtNode
  n28{"if (inferred != Unknown)"}:::branchNode
  n29["return inferred"]:::stmtNode
  n30("merge"):::mergeNode
  n31["return Str"]:::stmtNode
  n32("merge"):::mergeNode
  n33["Unknown"]:::stmtNode
  n0 --> n2
  n2 --> n3
  n4 --> n1
  n3 -->|true| n4
  n3 -->|false| n5
  n5 --> n6
  n7 --> n1
  n6 -->|true| n7
  n6 -->|false| n8
  n8 --> n9
  n10 --> n1
  n9 -->|true| n10
  n9 -->|false| n11
  n11 --> n12
  n13 --> n1
  n12 -->|true| n13
  n12 -->|false| n14
  n14 --> n15
  n15 --> n16
  n17 --> n1
  n16 -->|true| n17
  n16 -->|false| n18
  n18 --> n19
  n20 --> n1
  n19 -->|true| n20
  n19 -->|false| n21
  n21 --> n22
  n23 --> n1
  n22 -->|true| n23
  n22 -->|false| n24
  n24 --> n25
  n25 --> n26
  n27 --> n28
  n29 --> n1
  n28 -->|true| n29
  n28 -->|false| n30
  n30 --> n31
  n31 --> n1
  n26 -->|true| n27
  n26 -->|false| n32
  n32 --> n33
  n33 --> n1
```

Observed path (trial 0, first 6 events): `call@120` -> `def@120` -> `call@121` -> `cond@121` -> `ret@122` -> `def@119`

#### `collect_refs` (interproc.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry collect_refs"]):::entryNode
  n1(["exit"]):::exitNode
  n2{{"for _ in 0..#lt;3"}}:::loopNode
  n3{{"for _, text in sources"}}:::loopNode
  n4{{"for raw in split_lines(text)"}}:::loopNode
  n5{"match assignment(ascii_lower(raw))"}:::branchNode
  n6["let rhs = rhs0.trim().to_owned()"]:::stmtNode
  n7{"match rhs.find(#quot;{#quot;)"}:::branchNode
  n8["match rhs.find(}) { Some(close) =#gt; if open #lt; close { let all : Array[String] =[] ..."]:::stmtNode
  n9["()"]:::stmtNode
  n10("merge"):::mergeNode
  n11["let value = tail_identifier(rhs)"]:::stmtNode
  n12{"if has_function(summary, value)"}:::branchNode
  n13["set_ref(summary, name,[value])"]:::stmtNode
  n14["let chained = ref_targets(summary, value)"]:::stmtNode
  n15{"if (chained.length() #gt; 0)"}:::branchNode
  n16["set_ref(summary, name, chained)"]:::stmtNode
  n17("merge"):::mergeNode
  n18("merge"):::mergeNode
  n19{"match rhs.find(#quot;[#quot;)"}:::branchNode
  n20["let base = tail_identifier(rhs[: open].trim().to_owned())"]:::stmtNode
  n21["let chained = ref_targets(summary, base)"]:::stmtNode
  n22{"if (chained.length() #gt; 0)"}:::branchNode
  n23["set_ref(summary, name, chained)"]:::stmtNode
  n24("merge"):::mergeNode
  n25["()"]:::stmtNode
  n26("merge"):::mergeNode
  n27["()"]:::stmtNode
  n28("merge"):::mergeNode
  n29("after-loop"):::mergeNode
  n30("after-loop"):::mergeNode
  n31("after-loop"):::mergeNode
  n0 --> n2
  n6 --> n7
  n7 -->|true| n8
  n7 -->|true| n9
  n8 --> n10
  n9 --> n10
  n10 --> n11
  n11 --> n12
  n14 --> n15
  n15 -->|true| n16
  n16 --> n17
  n15 -->|false| n17
  n12 -->|true| n13
  n12 -->|false| n14
  n13 --> n18
  n17 --> n18
  n18 --> n19
  n20 --> n21
  n21 --> n22
  n22 -->|true| n23
  n23 --> n24
  n22 -->|false| n24
  n19 -->|true| n20
  n19 -->|true| n25
  n24 --> n26
  n25 --> n26
  n5 -->|true| n6
  n5 -->|true| n27
  n26 --> n28
  n27 --> n28
  n4 -->|true| n5
  n28 -.->|back| n4
  n4 -->|false| n29
  n3 -->|true| n4
  n3 -.->|back| n3
  n3 -->|false| n30
  n2 -->|true| n3
  n2 -.->|back| n2
  n2 -->|false| n31
  n31 --> n1
```

Observed path (trial 0, first 7 events): `def@533` -> `def@533` -> `def@533` -> `def@529` -> `def@533` -> `def@533` -> `def@533`

### 4.2 CFG findings

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| BUDGET-EXCEEDED | warning | unknown | run_scan | app.mbt:37 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | run_cli | cli.mbt:225 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | call_args_from | taint.mbt:309 | project | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | type_safe_lines | flow.mbt:526 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | computed_call | interproc.mbt:614 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | build_summary | interproc.mbt:637 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |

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
  t0["source: task"]:::src
  t1["source: root"]:::src
  t2["source: name"]:::src
  t3["source: config"]:::src
  t4["source: root"]:::src
  t5["source: name"]:::src
  t6["source: config"]:::src
  t7["source: root"]:::src
  t8["source: name"]:::src
  t9["source: config"]:::src
  t10["source: root"]:::src
  t11["source: name"]:::src
  t12["source: config"]:::src
  t13["source: root"]:::src
  t14["source: name"]:::src
  t15["source: config"]:::src
  t16["source: root"]:::src
  t17["source: name"]:::src
  t18["source: config"]:::src
  t19["source: root"]:::src
  t20["source: name"]:::src
  t21["source: config"]:::src
  t22["source: root"]:::src
  t23["source: name"]:::src
  t24["source: config"]:::src
  t25["source: id"]:::src
  t26["source: id"]:::src
  t27["source: id"]:::src
  t28["source: id"]:::src
  t29["source: finding"]:::src
  t30["source: filter"]:::src
  t31["source: filter"]:::src
  t32["source: kind"]:::src
  t33["source: value"]:::src
  t34["source: reason"]:::src
  t35["source: task"]:::src
  t36["source: kind"]:::src
  t37["source: value"]:::src
  t38["source: reason"]:::src
  t39["source: task"]:::src
```

### 5.1 Taint sinks

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| TAINT-INDEX | warning | unknown | need_value | cli.mbt:41 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | brace_block_end | flow.mbt:315 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | indent_block_end | flow.mbt:346 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | branch_header | flow.mbt:370 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | else_header | flow.mbt:416 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | body_end | interproc.mbt:114 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |

### 5.2 L2 abstract findings (may-analysis)

Abstract interpretation joins all paths and widens loops, so these alarms are *may* properties: a hit means the abstract state cannot exclude the defect, not that a concrete input was observed. Three rules keep the may-analysis from crying wolf. A branch that is unreachable in ONE iteration of a loop is not reported, because the loop's state changes between the iterations. A tainted index is only claimed when the container is known to be an array: the analyzer cannot see the type of a struct's field, and a Map's key is not an offset that untrusted input chose. And an allocation size that is PROVABLY CONSTANT is not claimed as one that untrusted input chose: no tainted value controls a size that is the same on every input.

**Scope.** The abstract layer analysed 174 of 174 — every function the abstract layer can analyse, in 57839 steps.

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| TAINT-INDEX | error | unknown | brace_block_end | flow.mbt:315 | project | tainted value from parameter `start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | brace_block_end | flow.mbt:317 | project | tainted value from parameter `start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | indent_block_end | flow.mbt:346 | project | tainted value from parameter `start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | indent_block_end | flow.mbt:349 | project | tainted value from parameter `start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | indent_block_end | flow.mbt:353 | project | tainted value from parameter `start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | branch_header | flow.mbt:370 | project | tainted value from parameter `index` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | else_header | flow.mbt:416 | project | tainted value from parameter `index` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | body_end | interproc.mbt:114 | project | tainted value from parameter `start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | body_end | interproc.mbt:117 | project | tainted value from parameter `start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | body_end | interproc.mbt:121 | project | tainted value from parameter `start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | body_end | interproc.mbt:132 | project | tainted value from parameter `start` may reach an array index / buffer offset | L2-abstract | 0.6 |

### 5.3 EVA findings (evolved value analysis)

The evolved value analysis rides on the same fixpoint and asks the second question about a value: not *what is its range* but *what happens when it is used*. These are the memory-safety and undefined-behaviour classes, mapped onto what MoonBit actually does — MoonBit's integer arithmetic WRAPS instead of trapping, so an overflow here is a silent wrong value and not a crash.

The index class is proved by the interval the abstract domain already computes — the array's length and the index's range are both known, so the comparison covers the whole input abstraction — and it is filed here because an index is a value USED to address storage.

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| INDEX-OOB | error | unknown | parse_args | cli.mbt:69 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | brace_block_end | flow.mbt:315 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | brace_block_end | flow.mbt:317 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | brace_block_end | flow.mbt:324 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | brace_block_end | flow.mbt:326 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | indent_block_end | flow.mbt:346 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | indent_block_end | flow.mbt:347 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | indent_block_end | flow.mbt:349 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | indent_block_end | flow.mbt:350 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | indent_block_end | flow.mbt:353 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | indent_block_end | flow.mbt:356 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | branch_header | flow.mbt:370 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | else_header | flow.mbt:416 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | body_end | interproc.mbt:114 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | body_end | interproc.mbt:115 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | body_end | interproc.mbt:117 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | body_end | interproc.mbt:118 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | body_end | interproc.mbt:121 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | body_end | interproc.mbt:124 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | body_end | interproc.mbt:132 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | body_end | interproc.mbt:137 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | body_end | interproc.mbt:139 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | args_after_paren | interproc.mbt:599 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |

### 5.4 The global region

MoonBit resolves top-level bindings by DEPENDENCY, not by file order: a global may read a global declared later in the file. The analyzer evaluates the global region once, in dependency order, outside the trials -- so a global's value does not depend on the input the analyzer happened to sample.

A top-level binding is IMMUTABLE in MoonBit: `let mut` at the top level is a parse error, so a global is a constant of the module. The analyzer still leaves a global unknown when the module assigns to it, because the analyzer does not compile the target and cannot know that the assignment is an error.

| Global | Type | Value | Location | State |
| --- | --- | --- | --- | --- |
| `store_root` | Ref[String] | ? | store.mbt:4 | resolved in dependency order |


### 5.5 Where the allocations live

MoonBit has no addresses: there is no pointer type, no address arithmetic and no address space, so a hardware memory model -- frames at fixed addresses, a heap, MMIO registers -- has nothing to model here. What there IS to model is placement. A **global** binding lives in the module's global region. An allocation that does not **escape** the function that made it could live in that function's frame. An allocation that **escapes** -- returned, stored into another object, handed to a call the analyzer cannot see into -- outlives the frame, so it is heap-allocated. A value from **outside** the analysed module has a region the analyzer cannot name.

The classification is STATIC: it is computed over the AST, so it does not depend on which inputs a run sampled.

Allocation sites: 60 — HEAP 34, FRAME 26.

| Allocation | Kind | Region | Location | Why |
| --- | --- | --- | --- | --- |
| run_scan | array literal | **FRAME** — frame (does not escape) | app.mbt:48 | bound to the local sources and never leaves the frame |
| run_scan | array literal | **FRAME** — frame (does not escape) | app.mbt:56 | bound to the local raw and never leaves the frame |
| query_findings | array literal | **HEAP** — heap (escapes the frame) | app.mbt:149 | returned as the last expression of the function, so it outlives the frame |
| remove_suppression | array literal | **HEAP** — heap (escapes the frame) | app.mbt:206 | stored into another object, so it outlives the frame |
| forget_narrowed | array literal | **HEAP** — heap (escapes the frame) | flow.mbt:62 | stored into another object, so it outlives the frame |
| forget_branch_kill | array literal | **HEAP** — heap (escapes the frame) | flow.mbt:81 | stored into another object, so it outlives the frame |
| kept_frames | array literal | **HEAP** — heap (escapes the frame) | flow.mbt:430 | returned as the last expression of the function, so it outlives the frame |
| guarded_lines | array literal | **HEAP** — heap (escapes the frame) | flow.mbt:468 | returned as the last expression of the function, so it outlives the frame |
| guarded_lines | array literal | **FRAME** — frame (does not escape) | flow.mbt:469 | bound to the local frames and never leaves the frame |
| type_safe_lines | array literal | **HEAP** — heap (escapes the frame) | flow.mbt:528 | returned as the last expression of the function, so it outlives the frame |
| compile_rule | array literal | **FRAME** — frame (does not escape) | scan.mbt:105 | bound to the local positive and never leaves the frame |
| compile_rule | array literal | **FRAME** — frame (does not escape) | scan.mbt:106 | bound to the local negative and never leaves the frame |
| compile_rules | array literal | **HEAP** — heap (escapes the frame) | scan.mbt:125 | returned as the last expression of the function, so it outlives the frame |
| scan_text_with_summaries | array literal | **FRAME** — frame (does not escape) | scan.mbt:181 | bound to the local lines and never leaves the frame |
| scan_text_with_summaries | array literal | **HEAP** — heap (escapes the frame) | scan.mbt:185 | returned as the last expression of the function, so it outlives the frame |
| collect_files | array literal | **HEAP** — heap (escapes the frame) | scan.mbt:292 | returned, so it outlives the frame |
| is_sanitized | array literal | **HEAP** — heap (escapes the frame) | alias.mbt:254 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| default_rulebook | array literal | **FRAME** — frame (does not escape) | rules.mbt:42 | bound to the local rules and never leaves the frame |
| field_strings | array literal | **HEAP** — heap (escapes the frame) | rules.mbt:208 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| merge_rules | copy | **HEAP** — heap (escapes the frame) | rules.mbt:272 | returned as the last expression of the function, so it outlives the frame |
| load_rulebook | array literal | **FRAME** — frame (does not escape) | rules.mbt:299 | bound to the local extras and never leaves the frame |
| rhs_tainted | array literal | **FRAME** — frame (does not escape) | taint.mbt:115 | bound to the local sanitizers and never leaves the frame |
| rhs_tainted | array literal | **FRAME** — frame (does not escape) | taint.mbt:126 | bound to the local accessors and never leaves the frame |
| rhs_tainted | array literal | **HEAP** — heap (escapes the frame) | taint.mbt:133 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| rhs_tainted | array literal | **HEAP** — heap (escapes the frame) | taint.mbt:137 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| is_db_call | array literal | **HEAP** — heap (escapes the frame) | taint.mbt:154 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| is_db_call | array literal | **HEAP** — heap (escapes the frame) | taint.mbt:155 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| call_args_from | array literal | **HEAP** — heap (escapes the frame) | taint.mbt:320 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| arrow_params | array literal | **HEAP** — heap (escapes the frame) | taint.mbt:384 | returned as the last expression of the function, so it outlives the frame |
| kept_taint_frames | array literal | **HEAP** — heap (escapes the frame) | taint.mbt:476 | returned as the last expression of the function, so it outlives the frame |
| scan_taint | array literal | **HEAP** — heap (escapes the frame) | taint.mbt:501 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| scan_taint | array literal | **HEAP** — heap (escapes the frame) | taint.mbt:506 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| scan_taint | array literal | **FRAME** — frame (does not escape) | taint.mbt:509 | bound to the local frames and never leaves the frame |
| scan_taint | array literal | **FRAME** — frame (does not escape) | taint.mbt:512 | bound to the local snapshots and never leaves the frame |
| scan_taint | array literal | **FRAME** — frame (does not escape) | taint.mbt:546 | bound to the local inline_params and never leaves the frame |
| scan_taint | array literal | **HEAP** — heap (escapes the frame) | taint.mbt:666 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| apply_suppressions | array literal | **FRAME** — frame (does not escape) | report.mbt:69 | bound to the local active and never leaves the frame |
| apply_suppressions | array literal | **FRAME** — frame (does not escape) | report.mbt:70 | bound to the local suppressed and never leaves the frame |
| rebuild_report | array literal | **FRAME** — frame (does not escape) | report.mbt:99 | bound to the local all and never leaves the frame |
| render_markdown | array literal | **HEAP** — heap (escapes the frame) | report.mbt:165 | passed to a call the analyzer cannot see into, so it may outlive the frame |

_Showing the first 40 of 60 allocation sites._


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

_No call on a reader or a writer._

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

44 claim(s) could not be decided. They are listed here rather than being absent: an absent claim and a claim that was decided and found clean are NOT the same thing, and only the second is good news.

| Family | Severity | Function | Location | What could not be decided |
| --- | --- | --- | --- | --- |
| BUDGET-EXCEEDED | warning | run_scan | app.mbt:37 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | run_cli | cli.mbt:225 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | call_args_from | taint.mbt:309 | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided |
| BUDGET-EXCEEDED | warning | type_safe_lines | flow.mbt:526 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | computed_call | interproc.mbt:614 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | build_summary | interproc.mbt:637 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| TAINT-INDEX | warning | need_value | cli.mbt:41 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | warning | brace_block_end | flow.mbt:315 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | warning | indent_block_end | flow.mbt:346 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | warning | body_end | interproc.mbt:114 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | brace_block_end | flow.mbt:315 | tainted value from parameter `start` may reach an array index / buffer offset |
| TAINT-INDEX | error | brace_block_end | flow.mbt:317 | tainted value from parameter `start` may reach an array index / buffer offset |
| TAINT-INDEX | error | indent_block_end | flow.mbt:346 | tainted value from parameter `start` may reach an array index / buffer offset |
| TAINT-INDEX | error | indent_block_end | flow.mbt:349 | tainted value from parameter `start` may reach an array index / buffer offset |
| TAINT-INDEX | error | indent_block_end | flow.mbt:353 | tainted value from parameter `start` may reach an array index / buffer offset |
| TAINT-INDEX | error | branch_header | flow.mbt:370 | tainted value from parameter `index` may reach an array index / buffer offset |
| TAINT-INDEX | error | else_header | flow.mbt:416 | tainted value from parameter `index` may reach an array index / buffer offset |
| TAINT-INDEX | error | body_end | interproc.mbt:114 | tainted value from parameter `start` may reach an array index / buffer offset |
| TAINT-INDEX | error | body_end | interproc.mbt:117 | tainted value from parameter `start` may reach an array index / buffer offset |
| TAINT-INDEX | error | body_end | interproc.mbt:121 | tainted value from parameter `start` may reach an array index / buffer offset |
| TAINT-INDEX | error | body_end | interproc.mbt:132 | tainted value from parameter `start` may reach an array index / buffer offset |
| INDEX-OOB | error | parse_args | cli.mbt:69 | index may be out of bounds on some inputs |
| INDEX-OOB | error | brace_block_end | flow.mbt:315 | index may be out of bounds on some inputs |
| INDEX-OOB | error | brace_block_end | flow.mbt:317 | index may be out of bounds on some inputs |
| INTEGER-OVERFLOW | error | brace_block_end | flow.mbt:324 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | brace_block_end | flow.mbt:326 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INDEX-OOB | error | indent_block_end | flow.mbt:346 | index may be out of bounds on some inputs |
| INTEGER-OVERFLOW | error | indent_block_end | flow.mbt:347 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INDEX-OOB | error | indent_block_end | flow.mbt:349 | index may be out of bounds on some inputs |
| INTEGER-OVERFLOW | error | indent_block_end | flow.mbt:350 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INDEX-OOB | error | indent_block_end | flow.mbt:353 | index may be out of bounds on some inputs |
| INTEGER-OVERFLOW | error | indent_block_end | flow.mbt:356 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INDEX-OOB | error | branch_header | flow.mbt:370 | index may be out of bounds on some inputs |
| INDEX-OOB | error | else_header | flow.mbt:416 | index may be out of bounds on some inputs |
| INDEX-OOB | error | body_end | interproc.mbt:114 | index may be out of bounds on some inputs |
| INTEGER-OVERFLOW | error | body_end | interproc.mbt:115 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INDEX-OOB | error | body_end | interproc.mbt:117 | index may be out of bounds on some inputs |
| INTEGER-OVERFLOW | error | body_end | interproc.mbt:118 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INDEX-OOB | error | body_end | interproc.mbt:121 | index may be out of bounds on some inputs |
| INTEGER-OVERFLOW | error | body_end | interproc.mbt:124 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INDEX-OOB | error | body_end | interproc.mbt:132 | index may be out of bounds on some inputs |
| INTEGER-OVERFLOW | error | body_end | interproc.mbt:137 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | body_end | interproc.mbt:139 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | args_after_paren | interproc.mbt:599 | the result may leave the range of its integer type, and MoonBit wraps it silently |


### 5.11 Which dimension found which rule

| Family | L2-EVA | L2-abstract | dynamic | dynamic+symbolic | Total |
| --- | ---: | ---: | ---: | ---: | ---: |
| TAINT-INDEX | · | 11 | · | 6 | 17 |
| INDEX-OOB | 12 | · | · | · | 12 |
| INTEGER-OVERFLOW | 11 | · | · | · | 11 |
| BUDGET-EXCEEDED | · | · | 6 | · | 6 |
| **Total** | **23** | **11** | **6** | **6** | **46** |

4 families over 4 method(s); 1 of them were found by MORE THAN ONE method and so rest on more than one kind of evidence: TAINT-INDEX.


### 5.12 Counterexamples: the smallest input that reproduces each finding

_The counterexample minimisation was not run._ Pass `--counterexamples` to re-run each finding an execution produced on its own input, and to shrink that input to the smallest one that still reproduces it.


## 6. Value ranges

Ranges are the union of concrete samples across synthesized input trials. They are *observed* intervals, not abstract-interpretation fixpoints: a missing input can hide a wider interval.

### 6.1 Per-program-point observations

Every definition event is keyed by function, source line and variable, so a value can be inspected at the exact program point that produced it (the full stream is in the JSONL trace).

| Function | Line | Variable | Observed values |
| --- | --- | --- | --- |
| main | 3 | args | ? |
| clip | 23 | count | 0 |
| clip | 22 | result | "" |
| base_name | 197 | i | 0, 1, 2, 3, 4, 5 |
| mk_rule | 22 | rule | ? |
| basename | 36 | name | ? |
| basename | 43 | name | ? |
| body_end | 115 | end | 1, 66, 131, 196, 261, 326 |
| body_end | 118 | end | 2, 3, 4, 5, 6, 7 |
| help_text | 16 | out | "" |
| help_text | 29 | out | """""CheckMoonBit - a self-contained S...", """""""CheckM... |
| run_scan | 49 | file | "", ? |
| run_scan | 50 | text | ? |
| taint_keys | 5 | key | "\{finding.rule_id}@\{finding.line}" |
| add_flow | 273 | flow | ? |
| body_end | 114 | base | () |
| find_word | 201 | end | ? |
| help_text | 17 | line | "CheckMoonBit - a self-contained SAST ...", "", "Usage:",... |
| join_options | 54 | i | 0, 1, 2 |
| merge_rules | 275 | i | 0 |
| new_task_id | 103 | _ | "", "abc", "../../etc/passwd", "0000000000000000000000000... |
| run_scan | 47 | files | [""], [?] |
| strip_punct | 179 | c | "c", "d", "0" |
| strip_punct | 187 | i | 0, 1, 2, 3, 4, 5 |
| taint_keys | 3 | keys | [] |
| assert_case | 19 | key | "", "x" |
| canonical | 109 | hops | 0 |
| canonical | 111 | next | (), "", "abc", "../../etc/passwd", "000000000000000000000... |
| collect_refs | 533 | _ | 0, 1, 2 |
| collect_refs | 534 | _ | ? |
| excluded_path | 80 | f | ? |
| extension | 74 | lower | () |
| extension | 75 | parts | ? |
| finding_keys | 6 | key | "\{finding.rule_id}@\{finding.line}" |
| join_lines | 138 | out | "" |
| join_lines | 140 | out | """""# CheckMoonBit Scan Report""" "", """""""# CheckMoon... |
| run_cli | 226 | action | ? |
| run_cli | 233 | report | () |
| assert_case | 17 | keys | () |
| base_name | 196 | chars | [], ["a", "b", "c"], [".", ".", "/", ".", ".", "/", "e", ... |
| build_summary | 642 | i | 0 |
| build_summary | 661 | i | 65, 130, 195, 260, 325, 390 |
| build_summary | 668 | _ | 0, 1, 2, 3 |
| computed_call | 617 | i | 0, 1, 2, 3, 4, 5 |
| computed_call | 619 | j | -1, 0, 1, 2, 3, 4 |
| computed_call | 621 | j | -1, 0, 1, 2, 3, 4 |
| finding_keys | 4 | keys | [] |
| guarded_lines | 470 | i | 0 |
| join_lines | 139 | line | "# CheckMoonBit Scan Report", "", "- **Task**: \{report.t... |
| join_patterns | 150 | i | 0, 1, 2 |
| load_report | 93 | path | () |
| param_name | 146 | text | ? |
| qualified_name | 20 | c | ?, "c", "d", "0" |
| qualified_name | 29 | c | ?, "c", "d", "0" |
| report_path | 33 | safe | "" |
| run_scan | 48 | sources | [] |
| run_scan | 55 | summary | () |
| scan_project | 6 | file | "", "abc", "../../etc/passwd", "0000000000000000000000000... |
| strip_punct | 177 | end | 0, 3, 16, 64 |
| strip_punct | 186 | out | "" |
| strip_punct | 188 | out | """""a""", """"""a"""""b""", """""""a"""""b"""""c""", """... |
| assignment | 78 | before | ? |
| extension_of | 50 | name | () |
| flow_findings | 6 | file | "examples/flow" |
| kept_frames | 430 | kept | [] |
| param_name | 153 | words | [] |
| ref_targets | 501 | hops | 0 |
| ref_targets | 503 | next | [] |
| ref_targets | 504 | item | "", "abc", "../../etc/passwd", "0000000000000000000000000... |
| ref_targets | 520 | hops | 1 |
| run_scan | 42 | rulebook | () |
| run_scan | 46 | compiled | () |
| scan_project | 4 | files | [""], ["abc"], ["../../etc/passwd"], ["000000000000000000... |
| split_lines | 64 | views | ? |
| split_lines | 65 | lines | [] |
| taint_keys | 4 | finding | -1, 0, 1 |
| tainted_hit | 215 | best | "" |
| update_task | 26 | index | ? |
| <global> | 4 | store_root | ? |
| any_contains | 103 | part | "req.", "shellescape", "allowlist", ""number"", ""boolean... |
| arrow_params | 378 | open | -1 |
| arrow_params | 397 | name | () |
| ascii_lower | 13 | result | "" |
| branch_header | 404 | end | () |
| build_summary | 641 | ext | () |
| build_summary | 646 | end | 65, 130, 195, 260, 325, 390 |
| canonical | 108 | current | (), "", "abc", "../../etc/passwd", "000000000000000000000... |
| collect_refs | 534 | text | ? |
| entry_by_id | 270 | entry | -1 |
| flow_findings | 4 | files | ["examples/flow"] |
| function_def | 182 | open | ? |
| kept_frames | 431 | frame | -1 |
| kill_taint | 163 | target | (), "", "abc", "../../etc/passwd", "000000000000000000000... |
| merge_rules | 273 | extra | -1, 0, 1 |
| qualified_name | 17 | all | ?, [], ["a", "b", "c"], [".", ".", "/", ".", ".", "/", "e... |
| qualified_name | 18 | end | ?, 0, 3, 16, 64 |
| rebuild_report | 99 | all | [] |
| strip_punct | 176 | chars | [], ["a", "b", "c"], [".", ".", "/", ".", ".", "/", "e", ... |
| tainted_hit | 214 | clean | () |
| type_safe_lines | 529 | i | 0, 1, 2 |
| type_safe_lines | 536 | _ | "", () |
| arrow_params | 377 | chars | ? |
| build_summary | 639 | path | "", ?, "examples/flow", "examples/dispatch", "abc", "../.... |
| build_summary | 639 | text | ? |
| collect_files | 293 | kind | ? |
| contains_site | 223 | site | -1, 0 |
| count_braces | 98 | result | 0 |
| earliest_sink | 172 | best | ? |
| earliest_sink | 173 | sink | "", "x" |
| earliest_sink | 178 | best | ? |
| empty_filter | 13 | filter | ? |
| excluded_path | 78 | lower | ? |
| find_word | 196 | position | ? |
| find_word | 202 | after_ok | ? |
| finding_keys | 5 | finding | -1, 0, 1 |
| function_def | 181 | lower | () |
| join_options | 53 | result | "" |
| join_options | 56 | result | """"""""\|"", """"""""""\|"""x"""\|"", """""x"""\|"" |
| join_options | 58 | result | """""", """""""""\|"""x"", """""""""""\|"""x"""\|""""", """"... |
| load_rulebook | 293 | text | ? |
| merge_rules | 272 | result | [], [-1] |
| merge_rules | 277 | result | [0], [1], [-1] |
| parse_report | 132 | value | ? |
| qualified_name | 36 | name | "" |
| ref_targets | 499 | result | [] |
| scan_project | 5 | sources | [] |
| scan_project | 9 | summary | () |
| summary_from | 28 | result | () |
| tail_identifier | 16 | end | 0, 3, 16, 64, ? |
| tail_identifier | 19 | end | 2, 1, 0, 15, 14, 13 |
| tail_identifier | 23 | end | ? |
| arrow_params | 376 | before | ? |
| arrow_params | 384 | result | [] |
| assert_case | 16 | findings | () |
| basename | 35 | slash_parts | ? |
| brace_block_end | 312 | end | -1, 0, 1, 2, 5 |
| brace_block_end | 326 | end | 0, 1 |
| branch_header | 370 | lower | () |
| branch_header | 373 | is_if | false |
| build_summary | 640 | lines | () |
| clip_evidence | 229 | count | 0 |
| computed_call | 615 | chars | [], ["a", "b", "c"], [".", ".", "/", ".", ".", "/", "e", ... |
| computed_call | 616 | limit | -1, 2, 15, 63 |
| else_header | 416 | trimmed | ? |
| external_expr | 108 | lower | () |
| find_assignment_eq | 43 | i | 0, 1, 2, 3, 4, 5 |
| find_word | 197 | before_ok | ? |
| flow_findings | 5 | sources | [] |
| flow_findings | 9 | summary | () |
| forget_narrowed | 62 | kept | [] |
| leading_spaces | 85 | count | 0 |
| load_rulebook | 294 | value | ? |
| parse_params | 169 | result | [] |
| qualified_name | 27 | start | ?, 0, 3, 16, 64 |
| rebuild_report | 107 | task | ? |
| ref_targets | 500 | pending | [""], ["abc"], ["../../etc/passwd"], ["000000000000000000... |
| ref_targets | 519 | pending | [] |
| scan_project | 3 | rulebook | () |
| summary_from | 30 | finding | -1, 0, 1 |
| tail_identifier | 29 | name | "" |
| validate_rulebook | 136 | _ | () |
| assert_taint_case | 18 | key | "", "x" |
| branch_header | 372 | python | ? |
| build_summary | 647 | params | [] |
| call_args_from | 307 | index | ? |
| clip_evidence | 228 | result | "" |
| collect_files | 292 | result | [] |
| dispatch_findings | 6 | file | "examples/dispatch" |
| empty_summary | 15 | summary | ? |
| field_strings | 208 | result | [] |
| flow_findings | 3 | rulebook | () |
| flow_header_braces | 271 | i | 0, 1, 2, 3, 4, 5 |
| guarded_lines | 468 | result | [] |
| guarded_lines | 469 | frames | [] |
| guarded_lines | 471 | frames | () |
| guarded_lines | 472 | active | false |
| indent_block_end | 347 | end | 0, 1, 2, 3, 6 |
| indent_block_end | 350 | end | 1 |
| infer_value_type | 120 | rhs | () |
| join_patterns | 149 | result | "" |
| join_patterns | 152 | result | """""""" AND "", """""""""" AND """x""" AND "", """""x"""... |
| join_patterns | 154 | result | """""", """"""""" AND """x"", """"""""""" AND """x""" AND... |
| load_task_index | 54 | index | ? |
| merge_rules | 274 | replaced | false |
| merge_rules | 278 | replaced | true |
| path_extension | 239 | parts | ? |
| query_findings | 142 | tasks | ? |
| scan_taint | 495 | sql_entry | () |
| tail_identifier | 15 | chars | [], ["a", "b", "c"], [".", ".", "/", ".", ".", "/", "e", ... |
| tail_identifier | 25 | start | 0, ? |
| tail_identifier | 27 | start | ? |
| type_safe_lines | 530 | line | () |
| args_after_paren | 599 | rest | ? |
| args_after_paren | 602 | args | [] |
| assert_taint_case | 16 | keys | () |
| brace_block_end | 310 | depth | 0 |
| brace_block_end | 314 | delta | () |
| brace_block_end | 319 | depth | ? |
| branch_header | 371 | trimmed | ? |
| branch_header | 374 | is_else | false |
| branch_header | 382 | is_else | true |
| branch_header | 409 | guarded | false, true |
| build_summary | 638 | summary | () |
| call_args_from | 303 | marker | "\{name}(" |
| clone_alias_state | 79 | copy | () |
| compile_rule | 105 | positive | [] |
| compile_rule | 106 | negative | [] |
| compile_rule | 117 | compiled | ? |
| cross_finding | 346 | finding | ? |
| default_rulebook | 168 | book | ? |
| default_rulebook | 42 | rules | [(), (), (), (), (), (), (), (), (), (), ()] |
| dispatch_findings | 4 | files | ["examples/dispatch"] |
| excluded_path | 79 | fragment | "", "x" |
| indent_block_end | 346 | base | () |
| query_findings | 144 | report | () |
| query_findings | 149 | result | [] |
| render_markdown | 165 | lines | ["# CheckMoonBit Scan Report", "", "- **Task**: \{report.... |
| report_tainted_args | 419 | j | 0 |
| taint_finding | 249 | finding | ? |
| type_safe_lines | 541 | found | false |
| compile_rules | 125 | compiled | [] |
| empty_alias_state | 61 | state | ? |
| find_assignment_eq | 44 | code | ? |
| flow_body_braces | 286 | chars | [], ["a", "b", "c"], [".", ".", "/", ".", ".", "/", "e", ... |
| flow_body_braces | 287 | first | 0 |
| flow_body_braces | 292 | count | 0 |
| flow_body_braces | 295 | count | 1 |
| flow_body_braces | 296 | first | 1 |
| forget_branch_kill | 81 | kept | [] |
| kept_taint_frames | 476 | kept | [] |
| load_suppressions | 71 | index | ? |
| rebuild_report | 110 | rebuilt | ? |
| rhs_tainted | 115 | sanitizers | ["shellescape", "shell_escape", "allowlist", "parameteriz... |
| type_safe_lines | 528 | result | [] |
| apply_suppressions | 80 | entry | ? |
| assign_alias_extra | 270 | name | () |
| basename | 41 | backslash_parts | ? |
| brace_block_end | 311 | entered | false |
| branch_header | 375 | condition | "" |
| dispatch_findings | 5 | sources | [] |
| dispatch_findings | 9 | summary | () |
| find_assignment_eq | 40 | chars | ?, [], ["a", "b", "c"], [".", ".", "/", ".", ".", "/", "e... |
| find_assignment_eq | 41 | quote | 0 |
| guarded_lines | 473 | surviving | false |
| is_db_call | 154 | db_receivers | ["db.", "cursor.", "stmt.", "mysqli_", "database."] |
| is_sanitized | 254 | sanitizers | ["shellescape", "shell_escape", "allowlist", "parameteriz... |
| kept_taint_frames | 477 | frame | -1 |
| patterns_contain | 41 | finding | -1 |
| type_safe_lines | 527 | aliases | () |
| analyze_function | 285 | aliases | () |
| analyze_function | 290 | updated | ? |
| apply_suppressions | 69 | active | [] |
| call_args_from | 308 | before_ok | ? |
| dispatch_findings | 3 | rulebook | () |
| flow_count_braces | 249 | result | 0 |
| flow_header_braces | 264 | chars | [], ["a", "b", "c"], [".", ".", "/", ".", ".", "/", "e", ... |
| flow_header_braces | 265 | first | 0 |
| guarded_lines | 484 | for_header | false |
| is_db_call | 155 | command_hints | ["child_process", "runtime", "subprocess", "os.system", "... |
| remove_suppression | 205 | index | ? |
| remove_suppression | 207 | found | false |
| scan_taint | 494 | command_entry | () |
| type_safe_lines | 542 | all_safe | true |
| type_safe_lines | 569 | all_safe | false |
| apply_suppressions | 71 | finding | -1 |
| apply_suppressions | 72 | matched | ? |
| apply_suppressions | 75 | matched | ? |
| assert_taint_case | 15 | findings | () |
| collect_directory | 313 | entries | ? |
| find_assignment_eq | 42 | escaped | false |
| find_assignment_eq | 46 | escaped | false |
| find_assignment_eq | 50 | escaped | true |
| flow_header_braces | 270 | result | 0 |
| flow_header_braces | 273 | result | 1 |
| flow_header_braces | 275 | result | 0 |
| flow_leading_spaces | 333 | count | 0 |
| markdown_finding | 147 | severity | ? |
| markdown_finding | 148 | evidence | ? |
| apply_branch_guard | 199 | numeric | true |
| apply_branch_guard | 203 | boolean | true |
| validation_condition | 175 | lower | () |
| tail_identifier | 21 | original_end | 0, ? |
| apply_branch_guard | 197 | condition | () |
| apply_branch_guard | 198 | validated | true |
| apply_suppressions | 70 | suppressed | [] |
| empty_program_summary | 58 | summary | ? |
| rebuild_report | 106 | _destructured | () |
| remove_suppression | 206 | remaining | [] |
| apply_suppressions | 73 | suppression | -1, 0, 1 |
| scan_text_with_summaries | 186 | seen | ? |
| scan_text_with_summaries | 180 | views | ? |
| scan_text_with_summaries | 181 | lines | [] |
| analyze_function | 289 | returns_tainted | false |
| scan_text_with_summaries | 187 | guarded | () |
| scan_text_with_summaries | 185 | findings | [] |
| scan_text_with_summaries | 188 | type_safe | () |

### 6.2 Function-level range union (L1)

| Function | Variable | Min | Max | Samples | Observed values | First site |
| --- | --- | --- | --- | --- | --- | --- |
| has | <ret> | 0 | 0 | 8 | false | interproc_wbtest.mbt:25:1-37:2 |
| clip | count | 0 | 0 | 8 | 0 | scan.mbt:23:3 |
| base_name | i | 0 | 63 | 83 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | alias.mbt:197:3-205:4 |
| body_end | end | 0 | 599 | 12265 | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 | interproc.mbt:115:5 |
| merge_rules | i | 0 | 0 | 9 | 0 | rules.mbt:275:5-280:6 |
| strip_punct | i | 0 | 63 | 249 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | alias.mbt:187:3-189:4 |
| body_end | <ret> | 0 | 1 | 8 | 0, 1 | interproc.mbt:112:1-142:2 |
| canonical | hops | 0 | 0 | 29 | 0 | alias.mbt:109:3 |
| collect_refs | _ | 0 | 2 | 15 | 0, 1, 2 | interproc.mbt:533:3-593:4 |
| flow_has | <ret> | 0 | 0 | 8 | false | flow_wbtest.mbt:25:1-37:2 |
| join_options | i | 0 | 2 | 18 | 0, 1, 2 | cli.mbt:54:3-59:4 |
| build_summary | _ | 0 | 3 | 4 | 0, 1, 2, 3 | interproc.mbt:668:3-673:4 |
| build_summary | i | 0 | 585 | 206 | 0, 65, 130, 195, 260, 325, 390, 455, 520, 585 | interproc.mbt:642:5 |
| computed_call | i | 0 | 59 | 77 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | interproc.mbt:617:3-630:4 |
| computed_call | j | -1 | 58 | 1941 | -1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 | interproc.mbt:619:7 |
| guarded_lines | i | 0 | 0 | 4 | 0 | flow.mbt:470:3-494:4 |
| join_patterns | i | 0 | 2 | 6 | 0, 1, 2 | scan.mbt:150:3-155:4 |
| strip_punct | end | 0 | 64 | 12 | 0, 3, 16, 64 | alias.mbt:177:3 |
| is_db_call | <ret> | 0 | 0 | 4 | false | taint.mbt:153:5-160:2 |
| ref_targets | hops | 0 | 1 | 8 | 0, 1 | interproc.mbt:501:3 |
| alias_ident | <ret> | 0 | 0 | 4 | false | alias.mbt:8:1-10:2 |
| arrow_params | open | -1 | -1 | 8 | -1 | taint.mbt:378:3 |
| build_summary | end | 65 | 585 | 185 | 65, 130, 195, 260, 325, 390, 455, 520, 585 | interproc.mbt:646:11 |
| else_header | <ret> | 0 | 0 | 8 | false | flow.mbt:415:5-423:2 |
| entry_by_id | entry | -1 | -1 | 4 | -1 | taint.mbt:270:3-274:4 |
| has_finding | <ret> | 0 | 0 | 8 | false | dispatch_wbtest.mbt:25:1-37:2 |
| is_excluded | <ret> | 0 | 0 | 4 | false | taint.mbt:216:5-224:2 |
| kept_frames | frame | -1 | -1 | 3 | -1 | flow.mbt:431:3-435:4 |
| merge_rules | extra | -1 | 1 | 12 | -1, 0, 1 | rules.mbt:273:3-284:4 |
| param_index | <ret> | -1 | -1 | 4 | -1 | taint.mbt:364:1-371:2 |
| rhs_tainted | <ret> | 0 | 0 | 8 | false | taint.mbt:114:5-139:2 |
| type_safe_lines | i | 0 | 2 | 6 | 0, 1, 2 | flow.mbt:529:3-575:4 |
| any_contains | <ret> | 0 | 1 | 8 | false, true | taint.mbt:102:5-109:2 |
| contains_site | site | -1 | 0 | 3 | -1, 0 | interproc.mbt:223:3-227:4 |
| count_braces | <ret> | 0 | 0 | 4 | 0 | interproc.mbt:97:1-107:2 |
| has_function | <ret> | 0 | 0 | 4 | false | interproc.mbt:449:5-456:2 |
| is_sanitized | <ret> | 1 | 1 | 4 | true | alias.mbt:253:5-259:2 |
| qualified_name | end | 0 | 64 | 20 | 0, 3, 16, 64 | alias.mbt:18:3 |
| taint_keys | finding | -1 | 1 | 6 | -1, 0, 1 | taint_wbtest.mbt:4:3-9:4 |
| brace_block_end | end | -1 | 5 | 36 | -1, 0, 1, 2, 5 | flow.mbt:312:3 |
| branch_header | is_if | 0 | 0 | 12 | false | flow.mbt:373:3 |
| clip_evidence | count | 0 | 0 | 8 | 0 | taint.mbt:229:3 |
| computed_call | limit | -1 | 63 | 4 | -1, 2, 15, 63 | interproc.mbt:616:3 |
| contains_site | <ret> | 0 | 0 | 8 | false | interproc.mbt:222:1-229:2 |
| count_braces | result | 0 | 0 | 4 | 0 | interproc.mbt:98:3 |
| excluded_path | <ret> | 0 | 0 | 8 | false | scan.mbt:77:1-92:2 |
| external_expr | <ret> | 1 | 1 | 4 | true | flow.mbt:107:5-113:2 |
| is_ident_char | <ret> | 0 | 0 | 4 | false | taint.mbt:7:1-9:2 |
| tail_identifier | end | 0 | 64 | 87 | 0, 3, 2, 1, 16, 15, 14, 13, 12, 11, 10, 9 | taint.mbt:16:3 |
| find_assignment_eq | i | 0 | 63 | 166 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | taint.mbt:43:3-64:4 |
| finding_keys | finding | -1 | 1 | 6 | -1, 0, 1 | injection_wbtest.mbt:5:3-10:4 |
| flow_header_braces | i | 0 | 63 | 83 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | flow.mbt:271:3-277:4 |
| guarded_lines | active | 0 | 0 | 4 | false | flow.mbt:472:5 |
| indent_block_end | end | 0 | 6 | 21 | 0, 1, 2, 3, 6 | flow.mbt:347:3 |
| leading_spaces | <ret> | 0 | 0 | 4 | 0 | interproc.mbt:84:1-94:2 |
| leading_spaces | count | 0 | 0 | 210 | 0 | interproc.mbt:85:3 |
| matches_filter | <ret> | 0 | 0 | 1 | false | app.mbt:109:1-136:2 |
| merge_rules | replaced | 0 | 1 | 21 | false, true | rules.mbt:274:5 |
| qualified_name | start | 0 | 64 | 20 | 0, 3, 16, 64 | alias.mbt:27:3 |
| summary_from | finding | -1 | 1 | 6 | -1, 0, 1 | report.mbt:30:3-39:4 |
| brace_block_end | <ret> | 0 | 1 | 8 | 0, 1 | flow.mbt:309:1-329:2 |
| brace_block_end | depth | 0 | 0 | 20 | 0 | flow.mbt:310:3 |
| branch_header | guarded | 0 | 1 | 12 | false, true | flow.mbt:409:3 |
| branch_header | is_else | 0 | 1 | 24 | false, true | flow.mbt:374:3 |
| report_tainted_args | j | 0 | 0 | 4 | 0 | taint.mbt:419:3-458:4 |
| tail_identifier | start | 0 | 0 | 4 | 0 | taint.mbt:25:3 |
| type_safe_lines | found | 0 | 0 | 5 | false | flow.mbt:541:7 |
| filtered_by_flow | <ret> | 0 | 0 | 8 | false | scan.mbt:162:1-169:2 |
| flow_body_braces | <ret> | -1 | -1 | 3 | -1 | flow.mbt:285:1-306:2 |
| flow_body_braces | count | 0 | 1 | 6 | 0, 1 | flow.mbt:292:5 |
| flow_body_braces | first | 0 | 1 | 8 | 0, 1 | flow.mbt:287:3 |
| has_numeric_cast | <ret> | 0 | 0 | 4 | false | flow.mbt:499:1-508:2 |
| indent_block_end | <ret> | 0 | 6 | 8 | 0, 1, 2, 3, 6 | flow.mbt:345:1-359:2 |
| patterns_contain | <ret> | 0 | 1 | 8 | false, true | dispatch_wbtest.mbt:40:1-47:2 |
| brace_block_end | entered | 0 | 0 | 20 | false | flow.mbt:311:3 |
| extension_allowed | <ret> | 1 | 1 | 8 | true | scan.mbt:63:1-74:2 |
| flow_count_braces | <ret> | 0 | 0 | 4 | 0 | flow.mbt:248:1-258:2 |
| guarded_lines | surviving | 0 | 0 | 4 | false | flow.mbt:473:5 |
| kept_taint_frames | frame | -1 | -1 | 3 | -1 | taint.mbt:477:3-481:4 |
| return_is_tainted | <ret> | 0 | 0 | 8 | false | interproc.mbt:239:1-265:2 |
| find_assignment_eq | quote | 0 | 0 | 14 | 0 | taint.mbt:41:3 |
| flow_count_braces | result | 0 | 0 | 6 | 0 | flow.mbt:249:3 |
| flow_header_braces | <ret> | 0 | 0 | 4 | 0 | flow.mbt:263:1-279:2 |
| flow_header_braces | first | 0 | 0 | 19 | 0 | flow.mbt:265:3 |
| guarded_lines | for_header | 0 | 0 | 4 | false | flow.mbt:484:5 |
| patterns_contain | finding | -1 | -1 | 4 | -1 | dispatch_wbtest.mbt:41:3-45:4 |
| remove_suppression | found | 0 | 0 | 4 | false | app.mbt:207:3 |
| type_safe_lines | all_safe | 0 | 1 | 10 | true, false | flow.mbt:542:7 |
| flow_header_braces | result | 0 | 1 | 185 | 0, 1 | flow.mbt:270:3 |
| flow_leading_spaces | <ret> | 0 | 0 | 4 | 0 | flow.mbt:332:1-342:2 |
| flow_leading_spaces | count | 0 | 0 | 24 | 0 | flow.mbt:333:3 |
| apply_branch_guard | boolean | 1 | 1 | 4 | true | flow.mbt:203:3-205:35 |
| apply_branch_guard | numeric | 1 | 1 | 4 | true | flow.mbt:199:3-202:31 |
| apply_suppressions | finding | -1 | -1 | 4 | -1 | report.mbt:71:3-89:4 |
| find_assignment_eq | escaped | 0 | 1 | 180 | false, true | taint.mbt:42:3 |
| validation_condition | <ret> | 1 | 1 | 4 | true | flow.mbt:174:1-190:2 |
| apply_branch_guard | validated | 1 | 1 | 4 | true | flow.mbt:198:3 |
| tail_identifier | original_end | 0 | 0 | 4 | 0 | taint.mbt:21:3 |
| apply_suppressions | suppression | -1 | 1 | 6 | -1, 0, 1 | report.mbt:73:5-77:6 |
| rhs_tainted_with_summary | <ret> | 0 | 0 | 8 | false | taint.mbt:281:5-295:2 |
| analyze_function | returns_tainted | 0 | 0 | 1 | false | interproc.mbt:289:3 |

### 6.3 Abstract may-ranges (L2)

These intervals are the abstract interpreter's fixpoint approximation at widening, not observed samples; they cover the whole input abstraction and therefore over-approximate.

| Function | Variable | May-range | Observations |
| --- | --- | --- | --- |
| has | line | [-2147483648, 2147483647] | 1 |
| clip | count | [0, 1000001] | 6 |
| clip | limit | [-2147483648, 2147483647] | 1 |
| body_end | end | [-2147483648, 2147483647] | 6 |
| parse_args | i | [1, 1000002] | 79 |
| flow_has | line | [-2147483648, 2147483647] | 1 |
| body_end | depth | [0, 0] | 1 |
| body_end | start | [-2147483648, 2147483647] | 1 |
| canonical | hops | [0, 16] | 6 |
| build_summary | i | [0, 0] | 2 |
| computed_call | j | [-1, 999999] | 4 |
| find_word | start | [-2147483648, 2147483647] | 1 |
| has_finding | line | [-2147483648, 2147483647] | 1 |
| need_value | index | [-2147483648, 2147483647] | 2 |
| ref_targets | hops | [0, 8] | 7 |
| arrow_params | open | [-1, 1000000] | 3 |
| else_header | index | [-2147483648, 2147483647] | 1 |
| kept_frames | index | [-2147483648, 2147483647] | 1 |
| arrow_params | arrow | [-2147483648, 2147483647] | 1 |
| contains_site | line | [-2147483648, 2147483647] | 1 |
| brace_block_end | end | [-2147483648, 2147483647] | 3 |
| branch_header | index | [-2147483648, 2147483647] | 1 |
| clip_evidence | count | [0, 1000001] | 6 |
| clip_evidence | limit | [-2147483648, 2147483647] | 1 |
| count_braces | result | [-1000001, 1000001] | 11 |
| branch_header | prefix | [3, 5] | 1 |
| call_args_from | start | [-2147483648, 2147483647] | 1 |
| indent_block_end | end | [-2147483647, 2147483647] | 3 |
| leading_spaces | count | [0, 1000001] | 6 |
| taint_finding | column | [-2147483648, 2147483647] | 1 |
| args_after_paren | open | [-2147483648, 2147483647] | 1 |
| brace_block_end | depth | [0, 0] | 1 |
| brace_block_end | start | [-2147483648, 2147483647] | 1 |
| flow_body_braces | count | [0, 1000001] | 6 |
| flow_body_braces | first | [0, 1000004] | 16 |
| indent_block_end | start | [-2147483648, 2147483647] | 1 |
| markdown_finding | index | [-2147483648, 2147483647] | 2 |
| cross_finding | call_line | [-2147483648, 2147483647] | 1 |
| kept_taint_frames | index | [-2147483648, 2147483647] | 2 |
| find_assignment_eq | quote | [0, 0] | 2 |
| flow_count_braces | result | [-1000001, 1000001] | 11 |
| flow_header_braces | first | [0, 1000001] | 6 |
| flow_header_braces | result | [-1000001, 1000001] | 11 |
| flow_leading_spaces | count | [0, 1000001] | 6 |
| taint_finding | line_number | [-2147483648, 2147483647] | 1 |
| analyze_function | param_index | [-1, 1000000] | 9 |
| report_tainted_args | call_line | [-2147483648, 2147483647] | 2 |
| scan_text_with_summaries | hits | [0, 1000001] | 216 |
| scan_text_with_summaries | line_number | [1, 6] | 36 |
| scan_text_with_summaries | first_column | [1, 1] | 36 |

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

Specification gaps (escalated, no `//@ requires`/`//@ ensures`): `run_scan (app.mbt:37)`, `need_value (cli.mbt:35)`, `parse_args (cli.mbt:65)`, `run_cli (cli.mbt:225)`, `brace_block_end (flow.mbt:309)`, `indent_block_end (flow.mbt:345)`, `branch_header (flow.mbt:364)`, `else_header (flow.mbt:415)`, `type_safe_lines (flow.mbt:526)`, `call_args_from (taint.mbt:298)`, `body_end (interproc.mbt:112)`, `args_after_paren (interproc.mbt:598)`, `computed_call (interproc.mbt:614)`, `build_summary (interproc.mbt:637)`, `flow_findings (flow_wbtest.mbt:2)`, `dispatch_findings (dispatch_wbtest.mbt:2)`, `scan_project (interproc_wbtest.mbt:2)`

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
LunaFlow analyze local/checkmoonbit@latest --funnel
```

The findings tables above are bounded, so this report may not carry every finding. The ones it does not carry are in the `_findings.jsonl` sidecar beside this file -- one JSON object per finding, with the family, the severity, the function, the file, the line, the scope, the message, the method, the confidence, and the cluster key (`cluster_message`, `cluster_evidence`, `cluster_id`, `cluster_size`). The sidecar holds EVERY finding the report rendered, so nothing is lost to the bound.

### 10.1 Which code the findings are about

A module's tree can hold a copy of somebody else's code: the toolchain writes a module's vendored dependencies into `.mooncakes`, `moon fetch` writes the modules it fetched into `.repos`, and a project may keep its own checked-in copy under `.ref` -- `riantr/moonbit_openssl` keeps `moonbitlang/core` there, and that directory carries its own `moon.mod`. A finding is the **project's** when its file is not under one of those directories and is not a test file, a **test's** when it is the module's own `*_test.mbt` / `*_wbtest.mbt`, and a **dependency's** when it is under one of those directories. The rule is the FIRST segment of the path, so `md/digest.mbt` is the project's and `md/vendor/digest.mbt` is too; tests are a separate scope so their assertions do not inflate the project total.

| Scope | Findings |
| --- | ---: |
| project | 46 |
| test | 0 |
| dependency | 0 |
| **total** | 46 |

Test-scope findings excluded from the tables above (the default; pass `--include-tests` to include them): **3**.

| Family | Project findings | Test findings | Dependency findings | Total |
| --- | ---: | ---: | ---: | ---: |
| TAINT-INDEX | 17 | 0 | 0 | 17 |
| INDEX-OOB | 12 | 0 | 0 | 12 |
| INTEGER-OVERFLOW | 11 | 0 | 0 | 11 |
| BUDGET-EXCEEDED | 6 | 0 | 0 | 6 |

The counts are the DISTINCT findings -- a finding two layers both reported is one row, exactly as the sidecar has it -- and they are the whole set the tables above rendered, not a sample of it.

Each finding's `_findings.jsonl` row also carries `entry`: where the claim entered -- `public_entry` (a `pub` function run as an entry point), `test_entry` (a function in a test file), or `standalone_synthesized` (a private helper entered on its own with synthesized parameters). A dynamic claim witnessed only through a standalone synthesized entry is reported as undecided, not certain.

The same row carries `precondition` (what the entry assumes about callers: `no precondition stated here; the callers are not modelled` for a standalone synthesized entry, `public entry: callers are not modelled` for a public entry, and empty otherwise), `modality` (one word per row: `witnessed` for a violation a concrete execution observed, `proven` for a claim decided statically, `may` for a claim over the modelled input space), and `range` (the modelled interval or observed value the evidence names, such as `observed index -1 (modelled); array length unknown`, or empty when the family carries no interval).

Each row also carries the cluster key of section 0: `cluster_message`, `cluster_evidence`, `cluster_id` (the `Cluster` column there) and `cluster_size` (the number of findings in that cluster across every scope).
Full method description, comparison with Frama-C/TIS, Joern, CodeQL, SVF and Soot, and the acceptance tests are in `docs/design.md`.
