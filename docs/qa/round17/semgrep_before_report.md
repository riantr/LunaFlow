# LunaFlow analysis report — local/module@0.0.0

> Trace-driven (dynamic-first) control-flow, data-flow, value-range and slicing analysis for a mooncakes.io module.

## 0. Finding clusters

Every distinct finding (the same set as section 10.1 and the `_findings.jsonl` sidecar), grouped by the rule, the stable reason code, the message shape and the evidence shape. This is the shape of the finding set in one place; the detail is in the sections below. Each row's `Cluster` id is the `cluster_id` on every `_findings.jsonl` row, and the row's `cluster_message`, `cluster_evidence` and `cluster_size` (the cluster's total across all scopes) are there too, so the table and the sidecar join row by row. Project and test findings are in the first table; dependency findings are listed separately.

None of the 24 findings is a `BUDGET-EXCEEDED` coverage report (the per-function step budget is `max_steps=2000`). The budgets in force are `max_steps=2000` per function, `max_depth=6` recursion depth, and `400000` steps per package (0 package(s) stopped by budget).

### 0.1 Project and test findings (24)

The table holds 24 distinct row(s); the `_findings.jsonl` sidecar holds 24 row(s) across all scopes; the packages reported 776 observation(s) before de-duplication.

| Cluster | Rule | Reason code | Message shape | Evidence shape | Project | Test | Total |
| --- | --- | --- | --- | --- | ---: | ---: | ---: |
| C1 | INDEX-OOB | INDEX-OOB.may-out-of-bounds | index may be out of bounds on some inputs | index [-N,N] vs length [N,N] | 5 | 0 | 5 |
| C2 | INTEGER-OVERFLOW | INTEGER-OVERFLOW.may-overflow | the result may leave the range of its integer type, and MoonBit wraps it silently | result [-N,N] vs type [-N,N] | 5 | 0 | 5 |
| C3 | TAINT-INDEX | TAINT-INDEX.unwitnessed | tainted value reaches an array index / buffer offset | synthesized input; parameter array (length as modelled, observed index negative) | 4 | 0 | 4 |
| C4 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | actual[[-N,N]] | 4 | 0 | 4 |
| C5 | INDEX-OOB | INDEX-OOB.may-out-of-bounds | index may be out of bounds on some inputs | index [N,N] vs length [N,N] | 2 | 0 | 2 |
| C6 | TAINT-INDEX | TAINT-INDEX.unwitnessed | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | synthesized input | 2 | 0 | 2 |
| C7 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | actual[[N,N]] | 1 | 0 | 1 |
| C8 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | pattern[[-N,N]] | 1 | 0 | 1 |

### 0.2 Dependency findings (0)

_No dependency findings._


## 1. Acquisition and version pinning

| Item | Value |
| --- | --- |
| Requested coordinate | `local/module` |
| Resolved version | `0.0.0` |
| Analyzer | LunaFlow 0.1.55 |
| Analyzer command | `D:\src\MiniMax\Projects\MoonBit\moonbit_LunaFlow\_build\native\debug\build\src\cli\cli.exe analyze --dir D:\src\WorkBuddy\moonbit_Semgrep --out D:\src\MiniMax\Projects\MoonBit\moonbit_LunaFlow\_build\qa\r17-moonbit_Semgrep --funnel --metrics` |
| Source tree digest | `1025faa326d88684` (poly60 over the parsed paths and lines) |
| Per-function step budget | `max_steps=2000` |
| Recursion depth budget | `max_depth=6` |
| Per-package step budget | `400000` steps |
| Pinning strategy | explicit local directory without moon.mod |
| Source root | `D:\src\WorkBuddy\moonbit_Semgrep` |
| Declared target | `` |
| Direct dependencies | (none) |

## 2. Ingestion statistics

| Metric | Value |
| --- | --- |
| Source files parsed | 12 |
| Functions extracted | 93 |
| Statements understood | 923 |
| Statements unsupported | 2 |
| Frontend coverage | 99.7% |
| Parse issues | 0 |
| CFG functions | 78 of 78 — every function |
| Budget-undecided functions | 0: (none) |
| Trace events | 30182 |
| Interpreted steps | 6826 |
| Observed functions | 78 |
| Entry selection | every function was entered, PACKAGE BY PACKAGE: each of the 2 packages had its own step budget for the WHOLE package (400000 steps) and none of them was reached; 78 functions were entered |

### 2.1 The packages

The scan ran package by package, and each package was a run of its own with its own step budget. The table says what each one cost. The `Finding observations` column counts every finding the package's executions reported, BEFORE de-duplication across trials and layers -- it is a measure of how much the scan observed, not the number of distinct findings. The distinct count is the family table (§5.11 / §10.1) and the `_findings.jsonl` sidecar; the two are different quantities and are not comparable.

| Package | Functions entered | Functions skipped | Steps | Trace events | Finding observations | Its own package step budget |
| --- | --- | --- | --- | --- | --- | --- |
| `moonbit-semgrep/cmd/main` | 1 | 0 | 2 | 7 | 0 | not reached |
| `moonbit-semgrep` | 77 | 0 | 6824 | 30175 | 776 | not reached |

| Wall time (analyzer) | 99 ms |
| Selected level | L3 (funnel: L1 → L2 → L3) |

### 2.2 Coverage and analysis state

| Item | Value |
| --- | --- |
| Coverage complete | **no** |
| CFG functions covered | 78 of 78 |
| Functions with unsupported statements or expressions | 24 |
| Analysis-state rows (BUDGET-EXCEEDED + UNSUPPORTED) | 0 (BUDGET-EXCEEDED 0, UNSUPPORTED 0) |
| Findings after excluding analysis state | 24 of 24 |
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
  L1["L1 concrete: 6 findings"]:::l1
  L2["L2 abstract: 18 findings, 14 new"]:::l2
  L3["L3 contracts: 0 proved / 0 failed / 0 unknown"]:::l3
  L1 -->|"dedup, escalate"| L2
  L2 -->|"critical functions"| L3
```

| Level | Checks | New vs previous | Functions / VCs | Note |
| --- | --- | --- | --- | --- |
| L1 concrete | 6 findings | — | 78 functions | observed facts |
| L2 abstract | 18 findings | 14 | 78 functions, 19397 steps | exhaustive over the input abstraction |
| L3 contracts | 0 VCs | 0 failed, 0 unknown | 4 critical functions | specs required |

### 3.3 Escalation and specification gaps

Escalated functions (have at least one L1/L2 finding or a contract): `match_children`, `line_at`, `line_offset`, `scan_taint`

Functions escalated without any contract (spec gap at L3): `match_children (moonbit-semgrep/ast.mbt:297)`, `scan_taint (moonbit-semgrep/taint.mbt:78)`, `line_at (moonbit-semgrep/engine.mbt:367)`, `line_offset (moonbit-semgrep/engine.mbt:380)`

## 4. Control-flow analysis

CFG nodes are built from the parsed statement tree; execution paths come from the concrete-execution trace engine. Dead/unreachable detection is static; path coverage and budget findings are dynamic. See `docs/design.md` §5 for the mapping rules.

### 4.1 CFG diagrams (top 8 by cyclomatic complexity)

#### `parse_args` (moonbit-semgrep/cli.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry parse_args"]):::entryNode
  n1(["exit"]):::exitNode
  n2["let options = default_cli()"]:::stmtNode
  n3["let mut positional = false"]:::stmtNode
  n4["let mut i = 0"]:::stmtNode
  n5{{"while (i #lt; args.length())"}}:::loopNode
  n6["let arg = args[i]"]:::stmtNode
  n7["i = i + 1"]:::stmtNode
  n8{"if positional"}:::branchNode
  n9["options.targets.push(arg)"]:::stmtNode
  n10["continue"]:::stmtNode
  n11("merge"):::mergeNode
  n12{"if (arg == #quot;--#quot;)"}:::branchNode
  n13["positional = true"]:::stmtNode
  n14{"if (arg == #quot;--json#quot;)"}:::branchNode
  n15["options.output = json"]:::stmtNode
  n16{"if (arg == #quot;--sarif#quot;)"}:::branchNode
  n17["options.output = sarif"]:::stmtNode
  n18{"if (arg == #quot;--error#quot;)"}:::branchNode
  n19["options.error_on_findings = true"]:::stmtNode
  n20{"if ((arg == #quot;--quiet#quot;) &#124;&#124; (arg == #quot;-q#quot;))"}:::branchNode
  n21["options.quiet = true"]:::stmtNode
  n22{"if (arg == #quot;--validate#quot;)"}:::branchNode
  n23["options.validate = true"]:::stmtNode
  n24{"if ((arg == #quot;--version#quot;) &#124;&#124; (arg == #quot;-V#quot;))"}:::branchNode
  n25["options.targets.push(--version)"]:::stmtNode
  n26{"if ((arg == #quot;--help#quot;) &#124;&#124; (arg == #quot;-h#quot;))"}:::branchNode
  n27["options.targets.push(--help)"]:::stmtNode
  n28{"if ((((arg == #quot;--config#quot;) &#124;&#124; (arg == #quot;-c#quot;)) &#124;&#124; ..."}:::branchNode
  n29{"if (i #gt;= args.length())"}:::branchNode
  n30["raise InvalidArguments(arg +  requires a value)"]:::stmtNode
  n31("merge"):::mergeNode
  n32["let value = args[i]"]:::stmtNode
  n33["i = i + 1"]:::stmtNode
  n34{"if (arg == #quot;--include#quot;)"}:::branchNode
  n35["options.include_globs.push(value)"]:::stmtNode
  n36{"if (arg == #quot;--exclude#quot;)"}:::branchNode
  n37["options.exclude_globs.push(value)"]:::stmtNode
  n38["options.configs.push(value)"]:::stmtNode
  n39("merge"):::mergeNode
  n40("merge"):::mergeNode
  n41{"if arg.has_prefix(#quot;--config=#quot;)"}:::branchNode
  n42["options.configs.push(arg[--config=.length() :].to_owned())"]:::stmtNode
  n43{"if (arg.has_prefix(#quot;-c#quot;) && (arg.length() #gt; 2))"}:::branchNode
  n44["options.configs.push(arg[2 :].to_owned())"]:::stmtNode
  n45{"if arg.has_prefix(#quot;--include=#quot;)"}:::branchNode
  n46["options.include_globs.push(arg[--include=.length() :].to_owned())"]:::stmtNode
  n47{"if arg.has_prefix(#quot;--exclude=#quot;)"}:::branchNode
  n48["options.exclude_globs.push(arg[--exclude=.length() :].to_owned())"]:::stmtNode
  n49{"if ((((arg == #quot;--metrics=off#quot;) &#124;&#124; (arg == #quot;--no-git-ignore#quo..."}:::branchNode
  n50["()"]:::stmtNode
  n51{"if (((arg.has_prefix(#quot;--jobs=#quot;) &#124;&#124; arg.has_prefix(#quot;--timeout=#..."}:::branchNode
  n52["()"]:::stmtNode
  n53{"if arg.has_prefix(#quot;-#quot;)"}:::branchNode
  n54["raise InvalidArguments(unknown option:  + arg)"]:::stmtNode
  n55["options.targets.push(arg)"]:::stmtNode
  n56("merge"):::mergeNode
  n57("merge"):::mergeNode
  n58("merge"):::mergeNode
  n59("merge"):::mergeNode
  n60("merge"):::mergeNode
  n61("merge"):::mergeNode
  n62("merge"):::mergeNode
  n63("merge"):::mergeNode
  n64("merge"):::mergeNode
  n65("merge"):::mergeNode
  n66("merge"):::mergeNode
  n67("merge"):::mergeNode
  n68("merge"):::mergeNode
  n69("merge"):::mergeNode
  n70("merge"):::mergeNode
  n71("merge"):::mergeNode
  n72("after-loop"):::mergeNode
  n73["options"]:::stmtNode
  n0 --> n2
  n2 --> n3
  n3 --> n4
  n4 --> n5
  n6 --> n7
  n7 --> n8
  n9 --> n10
  n8 -->|true| n9
  n8 -->|false| n11
  n11 --> n12
  n29 -->|true| n30
  n30 --> n31
  n29 -->|false| n31
  n31 --> n32
  n32 --> n33
  n33 --> n34
  n36 -->|true| n37
  n36 -->|false| n38
  n37 --> n39
  n38 --> n39
  n34 -->|true| n35
  n34 -->|false| n36
  n35 --> n40
  n39 --> n40
  n53 -->|true| n54
  n53 -->|false| n55
  n54 --> n56
  n55 --> n56
  n51 -->|true| n52
  n51 -->|false| n53
  n52 --> n57
  n56 --> n57
  n49 -->|true| n50
  n49 -->|false| n51
  n50 --> n58
  n57 --> n58
  n47 -->|true| n48
  n47 -->|false| n49
  n48 --> n59
  n58 --> n59
  n45 -->|true| n46
  n45 -->|false| n47
  n46 --> n60
  n59 --> n60
  n43 -->|true| n44
  n43 -->|false| n45
  n44 --> n61
  n60 --> n61
  n41 -->|true| n42
  n41 -->|false| n43
  n42 --> n62
  n61 --> n62
  n28 -->|true| n29
  n28 -->|false| n41
  n40 --> n63
  n62 --> n63
  n26 -->|true| n27
  n26 -->|false| n28
  n27 --> n64
  n63 --> n64
  n24 -->|true| n25
  n24 -->|false| n26
  n25 --> n65
  n64 --> n65
  n22 -->|true| n23
  n22 -->|false| n24
  n23 --> n66
  n65 --> n66
  n20 -->|true| n21
  n20 -->|false| n22
  n21 --> n67
  n66 --> n67
  n18 -->|true| n19
  n18 -->|false| n20
  n19 --> n68
  n67 --> n68
  n16 -->|true| n17
  n16 -->|false| n18
  n17 --> n69
  n68 --> n69
  n14 -->|true| n15
  n14 -->|false| n16
  n15 --> n70
  n69 --> n70
  n12 -->|true| n13
  n12 -->|false| n14
  n13 --> n71
  n70 --> n71
  n5 -->|true| n6
  n71 -.->|back| n5
  n5 -->|false| n72
  n72 --> n73
  n73 --> n1
```

Observed path (trial 0, first 11 events): `call@29` -> `def@29` -> `def@30` -> `def@31` -> `cond@32` -> `def@28` -> `call@29` -> `def@29` -> `def@30` -> `def@31` -> `cond@32`

#### `scan_taint` (moonbit-semgrep/taint.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry scan_taint"]):::entryNode
  n1(["exit"]):::exitNode
  n2{"if nodes.is_empty()"}:::branchNode
  n3["return []"]:::stmtNode
  n4("merge"):::mergeNode
  n5["let root = nodes[0]"]:::stmtNode
  n6["let tainted : Array[SNode] =[]"]:::stmtNode
  n7["let variables : Map[String, Bool] = Map([])"]:::stmtNode
  n8{{"for node in nodes"}}:::loopNode
  n9{{"for pattern in config.sources"}}:::loopNode
  n10{"if !eval_pattern(pattern, node, root, Map([])).is_empty()"}:::branchNode
  n11["tainted.push(node)"]:::stmtNode
  n12["break"]:::stmtNode
  n13("merge"):::mergeNode
  n14("after-loop"):::mergeNode
  n15("after-loop"):::mergeNode
  n16["let sanitizers : Array[SNode] =[]"]:::stmtNode
  n17{{"for node in nodes"}}:::loopNode
  n18{"if config.sanitizers.any(fn-literal)"}:::branchNode
  n19["sanitizers.push(node)"]:::stmtNode
  n20("merge"):::mergeNode
  n21("after-loop"):::mergeNode
  n22["let mut round = 0"]:::stmtNode
  n23{{"while (round #lt; 8)"}}:::loopNode
  n24["let mut changed = false"]:::stmtNode
  n25{{"for node in nodes"}}:::loopNode
  n26{"match assignment_parts(node)"}:::branchNode
  n27["let right_tainted = overlaps_taint(right, tainted) &#124;&#124; expression_uses_taint(r..."]:::stmtNode
  n28["let sanitized = sanitizers.any(fn(clean) { overlaps_taint(right,[clean])})"]:::stmtNode
  n29{"if (right_tainted && !sanitized)"}:::branchNode
  n30{"if !tainted.any(fn-literal)"}:::branchNode
  n31["tainted.push(left)"]:::stmtNode
  n32["changed = true"]:::stmtNode
  n33("merge"):::mergeNode
  n34{"if (left.kind == #quot;identifier#quot;)"}:::branchNode
  n35["let key = function_scope(left) + : + left.text"]:::stmtNode
  n36["let already_tainted = match variables.get(key) { Some(value) =#gt; value None =#gt; false}"]:::stmtNode
  n37{"if !already_tainted"}:::branchNode
  n38["variables[key] = true"]:::stmtNode
  n39["changed = true"]:::stmtNode
  n40("merge"):::mergeNode
  n41("merge"):::mergeNode
  n42{"if (left.kind == #quot;identifier#quot;)"}:::branchNode
  n43["let key = function_scope(left) + : + left.text"]:::stmtNode
  n44{"if (variables.get(key) is Some(true))"}:::branchNode
  n45["variables[key] = false"]:::stmtNode
  n46["changed = true"]:::stmtNode
  n47("merge"):::mergeNode
  n48["let remaining = tainted.filter(fn(item) { item.start != left.start &#124;&#124; item.en..."]:::stmtNode
  n49{"if (remaining.length() != tainted.length())"}:::branchNode
  n50["tainted.clear()"]:::stmtNode
  n51["append_all(tainted, remaining)"]:::stmtNode
  n52["changed = true"]:::stmtNode
  n53("merge"):::mergeNode
  n54("merge"):::mergeNode
  n55("merge"):::mergeNode
  n56["()"]:::stmtNode
  n57("merge"):::mergeNode
  n58("after-loop"):::mergeNode
  n59{"if !changed"}:::branchNode
  n60["break"]:::stmtNode
  n61("merge"):::mergeNode
  n62["round = round + 1"]:::stmtNode
  n63("after-loop"):::mergeNode
  n64["let results : Array[(SNode, MatchResult)] =[]"]:::stmtNode
  n65{{"for sink in nodes"}}:::loopNode
  n66{"if (!overlaps_taint(sink, tainted) && !expression_uses_taint(sink, variables))"}:::branchNode
  n67["continue"]:::stmtNode
  n68("merge"):::mergeNode
  n69{{"for pattern in config.sinks"}}:::loopNode
  n70["let bindings = eval_pattern(pattern, sink, root, Map([]))"]:::stmtNode
  n71{"if bindings.is_empty()"}:::branchNode
  n72["continue"]:::stmtNode
  n73("merge"):::mergeNode
  n74{"match find_item(tainted, fn-literal)"}:::branchNode
  n75{{"for result in bindings"}}:::loopNode
  n76["results.push((sink, result))"]:::stmtNode
  n77("after-loop"):::mergeNode
  n78["break"]:::stmtNode
  n79["()"]:::stmtNode
  n80("merge"):::mergeNode
  n81("after-loop"):::mergeNode
  n82("after-loop"):::mergeNode
  n83["nobreak {()}"]:::stmtNode
  n84["results"]:::stmtNode
  n0 --> n2
  n3 --> n1
  n2 -->|true| n3
  n2 -->|false| n4
  n4 --> n5
  n5 --> n6
  n6 --> n7
  n7 --> n8
  n11 --> n12
  n10 -->|true| n11
  n10 -->|false| n13
  n9 -->|true| n10
  n13 -.->|back| n9
  n9 -->|false| n14
  n8 -->|true| n9
  n8 -.->|back| n8
  n8 -->|false| n15
  n15 --> n16
  n16 --> n17
  n18 -->|true| n19
  n19 --> n20
  n18 -->|false| n20
  n17 -->|true| n18
  n20 -.->|back| n17
  n17 -->|false| n21
  n21 --> n22
  n22 --> n23
  n24 --> n25
  n27 --> n28
  n28 --> n29
  n31 --> n32
  n30 -->|true| n31
  n32 --> n33
  n30 -->|false| n33
  n33 --> n34
  n35 --> n36
  n36 --> n37
  n38 --> n39
  n37 -->|true| n38
  n39 --> n40
  n37 -->|false| n40
  n34 -->|true| n35
  n40 --> n41
  n34 -->|false| n41
  n43 --> n44
  n45 --> n46
  n44 -->|true| n45
  n46 --> n47
  n44 -->|false| n47
  n47 --> n48
  n48 --> n49
  n50 --> n51
  n51 --> n52
  n49 -->|true| n50
  n52 --> n53
  n49 -->|false| n53
  n42 -->|true| n43
  n53 --> n54
  n42 -->|false| n54
  n29 -->|true| n30
  n29 -->|false| n42
  n41 --> n55
  n54 --> n55
  n26 -->|true| n27
  n26 -->|true| n56
  n55 --> n57
  n56 --> n57
  n25 -->|true| n26
  n57 -.->|back| n25
  n25 -->|false| n58
  n58 --> n59
  n59 -->|true| n60
  n59 -->|false| n61
  n61 --> n62
  n23 -->|true| n24
  n62 -.->|back| n23
  n23 -->|false| n63
  n63 --> n64
  n64 --> n65
  n66 -->|true| n67
  n66 -->|false| n68
  n68 --> n69
  n70 --> n71
  n71 -->|true| n72
  n71 -->|false| n73
  n73 --> n74
  n75 -->|true| n76
  n76 -.->|back| n75
  n75 -->|false| n77
  n77 --> n78
  n74 -->|true| n75
  n74 -->|true| n79
  n79 --> n80
  n69 -->|true| n70
  n80 -.->|back| n69
  n69 -->|false| n81
  n65 -->|true| n66
  n65 -.->|back| n65
  n65 -->|false| n82
  n82 --> n83
  n83 --> n84
  n84 --> n1
```

Observed path (trial 0, first 4 events): `call@82` -> `cond@82` -> `ret@83` -> `def@78`

#### `eval_pattern` (moonbit-semgrep/engine.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry eval_pattern"]):::entryNode
  n1(["exit"]):::exitNode
  n2{"match pattern"}:::branchNode
  n3["match parse_pattern(code, language_of_node(root)) { None =#gt;[] Some(parsed) =#gt; { l..."]:::stmtNode
  n4["let bindings = initial.copy()"]:::stmtNode
  n5{"if regex_matches(regex, node.text)"}:::branchNode
  n6["[bindings]"]:::stmtNode
  n7["[]"]:::stmtNode
  n8("merge"):::mergeNode
  n9["let results : Array[MatchResult] =[]"]:::stmtNode
  n10{{"for child in patterns"}}:::loopNode
  n11["append_all(results, eval_pattern(child, node, root, initial))"]:::stmtNode
  n12("after-loop"):::mergeNode
  n13["results"]:::stmtNode
  n14{"if patterns.is_empty()"}:::branchNode
  n15["return []"]:::stmtNode
  n16("merge"):::mergeNode
  n17["let mut results : Array[MatchResult] =[initial]"]:::stmtNode
  n18{{"for child in patterns"}}:::loopNode
  n19["let next : Array[MatchResult] =[]"]:::stmtNode
  n20{{"for bindings in results"}}:::loopNode
  n21["append_all(next, eval_pattern(child, node, root, bindings))"]:::stmtNode
  n22("after-loop"):::mergeNode
  n23["results = next"]:::stmtNode
  n24{"if results.is_empty()"}:::branchNode
  n25["break"]:::stmtNode
  n26("merge"):::mergeNode
  n27("after-loop"):::mergeNode
  n28["results"]:::stmtNode
  n29["if eval_pattern(child, node, root, initial.copy()).is_empty() {[initial]} else {[]}"]:::stmtNode
  n30["let results : Array[MatchResult] =[]"]:::stmtNode
  n31{{"for parent in ancestors(node)"}}:::loopNode
  n32["append_all(results, eval_pattern(child, parent, root, initial.copy()))"]:::stmtNode
  n33("after-loop"):::mergeNode
  n34["results"]:::stmtNode
  n35["let mut found = false"]:::stmtNode
  n36{{"for parent in ancestors(node)"}}:::loopNode
  n37{"if !eval_pattern(child, parent, root, initial.copy()).is_empty()"}:::branchNode
  n38["found = true"]:::stmtNode
  n39["break"]:::stmtNode
  n40("merge"):::mergeNode
  n41("after-loop"):::mergeNode
  n42{"if found"}:::branchNode
  n43["[]"]:::stmtNode
  n44["[initial]"]:::stmtNode
  n45("merge"):::mergeNode
  n46["match initial.get(name) { None =#gt;[] Some(value) =#gt; if regex_matches(regex, value...."]:::stmtNode
  n47["match initial.get(name) { None =#gt;[] Some(value) =#gt; match parse_pattern(child_text..."]:::stmtNode
  n48["if code.has_prefix($) { match initial.get(code[1 :].to_owned()) { Some(value) =#gt; { l..."]:::stmtNode
  n49["eval_pattern(child, node, root, initial)"]:::stmtNode
  n50("merge"):::mergeNode
  n0 --> n2
  n2 -->|true| n3
  n4 --> n5
  n5 -->|true| n6
  n5 -->|false| n7
  n6 --> n8
  n7 --> n8
  n2 -->|true| n4
  n9 --> n10
  n10 -->|true| n11
  n11 -.->|back| n10
  n10 -->|false| n12
  n12 --> n13
  n2 -->|true| n9
  n15 --> n1
  n14 -->|true| n15
  n14 -->|false| n16
  n16 --> n17
  n17 --> n18
  n19 --> n20
  n20 -->|true| n21
  n21 -.->|back| n20
  n20 -->|false| n22
  n22 --> n23
  n23 --> n24
  n24 -->|true| n25
  n24 -->|false| n26
  n18 -->|true| n19
  n26 -.->|back| n18
  n18 -->|false| n27
  n27 --> n28
  n2 -->|true| n14
  n2 -->|true| n29
  n30 --> n31
  n31 -->|true| n32
  n32 -.->|back| n31
  n31 -->|false| n33
  n33 --> n34
  n2 -->|true| n30
  n35 --> n36
  n38 --> n39
  n37 -->|true| n38
  n37 -->|false| n40
  n36 -->|true| n37
  n40 -.->|back| n36
  n36 -->|false| n41
  n41 --> n42
  n42 -->|true| n43
  n42 -->|false| n44
  n43 --> n45
  n44 --> n45
  n2 -->|true| n35
  n2 -->|true| n46
  n2 -->|true| n47
  n2 -->|true| n48
  n2 -->|true| n49
  n3 --> n50
  n8 --> n50
  n13 --> n50
  n28 --> n50
  n29 --> n50
  n34 --> n50
  n45 --> n50
  n46 --> n50
  n47 --> n50
  n48 --> n50
  n49 --> n50
  n50 --> n1
```

Observed path (trial 0, first 14 events): `call@34` -> `call@34` -> `def@37` -> `call@38` -> `cond@38` -> `def@46` -> `call@47` -> `cond@47` -> `def@54` -> `gap@55` -> `call@61` -> `cond@61` -> `ret@62` -> `def@26`

#### `parse_mapping` (moonbit-semgrep/yaml_rules.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry parse_mapping"]):::entryNode
  n1(["exit"]):::exitNode
  n2["let parts : Array[Pattern] =[]"]:::stmtNode
  n3{{"for entry in map"}}:::loopNode
  n4{"match entry.0"}:::branchNode
  n5["parts.push(Code(yaml_string(entry.1, pattern)))"]:::stmtNode
  n6["parts.push(Regex(yaml_string(entry.1, pattern-regex)))"]:::stmtNode
  n7["parts.push(Either(parse_patterns(entry.1)))"]:::stmtNode
  n8["parts.push(And(parse_patterns(entry.1)))"]:::stmtNode
  n9["parts.push(Not(parse_form(entry.1)))"]:::stmtNode
  n10["parts.push(Inside(parse_form(entry.1)))"]:::stmtNode
  n11["parts.push(NotInside(parse_form(entry.1)))"]:::stmtNode
  n12["let name = yaml_string(entry.1, focus-metavariable)"]:::stmtNode
  n13["parts.push(Focus(Code($ + name)))"]:::stmtNode
  n14["let regex_map = match entry.1 { @yaml.Map(m) =#gt; m _ =#gt; raise InvalidRule(metavari..."]:::stmtNode
  n15["let name = optional_string(regex_map, metavariable, )"]:::stmtNode
  n16["let regex = optional_string(regex_map, regex, )"]:::stmtNode
  n17{"if ((name == #quot;#quot;) &#124;&#124; (regex == #quot;#quot;))"}:::branchNode
  n18["raise InvalidRule( metavariable-regex requires metavariable and regex,)"]:::stmtNode
  n19("merge"):::mergeNode
  n20["parts.push(MetavariableRegex(name, regex))"]:::stmtNode
  n21["let pattern_map = match entry.1 { @yaml.Map(m) =#gt; m _ =#gt; raise InvalidRule(metava..."]:::stmtNode
  n22["let name = optional_string(pattern_map, metavariable, )"]:::stmtNode
  n23{"if (name == #quot;#quot;)"}:::branchNode
  n24["raise InvalidRule(metavariable-pattern requires metavariable)"]:::stmtNode
  n25("merge"):::mergeNode
  n26["parts.push(MetavariablePattern(name, parse_mapping(pattern_map)))"]:::stmtNode
  n27["()"]:::stmtNode
  n28("merge"):::mergeNode
  n29("after-loop"):::mergeNode
  n30{"if parts.is_empty()"}:::branchNode
  n31["raise InvalidRule(unsupported or empty pattern mapping)"]:::stmtNode
  n32("merge"):::mergeNode
  n33{"if (parts.length() == 1)"}:::branchNode
  n34["parts[0]"]:::stmtNode
  n35["And(parts)"]:::stmtNode
  n36("merge"):::mergeNode
  n0 --> n2
  n2 --> n3
  n4 -->|true| n5
  n4 -->|true| n6
  n4 -->|true| n7
  n4 -->|true| n8
  n4 -->|true| n9
  n4 -->|true| n10
  n4 -->|true| n11
  n12 --> n13
  n4 -->|true| n12
  n14 --> n15
  n15 --> n16
  n16 --> n17
  n17 -->|true| n18
  n18 --> n19
  n17 -->|false| n19
  n19 --> n20
  n4 -->|true| n14
  n21 --> n22
  n22 --> n23
  n23 -->|true| n24
  n24 --> n25
  n23 -->|false| n25
  n25 --> n26
  n4 -->|true| n21
  n4 -->|true| n27
  n5 --> n28
  n6 --> n28
  n7 --> n28
  n8 --> n28
  n9 --> n28
  n10 --> n28
  n11 --> n28
  n13 --> n28
  n20 --> n28
  n26 --> n28
  n27 --> n28
  n3 -->|true| n4
  n28 -.->|back| n3
  n3 -->|false| n29
  n29 --> n30
  n30 -->|true| n31
  n31 --> n32
  n30 -->|false| n32
  n32 --> n33
  n33 -->|true| n34
  n33 -->|false| n35
  n34 --> n36
  n35 --> n36
  n36 --> n1
```

Observed path (trial 0, first 21 events): `def@130` -> `gap@131` -> `call@173` -> `cond@173` -> `call@174` -> `def@130` -> `gap@131` -> `call@173` -> `cond@173` -> `call@174` -> `def@130` -> `gap@131` -> `call@173` -> `cond@173` -> `call@174` -> `def@129` -> `def@130` -> `gap@131` -> `call@173` -> `cond@173` -> `call@174`

#### `match_children` (moonbit-semgrep/ast.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry match_children"]):::entryNode
  n1(["exit"]):::exitNode
  n2{"if (pi #gt;= pattern.length())"}:::branchNode
  n3["return (ai #gt;= actual.length())"]:::stmtNode
  n4("merge"):::mergeNode
  n5["let p = pattern[pi]"]:::stmtNode
  n6{"if ((p.kind == #quot;identifier#quot;) && p.text.has_prefix(#quot;__sg_args_#quot;))"}:::branchNode
  n7["let name = p.text[__sg_args_.length() :].to_owned()"]:::stmtNode
  n8["let mut next = ai"]:::stmtNode
  n9{{"while (next #lt;= actual.length())"}}:::loopNode
  n10["let snapshot = bindings.copy()"]:::stmtNode
  n11{"if match_children(pattern, actual, (pi + 1), next, snapshot)"}:::branchNode
  n12["let start = if ai #lt; actual.length() { actual[ai].start} else if ai #gt; 0 { actual[a..."]:::stmtNode
  n13["let end = if next #gt; ai { actual[next - 1].end} else { start}"]:::stmtNode
  n14["let text = if next #gt; ai { source_text(actual[ai])[start : end].to_owned()} else { }"]:::stmtNode
  n15["snapshot[name] = { text, start, end,}"]:::stmtNode
  n16["bindings.clear()"]:::stmtNode
  n17{{"for entry in snapshot"}}:::loopNode
  n18["bindings[entry.0] = entry.1"]:::stmtNode
  n19("after-loop"):::mergeNode
  n20["return true"]:::stmtNode
  n21("merge"):::mergeNode
  n22["next = next + 1"]:::stmtNode
  n23("after-loop"):::mergeNode
  n24["return false"]:::stmtNode
  n25("merge"):::mergeNode
  n26{"if ((p.kind == #quot;identifier#quot;) && (p.text == #quot;__sg_ellipsis#quot;))"}:::branchNode
  n27{"if match_children(pattern, actual, (pi + 1), ai, bindings)"}:::branchNode
  n28["return true"]:::stmtNode
  n29("merge"):::mergeNode
  n30{"if (ai #lt; actual.length())"}:::branchNode
  n31["return match_children(pattern, actual, pi, (ai + 1), bindings)"]:::stmtNode
  n32("merge"):::mergeNode
  n33["return false"]:::stmtNode
  n34("merge"):::mergeNode
  n35{"if (ai #gt;= actual.length())"}:::branchNode
  n36["return false"]:::stmtNode
  n37("merge"):::mergeNode
  n38["let snapshot = bindings.copy()"]:::stmtNode
  n39{"if match_node(p, actual[ai], bindings)"}:::branchNode
  n40{"if match_children(pattern, actual, (pi + 1), (ai + 1), bindings)"}:::branchNode
  n41["return true"]:::stmtNode
  n42("merge"):::mergeNode
  n43("merge"):::mergeNode
  n44["bindings.clear()"]:::stmtNode
  n45{{"for entry in snapshot"}}:::loopNode
  n46["bindings[entry.0] = entry.1"]:::stmtNode
  n47("after-loop"):::mergeNode
  n48["false"]:::stmtNode
  n0 --> n2
  n3 --> n1
  n2 -->|true| n3
  n2 -->|false| n4
  n4 --> n5
  n5 --> n6
  n7 --> n8
  n8 --> n9
  n10 --> n11
  n12 --> n13
  n13 --> n14
  n14 --> n15
  n15 --> n16
  n16 --> n17
  n17 -->|true| n18
  n18 -.->|back| n17
  n17 -->|false| n19
  n19 --> n20
  n20 --> n1
  n11 -->|true| n12
  n11 -->|false| n21
  n21 --> n22
  n9 -->|true| n10
  n22 -.->|back| n9
  n9 -->|false| n23
  n23 --> n24
  n24 --> n1
  n6 -->|true| n7
  n6 -->|false| n25
  n25 --> n26
  n28 --> n1
  n27 -->|true| n28
  n27 -->|false| n29
  n29 --> n30
  n31 --> n1
  n30 -->|true| n31
  n30 -->|false| n32
  n32 --> n33
  n33 --> n1
  n26 -->|true| n27
  n26 -->|false| n34
  n34 --> n35
  n36 --> n1
  n35 -->|true| n36
  n35 -->|false| n37
  n37 --> n38
  n38 --> n39
  n41 --> n1
  n40 -->|true| n41
  n40 -->|false| n42
  n39 -->|true| n40
  n42 --> n43
  n39 -->|false| n43
  n43 --> n44
  n44 --> n45
  n45 -->|true| n46
  n46 -.->|back| n45
  n45 -->|false| n47
  n47 --> n48
  n48 --> n1
```

Observed path (trial 0, first 24 events): `cond@304` -> `index@307` -> `def@307` -> `call@308` -> `cond@308` -> `call@309` -> `def@309` -> `def@310` -> `cond@311` -> `def@312` -> `call@313` -> `cond@304` -> `ret@305` -> `cond@313` -> `def@334` -> `loop@311` -> `cond@311` -> `def@312` -> `call@313` -> `cond@304` -> `ret@305` -> `cond@313` -> `index@315` -> `def@314`

#### `run` (moonbit-semgrep/cli.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry run"]):::entryNode
  n1(["exit"]):::exitNode
  n2["let options = parse_args(args) catch { InvalidArguments(message) =#gt; { eprintln(moonb..."]:::stmtNode
  n3{"if (options.targets == [#quot;--version#quot;])"}:::branchNode
  n4["println(moonbit-semgrep 0.1.0 (MoonBit native))"]:::stmtNode
  n5["return 0"]:::stmtNode
  n6("merge"):::mergeNode
  n7{"if (options.targets == [#quot;--help#quot;])"}:::branchNode
  n8["println( moonbit-semgrep - Semgrep-compatible static analysis   + Usage: moonbit-semgre..."]:::stmtNode
  n9["return 0"]:::stmtNode
  n10("merge"):::mergeNode
  n11{"if options.configs.is_empty()"}:::branchNode
  n12["eprintln(moonbit-semgrep: --config is required)"]:::stmtNode
  n13["return 2"]:::stmtNode
  n14("merge"):::mergeNode
  n15["let rules = load_rules(options.configs) catch { InvalidRule(message) =#gt; { eprintln(m..."]:::stmtNode
  n16{"if options.validate"}:::branchNode
  n17["println( Configuration is valid -  + rules.length().to_string() +  rule(s),)"]:::stmtNode
  n18["return 0"]:::stmtNode
  n19("merge"):::mergeNode
  n20["let targets = if options.targets.is_empty() {[.]} else { options.targets}"]:::stmtNode
  n21["let findings = scan(rules, targets, options) catch { error =#gt; { eprintln(moonbit-sem..."]:::stmtNode
  n22{"if !options.quiet"}:::branchNode
  n23{"match options.output"}:::branchNode
  n24["println(format_json(findings))"]:::stmtNode
  n25["println(format_sarif(findings))"]:::stmtNode
  n26["println(format_text(findings))"]:::stmtNode
  n27("merge"):::mergeNode
  n28("merge"):::mergeNode
  n29{"if findings.is_empty()"}:::branchNode
  n30["0"]:::stmtNode
  n31{"if options.error_on_findings"}:::branchNode
  n32["1"]:::stmtNode
  n33["0"]:::stmtNode
  n34("merge"):::mergeNode
  n35("merge"):::mergeNode
  n0 --> n2
  n2 --> n3
  n4 --> n5
  n5 --> n1
  n3 -->|true| n4
  n3 -->|false| n6
  n6 --> n7
  n8 --> n9
  n9 --> n1
  n7 -->|true| n8
  n7 -->|false| n10
  n10 --> n11
  n12 --> n13
  n13 --> n1
  n11 -->|true| n12
  n11 -->|false| n14
  n14 --> n15
  n15 --> n16
  n17 --> n18
  n18 --> n1
  n16 -->|true| n17
  n16 -->|false| n19
  n19 --> n20
  n20 --> n21
  n21 --> n22
  n23 -->|true| n24
  n23 -->|true| n25
  n23 -->|true| n26
  n24 --> n27
  n25 --> n27
  n26 --> n27
  n22 -->|true| n23
  n27 --> n28
  n22 -->|false| n28
  n28 --> n29
  n31 -->|true| n32
  n31 -->|false| n33
  n32 --> n34
  n33 --> n34
  n29 -->|true| n30
  n29 -->|false| n31
  n30 --> n35
  n34 --> n35
  n35 --> n1
```

Observed path (trial 0, first 6 events): `call@228` -> `call@230` -> `call@231` -> `ret@234` -> `def@228` -> `def@227`

#### `Language::from_name` (moonbit-semgrep/types.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry Language::from_name"]):::entryNode
  n1(["exit"]):::exitNode
  n2{"match name.to_lower()"}:::branchNode
  n3["Python"]:::stmtNode
  n4["JavaScript"]:::stmtNode
  n5["TypeScript"]:::stmtNode
  n6["Java"]:::stmtNode
  n7["Go"]:::stmtNode
  n8["C"]:::stmtNode
  n9["Cpp"]:::stmtNode
  n10["Rust"]:::stmtNode
  n11["Regex"]:::stmtNode
  n12["raise"]:::stmtNode
  n13("merge"):::mergeNode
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
  n3 --> n13
  n4 --> n13
  n5 --> n13
  n6 --> n13
  n7 --> n13
  n8 --> n13
  n9 --> n13
  n10 --> n13
  n11 --> n13
  n12 --> n13
  n13 --> n1
```

Observed path (trial 0, first 2 events): `call@135` -> `def@134`

#### `language_value` (moonbit-semgrep/ast.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry language_value"]):::entryNode
  n1(["exit"]):::exitNode
  n2{"match language"}:::branchNode
  n3["@tree_sitter_python.language()"]:::stmtNode
  n4["@tree_sitter_javascript.language()"]:::stmtNode
  n5["@tree_sitter_typescript.language()"]:::stmtNode
  n6["@tree_sitter_java.language()"]:::stmtNode
  n7["@tree_sitter_go.language()"]:::stmtNode
  n8["@tree_sitter_c.language()"]:::stmtNode
  n9["@tree_sitter_cpp.language()"]:::stmtNode
  n10["@tree_sitter_rust.language()"]:::stmtNode
  n11["raise"]:::stmtNode
  n12("merge"):::mergeNode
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
  n3 --> n12
  n4 --> n12
  n5 --> n12
  n6 --> n12
  n7 --> n12
  n8 --> n12
  n9 --> n12
  n10 --> n12
  n11 --> n12
  n12 --> n1
```

Observed path (trial 0, first 24 events): `call@22` -> `call@23` -> `call@24` -> `call@25` -> `call@26` -> `call@27` -> `call@28` -> `call@29` -> `def@20` -> `call@22` -> `call@23` -> `call@24` -> `call@25` -> `call@26` -> `call@27` -> `call@28` -> `call@29` -> `call@22` -> `call@23` -> `call@24` -> `call@25` -> `call@26` -> `call@27` -> `call@28`

### 4.2 CFG findings

_No findings._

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
  t0["source: language"]:::src
  t1["source: node"]:::src
  t2["source: source"]:::src
  t3["source: field"]:::src
  t4["source: language"]:::src
  t5["start = ?"]:::step
  t6["end = ?"]:::step
  t7["children = ?"]:::step
  t8["source: node"]:::src
  t9["source: source"]:::src
  t10["source: field"]:::src
  t11["source: language"]:::src
  t12["start = ?"]:::step
  t13["end = ?"]:::step
  t14["children = ?"]:::step
  t15["source: node"]:::src
  t16["source: source"]:::src
  t17["source: field"]:::src
  t18["source: language"]:::src
  t19["start = ?"]:::step
  t20["end = ?"]:::step
  t21["children = ?"]:::step
  t22["source: node"]:::src
  t23["source: source"]:::src
  t24["source: field"]:::src
  t25["source: language"]:::src
  t26["start = ?"]:::step
  t27["end = ?"]:::step
  t28["children = ?"]:::step
  t29["source: node"]:::src
  t30["source: source"]:::src
  t31["source: field"]:::src
  t32["source: language"]:::src
  t33["start = ?"]:::step
  t34["end = ?"]:::step
  t35["children = ?"]:::step
  t36["source: node"]:::src
  t37["source: source"]:::src
  t38["source: field"]:::src
  t39["source: language"]:::src
  t1 -->|propagates| t5
  t1 -->|propagates| t6
  t1 -->|propagates| t7
  t8 -->|propagates| t12
  t8 -->|propagates| t13
  t8 -->|propagates| t14
  t15 -->|propagates| t19
  t15 -->|propagates| t20
  t15 -->|propagates| t21
  t22 -->|propagates| t26
  t22 -->|propagates| t27
  t22 -->|propagates| t28
  t29 -->|propagates| t33
  t29 -->|propagates| t34
  t29 -->|propagates| t35
```

### 5.1 Taint sinks

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| TAINT-INDEX | warning | unknown | match_children | moonbit-semgrep/ast.mbt:307 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | match_children | moonbit-semgrep/ast.mbt:315 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | match_children | moonbit-semgrep/ast.mbt:321 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | match_children | moonbit-semgrep/ast.mbt:323 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | warning | unknown | line_at | moonbit-semgrep/engine.mbt:371 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | warning | unknown | line_offset | moonbit-semgrep/engine.mbt:384 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |

### 5.2 L2 abstract findings (may-analysis)

Abstract interpretation joins all paths and widens loops, so these alarms are *may* properties: a hit means the abstract state cannot exclude the defect, not that a concrete input was observed. Three rules keep the may-analysis from crying wolf. A branch that is unreachable in ONE iteration of a loop is not reported, because the loop's state changes between the iterations. A tainted index is only claimed when the container is known to be an array: the analyzer cannot see the type of a struct's field, and a Map's key is not an offset that untrusted input chose. And an allocation size that is PROVABLY CONSTANT is not claimed as one that untrusted input chose: no tainted value controls a size that is the same on every input.

**Scope.** The abstract layer analysed 78 of 78 — every function the abstract layer can analyse, in 19397 steps.

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| TAINT-INDEX | error | unknown | match_children | moonbit-semgrep/ast.mbt:307 | project | tainted value from parameter `pi` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | match_children | moonbit-semgrep/ast.mbt:315 | project | tainted value from parameter `ai` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | match_children | moonbit-semgrep/ast.mbt:317 | project | tainted value from parameter `ai` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | match_children | moonbit-semgrep/ast.mbt:321 | project | tainted value from parameter `ai` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | match_children | moonbit-semgrep/ast.mbt:323 | project | tainted value from parameter `ai` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | match_children | moonbit-semgrep/ast.mbt:351 | project | tainted value from parameter `ai` may reach an array index / buffer offset | L2-abstract | 0.6 |

### 5.3 EVA findings (evolved value analysis)

The evolved value analysis rides on the same fixpoint and asks the second question about a value: not *what is its range* but *what happens when it is used*. These are the memory-safety and undefined-behaviour classes, mapped onto what MoonBit actually does — MoonBit's integer arithmetic WRAPS instead of trapping, so an overflow here is a silent wrong value and not a crash.

The index class is proved by the interval the abstract domain already computes — the array's length and the index's range are both known, so the comparison covers the whole input abstraction — and it is filed here because an index is a value USED to address storage.

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| INDEX-OOB | error | unknown | match_children | moonbit-semgrep/ast.mbt:307 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | match_children | moonbit-semgrep/ast.mbt:313 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | match_children | moonbit-semgrep/ast.mbt:315 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | match_children | moonbit-semgrep/ast.mbt:317 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | match_children | moonbit-semgrep/ast.mbt:321 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | match_children | moonbit-semgrep/ast.mbt:323 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | match_children | moonbit-semgrep/ast.mbt:334 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | match_children | moonbit-semgrep/ast.mbt:339 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | match_children | moonbit-semgrep/ast.mbt:343 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | match_children | moonbit-semgrep/ast.mbt:351 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | match_children | moonbit-semgrep/ast.mbt:352 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | scan_taint | moonbit-semgrep/taint.mbt:85 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |

### 5.4 The global region

MoonBit resolves top-level bindings by DEPENDENCY, not by file order: a global may read a global declared later in the file. The analyzer evaluates the global region once, in dependency order, outside the trials -- so a global's value does not depend on the input the analyzer happened to sample.

A top-level binding is IMMUTABLE in MoonBit: `let mut` at the top level is a parse error, so a global is a constant of the module. The analyzer still leaves a global unknown when the module assigns to it, because the analyzer does not compile the target and cannot know that the assignment is an error.

_The module has no top-level bindings._


### 5.5 Where the allocations live

MoonBit has no addresses: there is no pointer type, no address arithmetic and no address space, so a hardware memory model -- frames at fixed addresses, a heap, MMIO registers -- has nothing to model here. What there IS to model is placement. A **global** binding lives in the module's global region. An allocation that does not **escape** the function that made it could live in that function's frame. An allocation that **escapes** -- returned, stored into another object, handed to a call the analyzer cannot see into -- outlives the frame, so it is heap-allocated. A value from **outside** the analysed module has a region the analyzer cannot name.

The classification is STATIC: it is computed over the AST, so it does not depend on which inputs a run sampled.

Allocation sites: 28 — HEAP 21, FRAME 7.

| Allocation | Kind | Region | Location | Why |
| --- | --- | --- | --- | --- |
| walk_nodes | array literal | **HEAP** — heap (escapes the frame) | moonbit-semgrep/ast.mbt:80 | returned as the last expression of the function, so it outlives the frame |
| walk_nodes | array literal | **HEAP** — heap (escapes the frame) | moonbit-semgrep/ast.mbt:81 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| match_children | copy | **FRAME** — frame (does not escape) | moonbit-semgrep/ast.mbt:312 | bound to the local snapshot and never leaves the frame |
| match_children | copy | **FRAME** — frame (does not escape) | moonbit-semgrep/ast.mbt:350 | bound to the local snapshot and never leaves the frame |
| scan | array literal | **HEAP** — heap (escapes the frame) | moonbit-semgrep/cli.mbt:170 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| scan | array literal | **HEAP** — heap (escapes the frame) | moonbit-semgrep/cli.mbt:177 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| load_rules | array literal | **HEAP** — heap (escapes the frame) | moonbit-semgrep/cli.mbt:216 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| scan_taint | array literal | **HEAP** — heap (escapes the frame) | moonbit-semgrep/taint.mbt:86 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| scan_taint | array literal | **FRAME** — frame (does not escape) | moonbit-semgrep/taint.mbt:96 | bound to the local sanitizers and never leaves the frame |
| scan_taint | array literal | **HEAP** — heap (escapes the frame) | moonbit-semgrep/taint.mbt:157 | returned as the last expression of the function, so it outlives the frame |
| ancestors | array literal | **HEAP** — heap (escapes the frame) | moonbit-semgrep/engine.mbt:16 | returned as the last expression of the function, so it outlives the frame |
| eval_pattern | copy | **FRAME** — frame (does not escape) | moonbit-semgrep/engine.mbt:37 | bound to the local bindings and never leaves the frame |
| eval_pattern | copy | **HEAP** — heap (escapes the frame) | moonbit-semgrep/engine.mbt:46 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| eval_pattern | array literal | **HEAP** — heap (escapes the frame) | moonbit-semgrep/engine.mbt:54 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| eval_pattern | array literal | **FRAME** — frame (does not escape) | moonbit-semgrep/engine.mbt:64 | bound to the local results and never leaves the frame |
| eval_pattern | array literal | **HEAP** — heap (escapes the frame) | moonbit-semgrep/engine.mbt:66 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| eval_pattern | array literal | **HEAP** — heap (escapes the frame) | moonbit-semgrep/engine.mbt:84 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| eval_pattern | copy | **FRAME** — frame (does not escape) | moonbit-semgrep/engine.mbt:127 | bound to the local bindings and never leaves the frame |
| eval_pattern | copy | **FRAME** — frame (does not escape) | moonbit-semgrep/engine.mbt:139 | bound to the local bindings and never leaves the frame |
| source_lines | array literal | **HEAP** — heap (escapes the frame) | moonbit-semgrep/engine.mbt:167 | returned as the last expression of the function, so it outlives the frame |
| regex_nodes | array literal | **HEAP** — heap (escapes the frame) | moonbit-semgrep/engine.mbt:189 | returned as the last expression of the function, so it outlives the frame |
| dedup_matches | array literal | **HEAP** — heap (escapes the frame) | moonbit-semgrep/engine.mbt:277 | returned as the last expression of the function, so it outlives the frame |
| scan_file | array literal | **HEAP** — heap (escapes the frame) | moonbit-semgrep/engine.mbt:290 | returned as the last expression of the function, so it outlives the frame |
| scan_file | array literal | **HEAP** — heap (escapes the frame) | moonbit-semgrep/engine.mbt:307 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| scan_file | array literal | **HEAP** — heap (escapes the frame) | moonbit-semgrep/engine.mbt:311 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| format_sarif | array literal | **HEAP** — heap (escapes the frame) | moonbit-semgrep/output.mbt:75 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| parse_mapping | array literal | **HEAP** — heap (escapes the frame) | moonbit-semgrep/yaml_rules.mbt:130 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| parse_rule | array literal | **HEAP** — heap (escapes the frame) | moonbit-semgrep/yaml_rules.mbt:237 | passed to a call the analyzer cannot see into, so it may outlive the frame |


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

#### 5.8.1 The tasks

| Task | Spawned by | Async | Instances | Await points | Body |
| --- | --- | --- | --- | --- | --- |
| `<fn@moonbit-semgrep/cli.mbt:160>` | `any` | no | 1 | 0 | `moonbit-semgrep/cli.mbt:160` |
| `<fn@moonbit-semgrep/cli.mbt:178>` | `any` | no | 1 | 0 | `moonbit-semgrep/cli.mbt:178` |
| `<fn@moonbit-semgrep/cli.mbt:189>` | `any` | no | 1 | 0 | `moonbit-semgrep/cli.mbt:189` |
| `<fn@moonbit-semgrep/taint.mbt:66>` | `any` | no | 1 | 0 | `moonbit-semgrep/taint.mbt:66` |
| `<fn@moonbit-semgrep/taint.mbt:98>` | `any` | no | 1 | 0 | `moonbit-semgrep/taint.mbt:98` |
| `<fn@moonbit-semgrep/taint.mbt:112>` | `any` | no | 1 | 0 | `moonbit-semgrep/taint.mbt:112` |
| `<fn@moonbit-semgrep/engine.mbt:266>` | `any` | no | 1 | 0 | `moonbit-semgrep/engine.mbt:266` |
| `<fn@moonbit-semgrep/yaml_rules.mbt:244>` | `any` | no | 1 | 0 | `moonbit-semgrep/yaml_rules.mbt:244` |

#### 5.8.2 The shared cells

_No shared cell._

#### 5.8.3 The waits

_No wait._

#### 5.8.4 What the concurrency costs

The runtime has its own deadlock detector -- `set_deadlock_handler` fires when there is no pending event and every task is blocked -- and it caught the ABBA deadlock in the fixture. It does NOT fire for a busy-wait: one task spinning while another is blocked hangs SILENTLY, because the loop is not idle. That is the shape the static analysis is for. What it cannot see is the C side of a boundary, and what it does not model is a resource that is not a lock: a semaphore's permits are counted, not waited on in a graph.

#### 5.8.5 What this model does NOT cover

The model is sound about what it reports and silent about the rest, so here is exactly what it does not model:

- **A thread-level data race.** MoonBit tasks do not run MoonBit code on several OS threads (measured above), so there is no second thread for a MoonBit value to race with. What the model finds is INTERLEAVING sensitivity.
- **A release on another path.** The lock that is never released is reported on the path that acquires it without releasing it; a lock released on a path the model cannot join is not modelled.
- **A resource that is not a lock.** A semaphore's permits are counted, a channel's capacity is counted, and neither is a node of the resource ordering graph.
- **A task the model does not see.** A closure handed to a spawn API is a task. A closure handed to anything else -- a callback, a `map` -- is not, and the model says nothing about it.
- **A `Ref` the model cannot trace.** The shared cells are the `Ref`s a task CAPTURES from the function that spawned it, and the `Ref` parameters a function is handed -- the caller's binding is substituted for the parameter, so the two are one cell. A `Ref` reached through a field, a container or an array is not tracked.
- **The C side.** A lock held across a C call is invisible on the other side of the boundary, exactly as §5.7 says.

_No findings._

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

24 claim(s) could not be decided. They are listed here rather than being absent: an absent claim and a claim that was decided and found clean are NOT the same thing, and only the second is good news.

| Family | Severity | Function | Location | What could not be decided |
| --- | --- | --- | --- | --- |
| TAINT-INDEX | warning | match_children | moonbit-semgrep/ast.mbt:307 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | warning | match_children | moonbit-semgrep/ast.mbt:315 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | warning | match_children | moonbit-semgrep/ast.mbt:321 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | warning | match_children | moonbit-semgrep/ast.mbt:323 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | warning | line_at | moonbit-semgrep/engine.mbt:371 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | warning | line_offset | moonbit-semgrep/engine.mbt:384 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | match_children | moonbit-semgrep/ast.mbt:307 | tainted value from parameter `pi` may reach an array index / buffer offset |
| TAINT-INDEX | error | match_children | moonbit-semgrep/ast.mbt:315 | tainted value from parameter `ai` may reach an array index / buffer offset |
| TAINT-INDEX | error | match_children | moonbit-semgrep/ast.mbt:317 | tainted value from parameter `ai` may reach an array index / buffer offset |
| TAINT-INDEX | error | match_children | moonbit-semgrep/ast.mbt:321 | tainted value from parameter `ai` may reach an array index / buffer offset |
| TAINT-INDEX | error | match_children | moonbit-semgrep/ast.mbt:323 | tainted value from parameter `ai` may reach an array index / buffer offset |
| TAINT-INDEX | error | match_children | moonbit-semgrep/ast.mbt:351 | tainted value from parameter `ai` may reach an array index / buffer offset |
| INDEX-OOB | error | match_children | moonbit-semgrep/ast.mbt:307 | index may be out of bounds on some inputs |
| INTEGER-OVERFLOW | error | match_children | moonbit-semgrep/ast.mbt:313 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INDEX-OOB | error | match_children | moonbit-semgrep/ast.mbt:315 | index may be out of bounds on some inputs |
| INDEX-OOB | error | match_children | moonbit-semgrep/ast.mbt:317 | index may be out of bounds on some inputs |
| INDEX-OOB | error | match_children | moonbit-semgrep/ast.mbt:321 | index may be out of bounds on some inputs |
| INDEX-OOB | error | match_children | moonbit-semgrep/ast.mbt:323 | index may be out of bounds on some inputs |
| INTEGER-OVERFLOW | error | match_children | moonbit-semgrep/ast.mbt:334 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | match_children | moonbit-semgrep/ast.mbt:339 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INTEGER-OVERFLOW | error | match_children | moonbit-semgrep/ast.mbt:343 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INDEX-OOB | error | match_children | moonbit-semgrep/ast.mbt:351 | index may be out of bounds on some inputs |
| INTEGER-OVERFLOW | error | match_children | moonbit-semgrep/ast.mbt:352 | the result may leave the range of its integer type, and MoonBit wraps it silently |
| INDEX-OOB | error | scan_taint | moonbit-semgrep/taint.mbt:85 | index may be out of bounds on some inputs |


### 5.11 Which dimension found which rule

| Family | L2-EVA | L2-abstract | dynamic+symbolic | Total |
| --- | ---: | ---: | ---: | ---: |
| TAINT-INDEX | · | 6 | 6 | 12 |
| INDEX-OOB | 7 | · | · | 7 |
| INTEGER-OVERFLOW | 5 | · | · | 5 |
| **Total** | **12** | **6** | **6** | **24** |

3 families over 3 method(s); 1 of them were found by MORE THAN ONE method and so rest on more than one kind of evidence: TAINT-INDEX.


### 5.12 Counterexamples: the smallest input that reproduces each finding

_The counterexample minimisation was not run._ Pass `--counterexamples` to re-run each finding an execution produced on its own input, and to shrink that input to the smallest one that still reproduces it.


## 6. Value ranges

Ranges are the union of concrete samples across synthesized input trials. They are *observed* intervals, not abstract-interpretation fixpoints: a missing input can hide a wider interval.

### 6.1 Per-program-point observations

Every definition event is keyed by function, source line and variable, so a value can be inspected at the exact program point that produced it (the full stream is in the JSONL trace).

| Function | Line | Variable | Observed values |
| --- | --- | --- | --- |
| main | 3 | args | ? |
| spaces | 39 | i | 0 |
| spaces | 42 | i | 1, 2, 3, 4, 5, 6 |
| line_at | 369 | i | ? |
| line_at | 374 | i | ? |
| scan | 179 | path | "", "x" |
| spaces | 38 | out | ? |
| scan | 170 | paths | [] |
| ident_char | 54 | n | ? |
| parse_args | 31 | i | 0 |
| parse_args | 34 | i | 1 |
| run | 228 | options | ? |
| scan | 171 | target | "", "x" |
| scan | 176 | unique | ? |
| line_at | 368 | line | ? |
| line_at | 372 | line | ? |
| append_all | 3 | item | -1, 0, 1 |
| find_item | 10 | item | -1, 0 |
| format_sarif | 81 | i | 0 |
| format_text | 162 | i | 0 |
| format_text | 171 | i | 1, 2, 3, 4, 5, 6 |
| json_escape | 3 | out | ? |
| line_offset | 382 | i | ? |
| line_offset | 387 | i | ? |
| parse_args | 33 | arg | "", "x" |
| parse_rule | 218 | id | () |
| scan | 177 | findings | [] |
| format_json | 22 | out | ? |
| format_sarif | 102 | i | 1, 2, 3 |
| format_sarif | 105 | i | 0 |
| format_sarif | 138 | i | 1, 2, 3 |
| glob_matches | 219 | i | 0 |
| glob_matches | 224 | i | 1 |
| glob_matches | 227 | i | 2 |
| glob_matches | 241 | i | 3 |
| glob_matches | 249 | i | 0 |
| glob_matches | 254 | i | 1, 2, 3, 4, 5, 6 |
| scan_file | 292 | rule | -1, 0, 1 |
| walk_nodes | 83 | node | ? |
| ancestors | 16 | result | [] |
| convert_node | 42 | end | ? |
| format_sarif | 71 | out | ? |
| format_text | 146 | out | ? |
| match_node | 366 | name | ? |
| scan_file | 291 | lines | () |
| scan_source | 7 | rules | ? |
| walk_nodes | 81 | stack | [?] |
| ancestors | 17 | current | ? |
| ancestors | 20 | current | ? |
| format_json | 24 | first | true |
| format_json | 29 | first | false |
| load_rules | 216 | rules | [] |
| match_children | 307 | p | ? |
| parse_ast | 72 | grammar | ? |
| regex_matches | 5 | body | ? |
| regex_nodes | 191 | line | 1 |
| walk_nodes | 80 | result | [] |
| convert_node | 41 | start | ? |
| convert_node | 59 | index | 0 |
| dedup_matches | 279 | key | ? |
| focused_span | 347 | name | "$FOCUS", "FOCUS" |
| load_rules | 217 | config | "", "x" |
| load_rules | 218 | source | ? |
| parse_args | 29 | options | () |
| regex_matches | 6 | flags | ? |
| regex_matches | 7 | regex | ? |
| regex_nodes | 188 | lines | () |
| convert_node | 43 | result | ? |
| dedup_matches | 276 | seen | ? |
| format_json | 25 | finding | -1, 0, 1 |
| glob_matches | 216 | regex | ? |
| glob_matches | 218 | chars | [], ["a", "b", "c"] |
| glob_matches | 248 | start | 0 |
| glob_matches | 252 | start | 1, 2, 3, 4, 5, 6 |
| line_offset | 381 | result | ? |
| line_offset | 385 | result | ? |
| match_children | 321 | end | ?, 0 |
| parse_pattern | 228 | node | ? |
| regex_nodes | 189 | result | [] |
| regex_nodes | 190 | offset | 0 |
| scan_file | 290 | findings | [] |
| source_lines | 167 | lines | [] |
| transform_pattern | 98 | i | 0 |
| dedup_matches | 278 | entry | -1, 0, 1 |
| eval_pattern | 54 | results | [] |
| format_sarif | 76 | finding | -1, 0, 1 |
| format_sarif | 86 | finding | ? |
| format_text | 147 | finding | -1, 0, 1 |
| format_text | 173 | padding | () |
| match_children | 309 | name | ? |
| match_children | 310 | next | -1, 0, 1, 2, 5 |
| match_children | 322 | text | ?, "" |
| match_children | 334 | next | 0 |
| parse_mapping | 130 | parts | [] |
| parse_taint | 187 | sources | ? |
| source_text | 289 | current | ? |
| source_text | 291 | current | ? |
| transform_pattern | 128 | i | 2, 4, 6, 8, 10, 12 |
| convert_node | 58 | children | ? |
| dedup_matches | 277 | result | [] |
| eval_pattern | 37 | bindings | ? |
| eval_pattern | 46 | bindings | ? |
| format_json | 47 | first_var | true |
| format_sarif | 110 | finding | -1, 0, 1 |
| format_sarif | 75 | rule_ids | [] |
| match_children | 314 | start | ?, 0 |
| parse_args | 30 | positional | false |
| parse_args | 40 | positional | true |
| parse_options | 59 | options | () |
| parse_options | 69 | pattern | () |
| parse_pattern | 238 | target | ? |
| scan | 178 | has_regex_rules | ? |
| source_lines | 168 | current | ? |
| transform_pattern | 103 | ch | "a", "c", ".", "/", "e", "p" |
| focused_span | 346 | selected | ? |
| focused_span | 351 | selected | ? |
| parse_pattern | 246 | closing | ? |
| parse_rules | 272 | documents | ? |
| path_allowed | 264 | included | false |
| path_allowed | 266 | excluded | ? |
| glob_matches | 245 | candidate | ? |
| transform_pattern | 104 | next | ? |
| transform_pattern | 97 | chars | [], ["a", "b", "c"], [".", ".", "/", ".", ".", "/", "e", ... |
| transform_pattern | 99 | quote | ? |
| unwrap_pattern | 196 | current | ? |
| focused_span | 350 | start_line | () |
| glob_matches | 244 | normalized | () |
| language_for_path | 100 | lower | ? |
| match_children | 312 | snapshot | ? |
| path_allowed | 263 | normalized | () |
| regex_matches | 4 | insensitive | ? |
| transform_pattern | 96 | output | ? |
| unwrap_pattern | 197 | wrapping | true |
| unwrap_pattern | 199 | children | ? |
| unwrap_pattern | 211 | wrapping | false |
| parse_options | 70 | replacement | () |
| parse_pattern | 220 | normalized | ? |
| parse_rule_options | 88 | parsed | () |
| source_lines | 169 | had_content | false |
| cli_path_allowed | 158 | included | false |
| cli_path_allowed | 160 | excluded | ? |
| parse_pattern | 225 | transformed | () |
| parse_rule_options | 86 | options | () |
| parse_rule_options | 89 | options | () |
| parse_rule_options | 99 | pattern | () |
| parse_rule_options | 100 | replacement | () |
| transform_pattern | 100 | line_comment | false |
| parse_pattern | 219 | trailing_ellipsis | true |
| transform_pattern | 101 | block_comment | false |

### 6.2 Function-level range union (L1)

| Function | Variable | Min | Max | Samples | Observed values | First site |
| --- | --- | --- | --- | --- | --- | --- |
| spaces | i | 0 | 64 | 433 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | moonbit-semgrep/util.mbt:39:3 |
| run | <ret> | 2 | 2 | 4 | 2 | moonbit-semgrep/cli.mbt:227:5-306:2 |
| parse_args | i | 0 | 1 | 14 | 0, 1 | moonbit-semgrep/cli.mbt:31:3 |
| format_text | i | 0 | 64 | 390 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | moonbit-semgrep/output.mbt:162:5 |
| find_item | item | -1 | 0 | 12 | -1, 0 | moonbit-semgrep/util.mbt:10:3-14:4 |
| format_sarif | i | 0 | 3 | 20 | 0, 1, 2, 3 | moonbit-semgrep/output.mbt:81:3 |
| glob_matches | i | 0 | 64 | 540 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | moonbit-semgrep/engine.mbt:219:3 |
| scan_file | rule | -1 | 1 | 6 | -1, 0, 1 | moonbit-semgrep/engine.mbt:292:3-340:4 |
| append_all | item | -1 | 1 | 12 | -1, 0, 1 | moonbit-semgrep/util.mbt:3:3-5:4 |
| ident_char | <ret> | 1 | 1 | 4 | true | moonbit-semgrep/util.mbt:53:1-59:2 |
| regex_nodes | line | 1 | 1 | 1 | 1 | moonbit-semgrep/engine.mbt:191:3 |
| format_json | first | 0 | 1 | 10 | true, false | moonbit-semgrep/output.mbt:24:3 |
| convert_node | index | 0 | 0 | 8 | 0 | moonbit-semgrep/ast.mbt:59:3 |
| glob_matches | start | 0 | 64 | 520 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | moonbit-semgrep/engine.mbt:248:5 |
| match_children | end | 0 | 0 | 1 | 0 | moonbit-semgrep/ast.mbt:321:9 |
| path_allowed | <ret> | 0 | 0 | 4 | false | moonbit-semgrep/engine.mbt:262:5-270:2 |
| regex_nodes | offset | 0 | 0 | 1 | 0 | moonbit-semgrep/engine.mbt:190:3 |
| dedup_matches | entry | -1 | 1 | 6 | -1, 0, 1 | moonbit-semgrep/engine.mbt:278:3-284:4 |
| format_json | finding | -1 | 1 | 6 | -1, 0, 1 | moonbit-semgrep/output.mbt:25:3-64:4 |
| format_text | finding | -1 | 1 | 6 | -1, 0, 1 | moonbit-semgrep/output.mbt:147:3-181:4 |
| match_children | next | -1 | 5 | 6 | -1, 0, 1, 2, 5 | moonbit-semgrep/ast.mbt:310:5 |
| transform_pattern | i | 0 | 128 | 371 | 0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22 | moonbit-semgrep/ast.mbt:98:3 |
| format_sarif | finding | -1 | 1 | 12 | -1, 0, 1 | moonbit-semgrep/output.mbt:76:3-80:4 |
| match_children | <ret> | 0 | 1 | 8 | true, false | moonbit-semgrep/ast.mbt:297:1-361:2 |
| match_children | start | 0 | 0 | 1 | 0 | moonbit-semgrep/ast.mbt:314:9-320:10 |
| format_json | first_var | 1 | 1 | 6 | true | moonbit-semgrep/output.mbt:47:5 |
| parse_args | positional | 0 | 1 | 14 | false, true | moonbit-semgrep/cli.mbt:30:3 |
| path_allowed | included | 0 | 0 | 4 | false | moonbit-semgrep/engine.mbt:264:3-265:72 |
| cli_path_allowed | <ret> | 0 | 0 | 4 | false | moonbit-semgrep/cli.mbt:157:1-162:2 |
| ignored_directory | <ret> | 0 | 0 | 4 | false | moonbit-semgrep/cli.mbt:128:1-137:2 |
| unwrap_pattern | wrapping | 0 | 1 | 12 | true, false | moonbit-semgrep/ast.mbt:197:3 |
| source_before_sink | <ret> | 1 | 1 | 1 | true | moonbit-semgrep/taint.mbt:72:1-75:2 |
| source_lines | had_content | 0 | 0 | 6 | false | moonbit-semgrep/engine.mbt:169:3 |
| cli_path_allowed | included | 0 | 0 | 16 | false | moonbit-semgrep/cli.mbt:158:3-159:69 |
| expression_uses_taint | <ret> | 0 | 0 | 2 | false | moonbit-semgrep/taint.mbt:49:1-62:2 |
| transform_pattern | line_comment | 0 | 0 | 9 | false | moonbit-semgrep/ast.mbt:100:3 |
| parse_pattern | trailing_ellipsis | 1 | 1 | 5 | true | moonbit-semgrep/ast.mbt:219:3 |
| transform_pattern | block_comment | 0 | 0 | 9 | false | moonbit-semgrep/ast.mbt:101:3 |

### 6.3 Abstract may-ranges (L2)

These intervals are the abstract interpreter's fixpoint approximation at widening, not observed samples; they cover the whole input abstraction and therefore over-approximate.

| Function | Variable | May-range | Observations |
| --- | --- | --- | --- |
| spaces | i | [0, 1000001] | 6 |
| max_int | a | [-2147483648, 2147483647] | 2 |
| max_int | b | [-2147483648, 2147483647] | 2 |
| min_int | a | [-2147483648, 2147483647] | 1 |
| min_int | b | [-2147483648, 2147483647] | 1 |
| parse_args | i | [0, 1000002] | 11 |
| spaces | count | [-2147483648, 2147483647] | 1 |
| format_text | i | [0, 1000001] | 12 |
| format_sarif | i | [0, 1000001] | 12 |
| glob_matches | i | [0, 1000002] | 22 |
| line_at | offset | [-2147483648, 2147483647] | 1 |
| regex_nodes | line | [1, 1000001] | 7 |
| scan_taint | round | [0, 8] | 7 |
| match_children | ai | [-2147483648, 2147483647] | 1 |
| match_children | pi | [-2147483648, 2147483647] | 1 |
| convert_node | index | [0, 1000001] | 6 |
| glob_matches | start | [0, 1000001] | 6 |
| line_offset | offset | [-2147483648, 2147483647] | 1 |
| regex_nodes | offset | [0, 0] | 1 |
| match_children | next | [-2147483648, 2147483647] | 3 |
| transform_pattern | i | [0, 1000046] | 58 |
| transform_pattern | j | [1, 1000050] | 60 |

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

Specification gaps (escalated, no `//@ requires`/`//@ ensures`): `match_children (moonbit-semgrep/ast.mbt:297)`, `scan_taint (moonbit-semgrep/taint.mbt:78)`, `line_at (moonbit-semgrep/engine.mbt:367)`, `line_offset (moonbit-semgrep/engine.mbt:380)`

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
| project | 24 |
| test | 0 |
| dependency | 0 |
| **total** | 24 |

Test-scope findings excluded from the tables above (the default; pass `--include-tests` to include them): **0**.

| Family | Project findings | Test findings | Dependency findings | Total |
| --- | ---: | ---: | ---: | ---: |
| TAINT-INDEX | 12 | 0 | 0 | 12 |
| INDEX-OOB | 7 | 0 | 0 | 7 |
| INTEGER-OVERFLOW | 5 | 0 | 0 | 5 |

The counts are the DISTINCT findings -- a finding two layers both reported is one row, exactly as the sidecar has it -- and they are the whole set the tables above rendered, not a sample of it.

Each finding's `_findings.jsonl` row also carries `entry`: where the claim entered -- `public_entry` (a `pub` function run as an entry point), `test_entry` (a function in a test file), or `standalone_synthesized` (a private helper entered on its own with synthesized parameters). A dynamic claim witnessed only through a standalone synthesized entry is reported as undecided, not certain.

The same row carries `precondition` (what the entry assumes about callers: `no precondition stated here; the callers are not modelled` for a standalone synthesized entry, `public entry: callers are not modelled` for a public entry, and empty otherwise), `modality` (one word per row: `witnessed` for a violation a concrete execution observed, `proven` for a claim decided statically, `may` for a claim over the modelled input space), and `range` (the modelled interval or observed value the evidence names, such as `observed index -1 (modelled); array length unknown`, or empty when the family carries no interval).

Each row also carries the cluster key of section 0: `cluster_message`, `cluster_evidence`, `cluster_id` (the `Cluster` column there) and `cluster_size` (the number of findings in that cluster across every scope).
Full method description, comparison with Frama-C/TIS, Joern, CodeQL, SVF and Soot, and the acceptance tests are in `docs/design.md`.
