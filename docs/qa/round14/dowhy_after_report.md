# LunaFlow analysis report — riantr/moonbit_dowhy@0.0.125

> Trace-driven (dynamic-first) control-flow, data-flow, value-range and slicing analysis for a mooncakes.io module.

## 0. Finding clusters

Every distinct finding (the same set as section 10.1 and the `_findings.jsonl` sidecar), grouped by the rule, the stable reason code, the message shape and the evidence shape. This is the shape of the finding set in one place; the detail is in the sections below. Each row's `Cluster` id is the `cluster_id` on every `_findings.jsonl` row, and the row's `cluster_message`, `cluster_evidence` and `cluster_size` (the cluster's total across all scopes) are there too, so the table and the sidecar join row by row. Project and test findings are in the first table; dependency findings are listed separately.

**Coverage limit, not defects:** 184 of the 1293 findings are `BUDGET-EXCEEDED` coverage reports (the per-function step budget `max_steps=2000` ran out in 181 function(s)); `findings_actionable` = 1109.

### 0.1 Project and test findings (1293)

| Cluster | Rule | Reason code | Message shape | Evidence shape | Project | Test | Total |
| --- | --- | --- | --- | --- | ---: | ---: | ---: |
| C1 | INDEX-OOB | INDEX-OOB.may-out-of-bounds | index may be out of bounds on some inputs | index [N,N] vs length [N,N] | 359 | 0 | 359 |
| C2 | BUDGET-EXCEEDED | BUDGET-EXCEEDED.function-steps | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | function step budget max_steps=N | 182 | 0 | 182 |
| C3 | INTEGER-OVERFLOW | INTEGER-OVERFLOW.may-overflow | the result may leave the range of its integer type, and MoonBit wraps it silently | result [-N,N] vs type [-N,N] | 118 | 0 | 118 |
| C4 | INDEX-OOB | INDEX-OOB.may-out-of-bounds | index may be out of bounds on some inputs | index [-N,N] vs length [N,N] | 92 | 0 | 92 |
| C5 | TAINT-ABORT | TAINT-ABORT.may-parameter | tainted value from parameter `X` may reach abort/panic | abort | 88 | 0 | 88 |
| C6 | TAINT-INDEX | TAINT-INDEX.unwitnessed | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | synthesized input | 56 | 0 | 56 |
| C7 | TAINT-INDEX | TAINT-INDEX.unwitnessed | tainted value reaches an array index / buffer offset | synthesized input; parameter array (length as modelled, observed index negative) | 30 | 0 | 30 |
| C8 | TAINT-ABORT | TAINT-ABORT.may-parameter | tainted value from parameters `X` and `X` may reach abort/panic | abort | 22 | 0 | 22 |
| C9 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | chars[[-N,N]] | 19 | 0 | 19 |
| C10 | INTEGER-OVERFLOW | INTEGER-OVERFLOW.may-overflow | the result may leave the range of its integer type, and MoonBit wraps it silently | result [N,N] vs type [-N,N] | 13 | 0 | 13 |
| C11 | TAINT-INDEX | TAINT-INDEX.unwitnessed | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | synthesized input; array length as modelled | 10 | 0 | 10 |
| C12 | TAINT-INDEX | TAINT-INDEX.unwitnessed | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | synthesized input; parameter array (length as modelled) | 10 | 0 | 10 |
| C13 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | values[top] | 9 | 0 | 9 |
| C14 | TAINT-INDEX | TAINT-INDEX.unwitnessed | tainted value reaches an array index / buffer offset | synthesized input; array length as modelled | 8 | 0 | 8 |
| C15 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | indices[[N,N]] | 8 | 0 | 8 |
| C16 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | order[[N,N]] | 6 | 0 | 6 |
| C17 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | sorted[[N,N]] | 6 | 0 | 6 |
| C18 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | indices[[-N,N]] | 6 | 0 | 6 |
| C19 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | y[[N,N]] | 5 | 0 | 5 |
| C20 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | columns[top] | 5 | 0 | 5 |
| C21 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | order[[-N,N]] | 5 | 0 | 5 |
| C22 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | tokens[[-N,N]] | 5 | 0 | 5 |
| C23 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | parameters[top] | 5 | 0 | 5 |
| C24 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X`, `X` and `X` may reach an array index / buffer offset | y_eval[top] | 4 | 0 | 4 |
| C25 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X`, `X` and `X` may reach an array index / buffer offset | residual[top] | 4 | 0 | 4 |
| C26 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | delta[top] | 3 | 0 | 3 |
| C27 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | mean[[N,N]] | 3 | 0 | 3 |
| C28 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | covered[top] | 3 | 0 | 3 |
| C29 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | ranks[[N,N]] | 3 | 0 | 3 |
| C30 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | adjusted[top] | 3 | 0 | 3 |
| C31 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | groups[[N,N]] | 3 | 0 | 3 |
| C32 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | y_pred[[N,N]] | 3 | 0 | 3 |
| C33 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | current[[N,N]] | 3 | 0 | 3 |
| C34 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | groups[[-N,N]] | 3 | 0 | 3 |
| C35 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | coverage[[-N,N]] | 3 | 0 | 3 |
| C36 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | pointers[[-N,N]] | 3 | 0 | 3 |
| C37 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | undirected[[N,N]] | 3 | 0 | 3 |
| C38 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | adjusted_sorted[[N,N]] | 3 | 0 | 3 |
| C39 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | responsibilities[[N,N]] | 3 | 0 | 3 |
| C40 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | order[top] | 3 | 0 | 3 |
| C41 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | pairs[top] | 3 | 0 | 3 |
| C42 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | labels[top] | 3 | 0 | 3 |
| C43 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | values[top] | 3 | 0 | 3 |
| C44 | INDEX-OOB | INDEX-OOB.proven-out-of-bounds | abstract interval proves the index is out of bounds | index [-N,-N] vs length [N,N] | 2 | 0 | 2 |
| C45 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | y[top] | 2 | 0 | 2 |
| C46 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | b[[N,N]] | 2 | 0 | 2 |
| C47 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | tab[top] | 2 | 0 | 2 |
| C48 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | sizes[top] | 2 | 0 | 2 |
| C49 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | labels[top] | 2 | 0 | 2 |
| C50 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | rows[[N,N]] | 2 | 0 | 2 |
| C51 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | encoded[top] | 2 | 0 | 2 |
| C52 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | means[[N,N]] | 2 | 0 | 2 |
| C53 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | outcome[top] | 2 | 0 | 2 |
| C54 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | price[[N,N]] | 2 | 0 | 2 |
| C55 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | labels[[N,N]] | 2 | 0 | 2 |
| C56 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | levels[[N,N]] | 2 | 0 | 2 |
| C57 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | p_values[top] | 2 | 0 | 2 |
| C58 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | scores[[N,N]] | 2 | 0 | 2 |
| C59 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | values[[N,N]] | 2 | 0 | 2 |
| C60 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | alphas[[-N,N]] | 2 | 0 | 2 |
| C61 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | new_names[top] | 2 | 0 | 2 |
| C62 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | treatment[top] | 2 | 0 | 2 |
| C63 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | nearest[[-N,N]] | 2 | 0 | 2 |
| C64 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | directed[[-N,N]] | 2 | 0 | 2 |
| C65 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | indices[[-N,-N]] | 2 | 0 | 2 |
| C66 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | y_history[[N,N]] | 2 | 0 | 2 |
| C67 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | y_history[[-N,N]] | 2 | 0 | 2 |
| C68 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | classifiers[[N,N]] | 2 | 0 | 2 |
| C69 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | log_determinants[[N,N]] | 2 | 0 | 2 |
| C70 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | ps[top] | 2 | 0 | 2 |
| C71 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | pool[top] | 2 | 0 | 2 |
| C72 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | taken[top] | 2 | 0 | 2 |
| C73 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | counts[top] | 2 | 0 | 2 |
| C74 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | chars[[N,N]] | 2 | 0 | 2 |
| C75 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | columns[top] | 2 | 0 | 2 |
| C76 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | outcome[top] | 2 | 0 | 2 |
| C77 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X`, `X` and `X` may reach an array index / buffer offset | scores_N[[N,N]] | 2 | 0 | 2 |
| C78 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X`, `X`, `X` and `X` may reach an array index / buffer offset | outcome[top] | 2 | 0 | 2 |
| C79 | INDEX-OOB | INDEX-OOB.proven-out-of-bounds | abstract interval proves the index is out of bounds | index [N,N] vs length [N,N] | 1 | 0 | 1 |
| C80 | NONE-DEREF | NONE-DEREF.unknown | the unwrapped Option may be None, and the runtime turns that into a panic | parents_new_data | 1 | 0 | 1 |
| C81 | TAINT-ABORT | TAINT-ABORT.may-parameter | tainted value from parameters `X`, `X` and `X` may reach abort/panic | abort | 1 | 0 | 1 |
| C82 | TAINT-INDEX | TAINT-INDEX.unwitnessed | tainted value reaches an array index / buffer offset | synthesized input; parameter array (length as modelled, observed index past the modelled length) | 1 | 0 | 1 |
| C83 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | t[top] | 1 | 0 | 1 |
| C84 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | ps[top] | 1 | 0 | 1 |
| C85 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | rows[top] | 1 | 0 | 1 |
| C86 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | sums[top] | 1 | 0 | 1 |
| C87 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | z[[-N,N]] | 1 | 0 | 1 |
| C88 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | out[[N,N]] | 1 | 0 | 1 |
| C89 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | adj[[-N,N]] | 1 | 0 | 1 |
| C90 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | bias[[N,N]] | 1 | 0 | 1 |
| C91 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | counts[top] | 1 | 0 | 1 |
| C92 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | h_data[top] | 1 | 0 | 1 |
| C93 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | others[top] | 1 | 0 | 1 |
| C94 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | sums[[N,N]] | 1 | 0 | 1 |
| C95 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | y_eval[top] | 1 | 0 | 1 |
| C96 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | after[[N,N]] | 1 | 0 | 1 |
| C97 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | edges[[N,N]] | 1 | 0 | 1 |
| C98 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | other[[N,N]] | 1 | 0 | 1 |
| C99 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | point[[N,N]] | 1 | 0 | 1 |
| C100 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | taken[[N,N]] | 1 | 0 | 1 |
| C101 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | alphas[[N,N]] | 1 | 0 | 1 |
| C102 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | counts[[N,N]] | 1 | 0 | 1 |
| C103 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | coverage[top] | 1 | 0 | 1 |
| C104 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | layout[[N,N]] | 1 | 0 | 1 |
| C105 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | matrix[[N,N]] | 1 | 0 | 1 |
| C106 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | between[[N,N]] | 1 | 0 | 1 |
| C107 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | factors[[N,N]] | 1 | 0 | 1 |
| C108 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | in_test[[N,N]] | 1 | 0 | 1 |
| C109 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | levels[[-N,N]] | 1 | 0 | 1 |
| C110 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | revenue[[N,N]] | 1 | 0 | 1 |
| C111 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | values[[-N,N]] | 1 | 0 | 1 |
| C112 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | ad_spend[[N,N]] | 1 | 0 | 1 |
| C113 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | categories[top] | 1 | 0 | 1 |
| C114 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | directed[[N,N]] | 1 | 0 | 1 |
| C115 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | visit_ad[[N,N]] | 1 | 0 | 1 |
| C116 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | next_values[top] | 1 | 0 | 1 |
| C117 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | child_values[top] | 1 | 0 | 1 |
| C118 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | cost_noise[[N,N]] | 1 | 0 | 1 |
| C119 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | cumulative[[N,N]] | 1 | 0 | 1 |
| C120 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | distances[[-N,N]] | 1 | 0 | 1 |
| C121 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | parents_of[[N,N]] | 1 | 0 | 1 |
| C122 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | s_history[[-N,N]] | 1 | 0 | 1 |
| C123 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | sold_units[[N,N]] | 1 | 0 | 1 |
| C124 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | visit_half[[N,N]] | 1 | 0 | 1 |
| C125 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | candidates[[-N,N]] | 1 | 0 | 1 |
| C126 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | log_weights[[N,N]] | 1 | 0 | 1 |
| C127 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | regressors[[-N,N]] | 1 | 0 | 1 |
| C128 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | visit_event[[N,N]] | 1 | 0 | 1 |
| C129 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | next_instances[top] | 1 | 0 | 1 |
| C130 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | permutation[[-N,N]] | 1 | 0 | 1 |
| C131 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | child_positions[top] | 1 | 0 | 1 |
| C132 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | probabilities[[N,N]] | 1 | 0 | 1 |
| C133 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | reject_sorted[[N,N]] | 1 | 0 | 1 |
| C134 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | visit_poisson[[N,N]] | 1 | 0 | 1 |
| C135 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | between_counts[[N,N]] | 1 | 0 | 1 |
| C136 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | demand_changes[[N,N]] | 1 | 0 | 1 |
| C137 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | event_ad_spend[[N,N]] | 1 | 0 | 1 |
| C138 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | event_discount[[N,N]] | 1 | 0 | 1 |
| C139 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | previous_means[[N,N]] | 1 | 0 | 1 |
| C140 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | small_discount[[N,N]] | 1 | 0 | 1 |
| C141 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | inverse_scatters[[N,N]] | 1 | 0 | 1 |
| C142 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | has_small_discount[[N,N]] | 1 | 0 | 1 |
| C143 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | has_local_markov_test[[N,N]] | 1 | 0 | 1 |
| C144 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | b[[N,N]] | 1 | 0 | 1 |
| C145 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | a[[-N,N]] | 1 | 0 | 1 |
| C146 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | folds[[N,N]] | 1 | 0 | 1 |
| C147 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | indices[top] | 1 | 0 | 1 |
| C148 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | path[[-N,N]] | 1 | 0 | 1 |
| C149 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | weights[top] | 1 | 0 | 1 |
| C150 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | chars[[-N,N]] | 1 | 0 | 1 |
| C151 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | residual[top] | 1 | 0 | 1 |
| C152 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | categories[top] | 1 | 0 | 1 |
| C153 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | test_rows[[N,N]] | 1 | 0 | 1 |
| C154 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | attributions[[N,N]] | 1 | 0 | 1 |
| C155 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | best_distances[[-N,N]] | 1 | 0 | 1 |
| C156 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | variables_of_interest[top] | 1 | 0 | 1 |
| C157 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X`, `X` and `X` may reach an array index / buffer offset | y[top] | 1 | 0 | 1 |
| C158 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X`, `X` and `X` may reach an array index / buffer offset | between[top] | 1 | 0 | 1 |
| C159 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X`, `X` and `X` may reach an array index / buffer offset | indices[top] | 1 | 0 | 1 |
| C160 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X`, `X` and `X` may reach an array index / buffer offset | y_train[top] | 1 | 0 | 1 |
| C161 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X`, `X` and `X` may reach an array index / buffer offset | between_counts[top] | 1 | 0 | 1 |
| C162 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X`, `X` and `X` may reach an array index / buffer offset | target_new_data[top] | 1 | 0 | 1 |
| C163 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X`, `X` and `X` may reach an array index / buffer offset | anomaly_scores[[N,N]] | 1 | 0 | 1 |
| C164 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X`, `X` and `X` may reach an array index / buffer offset | target_original_data[top] | 1 | 0 | 1 |
| C165 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X`, `X`, `X` and `X` may reach an array index / buffer offset | scale[[N,N]] | 1 | 0 | 1 |
| C166 | UNREACHABLE | UNREACHABLE.certain | else-branch is unreachable for the abstract input set | (index < strengths.length()) | 1 | 0 | 1 |
| C167 | UNREACHABLE | UNREACHABLE.certain | then-branch is unreachable for the abstract input set | null_interval | 1 | 0 | 1 |
| C168 | INFINITE-LOOP | INFINITE-LOOP.cap-reached | loop condition is true for the whole abstract input set and has no break | (chosen.length() < MIXTURE_SILHOUETTE_ROWS) | 1 | 0 | 1 |
| C169 | BUDGET-EXCEEDED | BUDGET-EXCEEDED.depth | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | max_depth=N depth=N call=evaluate_equation | 1 | 0 | 1 |
| C170 | BUDGET-EXCEEDED | BUDGET-EXCEEDED.depth | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | max_depth=N depth=N call=collect_combinations | 1 | 0 | 1 |
| C171 | DIVISION-BY-ZERO | DIVISION-BY-ZERO.may-zero | the divisor may be zero, and the runtime turns that into a panic | divisor [N,N] | 1 | 0 | 1 |
| C172 | INTEGER-OVERFLOW | INTEGER-OVERFLOW.may-overflow | the result may leave the range of its integer type, and MoonBit wraps it silently | result [-N,-N] vs type [-N,N] | 1 | 0 | 1 |

### 0.2 Dependency findings (0)

_No dependency findings._


## 1. Acquisition and version pinning

| Item | Value |
| --- | --- |
| Requested coordinate | `riantr/moonbit_dowhy` |
| Resolved version | `0.0.125` |
| Analyzer | LunaFlow 0.1.53 |
| Analyzer command | `D:\src\MiniMax\Projects\MoonBit\moonbit_LunaFlow\_build\native\debug\build\src\cli\cli.exe analyze --dir D:\src\MiniMax\Projects\MoonBit\moonbit_doWhy --out D:\src\MiniMax\Projects\MoonBit\moonbit_LunaFlow\_build\qa\r14-dowhy-0153 --funnel --metrics` |
| Pinning strategy | explicit local directory; no registry resolution performed |
| Source root | `D:\src\MiniMax\Projects\MoonBit\moonbit_doWhy` |
| Declared target | `native` |
| Direct dependencies | (none) |

## 2. Ingestion statistics

| Metric | Value |
| --- | --- |
| Source files parsed | 229 |
| Functions extracted | 3643 |
| Statements understood | 26490 |
| Statements unsupported | 15 |
| Frontend coverage | 99.9% |
| Parse issues | 0 |
| CFG functions | 2753 of 2753 — every function |
| Budget-undecided functions | 181: PC::compute, Cpdag::adjacency_matrix, Cpdag::directed_edges, Cpdag::undirected_edges, complete_graph, bool_matrix, collect_combinations, combinations, pc_skeleton, orient, build_cpdag, FisherZ::partial_correlation and 169 more |
| Trace events | 3412723 |
| Interpreted steps | 577743 |
| Observed functions | 2753 |
| Entry selection | every function was entered, PACKAGE BY PACKAGE: each of the 19 packages had its own step budget for the WHOLE package (400000 steps) and none of them was reached; 2753 functions were entered |

### 2.1 The packages

The scan ran package by package, and each package was a run of its own with its own step budget. The table says what each one cost. The `Finding observations` column counts every finding the package's executions reported, BEFORE de-duplication across trials and layers -- it is a measure of how much the scan observed, not the number of distinct findings. The distinct count is the family table (§5.11 / §10.1) and the `_findings.jsonl` sidecar; the two are different quantities and are not comparable.

| Package | Functions entered | Functions skipped | Steps | Trace events | Finding observations | Its own package step budget |
| --- | --- | --- | --- | --- | --- | --- |
| `src/cm` | 53 | 0 | 26306 | 112022 | 4096 | not reached |
| `src/api` | 47 | 0 | 5308 | 10860 | 2 | not reached |
| `src/gcm` | 1224 | 0 | 286204 | 1346629 | 31490 | not reached |
| `src/graph` | 124 | 0 | 12400 | 135934 | 47 | not reached |
| `src/model` | 22 | 0 | 23 | 298 | 0 | not reached |
| `src/tests` | 150 | 0 | 30195 | 94910 | 813 | not reached |
| `src/utils` | 154 | 0 | 50378 | 253003 | 22053 | not reached |
| `src/datasets` | 145 | 0 | 25709 | 383258 | 4160 | not reached |
| `src/examples` | 1 | 0 | 16 | 46 | 0 | not reached |
| `src/overrule` | 67 | 0 | 28072 | 173422 | 9908 | not reached |
| `src/plotting` | 31 | 0 | 551 | 4617 | 0 | not reached |
| `src/refuters` | 219 | 0 | 53955 | 577105 | 8571 | not reached |
| `src/estimators` | 120 | 0 | 19119 | 179055 | 12402 | not reached |
| `src/timeseries` | 55 | 0 | 7534 | 21679 | 3 | not reached |
| `src/do_samplers` | 55 | 0 | 14775 | 55437 | 5 | not reached |
| `src/identifiers` | 214 | 0 | 3784 | 38464 | 1008 | not reached |
| `src/interpreters` | 14 | 0 | 578 | 2866 | 0 | not reached |
| `src` | 38 | 0 | 590 | 3446 | 0 | not reached |
| `src/data_transformers` | 20 | 0 | 12246 | 19672 | 6 | not reached |

| Wall time (analyzer) | 22752 ms |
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
  L1["L1 concrete: 389 findings"]:::l1
  L2["L2 abstract: 1116 findings, 1055 new"]:::l2
  L3["L3 contracts: 0 proved / 0 failed / 0 unknown"]:::l3
  L1 -->|"dedup, escalate"| L2
  L2 -->|"critical functions"| L3
```

| Level | Checks | New vs previous | Functions / VCs | Note |
| --- | --- | --- | --- | --- |
| L1 concrete | 389 findings | — | 2753 functions | observed facts |
| L2 abstract | 1116 findings | 1055 | 2753 functions, 693705 steps | exhaustive over the input abstraction |
| L3 contracts | 0 VCs | 0 failed, 0 unknown | 575 critical functions | specs required |

### 3.3 Escalation and specification gaps

Escalated functions (have at least one L1/L2 finding or a contract): `PC::compute`, `Cpdag::adjacency_matrix`, `Cpdag::directed_edges`, `Cpdag::undirected_edges`, `complete_graph`, `bool_matrix`, `neighbours`, `collect_combinations`, `combinations`, `pc_skeleton`, `orient`, `adjacent`, `build_cpdag`, `FisherZ::partial_correlation`, `GraphLearner::learn_graph`, `correlation_matrix`, `OneHotEncoder::get_feature_names_out`, `OneHotEncoder::transform`, `evaluate_equation`, `PredictionModel::predict`, `fit_one_versus_rest`, `polynomial_features`, `with_intercept_column`, `merge_p_values_average`, `marginal_expectation`, `marginal_expectation_matrix`, `estimate_ftest_pvalue`, `estimate_ftest_pvalue_of_targets`, `predictions_of`, `mean_of_range`, `kernel_sample_indices`, `kernel_based`, `kernel_based_unconditional`, `kernel_based_conditional`, `kernel_evaluate`, `kernel_zscore`, `kernel_width_median`, `kernel_gaussian_kernel`, `kernel_center_kernel_matrix`, `kernel_center_kernel_matrix_regression`, `kernel_uu_product`, `kernel_descending_eigen`, `kernel_product_sum`, `kernel_sum_of_squares`, `kernel_scale_matrix`, `kernel_randomised_test`, `kernel_randomised_conditional_test`, `kernel_random_features`, `random_order`, `relabel_nodes`, `estimate_shapley_values`, `shapley_values_exact`, `evaluate_all_subsets`, `shapley_values_with_early_stopping`, `shapley_values_with_least_squares`, `choose_without_replacement`, `weighted_least_squares`, `auto_missing_frame`, `auto_missing_mixed_frame`, `auto_linear_target`, `auto_non_linear_target`, `auto_linear_labels`, `auto_non_linear_labels`, `auto_relationship_normals`, `auto_statistics_frame`, `auto_draw_statistics`, `auto_multiclass_frame`, `estimate_kl_divergence_categorical`, `estimate_kl_divergence_continuous_knn`, `auto_estimate_kl_divergence`, `distinct_values`, `count_value`, `kth_distance`, `kfold_splits`, `noise_columns`, `noise_data_columns`, `noise_categorical_data`, `noise_fixture`, `noise_two_parent_data`, `ftest_multivariate_independent_fixture`, `stats_with_intercept`, `stats_predict_with`, `unit_change_row`, `whatif_simple_data`, `whatif_simple_model`, `whatif_ace_noise`, `whatif_ace_data`, `whatif_ace_binary_data`, `whatif_categorical_data`, `whatif_categorical_model`, `whatif_discrete_data`, `whatif_discrete_model`, `whatif_ace_model`, `anomaly_fixture`, `anomaly_scores_of_model`, `generalised_cov_based`, `generalised_cov_based_with_categorical`, `residuals_of`, `linear_regression`, `nystroem_fit`, `nystroem_transform`, `rbf_kernel`, `indices_between`, `k_folds_split`, `shuffle_indices_of`, `shapley_fixture_few`, `shapley_set_function`, `setdiff2d`, `geometric_median`, `tree_counts`, `selection_k_folds`, `gaussian_fixture`, `gaussian_2d_fixture`, `exponential_fixture`, `categorical_fixture`, `overlapping_fixture`, `mixed_fixture`, `chars_to_string`, `EqParser::parse_value`, `EqParser::kind`, `predict_equation`, `kernel_categorical_frame`, `kernel_determinism_frame`, `kernel_conditional_determinism_frame`, `evaluate_root_performance`, `evaluate_continuous_performance`, `evaluate_categorical_performance`, `select_values`, `select_labels`, `find_suitable_continuous_distribution`, `StochasticModel::draw_category_samples`, `CausalMechanism::evaluate_categorical`, `rows_without_replacement`, `independence_fixture`, `shuffled_labels`, `auto_ml_train_test_split`, `auto_ml_values_of`, `auto_ml_labels_of`, `inverse_scatter`, `expected_precision`, `mechanism_change_test`, `distribution_change`, `distribution_change_of_graphs`, `difference_of`, `estimate_marginal_distribution_change`, `intrinsic_causal_influence`, `estimate_geometric_median`, `feature_relevance_parent_data`, `anomaly_chain_fixture`, `anomaly_assert_contribution_within`, `anomaly_non_linear_fixture`, `anomaly_gaussian_observations`, `shuffle_split`, `icc_data`, `icc_categorical_data`, `icc_complex_categorical_data`, `icc_only_categorical_data`, `train_regressions`, `compute_alphas`, `group_columns`, `select_array_values`, `categorical_independence_fixture`, `independent_categorical_independence_fixture`, `change_attribution`, `parse_dot`, `parse_dot_edges`, `dot_statements`, `dot_handle_name`, `dot_read_identifier`, `dot_chars_to_string`, `dot_starts_with`, `parse_gml`, `read_gml_block`, `gml_chars_to_string`, `letter_at`, `resampled_design`, `resampled_effect`, `randomize_discrete_column`, `notebook_gcm_data`, `sample_text_with_replacement`, `wfx_noise`, `wfx_treatment_frame`, `wfx_treatment_model`, `wfx_categorical_frame`, `wfx_categorical_model`, `visual_frame`, `notebook_do_sampler_frame`, `notebook_iv_frame`, `ruleset_text`, `brute_force_ate`, `psm_case`, `solve_lp`, `partial_corr`, `join_values`, `complete_columns`, `hermitian_pinv`, `glm_fit`, `gaussian_fit`, `irls_fit`, `weighted_covariance`, `scale_rows`, `percentile`, `jacobi_eigen`, `mat_pinv`, `lstsq`, `ols_fit`, `logistic_predict`, `Matrix::from_rows`, `Matrix::from_columns`, `Matrix::get`, `Matrix::row`, `Matrix::col`, `Matrix::take_rows`, `Matrix::transpose`, `Matrix::mul`, `Matrix::matvec`, `Matrix::matvec_t`, `Random::shuffle`, `Random::sample_with_replacement`, `OrderedSet::at`, `NumpyRandom::new`, `NumpyRandom::next_uint32`, `NumpyRandom::permutation`, `sample_event_days`, `sales_dataset`, `numeric_column`, `discrete_column`, `outcome_at`, `linear_dataset`, `confounded_dataset`, `confounded_data`, `no_confounding_dataset`, `no_confounding_data`, `effect_modifier_dataset`, `effect_modifier_data`, `frontdoor_dataset`, `frontdoor_data`, `node_name`, `parent_value`, `OverlapAnalyzer::fit`, `propensity_overlap`, `cross_fitted_propensity_scores`, `take_rows`, `FeatureBinarizer::fit`, `FeatureBinarizer::transform`, `PricingInstance::eval_singletons`, `remaining_literals`, `rows_holding`, `select_rows`, `take_values`, `conjunction_coverage`, `BooleanRule::solve_program`, `BooleanRule::fit`, `literals_of`, `scores_of`, `BooleanRule::predict`, `choose_variables`, `placebo_categories`, `permute_categories`, `permute_values`, `perturb_categories`, `permute_outcome`, `process_transformations`, `design_of`, `linear_regression_fit`, `linear_regression_predict`, `knn_predict`, `infer_default_kappa_t`, `infer_default_kappa_y`, `kappa_common_causes`, `kappa_from_flips`, `kappa_design`, `kappa_classes`, `svm_fit`, `svm_kernel`, `svm_predict`, `linear_sensitivity_analyzer`, `strength_of`, `design_of_columns`, `forest_best_split`, `forest_mean`, `forest_predict_row`, `network_initial`, `network_forward`, `network_loss_and_gradient`, `network_direction`, `network_fit`, `network_predict`, `CausalEstimator::generalized_linear_model_standard_error`, `CausalEstimator::group_by_effect_modifiers`, `effect_modifier_key`, `CausalEstimator::estimate_propensity_score_weighting`, `CausalEstimator::estimate_propensity_score_matching`, `strata_groups`, `CausalEstimator::estimate_propensity_score_stratification`, `CausalEstimator::strata_labels`, `CausalEstimator::estimate_doubly_robust`, `nearest_rows`, `create_graph_from_networkx_array`, `create_graph_from_csv_text`, `text_lines`, `DoSampler::disrupt_causes_weighting`, `DoSampler::sample_kernel`, `state_propensity_score`, `categorical_treatment_model`, `build_design`, `FlowNetwork::add_edge`, `maximum_flow_residual`, `blocking_flow`, `residual_reachable`, `HittingSetAlgorithm::count_vars`, `HittingSetAlgorithm::modify_count`, `HittingSetAlgorithm::indices_covered`, `DimensionalityReducer::components`, `DimensionalityReducer::reduce_pca`, `DimensionalityReducer::prepare`, `covariance_matrix`, `flip_signs`, `squared_distance`, `edge_key`, `apply_meek_rules`, `pearson`, `DataFrame::numeric`, `DataFrame::discrete`, `PredictionModel::fit`, `ClassificationModel::fit`, `knn_neighbour_rows`, `KnnClassifier::probabilities_of_row`, `noise_samples_of_ancestors`, `design_matrix_of`, `mechanism_of`, `merge_p_values_quantile`, `merge_p_values_fdr`, `centered_ols_fit`, `whatif_validate_interventions`, `whatif_design_matrix`, `whatif_mechanism`, `conditional_anomaly_scores`, `anomaly_scores`, `attribute_anomalies`, `noise_dependent_values`, `validate_pd`, `permutation_orders`, `BayesianGaussianMixtureDistribution::draw_samples`, `silhouette_score`, `sampled_rows`, `ml_max_error`, `ml_categorical_fixture`, `exact_subsets_and_weights`, `weight_of_subset`, `sampled_subsets_and_weights`, `draw_subset_size`, `evaluate_prefix_subsets`, `shapley_values_of_permutation`, `check_convergence`, `subset_of_mask`, `mask_of`, `binomial`, `auto_selection_frame`, `arrow_strength`, `estimate_kl_divergence_of_probabilities`, `check_same_dimension`, `kth_distance_in_column`, `insert_ordered`, `noise_columns_near`, `stats_scaled_sum`, `fdr_bh_adjust`, `refute_causal_structure`, `refute_invertible_model`, `kernel_first_p_value`, `kernel_smallest_p_value`, `estimate_entropy_using_discretization`, `sample_covariance`, `upper_bound`, `knn_distances`, `knn_distances_of_a_column`, `check_input_columns`, `whatif_dot`, `anomaly_sum`, `anomaly_assert_scores`, `regression_based_of_matrices`, `first_indices`, `shapley_values_agree`, `matrix_to_vector`, `compare_rows`, `variance_of_matching_values`, `deviations_of`, `ProbabilisticCausalModel::set_causal_mechanism`, `ProbabilisticCausalModel::set_root_model`, `validate_causal_model_assignment`, `validate_local_structure`, `DecisionTreeClassifier::fit`, `tree_encode`, `tree_build`, `tree_best_split`, `tree_subtract`, `tree_fixture`, `selection_stratified_k_folds`, `log_loss`, `limited_rows`, `complement_of`, `take_labels`, `influence_add`, `equation_components`, `parse_equation_arguments`, `parse_equation_number`, `noise_model_of`, `sanitize_equation`, `parse_equation`, `tokenize_equation`, `call_equation_function`, `CatBoostEncoder::transform_with_target`, `fit`, `fit_causal_model_of_target`, `draw_samples`, `values_of_rows`, `labels_of_rows`, `nmse`, `crps`, `crps_categorical`, `evaluate_invertibility_assumptions`, `evaluate_causal_model`, `mean_squared_error`, `r2_score`, `f1_score`, `uncertainty_multivariate_fixture`, `uncertainty_discrete_fixture`, `unit_change_sum`, `StochasticModel::fit`, `CausalMechanism::evaluate`, `residual_differences`, `parent_relevance`, `independence_categorical_fixture`, `auto_ml_linear_data`, `model_data`, `KernelDensityEstimator1D::fit`, `KernelDensityEstimator1D::density`, `GaussianMixtureDensityEstimator::fit`, `GaussianMixtureDensityEstimator::density`, `m_step`, `e_step`, `change_of_responsibilities`, `dot`, `polynomial_max_error`, `polynomial_product_target`, `polynomial_categorical_target`, `polynomial_class_labels`, `polynomial_correct_count`, `estimate_distribution_change_scores`, `classes_of`, `predictions_of_subset`, `rows_between`, `confidence_intervals`, `eqp_data`, `catboost_same_values`, `evaluation_sum`, `mechanism_arrays_near`, `feature_relevance_categorical_data`, `relationship_test_size`, `stratified_shuffle_split`, `distribution_change_add`, `distribution_change_robust`, `est_scores`, `stratified_folds`, `deal_rows`, `cms_same_result`, `dot_read_quoted`, `dot_attribute_block`, `is_blocked`, `swap_first_row`, `scm_mechanism`, `wfx_dot`, `kappa_list_near`, `centred_covariance`, `variance`, `cov`, `average_rank`, `digamma`, `logistic_fit`, `Matrix::zeros`, `arrays_close`, `pearson_corr`, `kendall_tau`, `DataGeneratingProcess::convert_to_binary`, `dgp_add_bias`, `days_from_civil`, `civil_from_days`, `discretise`, `simple_iv_dataset`, `xy_dataset`, `DataGeneratingProcess::generate_cubic`, `simple_ordered_tree`, `linear_values`, `same_values`, `masked_mean`, `DataGeneratingProcess::generate_quadratic`, `RulesetEstimator::fit`, `OverlapAnalyzer::predict_overlap_support`, `FeatureBinarizer::thresholds_of`, `sample_reference`, `PricingInstance::compute_LB`, `beam_search`, `coverage_column`, `BooleanRule::greedy_round`, `cost_of`, `roc_auc`, `BooleanRule::rules`, `BooleanRule::covers`, `refute_assess_overlap`, `graph_of_adjacency_matrix`, `evalue_rr`, `Transformation::permute`, `simulate_by_bucket`, `treatment_buckets`, `bucket_edges`, `discrete_buckets`, `shift_outcome`, `require_training_frame`, `require_training_outcome`, `add_effect`, `flip_with_confounder`, `kappa_range`, `svm_rho`, `compute_bias_adjusted_terms`, `robustness_value`, `index_of_feature`, `forest_fit`, `forest_max_features`, `forest_candidate_features`, `network_weight_count`, `network_weight_offset`, `network_bias_offset`, `network_parameter_count`, `network_dot`, `network_step`, `CausalEstimator::fit_two_stage_regression`, `equal_score_groups`, `nearest_score`, `kept_strata`, `bubble_match`, `CausalEstimator::effect_on_the_treated`, `CausalEstimator::effect_on_the_control`, `shift_values`, `shift_discrete`, `csv_column`, `search_cumulative`, `do_sample`, `VariableType::from_code`, `variable_type_of`, `upstream_data`, `label_encode`, `level_index`, `string_level_index`, `find_valid_adjustment_sets`, `identify_effect_auto`, `backdoor_assumptions`, `frontdoor_assumptions`, `iv_assumptions`, `mediation_assumptions`, `reverse_of`, `PathVar::update`, `unadjusted_difference`, `adjusted_difference`, `CausalModel::build_estimator`, `CausalModel::refute_estimate`, `meek_orient`, `polynomial_combinations`, `mean_of_column_range`, `select_pair_indices`, `kmeans_labels`, `mixture_squared_distance`, `shapley_values_with_permutations`, `change_attribution_data`, `group_rows`, `binary_logistic_fit`

Functions escalated without any contract (spec gap at L3): `PC::compute (src/cm/pc.mbt:112)`, `Cpdag::adjacency_matrix (src/cm/pc.mbt:138)`, `Cpdag::directed_edges (src/cm/pc.mbt:156)`, `Cpdag::undirected_edges (src/cm/pc.mbt:171)`, `complete_graph (src/cm/pc.mbt:270)`, `bool_matrix (src/cm/pc.mbt:284)`, `neighbours (src/cm/pc.mbt:298)`, `edge_key (src/cm/pc.mbt:311)`, `combinations (src/cm/pc.mbt:321)`, `collect_combinations (src/cm/pc.mbt:337)`, `pc_skeleton (src/cm/pc.mbt:363)`, `orient (src/cm/pc.mbt:417)`, `apply_meek_rules (src/cm/pc.mbt:469)`, `meek_orient (src/cm/pc.mbt:496)`, `adjacent (src/cm/pc.mbt:554)`, `build_cpdag (src/cm/pc.mbt:565)`, `FisherZ::partial_correlation (src/cm/independence.mbt:94)`, `GraphLearner::learn_graph (src/cm/graph_learner.mbt:63)`, `correlation_matrix (src/cm/graph_learner.mbt:88)`, `pearson (src/cm/graph_learner.mbt:108)`, `OneHotEncoder::get_feature_names_out (src/api/encoding.mbt:64)`, `OneHotEncoder::transform (src/api/encoding.mbt:86)`, `DataFrame::numeric (src/api/data_frame.mbt:203)`, `DataFrame::discrete (src/api/data_frame.mbt:215)`, `PredictionModel::fit (src/gcm/ml.mbt:197)`, `PredictionModel::predict (src/gcm/ml.mbt:310)`, `ClassificationModel::fit (src/gcm/ml.mbt:625)`, `fit_one_versus_rest (src/gcm/ml.mbt:726)`, `polynomial_features (src/gcm/ml.mbt:993)`, `polynomial_combinations (src/gcm/ml.mbt:1026)`, `with_intercept_column (src/gcm/ml.mbt:1051)`, `knn_neighbour_rows (src/gcm/ml.mbt:1228)`, `squared_distance (src/gcm/ml.mbt:1321)`, `KnnClassifier::probabilities_of_row (src/gcm/ml.mbt:1445)`, `noise_samples_of_ancestors (src/gcm/noise.mbt:102)`, `design_matrix_of (src/gcm/noise.mbt:256)`, `mechanism_of (src/gcm/noise.mbt:291)`, `merge_p_values_average (src/gcm/stats.mbt:54)`, `merge_p_values_quantile (src/gcm/stats.mbt:108)`, `merge_p_values_fdr (src/gcm/stats.mbt:191)`, `marginal_expectation (src/gcm/stats.mbt:277)`, `marginal_expectation_matrix (src/gcm/stats.mbt:313)`, `estimate_ftest_pvalue (src/gcm/stats.mbt:403)`, `estimate_ftest_pvalue_of_targets (src/gcm/stats.mbt:435)`, `centered_ols_fit (src/gcm/stats.mbt:515)`, `predictions_of (src/gcm/stats.mbt:550)`, `mean_of_column_range (src/gcm/stats.mbt:594)`, `mean_of_range (src/gcm/stats.mbt:609)`, `kernel_based (src/gcm/kernel.mbt:44)`, `kernel_based_unconditional (src/gcm/kernel.mbt:84)`, `kernel_based_conditional (src/gcm/kernel.mbt:126)`, `kernel_evaluate (src/gcm/kernel.mbt:171)`, `kernel_zscore (src/gcm/kernel.mbt:224)`, `kernel_width_median (src/gcm/kernel.mbt:249)`, `kernel_gaussian_kernel (src/gcm/kernel.mbt:289)`, `kernel_center_kernel_matrix (src/gcm/kernel.mbt:307)`, `kernel_center_kernel_matrix_regression (src/gcm/kernel.mbt:341)`, `kernel_uu_product (src/gcm/kernel.mbt:437)`, `kernel_descending_eigen (src/gcm/kernel.mbt:470)`, `kernel_product_sum (src/gcm/kernel.mbt:509)`, `kernel_sum_of_squares (src/gcm/kernel.mbt:521)`, `kernel_scale_matrix (src/gcm/kernel.mbt:544)`, `kernel_sample_indices (src/gcm/kernel.mbt:603)`, `kernel_randomised_test (src/gcm/kernel.mbt:730)`, `kernel_randomised_conditional_test (src/gcm/kernel.mbt:760)`, `kernel_random_features (src/gcm/kernel.mbt:835)`, `whatif_validate_interventions (src/gcm/whatif.mbt:480)`, `whatif_design_matrix (src/gcm/whatif.mbt:493)`, `whatif_mechanism (src/gcm/whatif.mbt:512)`, `conditional_anomaly_scores (src/gcm/anomaly.mbt:434)`, `anomaly_scores (src/gcm/anomaly.mbt:467)`, `attribute_anomalies (src/gcm/anomaly.mbt:603)`, `noise_dependent_values (src/gcm/anomaly.mbt:811)`, `validate_pd (src/gcm/falsify.mbt:826)`, `select_pair_indices (src/gcm/falsify.mbt:902)`, `permutation_orders (src/gcm/falsify.mbt:1218)`, `random_order (src/gcm/falsify.mbt:1259)`, `relabel_nodes (src/gcm/falsify.mbt:1290)`, `BayesianGaussianMixtureDistribution::draw_samples (src/gcm/mixture.mbt:136)`, `kmeans_labels (src/gcm/mixture.mbt:249)`, `silhouette_score (src/gcm/mixture.mbt:319)`, `sampled_rows (src/gcm/mixture.mbt:390)`, `mixture_squared_distance (src/gcm/mixture.mbt:439)`, `ml_max_error (src/gcm/ml_test.mbt:29)`, `ml_categorical_fixture (src/gcm/ml_test.mbt:51)`, `estimate_shapley_values (src/gcm/shapley.mbt:213)`, `shapley_values_exact (src/gcm/shapley.mbt:290)`, `evaluate_all_subsets (src/gcm/shapley.mbt:328)`, `shapley_values_with_permutations (src/gcm/shapley.mbt:357)`, `shapley_values_with_early_stopping (src/gcm/shapley.mbt:404)`, `shapley_values_with_least_squares (src/gcm/shapley.mbt:498)`, `exact_subsets_and_weights (src/gcm/shapley.mbt:530)`, `weight_of_subset (src/gcm/shapley.mbt:581)`, `sampled_subsets_and_weights (src/gcm/shapley.mbt:603)`, `draw_subset_size (src/gcm/shapley.mbt:664)`, `choose_without_replacement (src/gcm/shapley.mbt:683)`, `weighted_least_squares (src/gcm/shapley.mbt:710)`, `evaluate_prefix_subsets (src/gcm/shapley.mbt:751)`, `shapley_values_of_permutation (src/gcm/shapley.mbt:776)`, `check_convergence (src/gcm/shapley.mbt:806)`, `subset_of_mask (src/gcm/shapley.mbt:829)`, `mask_of (src/gcm/shapley.mbt:855)`, `binomial (src/gcm/shapley.mbt:867)`, `combinations (src/gcm/shapley.mbt:893)`, `auto_missing_frame (src/gcm/auto_test.mbt:66)`, `auto_missing_mixed_frame (src/gcm/auto_test.mbt:121)`, `auto_linear_target (src/gcm/auto_test.mbt:482)`, `auto_non_linear_target (src/gcm/auto_test.mbt:498)`, `auto_linear_labels (src/gcm/auto_test.mbt:521)`, `auto_non_linear_labels (src/gcm/auto_test.mbt:546)`, `auto_selection_frame (src/gcm/auto_test.mbt:560)`, `auto_relationship_normals (src/gcm/auto_test.mbt:1342)`, `auto_statistics_frame (src/gcm/auto_test.mbt:1634)`, `auto_draw_statistics (src/gcm/auto_test.mbt:1668)`, `auto_multiclass_frame (src/gcm/auto_test.mbt:1752)`, `arrow_strength (src/gcm/influence.mbt:114)`, `estimate_kl_divergence_categorical (src/gcm/divergence.mbt:67)`, `estimate_kl_divergence_of_probabilities (src/gcm/divergence.mbt:89)`, `estimate_kl_divergence_continuous_knn (src/gcm/divergence.mbt:143)`, `auto_estimate_kl_divergence (src/gcm/divergence.mbt:339)`, `check_same_dimension (src/gcm/divergence.mbt:359)`, `distinct_values (src/gcm/divergence.mbt:390)`, `count_value (src/gcm/divergence.mbt:414)`, `kth_distance (src/gcm/divergence.mbt:432)`, `kth_distance_in_column (src/gcm/divergence.mbt:475)`, `insert_ordered (src/gcm/divergence.mbt:547)`, `kfold_splits (src/gcm/divergence.mbt:565)`, `noise_columns_near (src/gcm/noise_test.mbt:58)`, `noise_columns (src/gcm/noise_test.mbt:90)`, `noise_data_columns (src/gcm/noise_test.mbt:118)`, `noise_categorical_data (src/gcm/noise_test.mbt:149)`, `noise_fixture (src/gcm/noise_test.mbt:189)`, `noise_two_parent_data (src/gcm/noise_test.mbt:281)`, `stats_scaled_sum (src/gcm/stats_test.mbt:87)`, `ftest_multivariate_independent_fixture (src/gcm/stats_test.mbt:217)`, `stats_with_intercept (src/gcm/stats_test.mbt:360)`, `stats_predict_with (src/gcm/stats_test.mbt:374)`, `fdr_bh_adjust (src/gcm/validation.mbt:312)`, `refute_causal_structure (src/gcm/validation.mbt:496)`, `refute_invertible_model (src/gcm/validation.mbt:619)`, `kernel_first_p_value (src/gcm/kernel_test.mbt:106)`, `kernel_smallest_p_value (src/gcm/kernel_test.mbt:112)`, `estimate_entropy_using_discretization (src/gcm/uncertainty.mbt:92)`, `sample_covariance (src/gcm/uncertainty.mbt:240)`, `upper_bound (src/gcm/uncertainty.mbt:291)`, `knn_distances (src/gcm/uncertainty.mbt:317)`, `knn_distances_of_a_column (src/gcm/uncertainty.mbt:359)`, `unit_change_row (src/gcm/unit_change.mbt:273)`, `check_input_columns (src/gcm/unit_change.mbt:386)`, `whatif_simple_data (src/gcm/whatif_test.mbt:77)`, `whatif_simple_model (src/gcm/whatif_test.mbt:102)`, `whatif_dot (src/gcm/whatif_test.mbt:158)`, `whatif_ace_noise (src/gcm/whatif_test.mbt:173)`, `whatif_ace_data (src/gcm/whatif_test.mbt:202)`, `whatif_ace_binary_data (src/gcm/whatif_test.mbt:230)`, `whatif_categorical_data (src/gcm/whatif_test.mbt:275)`, `whatif_categorical_model (src/gcm/whatif_test.mbt:304)`, `whatif_discrete_data (src/gcm/whatif_test.mbt:330)`, `whatif_discrete_model (src/gcm/whatif_test.mbt:356)`, `whatif_ace_model (src/gcm/whatif_test.mbt:379)`, `anomaly_sum (src/gcm/anomaly_test.mbt:69)`, `anomaly_fixture (src/gcm/anomaly_test.mbt:96)`, `anomaly_assert_scores (src/gcm/anomaly_test.mbt:211)`, `anomaly_scores_of_model (src/gcm/anomaly_test.mbt:224)`, `regression_based_of_matrices (src/gcm/independence.mbt:113)`, `generalised_cov_based (src/gcm/independence.mbt:272)`, `generalised_cov_based_with_categorical (src/gcm/independence.mbt:359)`, `residuals_of (src/gcm/independence.mbt:384)`, `linear_regression (src/gcm/independence.mbt:416)`, `nystroem_fit (src/gcm/independence.mbt:459)`, `nystroem_transform (src/gcm/independence.mbt:494)`, `rbf_kernel (src/gcm/independence.mbt:507)`, `k_folds_split (src/gcm/independence.mbt:533)`, `first_indices (src/gcm/independence.mbt:561)`, `indices_between (src/gcm/independence.mbt:572)`, `select_rows (src/gcm/independence.mbt:589)`, `shapley_fixture_few (src/gcm/shapley_test.mbt:57)`, `shapley_set_function (src/gcm/shapley_test.mbt:81)`, `shapley_values_agree (src/gcm/shapley_test.mbt:145)`, `matrix_to_vector (src/gcm/util_general.mbt:22)`, `setdiff2d (src/gcm/util_general.mbt:35)`, `compare_rows (src/gcm/util_general.mbt:72)`, `variance_of_matching_values (src/gcm/util_general.mbt:120)`, `deviations_of (src/gcm/util_general.mbt:138)`, `geometric_median (src/gcm/util_general.mbt:161)`, `ProbabilisticCausalModel::set_causal_mechanism (src/gcm/causal_models.mbt:72)`, `ProbabilisticCausalModel::set_root_model (src/gcm/causal_models.mbt:89)`, `validate_causal_model_assignment (src/gcm/causal_models.mbt:248)`, `validate_local_structure (src/gcm/causal_models.mbt:291)`, `DecisionTreeClassifier::fit (src/gcm/decision_tree.mbt:81)`, `tree_encode (src/gcm/decision_tree.mbt:173)`, `tree_build (src/gcm/decision_tree.mbt:198)`, `tree_best_split (src/gcm/decision_tree.mbt:253)`, `tree_counts (src/gcm/decision_tree.mbt:313)`, `tree_subtract (src/gcm/decision_tree.mbt:338)`, `tree_fixture (src/gcm/decision_tree.mbt:431)`, `selection_k_folds (src/gcm/auto_selection.mbt:381)`, `selection_stratified_k_folds (src/gcm/auto_selection.mbt:405)`, `log_loss (src/gcm/auto_selection.mbt:447)`, `limited_rows (src/gcm/auto_selection.mbt:553)`, `complement_of (src/gcm/auto_selection.mbt:566)`, `shuffle_indices_of (src/gcm/auto_selection.mbt:600)`, `take_values (src/gcm/auto_selection.mbt:619)`, `take_labels (src/gcm/auto_selection.mbt:631)`, `influence_add (src/gcm/influence_test.mbt:105)`, `gaussian_fixture (src/gcm/divergence_test.mbt:117)`, `gaussian_2d_fixture (src/gcm/divergence_test.mbt:126)`, `exponential_fixture (src/gcm/divergence_test.mbt:141)`, `categorical_fixture (src/gcm/divergence_test.mbt:150)`, `overlapping_fixture (src/gcm/divergence_test.mbt:159)`, `mixed_fixture (src/gcm/divergence_test.mbt:191)`, `equation_components (src/gcm/equation_parser.mbt:212)`, `parse_equation_arguments (src/gcm/equation_parser.mbt:371)`, `parse_equation_number (src/gcm/equation_parser.mbt:395)`, `noise_model_of (src/gcm/equation_parser.mbt:434)`, `sanitize_equation (src/gcm/equation_parser.mbt:483)`, `chars_to_string (src/gcm/equation_parser.mbt:530)`, `parse_equation (src/gcm/equation_parser.mbt:574)`, `tokenize_equation (src/gcm/equation_parser.mbt:625)`, `EqParser::parse_value (src/gcm/equation_parser.mbt:752)`, `EqParser::kind (src/gcm/equation_parser.mbt:797)`, `predict_equation (src/gcm/equation_parser.mbt:807)`, `evaluate_equation (src/gcm/equation_parser.mbt:822)`, `call_equation_function (src/gcm/equation_parser.mbt:912)`, `kernel_categorical_frame (src/gcm/kernel_testdata.mbt:39)`, `kernel_determinism_frame (src/gcm/kernel_testdata.mbt:69)`, `kernel_conditional_determinism_frame (src/gcm/kernel_testdata.mbt:93)`, `CatBoostEncoder::transform_with_target (src/gcm/catboost_encoder.mbt:107)`, `fit (src/gcm/fitting_sampling.mbt:32)`, `fit_causal_model_of_target (src/gcm/fitting_sampling.mbt:58)`, `draw_samples (src/gcm/fitting_sampling.mbt:161)`, `values_of_rows (src/gcm/fitting_sampling.mbt:258)`, `labels_of_rows (src/gcm/fitting_sampling.mbt:270)`, `nmse (src/gcm/model_evaluation.mbt:907)`, `crps (src/gcm/model_evaluation.mbt:951)`, `crps_categorical (src/gcm/model_evaluation.mbt:996)`, `evaluate_invertibility_assumptions (src/gcm/model_evaluation.mbt:1085)`, `evaluate_root_performance (src/gcm/model_evaluation.mbt:1197)`, `evaluate_continuous_performance (src/gcm/model_evaluation.mbt:1273)`, `evaluate_categorical_performance (src/gcm/model_evaluation.mbt:1373)`, `evaluate_causal_model (src/gcm/model_evaluation.mbt:1533)`, `mean_squared_error (src/gcm/model_evaluation.mbt:1729)`, `r2_score (src/gcm/model_evaluation.mbt:1756)`, `f1_score (src/gcm/model_evaluation.mbt:1794)`, `select_values (src/gcm/model_evaluation.mbt:1892)`, `select_labels (src/gcm/model_evaluation.mbt:1905)`, `uncertainty_multivariate_fixture (src/gcm/uncertainty_test.mbt:76)`, `uncertainty_discrete_fixture (src/gcm/uncertainty_test.mbt:102)`, `unit_change_sum (src/gcm/unit_change_test.mbt:66)`, `StochasticModel::fit (src/gcm/causal_mechanisms.mbt:282)`, `find_suitable_continuous_distribution (src/gcm/causal_mechanisms.mbt:511)`, `StochasticModel::draw_category_samples (src/gcm/causal_mechanisms.mbt:581)`, `CausalMechanism::evaluate (src/gcm/causal_mechanisms.mbt:890)`, `CausalMechanism::evaluate_categorical (src/gcm/causal_mechanisms.mbt:925)`, `residual_differences (src/gcm/causal_mechanisms.mbt:1061)`, `parent_relevance (src/gcm/feature_relevance.mbt:191)`, `rows_without_replacement (src/gcm/feature_relevance.mbt:331)`, `independence_fixture (src/gcm/independence_test.mbt:41)`, `independence_categorical_fixture (src/gcm/independence_test.mbt:224)`, `shuffled_labels (src/gcm/independence_test.mbt:255)`, `auto_ml_linear_data (src/gcm/ml_autogluon_test.mbt:29)`, `auto_ml_train_test_split (src/gcm/ml_autogluon_test.mbt:76)`, `auto_ml_values_of (src/gcm/ml_autogluon_test.mbt:95)`, `auto_ml_labels_of (src/gcm/ml_autogluon_test.mbt:108)`, `model_data (src/gcm/causal_models_test.mbt:39)`, `KernelDensityEstimator1D::fit (src/gcm/density_estimators.mbt:61)`, `KernelDensityEstimator1D::density (src/gcm/density_estimators.mbt:102)`, `GaussianMixtureDensityEstimator::fit (src/gcm/density_estimators.mbt:260)`, `GaussianMixtureDensityEstimator::density (src/gcm/density_estimators.mbt:297)`, `m_step (src/gcm/density_estimators.mbt:403)`, `e_step (src/gcm/density_estimators.mbt:486)`, `expected_precision (src/gcm/density_estimators.mbt:571)`, `inverse_scatter (src/gcm/density_estimators.mbt:592)`, `change_of_responsibilities (src/gcm/density_estimators.mbt:686)`, `dot (src/gcm/density_estimators.mbt:704)`, `polynomial_max_error (src/gcm/ml_polynomial_test.mbt:31)`, `polynomial_product_target (src/gcm/ml_polynomial_test.mbt:63)`, `polynomial_categorical_target (src/gcm/ml_polynomial_test.mbt:116)`, `polynomial_class_labels (src/gcm/ml_polynomial_test.mbt:310)`, `polynomial_correct_count (src/gcm/ml_polynomial_test.mbt:327)`, `mechanism_change_test (src/gcm/distribution_change.mbt:250)`, `distribution_change (src/gcm/distribution_change.mbt:349)`, `distribution_change_of_graphs (src/gcm/distribution_change.mbt:400)`, `estimate_distribution_change_scores (src/gcm/distribution_change.mbt:431)`, `difference_of (src/gcm/distribution_change.mbt:487)`, `estimate_marginal_distribution_change (src/gcm/distribution_change.mbt:570)`, `intrinsic_causal_influence (src/gcm/intrinsic_influence.mbt:251)`, `classes_of (src/gcm/intrinsic_influence.mbt:514)`, `predictions_of_subset (src/gcm/intrinsic_influence.mbt:584)`, `rows_between (src/gcm/intrinsic_influence.mbt:650)`, `confidence_intervals (src/gcm/confidence_intervals.mbt:28)`, `estimate_geometric_median (src/gcm/confidence_intervals.mbt:72)`, `eqp_data (src/gcm/equation_parser_test.mbt:25)`, `catboost_same_values (src/gcm/catboost_encoder_test.mbt:52)`, `evaluation_sum (src/gcm/model_evaluation_test.mbt:76)`, `mechanism_arrays_near (src/gcm/causal_mechanisms_test.mbt:15)`, `feature_relevance_parent_data (src/gcm/feature_relevance_test.mbt:187)`, `feature_relevance_categorical_data (src/gcm/feature_relevance_test.mbt:214)`, `anomaly_chain_fixture (src/gcm/anomaly_attribution_test.mbt:51)`, `anomaly_assert_contribution_within (src/gcm/anomaly_attribution_test.mbt:152)`, `anomaly_non_linear_fixture (src/gcm/anomaly_attribution_test.mbt:329)`, `anomaly_gaussian_observations (src/gcm/anomaly_attribution_test.mbt:475)`, `relationship_test_size (src/gcm/auto_linear_relationship.mbt:190)`, `shuffle_split (src/gcm/auto_linear_relationship.mbt:209)`, `stratified_shuffle_split (src/gcm/auto_linear_relationship.mbt:237)`, `distribution_change_add (src/gcm/distribution_change_test.mbt:83)`, `icc_data (src/gcm/intrinsic_influence_test.mbt:73)`, `icc_categorical_data (src/gcm/intrinsic_influence_test.mbt:103)`, `icc_complex_categorical_data (src/gcm/intrinsic_influence_test.mbt:139)`, `icc_only_categorical_data (src/gcm/intrinsic_influence_test.mbt:198)`, `distribution_change_robust (src/gcm/distribution_change_robust.mbt:220)`, `est_scores (src/gcm/distribution_change_robust.mbt:421)`, `train_regressions (src/gcm/distribution_change_robust.mbt:615)`, `compute_alphas (src/gcm/distribution_change_robust.mbt:689)`, `group_columns (src/gcm/distribution_change_robust.mbt:861)`, `select_array_values (src/gcm/distribution_change_robust.mbt:904)`, `stratified_folds (src/gcm/distribution_change_robust.mbt:969)`, `deal_rows (src/gcm/distribution_change_robust.mbt:1040)`, `cms_same_result (src/gcm/confidence_intervals_cms_test.mbt:138)`, `categorical_independence_fixture (src/gcm/independence_categorical_test.mbt:40)`, `independent_categorical_independence_fixture (src/gcm/independence_categorical_test.mbt:76)`, `change_attribution_data (src/gcm/distribution_change_robust_test.mbt:67)`, `change_attribution (src/gcm/distribution_change_robust_test.mbt:140)`, `parse_dot (src/graph/dot.mbt:22)`, `parse_dot_edges (src/graph/dot.mbt:54)`, `dot_statements (src/graph/dot.mbt:102)`, `dot_handle_name (src/graph/dot.mbt:136)`, `dot_read_quoted (src/graph/dot.mbt:169)`, `dot_read_identifier (src/graph/dot.mbt:182)`, `dot_attribute_block (src/graph/dot.mbt:201)`, `dot_starts_with (src/graph/dot.mbt:340)`, `dot_chars_to_string (src/graph/dot.mbt:373)`, `parse_gml (src/graph/gml.mbt:27)`, `read_gml_block (src/graph/gml.mbt:104)`, `gml_chars_to_string (src/graph/gml.mbt:272)`, `is_blocked (src/graph/d_separation.mbt:188)`, `letter_at (src/graph/graph_readers_test.mbt:81)`, `resampled_design (src/tests/gcm.mbt:71)`, `resampled_effect (src/tests/gcm.mbt:89)`, `swap_first_row (src/tests/glm.mbt:47)`, `randomize_discrete_column (src/tests/glm.mbt:85)`, `scm_mechanism (src/tests/gcm_scm.mbt:96)`, `notebook_gcm_data (src/tests/notebooks.mbt:47)`, `sample_text_with_replacement (src/tests/estimators.mbt:160)`, `wfx_dot (src/tests/gcm_whatif.mbt:109)`, `wfx_noise (src/tests/gcm_whatif.mbt:124)`, `wfx_treatment_frame (src/tests/gcm_whatif.mbt:164)`, `wfx_treatment_model (src/tests/gcm_whatif.mbt:203)`, `wfx_categorical_frame (src/tests/gcm_whatif.mbt:233)`, `wfx_categorical_model (src/tests/gcm_whatif.mbt:269)`, `visual_frame (src/tests/interpreters.mbt:14)`, `notebook_do_sampler_frame (src/tests/notebook_cases.mbt:281)`, `notebook_iv_frame (src/tests/notebook_cases.mbt:460)`, `kappa_list_near (src/tests/kappa_inference.mbt:76)`, `ruleset_text (src/tests/assess_overlap_refuter.mbt:79)`, `brute_force_ate (src/tests/propensity_score_matching.mbt:17)`, `psm_case (src/tests/propensity_score_matching.mbt:67)`, `solve_lp (src/utils/lp.mbt:38)`, `partial_corr (src/utils/cit.mbt:66)`, `join_values (src/utils/cit.mbt:179)`, `complete_columns (src/utils/cit.mbt:203)`, `covariance_matrix (src/utils/cit.mbt:259)`, `centred_covariance (src/utils/cit.mbt:281)`, `hermitian_pinv (src/utils/cit.mbt:305)`, `glm_fit (src/utils/glm.mbt:114)`, `gaussian_fit (src/utils/glm.mbt:140)`, `irls_fit (src/utils/glm.mbt:160)`, `weighted_least_squares (src/utils/glm.mbt:243)`, `weighted_covariance (src/utils/glm.mbt:258)`, `scale_rows (src/utils/glm.mbt:266)`, `variance (src/utils/stats.mbt:26)`, `cov (src/utils/stats.mbt:66)`, `percentile (src/utils/stats.mbt:102)`, `average_rank (src/utils/stats.mbt:128)`, `digamma (src/utils/stats.mbt:410)`, `jacobi_eigen (src/utils/linalg.mbt:137)`, `mat_pinv (src/utils/linalg.mbt:220)`, `lstsq (src/utils/linalg.mbt:257)`, `ols_fit (src/utils/linalg.mbt:312)`, `logistic_fit (src/utils/linalg.mbt:401)`, `logistic_predict (src/utils/linalg.mbt:497)`, `Matrix::zeros (src/utils/matrix.mbt:15)`, `Matrix::from_rows (src/utils/matrix.mbt:35)`, `Matrix::from_columns (src/utils/matrix.mbt:60)`, `Matrix::get (src/utils/matrix.mbt:86)`, `Matrix::row (src/utils/matrix.mbt:98)`, `Matrix::col (src/utils/matrix.mbt:108)`, `Matrix::take_rows (src/utils/matrix.mbt:121)`, `Matrix::transpose (src/utils/matrix.mbt:142)`, `Matrix::mul (src/utils/matrix.mbt:154)`, `Matrix::matvec (src/utils/matrix.mbt:172)`, `Matrix::matvec_t (src/utils/matrix.mbt:186)`, `Random::shuffle (src/utils/random.mbt:109)`, `Random::sample_with_replacement (src/utils/random.mbt:125)`, `arrays_close (src/utils/glm_test.mbt:69)`, `OrderedSet::at (src/utils/ordered_set.mbt:75)`, `NumpyRandom::new (src/utils/numpy_random.mbt:82)`, `NumpyRandom::next_uint32 (src/utils/numpy_random.mbt:97)`, `NumpyRandom::permutation (src/utils/numpy_random.mbt:296)`, `mask_of (src/utils/numpy_random.mbt:389)`, `pearson_corr (src/utils/distributions.mbt:194)`, `kendall_tau (src/utils/distributions.mbt:235)`, `DataGeneratingProcess::convert_to_binary (src/datasets/dgp.mbt:268)`, `dgp_add_bias (src/datasets/dgp.mbt:506)`, `sales_dataset (src/datasets/sales.mbt:128)`, `sample_event_days (src/datasets/sales.mbt:303)`, `days_from_civil (src/datasets/sales.mbt:390)`, `civil_from_days (src/datasets/sales.mbt:402)`, `discretise (src/datasets/datasets.mbt:645)`, `numeric_column (src/datasets/datasets.mbt:670)`, `discrete_column (src/datasets/datasets.mbt:684)`, `outcome_at (src/datasets/datasets.mbt:732)`, `linear_dataset (src/datasets/datasets.mbt:793)`, `simple_iv_dataset (src/datasets/datasets.mbt:1206)`, `xy_dataset (src/datasets/datasets.mbt:1275)`, `confounded_dataset (src/datasets/datasets.mbt:1440)`, `confounded_data (src/datasets/datasets.mbt:1446)`, `no_confounding_dataset (src/datasets/datasets.mbt:1456)`, `no_confounding_data (src/datasets/datasets.mbt:1462)`, `effect_modifier_dataset (src/datasets/datasets.mbt:1472)`, `effect_modifier_data (src/datasets/datasets.mbt:1478)`, `frontdoor_dataset (src/datasets/datasets.mbt:1505)`, `frontdoor_data (src/datasets/datasets.mbt:1511)`, `DataGeneratingProcess::generate_cubic (src/datasets/dgp_cubic.mbt:9)`, `simple_ordered_tree (src/datasets/random_graph.mbt:199)`, `node_name (src/datasets/random_graph.mbt:229)`, `linear_values (src/datasets/random_graph.mbt:695)`, `parent_value (src/datasets/random_graph.mbt:721)`, `same_values (src/datasets/datasets_test.mbt:15)`, `masked_mean (src/datasets/datasets_test.mbt:44)`, `DataGeneratingProcess::generate_quadratic (src/datasets/dgp_quadratic.mbt:10)`, `distinct_values (src/overrule/types.mbt:94)`, `RulesetEstimator::fit (src/overrule/ruleset.mbt:75)`, `OverlapAnalyzer::fit (src/overrule/analyzer.mbt:190)`, `OverlapAnalyzer::predict_overlap_support (src/overrule/analyzer.mbt:323)`, `propensity_overlap (src/overrule/analyzer.mbt:362)`, `cross_fitted_propensity_scores (src/overrule/analyzer.mbt:382)`, `take_rows (src/overrule/analyzer.mbt:435)`, `stratified_folds (src/overrule/analyzer.mbt:456)`, `FeatureBinarizer::fit (src/overrule/binarizer.mbt:42)`, `FeatureBinarizer::thresholds_of (src/overrule/binarizer.mbt:66)`, `FeatureBinarizer::transform (src/overrule/binarizer.mbt:90)`, `sample_reference (src/overrule/binarizer.mbt:180)`, `PricingInstance::eval_singletons (src/overrule/beam_search.mbt:40)`, `PricingInstance::compute_LB (src/overrule/beam_search.mbt:72)`, `remaining_literals (src/overrule/beam_search.mbt:267)`, `rows_holding (src/overrule/beam_search.mbt:299)`, `select_rows (src/overrule/beam_search.mbt:316)`, `take_values (src/overrule/beam_search.mbt:326)`, `beam_search (src/overrule/beam_search.mbt:346)`, `conjunction_coverage (src/overrule/boolean_rule.mbt:75)`, `group_rows (src/overrule/boolean_rule.mbt:107)`, `coverage_column (src/overrule/boolean_rule.mbt:141)`, `BooleanRule::solve_program (src/overrule/boolean_rule.mbt:171)`, `BooleanRule::fit (src/overrule/boolean_rule.mbt:253)`, `residuals_of (src/overrule/boolean_rule.mbt:360)`, `BooleanRule::greedy_round (src/overrule/boolean_rule.mbt:456)`, `cost_of (src/overrule/boolean_rule.mbt:533)`, `literals_of (src/overrule/boolean_rule.mbt:582)`, `scores_of (src/overrule/boolean_rule.mbt:592)`, `roc_auc (src/overrule/boolean_rule.mbt:612)`, `BooleanRule::rules (src/overrule/boolean_rule.mbt:653)`, `BooleanRule::covers (src/overrule/boolean_rule.mbt:687)`, `BooleanRule::predict (src/overrule/boolean_rule.mbt:701)`, `ruleset_text (src/overrule/overrule_test.mbt:94)`, `refute_assess_overlap (src/overrule/assess_overlap.mbt:24)`, `graph_of_adjacency_matrix (src/plotting/plotting.mbt:251)`, `evalue_rr (src/refuters/evalue.mbt:377)`, `choose_variables (src/refuters/refuters.mbt:316)`, `placebo_categories (src/refuters/refuters.mbt:671)`, `permute_categories (src/refuters/refuters.mbt:713)`, `permute_values (src/refuters/refuters.mbt:726)`, `take_rows (src/refuters/refuters.mbt:857)`, `perturb_categories (src/refuters/refuters.mbt:966)`, `Transformation::permute (src/refuters/dummy_outcome.mbt:124)`, `simulate_by_bucket (src/refuters/dummy_outcome.mbt:366)`, `treatment_buckets (src/refuters/dummy_outcome.mbt:490)`, `bucket_edges (src/refuters/dummy_outcome.mbt:531)`, `discrete_buckets (src/refuters/dummy_outcome.mbt:615)`, `shift_outcome (src/refuters/dummy_outcome.mbt:663)`, `take_values (src/refuters/dummy_outcome.mbt:737)`, `process_transformations (src/refuters/dummy_outcome.mbt:765)`, `require_training_frame (src/refuters/dummy_outcome.mbt:857)`, `require_training_outcome (src/refuters/dummy_outcome.mbt:874)`, `permute_outcome (src/refuters/dummy_outcome.mbt:919)`, `design_of (src/refuters/dummy_outcome.mbt:947)`, `linear_regression_fit (src/refuters/dummy_outcome.mbt:963)`, `linear_regression_predict (src/refuters/dummy_outcome.mbt:981)`, `knn_predict (src/refuters/dummy_outcome.mbt:994)`, `add_effect (src/refuters/add_unobserved.mbt:134)`, `flip_with_confounder (src/refuters/add_unobserved.mbt:157)`, `infer_default_kappa_t (src/refuters/kappa_inference.mbt:42)`, `infer_default_kappa_y (src/refuters/kappa_inference.mbt:66)`, `kappa_common_causes (src/refuters/kappa_inference.mbt:93)`, `kappa_from_flips (src/refuters/kappa_inference.mbt:126)`, `kappa_range (src/refuters/kappa_inference.mbt:209)`, `kappa_design (src/refuters/kappa_inference.mbt:239)`, `kappa_classes (src/refuters/kappa_inference.mbt:256)`, `svm_kernel (src/refuters/dummy_outcome_svm.mbt:61)`, `svm_rho (src/refuters/dummy_outcome_svm.mbt:121)`, `svm_fit (src/refuters/dummy_outcome_svm.mbt:169)`, `svm_predict (src/refuters/dummy_outcome_svm.mbt:380)`, `linear_sensitivity_analyzer (src/refuters/linear_sensitivity.mbt:246)`, `compute_bias_adjusted_terms (src/refuters/linear_sensitivity.mbt:438)`, `robustness_value (src/refuters/linear_sensitivity.mbt:520)`, `strength_of (src/refuters/linear_sensitivity.mbt:566)`, `index_of_feature (src/refuters/linear_sensitivity.mbt:579)`, `design_of_columns (src/refuters/linear_sensitivity.mbt:595)`, `forest_fit (src/refuters/dummy_outcome_models.mbt:82)`, `forest_max_features (src/refuters/dummy_outcome_models.mbt:143)`, `forest_candidate_features (src/refuters/dummy_outcome_models.mbt:166)`, `forest_best_split (src/refuters/dummy_outcome_models.mbt:268)`, `forest_mean (src/refuters/dummy_outcome_models.mbt:360)`, `forest_predict_row (src/refuters/dummy_outcome_models.mbt:373)`, `network_weight_count (src/refuters/dummy_outcome_network.mbt:89)`, `network_weight_offset (src/refuters/dummy_outcome_network.mbt:99)`, `network_bias_offset (src/refuters/dummy_outcome_network.mbt:112)`, `network_parameter_count (src/refuters/dummy_outcome_network.mbt:122)`, `network_initial (src/refuters/dummy_outcome_network.mbt:143)`, `network_forward (src/refuters/dummy_outcome_network.mbt:192)`, `network_loss_and_gradient (src/refuters/dummy_outcome_network.mbt:248)`, `network_dot (src/refuters/dummy_outcome_network.mbt:346)`, `network_step (src/refuters/dummy_outcome_network.mbt:366)`, `network_direction (src/refuters/dummy_outcome_network.mbt:383)`, `network_fit (src/refuters/dummy_outcome_network.mbt:445)`, `network_predict (src/refuters/dummy_outcome_network.mbt:568)`, `CausalEstimator::generalized_linear_model_standard_error (src/estimators/fit.mbt:488)`, `CausalEstimator::fit_two_stage_regression (src/estimators/two_stage.mbt:89)`, `CausalEstimator::group_by_effect_modifiers (src/estimators/conditional.mbt:66)`, `effect_modifier_key (src/estimators/conditional.mbt:178)`, `CausalEstimator::estimate_propensity_score_weighting (src/estimators/propensity_score.mbt:65)`, `CausalEstimator::estimate_propensity_score_matching (src/estimators/propensity_score.mbt:161)`, `equal_score_groups (src/estimators/propensity_score.mbt:255)`, `nearest_score (src/estimators/propensity_score.mbt:279)`, `CausalEstimator::estimate_propensity_score_stratification (src/estimators/propensity_score.mbt:329)`, `strata_groups (src/estimators/propensity_score.mbt:420)`, `kept_strata (src/estimators/propensity_score.mbt:498)`, `CausalEstimator::strata_labels (src/estimators/propensity_score.mbt:549)`, `CausalEstimator::estimate_doubly_robust (src/estimators/propensity_score.mbt:576)`, `nearest_rows (src/estimators/distance_matching.mbt:116)`, `bubble_match (src/estimators/distance_matching.mbt:173)`, `CausalEstimator::effect_on_the_treated (src/estimators/distance_matching.mbt:300)`, `CausalEstimator::effect_on_the_control (src/estimators/distance_matching.mbt:332)`, `edge_key (src/timeseries/temporal_graph.mbt:29)`, `create_graph_from_networkx_array (src/timeseries/temporal_graph.mbt:343)`, `shift_values (src/timeseries/temporal_shift.mbt:176)`, `shift_discrete (src/timeseries/temporal_shift.mbt:195)`, `create_graph_from_csv_text (src/timeseries/temporal_readers.mbt:23)`, `csv_column (src/timeseries/temporal_readers.mbt:122)`, `text_lines (src/timeseries/temporal_readers.mbt:154)`, `DoSampler::disrupt_causes_weighting (src/do_samplers/samplers.mbt:23)`, `search_cumulative (src/do_samplers/samplers.mbt:110)`, `DoSampler::sample_kernel (src/do_samplers/samplers.mbt:169)`, `do_sample (src/do_samplers/do_sample.mbt:29)`, `VariableType::from_code (src/do_samplers/variable_type.mbt:28)`, `variable_type_of (src/do_samplers/variable_type.mbt:81)`, `upstream_data (src/do_samplers/do_samplers_test.mbt:38)`, `state_propensity_score (src/do_samplers/propensity_score.mbt:68)`, `categorical_treatment_model (src/do_samplers/propensity_score.mbt:158)`, `binary_logistic_fit (src/do_samplers/propensity_score.mbt:205)`, `build_design (src/do_samplers/propensity_score.mbt:330)`, `label_encode (src/do_samplers/propensity_score.mbt:400)`, `level_index (src/do_samplers/propensity_score.mbt:457)`, `string_level_index (src/do_samplers/propensity_score.mbt:473)`, `find_valid_adjustment_sets (src/identifiers/identify.mbt:310)`, `identify_effect_auto (src/identifiers/identify.mbt:744)`, `backdoor_assumptions (src/identifiers/identify.mbt:906)`, `frontdoor_assumptions (src/identifiers/identify.mbt:937)`, `iv_assumptions (src/identifiers/identify.mbt:989)`, `combinations (src/identifiers/identify.mbt:1047)`, `mediation_assumptions (src/identifiers/mediation.mbt:209)`, `complete_graph (src/identifiers/identify_test.mbt:52)`, `neighbours (src/identifiers/efficient_backdoor.mbt:459)`, `FlowNetwork::add_edge (src/identifiers/efficient_backdoor.mbt:629)`, `maximum_flow_residual (src/identifiers/efficient_backdoor.mbt:656)`, `reverse_of (src/identifiers/efficient_backdoor.mbt:738)`, `blocking_flow (src/identifiers/efficient_backdoor.mbt:755)`, `residual_reachable (src/identifiers/efficient_backdoor.mbt:793)`, `PathVar::update (src/identifiers/optimized_backdoor.mbt:80)`, `HittingSetAlgorithm::count_vars (src/identifiers/optimized_backdoor.mbt:377)`, `HittingSetAlgorithm::modify_count (src/identifiers/optimized_backdoor.mbt:396)`, `HittingSetAlgorithm::indices_covered (src/identifiers/optimized_backdoor.mbt:434)`, `unadjusted_difference (src/interpreters/propensity_balance.mbt:77)`, `adjusted_difference (src/interpreters/propensity_balance.mbt:115)`, `CausalModel::build_estimator (src/causal_model.mbt:438)`, `CausalModel::refute_estimate (src/causal_model.mbt:654)`, `combinations (src/causal_model.mbt:933)`, `DimensionalityReducer::components (src/data_transformers/reducer.mbt:174)`, `DimensionalityReducer::reduce_pca (src/data_transformers/reducer.mbt:194)`, `DimensionalityReducer::prepare (src/data_transformers/reducer.mbt:217)`, `covariance_matrix (src/data_transformers/reducer.mbt:243)`, `flip_signs (src/data_transformers/reducer.mbt:276)`, `squared_distance (src/data_transformers/reducer_test.mbt:37)`

## 4. Control-flow analysis

CFG nodes are built from the parsed statement tree; execution paths come from the concrete-execution trace engine. Dead/unreachable detection is static; path coverage and budget findings are dynamic. See `docs/design.md` §5 for the mapping rules.

### 4.1 CFG diagrams (top 8 by cyclomatic complexity)

#### `linear_dataset` (src/datasets/datasets.mbt)

_Diagram omitted: 335 nodes exceeds the readability cap (90). Findings for this function are listed below._

#### `svm_fit` (src/refuters/dummy_outcome_svm.mbt)

_Diagram omitted: 159 nodes exceeds the readability cap (90). Findings for this function are listed below._

#### `est_scores` (src/gcm/distribution_change_robust.mbt)

_Diagram omitted: 125 nodes exceeds the readability cap (90). Findings for this function are listed below._

#### `sales_dataset` (src/datasets/sales.mbt)

_Diagram omitted: 113 nodes exceeds the readability cap (90). Findings for this function are listed below._

#### `call_equation_function` (src/gcm/equation_parser.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry call_equation_function"]):::entryNode
  n1(["exit"]):::exitNode
  n2{"match name"}:::branchNode
  n3["map_equation_values(arguments[0], fn(value) { value.abs()})"]:::stmtNode
  n4["map_equation_values(arguments[0], fn(value) { @math.acos(value)})"]:::stmtNode
  n5["map_equation_values(arguments[0], fn(value) { @math.asin(value)})"]:::stmtNode
  n6["map_equation_values(arguments[0], fn(value) { @math.atan(value)})"]:::stmtNode
  n7["map_equation_values(arguments[0], fn(value) { value.ceil()})"]:::stmtNode
  n8["map_equation_values(arguments[0], fn(value) { @math.cos(value)})"]:::stmtNode
  n9["map_equation_values(arguments[0], fn(value) { @math.cosh(value)})"]:::stmtNode
  n10["map_equation_values(arguments[0], fn(value) { @math.exp(value)})"]:::stmtNode
  n11["map_equation_values(arguments[0], fn(value) { value.floor()})"]:::stmtNode
  n12["map_equation_values(arguments[0], fn(value) { @math.ln(value)})"]:::stmtNode
  n13["map_equation_values(arguments[0], fn(value) { @math.log10(value)})"]:::stmtNode
  n14["map_equation_values(arguments[0], fn(value) { @math.log2(value)})"]:::stmtNode
  n15["combine_equation_values(arguments[0], arguments[1], fn(a, b) { @math.pow(a, b)})"]:::stmtNode
  n16["map_equation_values(arguments[0], fn(value) { value.round()})"]:::stmtNode
  n17["map_equation_values(arguments[0], fn(value) { value.signum()})"]:::stmtNode
  n18["map_equation_values(arguments[0], fn(value) { @math.sin(value)})"]:::stmtNode
  n19["map_equation_values(arguments[0], fn(value) { @math.sinh(value)})"]:::stmtNode
  n20["map_equation_values(arguments[0], fn(value) { value.sqrt()})"]:::stmtNode
  n21["map_equation_values(arguments[0], fn(value) { @math.tan(value)})"]:::stmtNode
  n22["map_equation_values(arguments[0], fn(value) { @math.tanh(value)})"]:::stmtNode
  n23["map_equation_values(arguments[0], fn(value) { value.trunc()})"]:::stmtNode
  n24["abort(the function  + name +  is not known)"]:::stmtNode
  n25("merge"):::mergeNode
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
  n3 --> n25
  n4 --> n25
  n5 --> n25
  n6 --> n25
  n7 --> n25
  n8 --> n25
  n9 --> n25
  n10 --> n25
  n11 --> n25
  n12 --> n25
  n13 --> n25
  n14 --> n25
  n15 --> n25
  n16 --> n25
  n17 --> n25
  n18 --> n25
  n19 --> n25
  n20 --> n25
  n21 --> n25
  n22 --> n25
  n23 --> n25
  n24 --> n25
  n25 --> n1
```

Observed path (trial 0, first 24 events): `index@917` -> `call@917` -> `index@918` -> `call@918` -> `index@919` -> `call@919` -> `index@920` -> `call@920` -> `index@921` -> `call@921` -> `index@922` -> `call@922` -> `index@923` -> `call@923` -> `index@924` -> `call@924` -> `index@925` -> `call@925` -> `index@926` -> `call@926` -> `index@928` -> `call@928` -> `index@929` -> `call@929`

#### `d_separated` (src/graph/d_separation.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry d_separated"]):::entryNode
  n1(["exit"]):::exitNode
  n2["let conditioned : Set[String] = Set::Set([])"]:::stmtNode
  n3{{"for node in z"}}:::loopNode
  n4["conditioned.insert(node)"]:::stmtNode
  n5("after-loop"):::mergeNode
  n6["let ancestors = conditioned.copy()"]:::stmtNode
  n7["let stack = z.copy()"]:::stmtNode
  n8{{"while (stack.length() #gt; 0)"}}:::loopNode
  n9["let node = stack[stack.length() - 1]"]:::stmtNode
  n10["let _ = stack.pop()"]:::stmtNode
  n11{{"for parent in graph.predecessors(node)"}}:::loopNode
  n12{"if !ancestors.contains(parent)"}:::branchNode
  n13["ancestors.insert(parent)"]:::stmtNode
  n14["stack.push(parent)"]:::stmtNode
  n15("merge"):::mergeNode
  n16("after-loop"):::mergeNode
  n17("after-loop"):::mergeNode
  n18["let visited_down : Set[String] = Set::Set([])"]:::stmtNode
  n19["let visited_up : Set[String] = Set::Set([])"]:::stmtNode
  n20["let queue : Array[(String, Bool)] =[]"]:::stmtNode
  n21["let reachable : Set[String] = Set::Set([])"]:::stmtNode
  n22{{"for node in x"}}:::loopNode
  n23["reachable.insert(node)"]:::stmtNode
  n24{{"for child in graph.successors(node)"}}:::loopNode
  n25{"if !visited_down.contains(child)"}:::branchNode
  n26["visited_down.insert(child)"]:::stmtNode
  n27["reachable.insert(child)"]:::stmtNode
  n28["queue.push((child, true))"]:::stmtNode
  n29("merge"):::mergeNode
  n30("after-loop"):::mergeNode
  n31{{"for parent in graph.predecessors(node)"}}:::loopNode
  n32{"if !visited_up.contains(parent)"}:::branchNode
  n33["visited_up.insert(parent)"]:::stmtNode
  n34["reachable.insert(parent)"]:::stmtNode
  n35["queue.push((parent, false))"]:::stmtNode
  n36("merge"):::mergeNode
  n37("after-loop"):::mergeNode
  n38("after-loop"):::mergeNode
  n39["let mut head = 0"]:::stmtNode
  n40{{"while (head #lt; queue.length())"}}:::loopNode
  n41["let(node, downwards) = queue[head]"]:::stmtNode
  n42["head = head + 1"]:::stmtNode
  n43{"if downwards"}:::branchNode
  n44{{"for child in graph.successors(node)"}}:::loopNode
  n45{"if (!conditioned.contains(node) && !visited_down.contains(child))"}:::branchNode
  n46["visited_down.insert(child)"]:::stmtNode
  n47["reachable.insert(child)"]:::stmtNode
  n48["queue.push((child, true))"]:::stmtNode
  n49("merge"):::mergeNode
  n50("after-loop"):::mergeNode
  n51{{"for parent in graph.predecessors(node)"}}:::loopNode
  n52{"if (ancestors.contains(node) && !visited_up.contains(parent))"}:::branchNode
  n53["visited_up.insert(parent)"]:::stmtNode
  n54["reachable.insert(parent)"]:::stmtNode
  n55["queue.push((parent, false))"]:::stmtNode
  n56("merge"):::mergeNode
  n57("after-loop"):::mergeNode
  n58{{"for child in graph.successors(node)"}}:::loopNode
  n59{"if (!conditioned.contains(node) && !visited_down.contains(child))"}:::branchNode
  n60["visited_down.insert(child)"]:::stmtNode
  n61["reachable.insert(child)"]:::stmtNode
  n62["queue.push((child, true))"]:::stmtNode
  n63("merge"):::mergeNode
  n64("after-loop"):::mergeNode
  n65{{"for parent in graph.predecessors(node)"}}:::loopNode
  n66{"if (!conditioned.contains(node) && !visited_up.contains(parent))"}:::branchNode
  n67["visited_up.insert(parent)"]:::stmtNode
  n68["reachable.insert(parent)"]:::stmtNode
  n69["queue.push((parent, false))"]:::stmtNode
  n70("merge"):::mergeNode
  n71("after-loop"):::mergeNode
  n72("merge"):::mergeNode
  n73("after-loop"):::mergeNode
  n74{{"for node in y"}}:::loopNode
  n75{"if reachable.contains(node)"}:::branchNode
  n76["return false"]:::stmtNode
  n77("merge"):::mergeNode
  n78("after-loop"):::mergeNode
  n79["true"]:::stmtNode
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
  n13 --> n14
  n12 -->|true| n13
  n14 --> n15
  n12 -->|false| n15
  n11 -->|true| n12
  n15 -.->|back| n11
  n11 -->|false| n16
  n8 -->|true| n9
  n8 -.->|back| n8
  n8 -->|false| n17
  n17 --> n18
  n18 --> n19
  n19 --> n20
  n20 --> n21
  n21 --> n22
  n23 --> n24
  n26 --> n27
  n27 --> n28
  n25 -->|true| n26
  n28 --> n29
  n25 -->|false| n29
  n24 -->|true| n25
  n29 -.->|back| n24
  n24 -->|false| n30
  n30 --> n31
  n33 --> n34
  n34 --> n35
  n32 -->|true| n33
  n35 --> n36
  n32 -->|false| n36
  n31 -->|true| n32
  n36 -.->|back| n31
  n31 -->|false| n37
  n22 -->|true| n23
  n22 -.->|back| n22
  n22 -->|false| n38
  n38 --> n39
  n39 --> n40
  n41 --> n42
  n42 --> n43
  n46 --> n47
  n47 --> n48
  n45 -->|true| n46
  n48 --> n49
  n45 -->|false| n49
  n44 -->|true| n45
  n49 -.->|back| n44
  n44 -->|false| n50
  n50 --> n51
  n53 --> n54
  n54 --> n55
  n52 -->|true| n53
  n55 --> n56
  n52 -->|false| n56
  n51 -->|true| n52
  n56 -.->|back| n51
  n51 -->|false| n57
  n60 --> n61
  n61 --> n62
  n59 -->|true| n60
  n62 --> n63
  n59 -->|false| n63
  n58 -->|true| n59
  n63 -.->|back| n58
  n58 -->|false| n64
  n64 --> n65
  n67 --> n68
  n68 --> n69
  n66 -->|true| n67
  n69 --> n70
  n66 -->|false| n70
  n65 -->|true| n66
  n70 -.->|back| n65
  n65 -->|false| n71
  n43 -->|true| n44
  n43 -->|false| n58
  n57 --> n72
  n71 --> n72
  n40 -->|true| n41
  n72 -.->|back| n40
  n40 -->|false| n73
  n73 --> n74
  n76 --> n1
  n75 -->|true| n76
  n75 -->|false| n77
  n74 -->|true| n75
  n77 -.->|back| n74
  n74 -->|false| n78
  n78 --> n79
  n79 --> n1
```

Observed path (trial 0, first 24 events): `call@22` -> `def@22` -> `def@28` -> `def@29` -> `cond@30` -> `call@43` -> `def@43` -> `call@44` -> `def@44` -> `def@45` -> `call@46` -> `def@46` -> `def@64` -> `cond@65` -> `call@22` -> `def@22` -> `def@28` -> `def@29` -> `cond@30` -> `call@43` -> `def@43` -> `call@44` -> `def@44` -> `def@45`

#### `solve_lp` (src/utils/lp.mbt)

_Diagram omitted: 116 nodes exceeds the readability cap (90). Findings for this function are listed below._

#### `CausalModelEvaluationResult::to_string` (src/gcm/model_evaluation.mbt)

_Diagram omitted: 95 nodes exceeds the readability cap (90). Findings for this function are listed below._

### 4.2 CFG findings

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| BUDGET-EXCEEDED | warning | unknown | PC::compute | src/cm/pc.mbt:112 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Cpdag::adjacency_matrix | src/cm/pc.mbt:138 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Cpdag::directed_edges | src/cm/pc.mbt:156 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Cpdag::undirected_edges | src/cm/pc.mbt:171 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | complete_graph | src/cm/pc.mbt:270 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | bool_matrix | src/cm/pc.mbt:284 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | collect_combinations | src/cm/pc.mbt:352 | project | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | combinations | src/cm/pc.mbt:321 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | collect_combinations | src/cm/pc.mbt:337 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | pc_skeleton | src/cm/pc.mbt:363 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | orient | src/cm/pc.mbt:417 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | build_cpdag | src/cm/pc.mbt:565 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | FisherZ::partial_correlation | src/cm/independence.mbt:94 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | GraphLearner::learn_graph | src/cm/graph_learner.mbt:63 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | correlation_matrix | src/cm/graph_learner.mbt:88 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | OneHotEncoder::get_feature_names_out | src/api/encoding.mbt:64 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | OneHotEncoder::transform | src/api/encoding.mbt:86 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | evaluate_equation | src/gcm/equation_parser.mbt:841 | project | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | PredictionModel::predict | src/gcm/ml.mbt:310 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | fit_one_versus_rest | src/gcm/ml.mbt:726 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | polynomial_features | src/gcm/ml.mbt:993 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | with_intercept_column | src/gcm/ml.mbt:1051 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | merge_p_values_average | src/gcm/stats.mbt:54 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | marginal_expectation | src/gcm/stats.mbt:277 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | marginal_expectation_matrix | src/gcm/stats.mbt:313 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | estimate_ftest_pvalue | src/gcm/stats.mbt:403 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | estimate_ftest_pvalue_of_targets | src/gcm/stats.mbt:435 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | predictions_of | src/gcm/stats.mbt:550 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kernel_based | src/gcm/kernel.mbt:44 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kernel_based_unconditional | src/gcm/kernel.mbt:84 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kernel_based_conditional | src/gcm/kernel.mbt:126 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kernel_evaluate | src/gcm/kernel.mbt:171 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kernel_zscore | src/gcm/kernel.mbt:224 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kernel_width_median | src/gcm/kernel.mbt:249 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kernel_gaussian_kernel | src/gcm/kernel.mbt:289 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kernel_center_kernel_matrix | src/gcm/kernel.mbt:307 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kernel_center_kernel_matrix_regression | src/gcm/kernel.mbt:341 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kernel_uu_product | src/gcm/kernel.mbt:437 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kernel_descending_eigen | src/gcm/kernel.mbt:470 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kernel_product_sum | src/gcm/kernel.mbt:509 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kernel_sum_of_squares | src/gcm/kernel.mbt:521 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kernel_scale_matrix | src/gcm/kernel.mbt:544 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kernel_randomised_test | src/gcm/kernel.mbt:730 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kernel_randomised_conditional_test | src/gcm/kernel.mbt:760 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kernel_random_features | src/gcm/kernel.mbt:835 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | estimate_shapley_values | src/gcm/shapley.mbt:213 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | shapley_values_exact | src/gcm/shapley.mbt:290 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | evaluate_all_subsets | src/gcm/shapley.mbt:328 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | shapley_values_with_early_stopping | src/gcm/shapley.mbt:404 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | shapley_values_with_least_squares | src/gcm/shapley.mbt:498 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | weighted_least_squares | src/gcm/shapley.mbt:710 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | estimate_kl_divergence_categorical | src/gcm/divergence.mbt:67 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | estimate_kl_divergence_continuous_knn | src/gcm/divergence.mbt:143 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | auto_estimate_kl_divergence | src/gcm/divergence.mbt:339 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | distinct_values | src/gcm/divergence.mbt:390 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | count_value | src/gcm/divergence.mbt:414 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kth_distance | src/gcm/divergence.mbt:432 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kfold_splits | src/gcm/divergence.mbt:565 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | unit_change_row | src/gcm/unit_change.mbt:273 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | generalised_cov_based | src/gcm/independence.mbt:272 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | generalised_cov_based_with_categorical | src/gcm/independence.mbt:359 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | residuals_of | src/gcm/independence.mbt:384 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | linear_regression | src/gcm/independence.mbt:416 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | nystroem_fit | src/gcm/independence.mbt:459 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | nystroem_transform | src/gcm/independence.mbt:494 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | rbf_kernel | src/gcm/independence.mbt:507 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | k_folds_split | src/gcm/independence.mbt:533 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | setdiff2d | src/gcm/util_general.mbt:35 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | geometric_median | src/gcm/util_general.mbt:161 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | predict_equation | src/gcm/equation_parser.mbt:807 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | evaluate_equation | src/gcm/equation_parser.mbt:822 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kernel_categorical_frame | src/gcm/kernel_testdata.mbt:39 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kernel_determinism_frame | src/gcm/kernel_testdata.mbt:69 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kernel_conditional_determinism_frame | src/gcm/kernel_testdata.mbt:93 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | evaluate_root_performance | src/gcm/model_evaluation.mbt:1197 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | evaluate_continuous_performance | src/gcm/model_evaluation.mbt:1273 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | evaluate_categorical_performance | src/gcm/model_evaluation.mbt:1373 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | find_suitable_continuous_distribution | src/gcm/causal_mechanisms.mbt:511 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | CausalMechanism::evaluate_categorical | src/gcm/causal_mechanisms.mbt:925 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | mechanism_change_test | src/gcm/distribution_change.mbt:250 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | distribution_change | src/gcm/distribution_change.mbt:349 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | distribution_change_of_graphs | src/gcm/distribution_change.mbt:400 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | difference_of | src/gcm/distribution_change.mbt:487 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | estimate_marginal_distribution_change | src/gcm/distribution_change.mbt:570 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | intrinsic_causal_influence | src/gcm/intrinsic_influence.mbt:251 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | estimate_geometric_median | src/gcm/confidence_intervals.mbt:72 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | parse_dot | src/graph/dot.mbt:22 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | parse_dot_edges | src/graph/dot.mbt:54 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | dot_statements | src/graph/dot.mbt:102 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | parse_gml | src/graph/gml.mbt:27 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | notebook_gcm_data | src/tests/notebooks.mbt:47 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | wfx_noise | src/tests/gcm_whatif.mbt:124 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | wfx_treatment_frame | src/tests/gcm_whatif.mbt:164 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | wfx_treatment_model | src/tests/gcm_whatif.mbt:203 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | wfx_categorical_frame | src/tests/gcm_whatif.mbt:233 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | wfx_categorical_model | src/tests/gcm_whatif.mbt:269 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | visual_frame | src/tests/interpreters.mbt:14 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | notebook_do_sampler_frame | src/tests/notebook_cases.mbt:281 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | notebook_iv_frame | src/tests/notebook_cases.mbt:460 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | ruleset_text | src/tests/assess_overlap_refuter.mbt:79 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | psm_case | src/tests/propensity_score_matching.mbt:67 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | solve_lp | src/utils/lp.mbt:38 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | partial_corr | src/utils/cit.mbt:66 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | hermitian_pinv | src/utils/cit.mbt:305 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | glm_fit | src/utils/glm.mbt:114 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | gaussian_fit | src/utils/glm.mbt:140 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | irls_fit | src/utils/glm.mbt:160 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | weighted_least_squares | src/utils/glm.mbt:243 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | weighted_covariance | src/utils/glm.mbt:258 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | scale_rows | src/utils/glm.mbt:266 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | jacobi_eigen | src/utils/linalg.mbt:137 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | mat_pinv | src/utils/linalg.mbt:220 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | lstsq | src/utils/linalg.mbt:257 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | ols_fit | src/utils/linalg.mbt:312 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | logistic_predict | src/utils/linalg.mbt:497 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Matrix::from_rows | src/utils/matrix.mbt:35 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Matrix::from_columns | src/utils/matrix.mbt:60 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Matrix::take_rows | src/utils/matrix.mbt:121 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Matrix::transpose | src/utils/matrix.mbt:142 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Matrix::mul | src/utils/matrix.mbt:154 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Matrix::matvec | src/utils/matrix.mbt:172 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Matrix::matvec_t | src/utils/matrix.mbt:186 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | NumpyRandom::new | src/utils/numpy_random.mbt:82 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | outcome_at | src/datasets/datasets.mbt:732 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | linear_dataset | src/datasets/datasets.mbt:793 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | confounded_dataset | src/datasets/datasets.mbt:1440 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | confounded_data | src/datasets/datasets.mbt:1446 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | no_confounding_dataset | src/datasets/datasets.mbt:1456 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | no_confounding_data | src/datasets/datasets.mbt:1462 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | effect_modifier_dataset | src/datasets/datasets.mbt:1472 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | effect_modifier_data | src/datasets/datasets.mbt:1478 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | frontdoor_dataset | src/datasets/datasets.mbt:1505 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | frontdoor_data | src/datasets/datasets.mbt:1511 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | OverlapAnalyzer::fit | src/overrule/analyzer.mbt:190 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | propensity_overlap | src/overrule/analyzer.mbt:362 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | cross_fitted_propensity_scores | src/overrule/analyzer.mbt:382 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | take_rows | src/overrule/analyzer.mbt:435 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | FeatureBinarizer::fit | src/overrule/binarizer.mbt:42 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | FeatureBinarizer::transform | src/overrule/binarizer.mbt:90 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | PricingInstance::eval_singletons | src/overrule/beam_search.mbt:40 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | conjunction_coverage | src/overrule/boolean_rule.mbt:75 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | BooleanRule::solve_program | src/overrule/boolean_rule.mbt:171 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | BooleanRule::fit | src/overrule/boolean_rule.mbt:253 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | BooleanRule::predict | src/overrule/boolean_rule.mbt:701 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | process_transformations | src/refuters/dummy_outcome.mbt:765 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | design_of | src/refuters/dummy_outcome.mbt:947 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | linear_regression_fit | src/refuters/dummy_outcome.mbt:963 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | linear_regression_predict | src/refuters/dummy_outcome.mbt:981 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | knn_predict | src/refuters/dummy_outcome.mbt:994 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | infer_default_kappa_t | src/refuters/kappa_inference.mbt:42 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | infer_default_kappa_y | src/refuters/kappa_inference.mbt:66 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kappa_common_causes | src/refuters/kappa_inference.mbt:93 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kappa_from_flips | src/refuters/kappa_inference.mbt:126 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kappa_design | src/refuters/kappa_inference.mbt:239 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kappa_classes | src/refuters/kappa_inference.mbt:256 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | svm_fit | src/refuters/dummy_outcome_svm.mbt:169 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | svm_predict | src/refuters/dummy_outcome_svm.mbt:380 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | linear_sensitivity_analyzer | src/refuters/linear_sensitivity.mbt:246 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | design_of_columns | src/refuters/linear_sensitivity.mbt:595 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | network_initial | src/refuters/dummy_outcome_network.mbt:143 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | network_forward | src/refuters/dummy_outcome_network.mbt:192 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | network_loss_and_gradient | src/refuters/dummy_outcome_network.mbt:248 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | network_direction | src/refuters/dummy_outcome_network.mbt:383 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | network_fit | src/refuters/dummy_outcome_network.mbt:445 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | network_predict | src/refuters/dummy_outcome_network.mbt:568 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | CausalEstimator::generalized_linear_model_standard_error | src/estimators/fit.mbt:488 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | CausalEstimator::group_by_effect_modifiers | src/estimators/conditional.mbt:66 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | CausalEstimator::estimate_propensity_score_weighting | src/estimators/propensity_score.mbt:65 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | CausalEstimator::estimate_propensity_score_matching | src/estimators/propensity_score.mbt:161 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | CausalEstimator::estimate_propensity_score_stratification | src/estimators/propensity_score.mbt:329 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | CausalEstimator::strata_labels | src/estimators/propensity_score.mbt:549 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | create_graph_from_networkx_array | src/timeseries/temporal_graph.mbt:343 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | create_graph_from_csv_text | src/timeseries/temporal_readers.mbt:23 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | text_lines | src/timeseries/temporal_readers.mbt:154 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | DoSampler::disrupt_causes_weighting | src/do_samplers/samplers.mbt:23 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | DoSampler::sample_kernel | src/do_samplers/samplers.mbt:169 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | state_propensity_score | src/do_samplers/propensity_score.mbt:68 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | categorical_treatment_model | src/do_samplers/propensity_score.mbt:158 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | build_design | src/do_samplers/propensity_score.mbt:330 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | DimensionalityReducer::components | src/data_transformers/reducer.mbt:174 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | DimensionalityReducer::reduce_pca | src/data_transformers/reducer.mbt:194 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | DimensionalityReducer::prepare | src/data_transformers/reducer.mbt:217 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | covariance_matrix | src/data_transformers/reducer.mbt:243 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | flip_signs | src/data_transformers/reducer.mbt:276 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |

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
  t0["source: labels"]:::src
  t1["source: corr"]:::src
  t2["source: n"]:::src
  t3["source: alpha"]:::src
  t4["source: labels"]:::src
  t5["source: corr"]:::src
  t6["source: n"]:::src
  t7["source: alpha"]:::src
  t8["source: labels"]:::src
  t9["source: corr"]:::src
  t10["source: n"]:::src
  t11["source: alpha"]:::src
  t12["source: labels"]:::src
  t13["source: corr"]:::src
  t14["source: n"]:::src
  t15["source: alpha"]:::src
  t16["source: labels"]:::src
  t17["source: corr"]:::src
  t18["source: n"]:::src
  t19["source: alpha"]:::src
  t20["source: labels"]:::src
  t21["source: corr"]:::src
  t22["source: n"]:::src
  t23["source: alpha"]:::src
  t24["source: labels"]:::src
  t25["source: corr"]:::src
  t26["source: n"]:::src
  t27["source: alpha"]:::src
  t28["source: labels"]:::src
  t29["source: corr"]:::src
  t30["source: n"]:::src
  t31["source: alpha"]:::src
  t32["source: self"]:::src
  t33["#lt;ret#gt; = ?"]:::step
  t34["source: self"]:::src
  t35["#lt;ret#gt; = ?"]:::step
  t36["source: self"]:::src
  t37["cpdag = ?"]:::step
  t38["#lt;ret#gt; = ?"]:::step
  t39["source: self"]:::src
  t32 -->|propagates| t33
  t34 -->|propagates| t35
  t36 -->|propagates| t37
  t37 -->|propagates| t38
```

### 5.1 Taint sinks

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| TAINT-INDEX | error | unknown | neighbours | src/cm/pc.mbt:302 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | collect_combinations | src/cm/pc.mbt:351 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | adjacent | src/cm/pc.mbt:560 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | mean_of_range | src/gcm/stats.mbt:612 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | kernel_sample_indices | src/gcm/kernel.mbt:617 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | random_order | src/gcm/falsify.mbt:1267 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | relabel_nodes | src/gcm/falsify.mbt:1302 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | relabel_nodes | src/gcm/falsify.mbt:1306 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | choose_without_replacement | src/gcm/shapley.mbt:696 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | kth_distance | src/gcm/divergence.mbt:443 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | kfold_splits | src/gcm/divergence.mbt:592 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | indices_between | src/gcm/independence.mbt:581 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | shuffle_indices_of | src/gcm/auto_selection.mbt:610 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | tree_counts | src/gcm/decision_tree.mbt:320 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | tree_counts | src/gcm/decision_tree.mbt:321 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | selection_k_folds | src/gcm/auto_selection.mbt:391 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | chars_to_string | src/gcm/equation_parser.mbt:533 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | EqParser::parse_value | src/gcm/equation_parser.mbt:753 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | EqParser::kind | src/gcm/equation_parser.mbt:798 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | select_values | src/gcm/model_evaluation.mbt:1898 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | select_labels | src/gcm/model_evaluation.mbt:1911 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | StochasticModel::draw_category_samples | src/gcm/causal_mechanisms.mbt:594 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | rows_without_replacement | src/gcm/feature_relevance.mbt:339 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | inverse_scatter | src/gcm/density_estimators.mbt:593 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | inverse_scatter | src/gcm/density_estimators.mbt:594 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | expected_precision | src/gcm/density_estimators.mbt:576 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | shuffle_split | src/gcm/auto_linear_relationship.mbt:225 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | train_regressions | src/gcm/distribution_change_robust.mbt:630 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | compute_alphas | src/gcm/distribution_change_robust.mbt:762 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | group_columns | src/gcm/distribution_change_robust.mbt:867 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | select_array_values | src/gcm/distribution_change_robust.mbt:910 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | dot_handle_name | src/graph/dot.mbt:143 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | dot_read_identifier | src/graph/dot.mbt:188 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | dot_chars_to_string | src/graph/dot.mbt:380 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | dot_starts_with | src/graph/dot.mbt:350 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | read_gml_block | src/graph/gml.mbt:115 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | gml_chars_to_string | src/graph/gml.mbt:279 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | resampled_design | src/tests/gcm.mbt:78 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | resampled_effect | src/tests/gcm.mbt:102 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | randomize_discrete_column | src/tests/glm.mbt:100 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | sample_text_with_replacement | src/tests/estimators.mbt:167 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | join_values | src/utils/cit.mbt:185 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | complete_columns | src/utils/cit.mbt:208 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | complete_columns | src/utils/cit.mbt:214 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | complete_columns | src/utils/cit.mbt:228 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | complete_columns | src/utils/cit.mbt:236 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | percentile | src/utils/stats.mbt:118 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | Matrix::get | src/utils/matrix.mbt:87 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | Matrix::row | src/utils/matrix.mbt:101 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | Matrix::col | src/utils/matrix.mbt:111 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | Matrix::transpose | src/utils/matrix.mbt:146 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | Matrix::mul | src/utils/matrix.mbt:158 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | Matrix::mul | src/utils/matrix.mbt:161 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | Matrix::mul | src/utils/matrix.mbt:162 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | Matrix::matvec | src/utils/matrix.mbt:177 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | Matrix::matvec_t | src/utils/matrix.mbt:191 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | Random::shuffle | src/utils/random.mbt:116 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | Random::sample_with_replacement | src/utils/random.mbt:132 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | OrderedSet::at | src/utils/ordered_set.mbt:79 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | NumpyRandom::next_uint32 | src/utils/numpy_random.mbt:101 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | NumpyRandom::permutation | src/utils/numpy_random.mbt:308 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | sample_event_days | src/datasets/sales.mbt:318 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | sales_dataset | src/datasets/sales.mbt:154 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | sales_dataset | src/datasets/sales.mbt:181 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | sales_dataset | src/datasets/sales.mbt:208 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | sales_dataset | src/datasets/sales.mbt:242 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | sales_dataset | src/datasets/sales.mbt:278 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | numeric_column | src/datasets/datasets.mbt:676 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | discrete_column | src/datasets/datasets.mbt:690 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | node_name | src/datasets/random_graph.mbt:237 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | parent_value | src/datasets/random_graph.mbt:727 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | PricingInstance::eval_singletons | src/overrule/beam_search.mbt:50 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | PricingInstance::eval_singletons | src/overrule/beam_search.mbt:53 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | PricingInstance::eval_singletons | src/overrule/beam_search.mbt:57 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | remaining_literals | src/overrule/beam_search.mbt:272 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | remaining_literals | src/overrule/beam_search.mbt:273 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | remaining_literals | src/overrule/beam_search.mbt:274 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | remaining_literals | src/overrule/beam_search.mbt:277 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | rows_holding | src/overrule/beam_search.mbt:304 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | rows_holding | src/overrule/beam_search.mbt:307 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | select_rows | src/overrule/beam_search.mbt:319 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | take_values | src/overrule/beam_search.mbt:332 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | literals_of | src/overrule/boolean_rule.mbt:584 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | scores_of | src/overrule/boolean_rule.mbt:600 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | choose_variables | src/refuters/refuters.mbt:335 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | placebo_categories | src/refuters/refuters.mbt:681 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | permute_categories | src/refuters/refuters.mbt:719 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | permute_values | src/refuters/refuters.mbt:732 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | perturb_categories | src/refuters/refuters.mbt:983 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | take_values | src/refuters/dummy_outcome.mbt:740 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | take_values | src/gcm/auto_selection.mbt:623 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | permute_outcome | src/refuters/dummy_outcome.mbt:928 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | svm_kernel | src/refuters/dummy_outcome_svm.mbt:71 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | strength_of | src/refuters/linear_sensitivity.mbt:571 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | forest_best_split | src/refuters/dummy_outcome_models.mbt:278 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | forest_mean | src/refuters/dummy_outcome_models.mbt:366 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | forest_predict_row | src/refuters/dummy_outcome_models.mbt:385 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | forest_predict_row | src/refuters/dummy_outcome_models.mbt:387 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | effect_modifier_key | src/estimators/conditional.mbt:185 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | nearest_rows | src/estimators/distance_matching.mbt:140 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | FlowNetwork::add_edge | src/identifiers/efficient_backdoor.mbt:641 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | FlowNetwork::add_edge | src/identifiers/efficient_backdoor.mbt:644 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | maximum_flow_residual | src/identifiers/efficient_backdoor.mbt:675 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | maximum_flow_residual | src/identifiers/efficient_backdoor.mbt:683 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | blocking_flow | src/identifiers/efficient_backdoor.mbt:767 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | blocking_flow | src/identifiers/efficient_backdoor.mbt:768 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | blocking_flow | src/identifiers/efficient_backdoor.mbt:769 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | blocking_flow | src/identifiers/efficient_backdoor.mbt:770 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | blocking_flow | src/identifiers/efficient_backdoor.mbt:771 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | blocking_flow | src/identifiers/efficient_backdoor.mbt:776 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | residual_reachable | src/identifiers/efficient_backdoor.mbt:802 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | residual_reachable | src/identifiers/efficient_backdoor.mbt:807 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | HittingSetAlgorithm::count_vars | src/identifiers/optimized_backdoor.mbt:382 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | HittingSetAlgorithm::modify_count | src/identifiers/optimized_backdoor.mbt:401 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | HittingSetAlgorithm::indices_covered | src/identifiers/optimized_backdoor.mbt:441 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |

### 5.2 L2 abstract findings (may-analysis)

Abstract interpretation joins all paths and widens loops, so these alarms are *may* properties: a hit means the abstract state cannot exclude the defect, not that a concrete input was observed. Three rules keep the may-analysis from crying wolf. A branch that is unreachable in ONE iteration of a loop is not reported, because the loop's state changes between the iterations. A tainted index is only claimed when the container is known to be an array: the analyzer cannot see the type of a struct's field, and a Map's key is not an offset that untrusted input chose. And an allocation size that is PROVABLY CONSTANT is not claimed as one that untrusted input chose: no tainted value controls a size that is the same on every input.

**Scope.** The abstract layer analysed 2753 of 2753 — every function the abstract layer can analyse, in 693705 steps.

| Family | Project | Test | Dependency | Total |
| --- | ---: | ---: | ---: | ---: |
| TAINT-INDEX | 292 | 0 | 0 | 292 |
| TAINT-ABORT | 111 | 0 | 0 | 111 |
| UNREACHABLE | 2 | 0 | 0 | 2 |
| INFINITE-LOOP | 1 | 0 | 0 | 1 |

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| TAINT-INDEX | error | unknown | neighbours | src/cm/pc.mbt:302 | project | tainted value from parameter `x` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | adjacent | src/cm/pc.mbt:560 | project | tainted value from parameter `x` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | adjacent | src/cm/pc.mbt:560 | project | tainted value from parameter `y` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | OneHotEncoder::transform | src/api/encoding.mbt:123 | project | tainted value from parameters `data` and `self` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | DataFrame::numeric | src/api/data_frame.mbt:206 | project | tainted value from parameter `name` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | DataFrame::numeric | src/api/data_frame.mbt:207 | project | tainted value from parameter `name` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | DataFrame::discrete | src/api/data_frame.mbt:218 | project | tainted value from parameter `name` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | DataFrame::discrete | src/api/data_frame.mbt:219 | project | tainted value from parameter `name` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | ClassificationModel::fit | src/gcm/ml.mbt:632 | project | tainted value from parameter `y` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | knn_neighbour_rows | src/gcm/ml.mbt:1245 | project | tainted value from parameter `order` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | knn_neighbour_rows | src/gcm/ml.mbt:1263 | project | tainted value from parameter `order` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | knn_neighbour_rows | src/gcm/ml.mbt:1267 | project | tainted value from parameter `order` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | knn_neighbour_rows | src/gcm/ml.mbt:1273 | project | tainted value from parameters `k` and `order` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | knn_neighbour_rows | src/gcm/ml.mbt:1285 | project | tainted value from parameter `order` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | knn_neighbour_rows | src/gcm/ml.mbt:1286 | project | tainted value from parameter `order` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | knn_neighbour_rows | src/gcm/ml.mbt:1290 | project | tainted value from parameter `order` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | knn_neighbour_rows | src/gcm/ml.mbt:1294 | project | tainted value from parameter `order` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | KnnClassifier::probabilities_of_row | src/gcm/ml.mbt:1457 | project | tainted value from parameters `self` and `query` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | noise_samples_of_ancestors | src/gcm/noise.mbt:120 | project | tainted value from parameter `causal_model` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | design_matrix_of | src/gcm/noise.mbt:265 | project | tainted value from parameter `node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | mechanism_of | src/gcm/noise.mbt:298 | project | tainted value from parameter `node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | merge_p_values_quantile | src/gcm/stats.mbt:114 | project | tainted value from parameter `quantile` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | merge_p_values_fdr | src/gcm/stats.mbt:206 | project | tainted value from parameter `p_values` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | merge_p_values_fdr | src/gcm/stats.mbt:208 | project | tainted value from parameter `p_values` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | merge_p_values_fdr | src/gcm/stats.mbt:211 | project | tainted value from parameter `p_values` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | kernel_sample_indices | src/gcm/kernel.mbt:617 | project | tainted value from parameters `n` and `rng` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | whatif_validate_interventions | src/gcm/whatif.mbt:486 | project | tainted value from parameter `interventions` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | whatif_design_matrix | src/gcm/whatif.mbt:502 | project | tainted value from parameter `node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | whatif_mechanism | src/gcm/whatif.mbt:519 | project | tainted value from parameter `node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | anomaly_scores | src/gcm/anomaly.mbt:482 | project | tainted value from parameter `causal_model` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | anomaly_scores | src/gcm/anomaly.mbt:500 | project | tainted value from parameter `causal_model` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | attribute_anomalies | src/gcm/anomaly.mbt:615 | project | tainted value from parameter `target_node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | attribute_anomalies | src/gcm/anomaly.mbt:668 | project | tainted value from parameters `target_node`, `causal_model` and `anomaly_samples` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | noise_dependent_values | src/gcm/anomaly.mbt:840 | project | tainted value from parameter `target_node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | validate_pd | src/gcm/falsify.mbt:851 | project | tainted value from parameter `n_pairs` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | validate_pd | src/gcm/falsify.mbt:864 | project | tainted value from parameters `rng` and `n_pairs` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | validate_pd | src/gcm/falsify.mbt:870 | project | tainted value from parameters `rng` and `n_pairs` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | validate_pd | src/gcm/falsify.mbt:882 | project | tainted value from parameters `rng` and `n_pairs` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | permutation_orders | src/gcm/falsify.mbt:1229 | project | tainted value from parameter `count` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | permutation_orders | src/gcm/falsify.mbt:1236 | project | tainted value from parameter `count` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | permutation_orders | src/gcm/falsify.mbt:1239 | project | tainted value from parameter `count` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | permutation_orders | src/gcm/falsify.mbt:1240 | project | tainted value from parameter `count` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | permutation_orders | src/gcm/falsify.mbt:1246 | project | tainted value from parameter `count` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | permutation_orders | src/gcm/falsify.mbt:1247 | project | tainted value from parameter `count` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | random_order | src/gcm/falsify.mbt:1266 | project | tainted value from parameter `count` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | random_order | src/gcm/falsify.mbt:1267 | project | tainted value from parameters `rng` and `count` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | relabel_nodes | src/gcm/falsify.mbt:1312 | project | tainted value from parameter `causal_graph` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | relabel_nodes | src/gcm/falsify.mbt:1313 | project | tainted value from parameter `causal_graph` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | BayesianGaussianMixtureDistribution::draw_samples | src/gcm/mixture.mbt:190 | project | tainted value from parameter `self` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | silhouette_score | src/gcm/mixture.mbt:332 | project | tainted value from parameters `x` and `rng` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | silhouette_score | src/gcm/mixture.mbt:348 | project | tainted value from parameters `x` and `rng` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | silhouette_score | src/gcm/mixture.mbt:352 | project | tainted value from parameters `x` and `rng` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | silhouette_score | src/gcm/mixture.mbt:353 | project | tainted value from parameters `x`, `rng` and `labels` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | silhouette_score | src/gcm/mixture.mbt:354 | project | tainted value from parameters `x`, `rng` and `labels` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | silhouette_score | src/gcm/mixture.mbt:363 | project | tainted value from parameter `labels` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | silhouette_score | src/gcm/mixture.mbt:366 | project | tainted value from parameter `labels` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | sampled_rows | src/gcm/mixture.mbt:405 | project | tainted value from parameters `rng` and `samples` may reach an array index / buffer offset | L2-abstract | 0.6 |
| INFINITE-LOOP | warning | certain | sampled_rows | src/gcm/mixture.mbt:403 | project | loop condition is true for the whole abstract input set and has no break | L2-abstract | 0.7 |
| TAINT-ABORT | error | unknown | estimate_shapley_values | src/gcm/shapley.mbt:219 | project | tainted value from parameter `num_players` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | evaluate_all_subsets | src/gcm/shapley.mbt:333 | project | tainted value from parameter `num_players` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | sampled_subsets_and_weights | src/gcm/shapley.mbt:628 | project | tainted value from parameters `rng` and `num_players` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | choose_without_replacement | src/gcm/shapley.mbt:696 | project | tainted value from parameters `n` and `rng` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | shapley_values_of_permutation | src/gcm/shapley.mbt:796 | project | tainted value from parameter `permutation` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | combinations | src/gcm/shapley.mbt:910 | project | tainted value from parameter `size` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | combinations | src/gcm/shapley.mbt:916 | project | tainted value from parameter `size` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | combinations | src/gcm/shapley.mbt:919 | project | tainted value from parameter `size` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | arrow_strength | src/gcm/influence.mbt:122 | project | tainted value from parameter `target_node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | arrow_strength | src/gcm/influence.mbt:125 | project | tainted value from parameter `target_node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | arrow_strength | src/gcm/influence.mbt:153 | project | tainted value from parameter `target_node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | estimate_kl_divergence_of_probabilities | src/gcm/divergence.mbt:95 | project | tainted value from parameters `x` and `y` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | estimate_kl_divergence_continuous_knn | src/gcm/divergence.mbt:164 | project | tainted value from parameters `k`, `x` and `y` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | estimate_kl_divergence_continuous_knn | src/gcm/divergence.mbt:173 | project | tainted value from parameters `k` and `y` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | check_same_dimension | src/gcm/divergence.mbt:361 | project | tainted value from parameters `x` and `y` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | kth_distance_in_column | src/gcm/divergence.mbt:486 | project | tainted value from parameter `sorted` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | kth_distance_in_column | src/gcm/divergence.mbt:498 | project | tainted value from parameter `sorted` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | kth_distance_in_column | src/gcm/divergence.mbt:501 | project | tainted value from parameter `sorted` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | kth_distance_in_column | src/gcm/divergence.mbt:504 | project | tainted value from parameter `sorted` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | insert_ordered | src/gcm/divergence.mbt:550 | project | tainted value from parameter `sorted` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | insert_ordered | src/gcm/divergence.mbt:551 | project | tainted value from parameter `sorted` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | fdr_bh_adjust | src/gcm/validation.mbt:329 | project | tainted value from parameter `p_values` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | fdr_bh_adjust | src/gcm/validation.mbt:334 | project | tainted value from parameter `p_values` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | fdr_bh_adjust | src/gcm/validation.mbt:348 | project | tainted value from parameter `p_values` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | fdr_bh_adjust | src/gcm/validation.mbt:352 | project | tainted value from parameter `p_values` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | fdr_bh_adjust | src/gcm/validation.mbt:353 | project | tainted value from parameter `p_values` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | fdr_bh_adjust | src/gcm/validation.mbt:358 | project | tainted value from parameter `p_values` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | fdr_bh_adjust | src/gcm/validation.mbt:374 | project | tainted value from parameter `p_values` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | fdr_bh_adjust | src/gcm/validation.mbt:375 | project | tainted value from parameter `p_values` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | refute_causal_structure | src/gcm/validation.mbt:573 | project | tainted value from parameter `causal_graph` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | refute_causal_structure | src/gcm/validation.mbt:587 | project | tainted value from parameter `causal_graph` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | refute_invertible_model | src/gcm/validation.mbt:637 | project | tainted value from parameter `causal_model` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | estimate_entropy_using_discretization | src/gcm/uncertainty.mbt:97 | project | tainted value from parameter `x` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | estimate_entropy_using_discretization | src/gcm/uncertainty.mbt:148 | project | tainted value from parameters `x` and `bin_width` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | sample_covariance | src/gcm/uncertainty.mbt:255 | project | tainted value from parameter `x` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | upper_bound | src/gcm/uncertainty.mbt:296 | project | tainted value from parameter `edges` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | knn_distances | src/gcm/uncertainty.mbt:346 | project | tainted value from parameter `k` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | knn_distances_of_a_column | src/gcm/uncertainty.mbt:388 | project | tainted value from parameter `values` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | knn_distances_of_a_column | src/gcm/uncertainty.mbt:400 | project | tainted value from parameter `values` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | knn_distances_of_a_column | src/gcm/uncertainty.mbt:405 | project | tainted value from parameter `values` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | check_input_columns | src/gcm/unit_change.mbt:393 | project | tainted value from parameter `input_column_names` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | regression_based_of_matrices | src/gcm/independence.mbt:124 | project | tainted value from parameter `max_num_components_all_inputs` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | regression_based_of_matrices | src/gcm/independence.mbt:131 | project | tainted value from parameter `k_folds` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | generalised_cov_based | src/gcm/independence.mbt:278 | project | tainted value from parameters `x` and `y` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | generalised_cov_based | src/gcm/independence.mbt:292 | project | tainted value from parameters `x` and `y` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | generalised_cov_based | src/gcm/independence.mbt:303 | project | tainted value from parameters `x` and `y` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | indices_between | src/gcm/independence.mbt:581 | project | tainted value from parameter `start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | matrix_to_vector | src/gcm/util_general.mbt:24 | project | tainted value from parameter `m` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | ProbabilisticCausalModel::set_causal_mechanism | src/gcm/causal_models.mbt:78 | project | tainted value from parameter `node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | ProbabilisticCausalModel::set_root_model | src/gcm/causal_models.mbt:95 | project | tainted value from parameter `node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | validate_causal_model_assignment | src/gcm/causal_models.mbt:253 | project | tainted value from parameter `node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | validate_causal_model_assignment | src/gcm/causal_models.mbt:257 | project | tainted value from parameter `node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | validate_causal_model_assignment | src/gcm/causal_models.mbt:263 | project | tainted value from parameter `node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | validate_local_structure | src/gcm/causal_models.mbt:296 | project | tainted value from parameter `node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | DecisionTreeClassifier::fit | src/gcm/decision_tree.mbt:88 | project | tainted value from parameter `y` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | tree_encode | src/gcm/decision_tree.mbt:186 | project | tainted value from parameter `y` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | tree_best_split | src/gcm/decision_tree.mbt:274 | project | tainted value from parameter `indices` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | tree_counts | src/gcm/decision_tree.mbt:320 | project | tainted value from parameter `indices` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | tree_subtract | src/gcm/decision_tree.mbt:341 | project | tainted value from parameter `counts` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | log_loss | src/gcm/auto_selection.mbt:459 | project | tainted value from parameter `y_true` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | complement_of | src/gcm/auto_selection.mbt:578 | project | tainted value from parameter `n` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | take_values | src/gcm/auto_selection.mbt:623 | project | tainted value from parameter `rows` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | take_labels | src/gcm/auto_selection.mbt:635 | project | tainted value from parameter `rows` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | equation_components | src/gcm/equation_parser.mbt:218 | project | tainted value from parameter `equation` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | parse_equation_arguments | src/gcm/equation_parser.mbt:380 | project | tainted value from parameter `arguments` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | parse_equation_number | src/gcm/equation_parser.mbt:420 | project | tainted value from parameter `text` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | noise_model_of | src/gcm/equation_parser.mbt:460 | project | tainted value from parameter `name` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | sanitize_equation | src/gcm/equation_parser.mbt:486 | project | tainted value from parameter `equation` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | sanitize_equation | src/gcm/equation_parser.mbt:496 | project | tainted value from parameter `equation` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | parse_equation | src/gcm/equation_parser.mbt:578 | project | tainted value from parameter `expression` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | tokenize_equation | src/gcm/equation_parser.mbt:681 | project | tainted value from parameter `expression` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | EqParser::parse_value | src/gcm/equation_parser.mbt:772 | project | tainted value from parameter `self` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:942 | project | tainted value from parameter `name` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | CatBoostEncoder::transform_with_target | src/gcm/catboost_encoder.mbt:129 | project | tainted value from parameter `x` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | CatBoostEncoder::transform_with_target | src/gcm/catboost_encoder.mbt:133 | project | tainted value from parameter `x` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | fit | src/gcm/fitting_sampling.mbt:38 | project | tainted value from parameter `causal_model` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | fit_causal_model_of_target | src/gcm/fitting_sampling.mbt:69 | project | tainted value from parameter `target_node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | fit_causal_model_of_target | src/gcm/fitting_sampling.mbt:77 | project | tainted value from parameter `target_node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | fit_causal_model_of_target | src/gcm/fitting_sampling.mbt:89 | project | tainted value from parameter `target_node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | fit_causal_model_of_target | src/gcm/fitting_sampling.mbt:113 | project | tainted value from parameter `target_node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | fit_causal_model_of_target | src/gcm/fitting_sampling.mbt:121 | project | tainted value from parameter `target_node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | fit_causal_model_of_target | src/gcm/fitting_sampling.mbt:134 | project | tainted value from parameter `target_node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | draw_samples | src/gcm/fitting_sampling.mbt:175 | project | tainted value from parameter `causal_model` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | draw_samples | src/gcm/fitting_sampling.mbt:196 | project | tainted value from parameter `causal_model` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | draw_samples | src/gcm/fitting_sampling.mbt:206 | project | tainted value from parameter `causal_model` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | values_of_rows | src/gcm/fitting_sampling.mbt:262 | project | tainted value from parameter `rows` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | labels_of_rows | src/gcm/fitting_sampling.mbt:274 | project | tainted value from parameter `rows` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | nmse | src/gcm/model_evaluation.mbt:913 | project | tainted value from parameters `y_pred` and `y_true` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | crps | src/gcm/model_evaluation.mbt:960 | project | tainted value from parameters `x` and `y` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | crps | src/gcm/model_evaluation.mbt:983 | project | tainted value from parameter `x` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | crps_categorical | src/gcm/model_evaluation.mbt:1004 | project | tainted value from parameters `x` and `y` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | crps_categorical | src/gcm/model_evaluation.mbt:1023 | project | tainted value from parameter `x` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | evaluate_invertibility_assumptions | src/gcm/model_evaluation.mbt:1109 | project | tainted value from parameter `causal_model` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | evaluate_root_performance | src/gcm/model_evaluation.mbt:1208 | project | tainted value from parameter `node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | evaluate_continuous_performance | src/gcm/model_evaluation.mbt:1287 | project | tainted value from parameter `node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | evaluate_categorical_performance | src/gcm/model_evaluation.mbt:1387 | project | tainted value from parameter `node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | evaluate_causal_model | src/gcm/model_evaluation.mbt:1566 | project | tainted value from parameter `causal_model` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | mean_squared_error | src/gcm/model_evaluation.mbt:1731 | project | tainted value from parameters `y_pred` and `y_true` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | mean_squared_error | src/gcm/model_evaluation.mbt:1744 | project | tainted value from parameter `y_true` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | r2_score | src/gcm/model_evaluation.mbt:1758 | project | tainted value from parameters `y_pred` and `y_true` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | r2_score | src/gcm/model_evaluation.mbt:1773 | project | tainted value from parameter `y_true` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | f1_score | src/gcm/model_evaluation.mbt:1796 | project | tainted value from parameters `y_pred` and `y_true` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | f1_score | src/gcm/model_evaluation.mbt:1820 | project | tainted value from parameter `y_true` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | select_values | src/gcm/model_evaluation.mbt:1898 | project | tainted value from parameter `indices` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | select_labels | src/gcm/model_evaluation.mbt:1911 | project | tainted value from parameter `indices` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | parent_relevance | src/gcm/feature_relevance.mbt:203 | project | tainted value from parameter `target_node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | parent_relevance | src/gcm/feature_relevance.mbt:212 | project | tainted value from parameter `target_node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | KernelDensityEstimator1D::fit | src/gcm/density_estimators.mbt:66 | project | tainted value from parameter `x` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | KernelDensityEstimator1D::density | src/gcm/density_estimators.mbt:110 | project | tainted value from parameter `x` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | GaussianMixtureDensityEstimator::fit | src/gcm/density_estimators.mbt:276 | project | tainted value from parameters `x` and `self` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | GaussianMixtureDensityEstimator::density | src/gcm/density_estimators.mbt:328 | project | tainted value from parameter `self` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | m_step | src/gcm/density_estimators.mbt:419 | project | tainted value from parameter `x` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | m_step | src/gcm/density_estimators.mbt:432 | project | tainted value from parameter `x` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | m_step | src/gcm/density_estimators.mbt:439 | project | tainted value from parameter `components` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | m_step | src/gcm/density_estimators.mbt:446 | project | tainted value from parameter `x` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | m_step | src/gcm/density_estimators.mbt:452 | project | tainted value from parameter `x` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | m_step | src/gcm/density_estimators.mbt:453 | project | tainted value from parameter `x` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | m_step | src/gcm/density_estimators.mbt:466 | project | tainted value from parameter `x` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | e_step | src/gcm/density_estimators.mbt:533 | project | tainted value from parameter `parameters` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | e_step | src/gcm/density_estimators.mbt:543 | project | tainted value from parameter `parameters` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | e_step | src/gcm/density_estimators.mbt:544 | project | tainted value from parameter `parameters` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | change_of_responsibilities | src/gcm/density_estimators.mbt:693 | project | tainted value from parameter `before` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot | src/gcm/density_estimators.mbt:707 | project | tainted value from parameter `a` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | mechanism_change_test | src/gcm/distribution_change.mbt:278 | project | tainted value from parameters `rng`, `target_new_data` and `target_original_data` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | mechanism_change_test | src/gcm/distribution_change.mbt:279 | project | tainted value from parameters `rng`, `target_new_data` and `target_original_data` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | estimate_distribution_change_scores | src/gcm/distribution_change.mbt:466 | project | tainted value from parameter `causal_model` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | classes_of | src/gcm/intrinsic_influence.mbt:520 | project | tainted value from parameter `target_node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | predictions_of_subset | src/gcm/intrinsic_influence.mbt:625 | project | tainted value from parameter `subset` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | confidence_intervals | src/gcm/confidence_intervals.mbt:36 | project | tainted value from parameter `num_bootstrap_resamples` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | distribution_change_robust | src/gcm/distribution_change_robust.mbt:361 | project | tainted value from parameters `target_node` and `causal_model` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | est_scores | src/gcm/distribution_change_robust.mbt:456 | project | tainted value from parameters `change`, `t_eval` and `all_indep` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | est_scores | src/gcm/distribution_change_robust.mbt:462 | project | tainted value from parameters `change`, `t_eval` and `all_indep` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | est_scores | src/gcm/distribution_change_robust.mbt:519 | project | tainted value from parameters `change`, `t_eval` and `all_indep` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | est_scores | src/gcm/distribution_change_robust.mbt:528 | project | tainted value from parameters `change`, `t_eval` and `all_indep` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | est_scores | src/gcm/distribution_change_robust.mbt:564 | project | tainted value from parameters `change`, `t_eval` and `all_indep` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | est_scores | src/gcm/distribution_change_robust.mbt:568 | project | tainted value from parameters `change`, `t_eval` and `all_indep` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | est_scores | src/gcm/distribution_change_robust.mbt:584 | project | tainted value from parameter `t_eval` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | est_scores | src/gcm/distribution_change_robust.mbt:592 | project | tainted value from parameter `t_eval` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | est_scores | src/gcm/distribution_change_robust.mbt:594 | project | tainted value from parameter `t_eval` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | train_regressions | src/gcm/distribution_change_robust.mbt:630 | project | tainted value from parameter `num_groups` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | train_regressions | src/gcm/distribution_change_robust.mbt:633 | project | tainted value from parameters `groups`, `t_train` and `num_groups` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | train_regressions | src/gcm/distribution_change_robust.mbt:638 | project | tainted value from parameter `num_groups` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | train_regressions | src/gcm/distribution_change_robust.mbt:640 | project | tainted value from parameter `num_groups` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | compute_alphas | src/gcm/distribution_change_robust.mbt:703 | project | tainted value from parameter `num_groups` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | compute_alphas | src/gcm/distribution_change_robust.mbt:726 | project | tainted value from parameter `num_groups` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | compute_alphas | src/gcm/distribution_change_robust.mbt:731 | project | tainted value from parameter `num_groups` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | compute_alphas | src/gcm/distribution_change_robust.mbt:751 | project | tainted value from parameter `num_groups` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | compute_alphas | src/gcm/distribution_change_robust.mbt:762 | project | tainted value from parameter `num_groups` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | select_array_values | src/gcm/distribution_change_robust.mbt:910 | project | tainted value from parameter `rows` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | stratified_folds | src/gcm/distribution_change_robust.mbt:1000 | project | tainted value from parameter `random_state` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | stratified_folds | src/gcm/distribution_change_robust.mbt:1014 | project | tainted value from parameters `train_size` and `xfit_folds` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | stratified_folds | src/gcm/distribution_change_robust.mbt:1024 | project | tainted value from parameter `t` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | deal_rows | src/gcm/distribution_change_robust.mbt:1042 | project | tainted value from parameters `rows` and `folds` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot_handle_name | src/graph/dot.mbt:143 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot_handle_name | src/graph/dot.mbt:146 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot_handle_name | src/graph/dot.mbt:148 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot_handle_name | src/graph/dot.mbt:151 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot_read_quoted | src/graph/dot.mbt:172 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot_read_identifier | src/graph/dot.mbt:188 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot_attribute_block | src/graph/dot.mbt:208 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot_attribute_block | src/graph/dot.mbt:211 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot_attribute_block | src/graph/dot.mbt:219 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot_attribute_block | src/graph/dot.mbt:220 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot_attribute_block | src/graph/dot.mbt:221 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot_attribute_block | src/graph/dot.mbt:225 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot_attribute_block | src/graph/dot.mbt:228 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot_attribute_block | src/graph/dot.mbt:232 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot_attribute_block | src/graph/dot.mbt:235 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot_attribute_block | src/graph/dot.mbt:242 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot_attribute_block | src/graph/dot.mbt:243 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot_attribute_block | src/graph/dot.mbt:244 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot_starts_with | src/graph/dot.mbt:350 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dot_chars_to_string | src/graph/dot.mbt:380 | project | tainted value from parameters `end` and `start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | read_gml_block | src/graph/gml.mbt:115 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | read_gml_block | src/graph/gml.mbt:130 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | read_gml_block | src/graph/gml.mbt:135 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | read_gml_block | src/graph/gml.mbt:140 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | read_gml_block | src/graph/gml.mbt:145 | project | tainted value from parameter `position` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | resampled_design | src/tests/gcm.mbt:78 | project | tainted value from parameter `rows` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | resampled_effect | src/tests/gcm.mbt:102 | project | tainted value from parameters `seed` and `outcome` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | randomize_discrete_column | src/tests/glm.mbt:100 | project | tainted value from parameter `seed` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | scm_mechanism | src/tests/gcm_scm.mbt:102 | project | tainted value from parameter `node` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | sample_text_with_replacement | src/tests/estimators.mbt:167 | project | tainted value from parameters `random` and `values` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | wfx_dot | src/tests/gcm_whatif.mbt:112 | project | tainted value from parameter `a` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | solve_lp | src/utils/lp.mbt:77 | project | tainted value from parameter `a_ub` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | solve_lp | src/utils/lp.mbt:150 | project | tainted value from parameter `a_ub` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | partial_corr | src/utils/cit.mbt:95 | project | tainted value from parameters `x`, `y`, `z` and `columns` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | complete_columns | src/utils/cit.mbt:208 | project | tainted value from parameter `selected` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | complete_columns | src/utils/cit.mbt:214 | project | tainted value from parameter `selected` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | complete_columns | src/utils/cit.mbt:228 | project | tainted value from parameter `selected` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | complete_columns | src/utils/cit.mbt:236 | project | tainted value from parameter `selected` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | complete_columns | src/utils/cit.mbt:248 | project | tainted value from parameter `selected` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | covariance_matrix | src/utils/cit.mbt:268 | project | tainted value from parameter `columns` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | centred_covariance | src/utils/cit.mbt:293 | project | tainted value from parameter `x` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | digamma | src/utils/stats.mbt:412 | project | tainted value from parameter `x` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-INDEX | error | unknown | logistic_fit | src/utils/linalg.mbt:454 | project | tainted value from parameter `x` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | Random::sample_with_replacement | src/utils/random.mbt:132 | project | tainted value from parameters `self` and `values` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | NumpyRandom::permutation | src/utils/numpy_random.mbt:307 | project | tainted value from parameter `count` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | NumpyRandom::permutation | src/utils/numpy_random.mbt:308 | project | tainted value from parameters `self` and `count` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | DataGeneratingProcess::convert_to_binary | src/datasets/dgp.mbt:292 | project | tainted value from parameter `treatment` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | dgp_add_bias | src/datasets/dgp.mbt:510 | project | tainted value from parameter `matrix` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | sales_dataset | src/datasets/sales.mbt:154 | project | tainted value from parameter `days` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | sales_dataset | src/datasets/sales.mbt:180 | project | tainted value from parameter `days` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | sales_dataset | src/datasets/sales.mbt:182 | project | tainted value from parameter `days` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | sales_dataset | src/datasets/sales.mbt:184 | project | tainted value from parameter `days` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | sales_dataset | src/datasets/sales.mbt:185 | project | tainted value from parameter `days` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | sales_dataset | src/datasets/sales.mbt:209 | project | tainted value from parameter `days` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | sales_dataset | src/datasets/sales.mbt:211 | project | tainted value from parameter `days` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | sales_dataset | src/datasets/sales.mbt:212 | project | tainted value from parameter `days` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | sales_dataset | src/datasets/sales.mbt:226 | project | tainted value from parameter `days` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | sales_dataset | src/datasets/sales.mbt:243 | project | tainted value from parameter `days` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | sales_dataset | src/datasets/sales.mbt:251 | project | tainted value from parameter `days` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | sales_dataset | src/datasets/sales.mbt:260 | project | tainted value from parameter `days` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | sales_dataset | src/datasets/sales.mbt:261 | project | tainted value from parameter `days` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | sales_dataset | src/datasets/sales.mbt:262 | project | tainted value from parameter `days` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | sales_dataset | src/datasets/sales.mbt:264 | project | tainted value from parameter `days` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | linear_values | src/datasets/random_graph.mbt:709 | project | tainted value from parameter `num_samples` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | select_rows | src/overrule/beam_search.mbt:319 | project | tainted value from parameter `positions` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | take_values | src/overrule/beam_search.mbt:332 | project | tainted value from parameter `positions` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | beam_search | src/overrule/beam_search.mbt:444 | project | tainted value from parameter `b` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | beam_search | src/overrule/beam_search.mbt:462 | project | tainted value from parameter `b` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | beam_search | src/overrule/beam_search.mbt:494 | project | tainted value from parameter `b` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | beam_search | src/overrule/beam_search.mbt:495 | project | tainted value from parameter `b` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | BooleanRule::greedy_round | src/overrule/boolean_rule.mbt:480 | project | tainted value from parameter `positive` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | cost_of | src/overrule/boolean_rule.mbt:548 | project | tainted value from parameter `column` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | cost_of | src/overrule/boolean_rule.mbt:556 | project | tainted value from parameter `column` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | cost_of | src/overrule/boolean_rule.mbt:562 | project | tainted value from parameter `positive` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | cost_of | src/overrule/boolean_rule.mbt:570 | project | tainted value from parameter `positive` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | cost_of | src/overrule/boolean_rule.mbt:571 | project | tainted value from parameter `column` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | literals_of | src/overrule/boolean_rule.mbt:584 | project | tainted value from parameter `column` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | scores_of | src/overrule/boolean_rule.mbt:600 | project | tainted value from parameter `used` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | refute_assess_overlap | src/overrule/assess_overlap.mbt:40 | project | tainted value from parameters `names` and `backdoor_vars` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | refute_assess_overlap | src/overrule/assess_overlap.mbt:46 | project | tainted value from parameters `names` and `treatment_name` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | graph_of_adjacency_matrix | src/plotting/plotting.mbt:264 | project | tainted value from parameter `labels` may reach an array index / buffer offset | L2-abstract | 0.6 |
| UNREACHABLE | info | certain | evalue_rr | src/refuters/evalue.mbt:436 | project | then-branch is unreachable for the abstract input set | L2-abstract | 0.8 |
| TAINT-INDEX | error | unknown | choose_variables | src/refuters/refuters.mbt:335 | project | tainted value from parameters `random` and `variables_of_interest` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | placebo_categories | src/refuters/refuters.mbt:681 | project | tainted value from parameters `random` and `categories` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | permute_categories | src/refuters/refuters.mbt:719 | project | tainted value from parameter `permutation` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | permute_values | src/refuters/refuters.mbt:732 | project | tainted value from parameter `permutation` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | perturb_categories | src/refuters/refuters.mbt:983 | project | tainted value from parameter `random` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ABORT | error | unknown | Transformation::permute | src/refuters/dummy_outcome.mbt:126 | project | tainted value from parameter `fraction` may reach abort/panic | L2-abstract | 0.5 |
| TAINT-ABORT | error | unknown | bucket_edges | src/refuters/dummy_outcome.mbt:538 | project | tainted value from parameters `data` and `treatment_name` may reach abort/panic | L2-abstract | 0.5 |
| ... | ... | ... | ... | ... | ... | (truncated at 300 of 406 rows) | ... | ... |

_This table shows the first 300 of 406 findings, in the order the analysis produced them. The count table above is the whole set, family by family, and every finding -- the 106 not shown here among them -- is in the report's `_findings.jsonl` sidecar._


### 5.3 EVA findings (evolved value analysis)

The evolved value analysis rides on the same fixpoint and asks the second question about a value: not *what is its range* but *what happens when it is used*. These are the memory-safety and undefined-behaviour classes, mapped onto what MoonBit actually does — MoonBit's integer arithmetic WRAPS instead of trapping, so an overflow here is a silent wrong value and not a crash.

The index class is proved by the interval the abstract domain already computes — the array's length and the index's range are both known, so the comparison covers the whole input abstraction — and it is filed here because an index is a value USED to address storage.

| Family | Project | Test | Dependency | Total |
| --- | ---: | ---: | ---: | ---: |
| INDEX-OOB | 454 | 0 | 0 | 454 |
| INTEGER-OVERFLOW | 132 | 0 | 0 | 132 |
| NONE-DEREF | 1 | 0 | 0 | 1 |
| DIVISION-BY-ZERO | 1 | 0 | 0 | 1 |

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| INDEX-OOB | error | unknown | neighbours | src/cm/pc.mbt:302 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | edge_key | src/cm/pc.mbt:313 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | edge_key | src/cm/pc.mbt:315 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | pc_skeleton | src/cm/pc.mbt:375 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | orient | src/cm/pc.mbt:426 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | orient | src/cm/pc.mbt:435 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | orient | src/cm/pc.mbt:447 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | apply_meek_rules | src/cm/pc.mbt:479 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | adjacent | src/cm/pc.mbt:560 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | build_cpdag | src/cm/pc.mbt:576 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | pearson | src/cm/graph_learner.mbt:123 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | pearson | src/cm/graph_learner.mbt:124 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | PredictionModel::fit | src/gcm/ml.mbt:284 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | PredictionModel::fit | src/gcm/ml.mbt:294 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | knn_neighbour_rows | src/gcm/ml.mbt:1245 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | knn_neighbour_rows | src/gcm/ml.mbt:1246 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | knn_neighbour_rows | src/gcm/ml.mbt:1244 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | knn_neighbour_rows | src/gcm/ml.mbt:1263 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | knn_neighbour_rows | src/gcm/ml.mbt:1267 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | knn_neighbour_rows | src/gcm/ml.mbt:1273 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | knn_neighbour_rows | src/gcm/ml.mbt:1273 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | knn_neighbour_rows | src/gcm/ml.mbt:1285 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | knn_neighbour_rows | src/gcm/ml.mbt:1286 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | knn_neighbour_rows | src/gcm/ml.mbt:1290 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | knn_neighbour_rows | src/gcm/ml.mbt:1294 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | knn_neighbour_rows | src/gcm/ml.mbt:1295 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | merge_p_values_fdr | src/gcm/stats.mbt:214 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | centered_ols_fit | src/gcm/stats.mbt:532 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | centered_ols_fit | src/gcm/stats.mbt:542 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | kernel_center_kernel_matrix | src/gcm/kernel.mbt:328 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | kernel_descending_eigen | src/gcm/kernel.mbt:487 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | kernel_sample_indices | src/gcm/kernel.mbt:616 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | kernel_sample_indices | src/gcm/kernel.mbt:619 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | conditional_anomaly_scores | src/gcm/anomaly.mbt:455 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | attribute_anomalies | src/gcm/anomaly.mbt:668 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | permutation_orders | src/gcm/falsify.mbt:1228 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | permutation_orders | src/gcm/falsify.mbt:1229 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | permutation_orders | src/gcm/falsify.mbt:1235 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | permutation_orders | src/gcm/falsify.mbt:1236 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | permutation_orders | src/gcm/falsify.mbt:1237 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | permutation_orders | src/gcm/falsify.mbt:1239 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | permutation_orders | src/gcm/falsify.mbt:1240 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | permutation_orders | src/gcm/falsify.mbt:1244 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | permutation_orders | src/gcm/falsify.mbt:1246 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | permutation_orders | src/gcm/falsify.mbt:1247 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | permutation_orders | src/gcm/falsify.mbt:1250 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | random_order | src/gcm/falsify.mbt:1265 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | random_order | src/gcm/falsify.mbt:1266 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | BayesianGaussianMixtureDistribution::draw_samples | src/gcm/mixture.mbt:190 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | silhouette_score | src/gcm/mixture.mbt:363 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | silhouette_score | src/gcm/mixture.mbt:366 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | exact_subsets_and_weights | src/gcm/shapley.mbt:536 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | weight_of_subset | src/gcm/shapley.mbt:589 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | weight_of_subset | src/gcm/shapley.mbt:593 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | sampled_subsets_and_weights | src/gcm/shapley.mbt:624 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | draw_subset_size | src/gcm/shapley.mbt:672 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | choose_without_replacement | src/gcm/shapley.mbt:695 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | choose_without_replacement | src/gcm/shapley.mbt:698 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | weighted_least_squares | src/gcm/shapley.mbt:725 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | weighted_least_squares | src/gcm/shapley.mbt:731 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | weighted_least_squares | src/gcm/shapley.mbt:737 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | weighted_least_squares | src/gcm/shapley.mbt:739 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | weighted_least_squares | src/gcm/shapley.mbt:741 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | evaluate_prefix_subsets | src/gcm/shapley.mbt:760 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | shapley_values_of_permutation | src/gcm/shapley.mbt:790 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | shapley_values_of_permutation | src/gcm/shapley.mbt:791 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | shapley_values_of_permutation | src/gcm/shapley.mbt:796 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | check_convergence | src/gcm/shapley.mbt:813 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | check_convergence | src/gcm/shapley.mbt:814 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | check_convergence | src/gcm/shapley.mbt:818 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | subset_of_mask | src/gcm/shapley.mbt:832 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | mask_of | src/gcm/shapley.mbt:858 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | binomial | src/gcm/shapley.mbt:871 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | binomial | src/gcm/shapley.mbt:874 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | combinations | src/gcm/shapley.mbt:910 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | combinations | src/gcm/shapley.mbt:910 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | combinations | src/gcm/shapley.mbt:916 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | combinations | src/gcm/shapley.mbt:919 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | estimate_kl_divergence_continuous_knn | src/gcm/divergence.mbt:154 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | estimate_kl_divergence_continuous_knn | src/gcm/divergence.mbt:163 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | estimate_kl_divergence_continuous_knn | src/gcm/divergence.mbt:168 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | estimate_kl_divergence_continuous_knn | src/gcm/divergence.mbt:196 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | estimate_kl_divergence_continuous_knn | src/gcm/divergence.mbt:204 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | kth_distance_in_column | src/gcm/divergence.mbt:486 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | kth_distance_in_column | src/gcm/divergence.mbt:485 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | kth_distance_in_column | src/gcm/divergence.mbt:498 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | kth_distance_in_column | src/gcm/divergence.mbt:501 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | kth_distance_in_column | src/gcm/divergence.mbt:504 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | kfold_splits | src/gcm/divergence.mbt:579 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | fdr_bh_adjust | src/gcm/validation.mbt:329 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | fdr_bh_adjust | src/gcm/validation.mbt:334 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | fdr_bh_adjust | src/gcm/validation.mbt:348 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | fdr_bh_adjust | src/gcm/validation.mbt:352 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | fdr_bh_adjust | src/gcm/validation.mbt:353 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | fdr_bh_adjust | src/gcm/validation.mbt:358 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | fdr_bh_adjust | src/gcm/validation.mbt:374 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | fdr_bh_adjust | src/gcm/validation.mbt:375 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | refute_causal_structure | src/gcm/validation.mbt:573 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | refute_causal_structure | src/gcm/validation.mbt:587 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | sample_covariance | src/gcm/uncertainty.mbt:255 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | upper_bound | src/gcm/uncertainty.mbt:296 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | upper_bound | src/gcm/uncertainty.mbt:295 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | knn_distances | src/gcm/uncertainty.mbt:342 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | knn_distances | src/gcm/uncertainty.mbt:346 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | knn_distances_of_a_column | src/gcm/uncertainty.mbt:388 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | knn_distances_of_a_column | src/gcm/uncertainty.mbt:400 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | knn_distances_of_a_column | src/gcm/uncertainty.mbt:405 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | knn_distances_of_a_column | src/gcm/uncertainty.mbt:414 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | linear_regression | src/gcm/independence.mbt:431 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | linear_regression | src/gcm/independence.mbt:433 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | linear_regression | src/gcm/independence.mbt:438 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | first_indices | src/gcm/independence.mbt:565 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | indices_between | src/gcm/independence.mbt:581 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | compare_rows | src/gcm/util_general.mbt:75 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | compare_rows | src/gcm/util_general.mbt:78 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | variance_of_matching_values | src/gcm/util_general.mbt:131 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | deviations_of | src/gcm/util_general.mbt:149 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | geometric_median | src/gcm/util_general.mbt:181 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | geometric_median | src/gcm/util_general.mbt:193 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | geometric_median | src/gcm/util_general.mbt:201 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | geometric_median | src/gcm/util_general.mbt:202 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | tree_build | src/gcm/decision_tree.mbt:208 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | tree_subtract | src/gcm/decision_tree.mbt:341 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | tree_fixture | src/gcm/decision_tree.mbt:447 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | selection_stratified_k_folds | src/gcm/auto_selection.mbt:428 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | selection_stratified_k_folds | src/gcm/auto_selection.mbt:435 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | log_loss | src/gcm/auto_selection.mbt:459 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | limited_rows | src/gcm/auto_selection.mbt:559 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | complement_of | src/gcm/auto_selection.mbt:578 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:917 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:918 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:919 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:920 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:921 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:922 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:923 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:924 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:925 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:926 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:928 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:929 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:931 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:934 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:935 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:936 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:937 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:938 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:939 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:940 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | call_equation_function | src/gcm/equation_parser.mbt:941 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | CatBoostEncoder::transform_with_target | src/gcm/catboost_encoder.mbt:129 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | CatBoostEncoder::transform_with_target | src/gcm/catboost_encoder.mbt:133 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | crps | src/gcm/model_evaluation.mbt:983 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | crps_categorical | src/gcm/model_evaluation.mbt:1023 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | mean_squared_error | src/gcm/model_evaluation.mbt:1744 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | r2_score | src/gcm/model_evaluation.mbt:1773 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | f1_score | src/gcm/model_evaluation.mbt:1820 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | StochasticModel::fit | src/gcm/causal_mechanisms.mbt:364 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | StochasticModel::fit | src/gcm/causal_mechanisms.mbt:365 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | StochasticModel::fit | src/gcm/causal_mechanisms.mbt:393 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | StochasticModel::fit | src/gcm/causal_mechanisms.mbt:394 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | CausalMechanism::evaluate | src/gcm/causal_mechanisms.mbt:903 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | CausalMechanism::evaluate | src/gcm/causal_mechanisms.mbt:911 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | CausalMechanism::evaluate_categorical | src/gcm/causal_mechanisms.mbt:943 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | residual_differences | src/gcm/causal_mechanisms.mbt:1072 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | GaussianMixtureDensityEstimator::density | src/gcm/density_estimators.mbt:328 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | m_step | src/gcm/density_estimators.mbt:419 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | m_step | src/gcm/density_estimators.mbt:432 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | m_step | src/gcm/density_estimators.mbt:439 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | m_step | src/gcm/density_estimators.mbt:446 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | m_step | src/gcm/density_estimators.mbt:452 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | m_step | src/gcm/density_estimators.mbt:453 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | m_step | src/gcm/density_estimators.mbt:466 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | e_step | src/gcm/density_estimators.mbt:533 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | e_step | src/gcm/density_estimators.mbt:543 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | e_step | src/gcm/density_estimators.mbt:544 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | change_of_responsibilities | src/gcm/density_estimators.mbt:693 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | dot | src/gcm/density_estimators.mbt:707 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | mechanism_change_test | src/gcm/distribution_change.mbt:276 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | mechanism_change_test | src/gcm/distribution_change.mbt:279 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | mechanism_change_test | src/gcm/distribution_change.mbt:285 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | mechanism_change_test | src/gcm/distribution_change.mbt:286 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| NONE-DEREF | error | unknown | mechanism_change_test | src/gcm/distribution_change.mbt:295 | project | the unwrapped Option may be None, and the runtime turns that into a panic | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | mechanism_change_test | src/gcm/distribution_change.mbt:302 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | mechanism_change_test | src/gcm/distribution_change.mbt:309 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | intrinsic_causal_influence | src/gcm/intrinsic_influence.mbt:296 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | predictions_of_subset | src/gcm/intrinsic_influence.mbt:625 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | rows_between | src/gcm/intrinsic_influence.mbt:660 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | relationship_test_size | src/gcm/auto_linear_relationship.mbt:195 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | shuffle_split | src/gcm/auto_linear_relationship.mbt:223 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | stratified_shuffle_split | src/gcm/auto_linear_relationship.mbt:254 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | distribution_change_robust | src/gcm/distribution_change_robust.mbt:361 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | est_scores | src/gcm/distribution_change_robust.mbt:564 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | est_scores | src/gcm/distribution_change_robust.mbt:568 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | est_scores | src/gcm/distribution_change_robust.mbt:584 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | est_scores | src/gcm/distribution_change_robust.mbt:592 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | train_regressions | src/gcm/distribution_change_robust.mbt:628 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | train_regressions | src/gcm/distribution_change_robust.mbt:630 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | train_regressions | src/gcm/distribution_change_robust.mbt:637 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | train_regressions | src/gcm/distribution_change_robust.mbt:638 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | train_regressions | src/gcm/distribution_change_robust.mbt:638 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | train_regressions | src/gcm/distribution_change_robust.mbt:639 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | train_regressions | src/gcm/distribution_change_robust.mbt:640 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | compute_alphas | src/gcm/distribution_change_robust.mbt:703 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | compute_alphas | src/gcm/distribution_change_robust.mbt:710 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | compute_alphas | src/gcm/distribution_change_robust.mbt:711 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | compute_alphas | src/gcm/distribution_change_robust.mbt:726 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | compute_alphas | src/gcm/distribution_change_robust.mbt:731 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | compute_alphas | src/gcm/distribution_change_robust.mbt:751 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | compute_alphas | src/gcm/distribution_change_robust.mbt:761 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | compute_alphas | src/gcm/distribution_change_robust.mbt:762 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | stratified_folds | src/gcm/distribution_change_robust.mbt:1014 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | stratified_folds | src/gcm/distribution_change_robust.mbt:1024 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | stratified_folds | src/gcm/distribution_change_robust.mbt:1034 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| DIVISION-BY-ZERO | error | unknown | deal_rows | src/gcm/distribution_change_robust.mbt:1042 | project | the divisor may be zero, and the runtime turns that into a panic | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | deal_rows | src/gcm/distribution_change_robust.mbt:1042 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | dot_handle_name | src/graph/dot.mbt:143 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | dot_handle_name | src/graph/dot.mbt:144 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | dot_handle_name | src/graph/dot.mbt:146 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | dot_handle_name | src/graph/dot.mbt:146 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | dot_handle_name | src/graph/dot.mbt:147 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | dot_handle_name | src/graph/dot.mbt:148 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | dot_handle_name | src/graph/dot.mbt:149 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | dot_handle_name | src/graph/dot.mbt:151 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | dot_read_quoted | src/graph/dot.mbt:170 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | dot_read_quoted | src/graph/dot.mbt:172 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | dot_read_quoted | src/graph/dot.mbt:173 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | dot_read_quoted | src/graph/dot.mbt:176 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | dot_read_identifier | src/graph/dot.mbt:188 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | dot_read_identifier | src/graph/dot.mbt:189 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | dot_attribute_block | src/graph/dot.mbt:205 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | dot_attribute_block | src/graph/dot.mbt:208 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | dot_attribute_block | src/graph/dot.mbt:209 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | dot_attribute_block | src/graph/dot.mbt:211 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | dot_attribute_block | src/graph/dot.mbt:213 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | dot_attribute_block | src/graph/dot.mbt:219 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | dot_attribute_block | src/graph/dot.mbt:220 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | dot_attribute_block | src/graph/dot.mbt:221 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | dot_attribute_block | src/graph/dot.mbt:222 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | dot_attribute_block | src/graph/dot.mbt:225 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | dot_attribute_block | src/graph/dot.mbt:226 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | dot_attribute_block | src/graph/dot.mbt:228 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | dot_attribute_block | src/graph/dot.mbt:231 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | dot_attribute_block | src/graph/dot.mbt:232 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | dot_attribute_block | src/graph/dot.mbt:233 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | dot_attribute_block | src/graph/dot.mbt:235 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | dot_attribute_block | src/graph/dot.mbt:242 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | dot_attribute_block | src/graph/dot.mbt:243 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | dot_attribute_block | src/graph/dot.mbt:244 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | dot_attribute_block | src/graph/dot.mbt:245 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | dot_starts_with | src/graph/dot.mbt:345 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | dot_starts_with | src/graph/dot.mbt:350 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | dot_starts_with | src/graph/dot.mbt:350 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | dot_chars_to_string | src/graph/dot.mbt:380 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | read_gml_block | src/graph/gml.mbt:115 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | read_gml_block | src/graph/gml.mbt:118 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | read_gml_block | src/graph/gml.mbt:123 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | read_gml_block | src/graph/gml.mbt:129 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | read_gml_block | src/graph/gml.mbt:130 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | read_gml_block | src/graph/gml.mbt:130 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | read_gml_block | src/graph/gml.mbt:131 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | read_gml_block | src/graph/gml.mbt:134 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | read_gml_block | src/graph/gml.mbt:135 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | read_gml_block | src/graph/gml.mbt:135 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | read_gml_block | src/graph/gml.mbt:136 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | read_gml_block | src/graph/gml.mbt:139 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | read_gml_block | src/graph/gml.mbt:140 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | read_gml_block | src/graph/gml.mbt:140 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | read_gml_block | src/graph/gml.mbt:141 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | read_gml_block | src/graph/gml.mbt:144 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | read_gml_block | src/graph/gml.mbt:145 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | read_gml_block | src/graph/gml.mbt:145 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | read_gml_block | src/graph/gml.mbt:146 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | read_gml_block | src/graph/gml.mbt:149 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | unknown | is_blocked | src/graph/d_separation.mbt:201 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | is_blocked | src/graph/d_separation.mbt:202 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | is_blocked | src/graph/d_separation.mbt:203 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | swap_first_row | src/tests/glm.mbt:52 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | swap_first_row | src/tests/glm.mbt:53 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | wfx_dot | src/tests/gcm_whatif.mbt:112 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | wfx_noise | src/tests/gcm_whatif.mbt:135 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | wfx_noise | src/tests/gcm_whatif.mbt:140 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | kappa_list_near | src/tests/kappa_inference.mbt:85 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | brute_force_ate | src/tests/propensity_score_matching.mbt:34 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | brute_force_ate | src/tests/propensity_score_matching.mbt:47 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | solve_lp | src/utils/lp.mbt:57 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | solve_lp | src/utils/lp.mbt:62 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | solve_lp | src/utils/lp.mbt:115 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | solve_lp | src/utils/lp.mbt:117 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | solve_lp | src/utils/lp.mbt:128 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | solve_lp | src/utils/lp.mbt:143 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | partial_corr | src/utils/cit.mbt:95 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | covariance_matrix | src/utils/cit.mbt:268 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | centred_covariance | src/utils/cit.mbt:293 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | irls_fit | src/utils/glm.mbt:183 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | irls_fit | src/utils/glm.mbt:188 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | scale_rows | src/utils/glm.mbt:275 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | unknown | scale_rows | src/utils/glm.mbt:283 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | unknown | variance | src/utils/stats.mbt:28 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | unknown | variance | src/utils/stats.mbt:37 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| ... | ... | ... | ... | ... | ... | (truncated at 300 of 588 rows) | ... | ... |

_This table shows the first 300 of 588 findings, in the order the analysis produced them. The count table above is the whole set, family by family, and every finding -- the 288 not shown here among them -- is in the report's `_findings.jsonl` sidecar._


### 5.4 The global region

MoonBit resolves top-level bindings by DEPENDENCY, not by file order: a global may read a global declared later in the file. The analyzer evaluates the global region once, in dependency order, outside the trials -- so a global's value does not depend on the input the analyzer happened to sample.

A top-level binding is IMMUTABLE in MoonBit: `let mut` at the top level is a parse error, so a global is a constant of the module. The analyzer still leaves a global unknown when the module assigns to it, because the analyzer does not compile the target and cannot know that the assignment is an error.

| Global | Type | Value | Location | State |
| --- | --- | --- | --- | --- |
| `EPS` | Double | 2.220446049250313 | src/gcm/constant.mbt:7 | resolved in dependency order |
| `ROWS` | Int32 | 800 | src/utils/glm_test.mbt:13 | resolved in dependency order |
| `SEED` | UInt64 | 2024 | src/gcm/util_general_test.mbt:26 | resolved in dependency order |
| `EULER` | Double | 2.718281828459045 | src/gcm/uncertainty.mbt:14 | resolved in dependency order |
| `ACTION` | String | "v0" | src/graph/causal_graph_test.mbt:19 | resolved in dependency order |
| `CI_SEED` | UInt64 | 2024 | src/gcm/confidence_intervals_test.mbt:15 | resolved in dependency order |
| `OUTCOME` | String | "y" | src/graph/causal_graph_test.mbt:23 | resolved in dependency order |
| `SVR_TAU` | Double | 1e-12 | src/refuters/dummy_outcome_svm.mbt:37 | resolved in dependency order |
| `SVR_TOL` | Double | 0.001 | src/refuters/dummy_outcome_svm.mbt:31 | resolved in dependency order |
| `CMS_SEED` | UInt64 | 2024 | src/gcm/confidence_intervals_cms_test.mbt:18 | resolved in dependency order |
| `EQP_ROWS` | Int32 | 100 | src/gcm/equation_parser_test.mbt:18 | resolved in dependency order |
| `EQP_SEED` | UInt64 | 2070 | src/gcm/equation_parser_test.mbt:14 | resolved in dependency order |
| `GCM_SEED` | UInt64 | 2024 | src/tests/gcm.mbt:9 | resolved in dependency order |
| `ICC_ROWS` | Int32 | 1000 | src/gcm/intrinsic_influence_test.mbt:26 | resolved in dependency order |
| `ICC_SEED` | UInt64 | 2060 | src/gcm/intrinsic_influence_test.mbt:22 | resolved in dependency order |
| `SCM_SEED` | UInt64 | 20240 | src/tests/gcm_scm.mbt:12 | resolved in dependency order |
| `WFX_ROWS` | Int32 | 64 | src/tests/gcm_whatif.mbt:16 | resolved in dependency order |
| `WFX_SEED` | UInt64 | 20260901 | src/tests/gcm_whatif.mbt:12 | resolved in dependency order |
| `AUTO_SEED` | UInt64 | 20240101 | src/gcm/auto_test.mbt:439 | resolved in dependency order |
| `TOLERANCE` | Double | 1e-12 | src/tests/book_test.mbt:20 | resolved in dependency order |
| `AUTO_NOISE` | Double | 0.2 | src/gcm/auto_test.mbt:448 | resolved in dependency order |
| `MIXED_SEED` | UInt64 | 2028 | src/gcm/divergence_test.mbt:33 | resolved in dependency order |
| `MODEL_SEED` | UInt64 | 2026 | src/gcm/causal_models_test.mbt:31 | resolved in dependency order |
| `MULTI_SEED` | UInt64 | 2025 | src/gcm/divergence_test.mbt:21 | resolved in dependency order |
| `NOISE_ROWS` | Int32 | 1000 | src/gcm/noise_test.mbt:23 | resolved in dependency order |
| `NOISE_SEED` | UInt64 | 2040 | src/gcm/noise_test.mbt:19 | resolved in dependency order |
| `SPLIT_SEED` | UInt64 | 99 | src/gcm/divergence_test.mbt:37 | resolved in dependency order |
| `SUITE_SEED` | Int32 | 44 | src/tests/estimator_suites.mbt:43 | resolved in dependency order |
| `KERNEL_SEED` | UInt64 | 2024 | src/gcm/kernel_test.mbt:30 | resolved in dependency order |
| `NETWORK_TOL` | Double | 0.0001 | src/refuters/dummy_outcome_network.mbt:48 | resolved in dependency order |
| `NOISE_SCALE` | Double | 0.1 | src/gcm/noise_test.mbt:36 | resolved in dependency order |
| `NUM_SAMPLES` | Int32 | 2000 | src/tests/fixtures.mbt:5 | resolved in dependency order |
| `SUBSET_SEED` | UInt64 | 37 | src/tests/data_subset_refuter.mbt:20 | resolved in dependency order |
| `TRUE_EFFECT` | Double | 10 | src/do_samplers/do_samplers_test.mbt:14 | resolved in dependency order |
| `WHATIF_SEED` | UInt64 | 20261031 | src/gcm/whatif_test.mbt:24 | resolved in dependency order |
| `ANOMALY_SEED` | UInt64 | 2025 | src/gcm/anomaly_test.mbt:21 | resolved in dependency order |
| `BACKDOOR_MAX` | String | "maximal-adjustment" | src/identifiers/identify.mbt:60 | resolved in dependency order |
| `BACKDOOR_MIN` | String | "minimal-adjustment" | src/identifiers/identify.mbt:56 | resolved in dependency order |
| `FITTING_SEED` | UInt64 | 20240 | src/gcm/fitting_sampling_test.mbt:23 | resolved in dependency order |
| `ID_NOT_A_DAG` | String | "the graph must be a directed acyclic ..." | src/identifiers/id_identifier.mbt:16 | resolved in dependency order |
| `LP_TOLERANCE` | Double | 1e-9 | src/utils/lp.mbt:17 | resolved in dependency order |
| `MIXTURE_SEED` | UInt64 | 2080 | src/gcm/mixture_test.mbt:19 | resolved in dependency order |
| `PLACEBO_SEED` | UInt64 | 23 | src/tests/placebo_refuter.mbt:19 | resolved in dependency order |
| `SHAPLEY_SEED` | UInt64 | 2024 | src/gcm/shapley_test.mbt:16 | resolved in dependency order |
| `SVR_MAX_ITER` | Int32 | 1000000 | src/refuters/dummy_outcome_svm.mbt:41 | resolved in dependency order |
| `UPSTREAM_ATE` | Double | 9.99895134363435 | src/tests/upstream_estimator_testdata.mbt:20 | resolved in dependency order |
| `AUTO_NUM_ROWS` | Int32 | 120 | src/gcm/auto_test.mbt:434 | resolved in dependency order |
| `CMS_DRAW_SEED` | UInt64 | 20240 | src/gcm/confidence_intervals_cms_test.mbt:22 | resolved in dependency order |
| `DGP_TOLERANCE` | Double | 1 | src/datasets/dgp_test.mbt:20 | resolved in dependency order |
| `GAUSSIAN_NORM` | Double | 2.5066282746310002 | src/gcm/density_estimators.mbt:18 | resolved in dependency order |
| `GAUSSIAN_SEED` | UInt64 | 2024 | src/gcm/divergence_test.mbt:17 | resolved in dependency order |
| `NOTEBOOK_SEED` | Int32 | 42 | src/tests/notebook_cases.mbt:36 | resolved in dependency order |
| `BOOTSTRAP_SEED` | UInt64 | 41 | src/tests/bootstrap_refuter.mbt:16 | resolved in dependency order |
| `INFLUENCE_SEED` | UInt64 | 2025 | src/gcm/influence_test.mbt:29 | resolved in dependency order |
| `LP_BLAND_AFTER` | Int32 | 400 | src/utils/lp.mbt:24 | resolved in dependency order |
| `MODEL_NUM_ROWS` | Int32 | 1000 | src/gcm/causal_models_test.mbt:23 | resolved in dependency order |
| `NETWORK_ARMIJO` | Double | 0.0001 | src/refuters/dummy_outcome_network.mbt:56 | resolved in dependency order |
| `NUMPY_RANDOM_M` | Int32 | 397 | src/utils/numpy_random.mbt:39 | resolved in dependency order |
| `ERROR_TOLERANCE` | Double | 0.1 | src/tests/estimators.mbt:10 | resolved in dependency order |
| `EVALUATION_SEED` | UInt64 | 2025 | src/gcm/model_evaluation_test.mbt:24 | resolved in dependency order |
| `KERNEL_RIT_ROWS` | Int32 | 200 | src/gcm/kernel_test.mbt:756 | resolved in dependency order |
| `KERNEL_RIT_RUNS` | Int32 | 5 | src/gcm/kernel_test.mbt:768 | resolved in dependency order |
| `KERNEL_RIT_SEED` | UInt64 | 2026 | src/gcm/kernel_test.mbt:746 | resolved in dependency order |
| `NETWORK_HISTORY` | Int32 | 10 | src/refuters/dummy_outcome_network.mbt:34 | resolved in dependency order |
| `NOISE_TOLERANCE` | Double | 1 | src/gcm/noise_test.mbt:40 | resolved in dependency order |
| `VALIDATION_SEED` | UInt64 | 20261031 | src/gcm/validation_test.mbt:41 | resolved in dependency order |
| `WHATIF_NUM_ROWS` | Int32 | 1000 | src/gcm/whatif_test.mbt:16 | resolved in dependency order |
| `ANOMALY_NUM_ROWS` | Int32 | 1000 | src/gcm/anomaly_test.mbt:25 | resolved in dependency order |
| `AUTO_TARGET_SEED` | UInt64 | 20240102 | src/gcm/auto_test.mbt:444 | resolved in dependency order |
| `BACKDOOR_DEFAULT` | String | "default" | src/identifiers/identify.mbt:48 | resolved in dependency order |
| `CATEGORICAL_SEED` | UInt64 | 2027 | src/gcm/divergence_test.mbt:29 | resolved in dependency order |
| `DGP_DEFAULT_SEED` | Int64 | 0 | src/datasets/dgp.mbt:27 | resolved in dependency order |
| `EXPONENTIAL_SEED` | UInt64 | 2026 | src/gcm/divergence_test.mbt:25 | resolved in dependency order |
| `FITTING_NUM_ROWS` | Int32 | 240 | src/gcm/fitting_sampling_test.mbt:15 | resolved in dependency order |
| `FOREST_NUM_TREES` | Int32 | 100 | src/refuters/dummy_outcome_models.mbt:22 | resolved in dependency order |
| `KERNEL_TOLERANCE` | Double | 1 | src/gcm/kernel_test.mbt:47 | resolved in dependency order |
| `LOG_LOSS_EPSILON` | Double | 2.2204460492503136e-16 | src/gcm/auto_selection.mbt:48 | resolved in dependency order |
| `NETWORK_MAX_ITER` | Int32 | 200 | src/refuters/dummy_outcome_network.mbt:41 | resolved in dependency order |
| `STATS_FTEST_ROWS` | Int32 | 200 | src/gcm/stats_test.mbt:26 | resolved in dependency order |
| `STATS_SEED_FTEST` | UInt64 | 2024 | src/gcm/stats_test.mbt:18 | resolved in dependency order |
| `UNCERTAINTY_SEED` | UInt64 | 2025 | src/gcm/uncertainty_test.mbt:18 | resolved in dependency order |
| `UNIT_CHANGE_SEED` | UInt64 | 2025 | src/gcm/unit_change_test.mbt:32 | resolved in dependency order |
| `AUTO_MISSING_ROWS` | Int32 | 600 | src/gcm/auto_test.mbt:38 | resolved in dependency order |
| `AUTO_MISSING_SEED` | UInt64 | 20240301 | src/gcm/auto_test.mbt:42 | resolved in dependency order |
| `AUTO_NUM_FEATURES` | Int32 | 5 | src/gcm/auto_test.mbt:430 | resolved in dependency order |
| `CAUSAL_MODEL_SEED` | Int32 | 42 | src/tests/causal_model_graph_test.mbt:20 | resolved in dependency order |
| `ICC_NOISE_SAMPLES` | Int32 | 2000 | src/gcm/intrinsic_influence_test.mbt:55 | resolved in dependency order |
| `INDEPENDENCE_SEED` | UInt64 | 2024 | src/gcm/independence_test.mbt:29 | resolved in dependency order |
| `LABEL_WRAP_LENGTH` | Int32 | 3 | src/plotting/networkx.mbt:61 | resolved in dependency order |
| `MIXTURE_TOLERANCE` | Double | 1 | src/gcm/density_estimators.mbt:149 | resolved in dependency order |
| `MODEL_NUM_SAMPLES` | Int32 | 1000 | src/gcm/causal_models_test.mbt:27 | resolved in dependency order |
| `NOISE_APPROX_ROWS` | Int32 | 2000 | src/gcm/noise_test.mbt:32 | resolved in dependency order |
| `NOISE_SINGLE_ROWS` | Int32 | 10 | src/gcm/noise_test.mbt:27 | resolved in dependency order |
| `NUMPY_RANDOM_MASK` | UInt64 | -1 | src/utils/numpy_random.mbt:55 | resolved in dependency order |
| `STATS_FTEST_NOISE` | Double | 4 | src/gcm/stats_test.mbt:39 | resolved in dependency order |
| `SUITE_NUM_SAMPLES` | Int32 | 100000 | src/tests/estimator_suites.mbt:31 | resolved in dependency order |
| `UPSTREAM_CI_LOWER` | Double | 9.997929501691063 | src/tests/upstream_estimator_testdata.mbt:24 | resolved in dependency order |
| `UPSTREAM_CI_UPPER` | Double | 9.999973185577632 | src/tests/upstream_estimator_testdata.mbt:28 | resolved in dependency order |
| `UPSTREAM_ESTIMATE` | Double | -0.417448516953309 | src/tests/book_test.mbt:24 | resolved in dependency order |
| `UPSTREAM_TRUE_ATE` | Double | 10.000512614385439 | src/tests/upstream_estimator_testdata.mbt:36 | resolved in dependency order |
| `ANOMALY_SCORER_EPS` | Double | 2.220446049250313 | src/gcm/anomaly.mbt:13 | resolved in dependency order |
| `AUTO_MISSING_SHARE` | Double | 0.25 | src/gcm/auto_test.mbt:47 | resolved in dependency order |
| `BACKDOOR_EFFICIENT` | String | "efficient-adjustment" | src/identifiers/identify.mbt:64 | resolved in dependency order |
| `CATBOOST_THRESHOLD` | Int32 | 7 | src/gcm/catboost_encoder.mbt:19 | resolved in dependency order |
| `CATBOOST_TOLERANCE` | Double | 1 | src/gcm/catboost_encoder_test.mbt:42 | resolved in dependency order |
| `GRAPH_REFUTER_SEED` | Int32 | 7 | src/tests/causal_model_graph_test.mbt:497 | resolved in dependency order |
| `ICC_SELECTION_SEED` | UInt64 | 2063 | src/gcm/intrinsic_influence.mbt:53 | resolved in dependency order |
| `INFLUENCE_NUM_ROWS` | Int32 | 300 | src/gcm/influence_test.mbt:33 | resolved in dependency order |
| `MINIMUM_PROPENSITY` | Double | 1 | src/do_samplers/propensity_score.mbt:32 | resolved in dependency order |
| `NOTEBOOK_TOLERANCE` | Double | 0.1 | src/tests/notebook_cases.mbt:40 | resolved in dependency order |
| `SUBSET_NUM_SAMPLES` | Int32 | 100000 | src/tests/data_subset_refuter.mbt:16 | resolved in dependency order |
| `WFX_TREATMENT_ROWS` | Int32 | 1000 | src/tests/gcm_whatif.mbt:20 | resolved in dependency order |
| `WHATIF_NUM_SAMPLES` | Int32 | 1000 | src/gcm/whatif_test.mbt:20 | resolved in dependency order |
| `ANOMALY_NUM_SAMPLES` | Int32 | 10000 | src/gcm/anomaly_test.mbt:29 | resolved in dependency order |
| `BACKDOOR_EXHAUSTIVE` | String | "exhaustive-search" | src/identifiers/identify.mbt:52 | resolved in dependency order |
| `EVALUATION_NUM_ROWS` | Int32 | 1000 | src/gcm/model_evaluation_test.mbt:28 | resolved in dependency order |
| `FITTING_NUM_SAMPLES` | Int32 | 1000 | src/gcm/fitting_sampling_test.mbt:19 | resolved in dependency order |
| `ID_NOT_IDENTIFIABLE` | String | "the graph is not identifiable" | src/identifiers/id_identifier.mbt:20 | resolved in dependency order |
| `KERNEL_RIT_FEATURES` | Int32 | 10 | src/gcm/kernel_test.mbt:760 | resolved in dependency order |
| `SHAPLEY_NUM_SAMPLES` | Int32 | 100 | src/gcm/shapley_test.mbt:20 | resolved in dependency order |
| `STATS_MARGINAL_ROWS` | Int32 | 200 | src/gcm/stats_test.mbt:29 | resolved in dependency order |
| `STATS_SEED_MARGINAL` | UInt64 | 2025 | src/gcm/stats_test.mbt:22 | resolved in dependency order |
| `STOCHASTIC_FIT_ROWS` | Int32 | 1000 | src/gcm/stochastic_models_test.mbt:61 | resolved in dependency order |
| `STOCHASTIC_SEED_FIT` | UInt64 | 2030 | src/gcm/stochastic_models_test.mbt:18 | resolved in dependency order |
| `TWO_STAGE_TOLERANCE` | Double | 1e-12 | src/tests/two_stage_estimator.mbt:34 | resolved in dependency order |
| `AUTO_MISSING_SAMPLES` | Int32 | 5000 | src/gcm/auto_test.mbt:51 | resolved in dependency order |
| `AUTO_MULTICLASS_ROWS` | Int32 | 100 | src/gcm/auto_test.mbt:1732 | resolved in dependency order |
| `AUTO_MULTICLASS_SEED` | UInt64 | 20240104 | src/gcm/auto_test.mbt:1728 | resolved in dependency order |
| `AUTO_STATISTICS_ROWS` | Int32 | 2000 | src/gcm/auto_test.mbt:1609 | resolved in dependency order |
| `AUTO_STATISTICS_SEED` | UInt64 | 20240105 | src/gcm/auto_test.mbt:1604 | resolved in dependency order |
| `DIVERGENCE_AGREEMENT` | Double | 0.0015 | src/gcm/divergence_test.mbt:48 | resolved in dependency order |
| `ICC_BASELINE_SAMPLES` | Int32 | 500 | src/gcm/intrinsic_influence_test.mbt:38 | resolved in dependency order |
| `ICC_CATEGORICAL_SEED` | UInt64 | 2061 | src/gcm/intrinsic_influence_test.mbt:42 | resolved in dependency order |
| `ICC_TRAINING_SAMPLES` | Int32 | 2000 | src/gcm/intrinsic_influence_test.mbt:30 | resolved in dependency order |
| `SHAPLEY_NUM_FEATURES` | Int32 | 8 | src/gcm/shapley_test.mbt:24 | resolved in dependency order |
| `STATS_GEOMETRIC_ROWS` | Int32 | 120 | src/gcm/stats_test.mbt:67 | resolved in dependency order |
| `STATS_SEED_GEOMETRIC` | UInt64 | 2026 | src/gcm/stats_test.mbt:58 | resolved in dependency order |
| `STOCHASTIC_AUTO_ROWS` | Int32 | 5000 | src/gcm/stochastic_models_test.mbt:79 | resolved in dependency order |
| `STOCHASTIC_BETA_ROWS` | Int32 | 10000 | src/gcm/stochastic_models_test.mbt:65 | resolved in dependency order |
| `STOCHASTIC_SEED_AUTO` | UInt64 | 2031 | src/gcm/stochastic_models_test.mbt:23 | resolved in dependency order |
| `STOCHASTIC_SEED_BETA` | UInt64 | 2036 | src/gcm/stochastic_models_test.mbt:43 | resolved in dependency order |
| `STOCHASTIC_TOLERANCE` | Double | 1 | src/gcm/stochastic_models_test.mbt:96 | resolved in dependency order |
| `UNCERTAINTY_NUM_ROWS` | Int32 | 10000 | src/gcm/uncertainty_test.mbt:22 | resolved in dependency order |
| `UNIT_CHANGE_NUM_ROWS` | Int32 | 100 | src/gcm/unit_change_test.mbt:36 | resolved in dependency order |
| `WFX_CATEGORICAL_ROWS` | Int32 | 500 | src/tests/gcm_whatif.mbt:223 | resolved in dependency order |
| `WHATIF_DISCRETE_SEED` | UInt64 | 20261033 | src/gcm/whatif_test.mbt:40 | resolved in dependency order |
| `AUTO_STATISTICS_NOISE` | Double | 0.2 | src/gcm/auto_test.mbt:1614 | resolved in dependency order |
| `CONSISTENCY_TOLERANCE` | Double | 1 | src/tests/glm.mbt:107 | resolved in dependency order |
| `NEIGHBOUR_COUNT_ERROR` | String | "The number of neighbours has to be at..." | src/utils/neighbour.mbt:11 | resolved in dependency order |
| `NUMPY_RANDOM_MATRIX_A` | UInt64 | -1727483681 | src/utils/numpy_random.mbt:43 | resolved in dependency order |
| `STOCHASTIC_DRAWN_ROWS` | Int32 | 1000 | src/gcm/stochastic_models_test.mbt:83 | resolved in dependency order |
| `ANOMALY_NUM_ROWS_CHAIN` | Int32 | 5000 | src/gcm/anomaly_attribution_test.mbt:28 | resolved in dependency order |
| `AUTO_RELATIONSHIP_ROWS` | Int32 | 1000 | src/gcm/auto_test.mbt:1325 | resolved in dependency order |
| `AUTO_RELATIONSHIP_SEED` | UInt64 | 20240103 | src/gcm/auto_test.mbt:1321 | resolved in dependency order |
| `BACKDOOR_MIN_EFFICIENT` | String | "efficient-minimal-adjustment" | src/identifiers/identify.mbt:68 | resolved in dependency order |
| `BOOTSTRAP_DATASET_SEED` | Int32 | 43 | src/tests/bootstrap_refuter.mbt:27 | resolved in dependency order |
| `DGP_DEFAULT_PERCENTILE` | Double | 0.9 | src/datasets/dgp.mbt:23 | resolved in dependency order |
| `FEATURE_RELEVANCE_ROWS` | Int32 | 200 | src/gcm/feature_relevance_test.mbt:54 | resolved in dependency order |
| `FEATURE_RELEVANCE_SEED` | UInt64 | 2050 | src/gcm/feature_relevance_test.mbt:18 | resolved in dependency order |
| `GRAPH_REFUTER_NUM_ROWS` | Int32 | 60 | src/tests/causal_model_graph_test.mbt:501 | resolved in dependency order |
| `INFLUENCE_MAX_NUM_RUNS` | Int32 | 20 | src/gcm/influence_test.mbt:41 | resolved in dependency order |
| `MIXTURE_MAX_ITERATIONS` | Int32 | 100 | src/gcm/density_estimators.mbt:145 | resolved in dependency order |
| `MODEL_SELECTION_SPLITS` | Int32 | 5 | src/gcm/auto_selection.mbt:33 | resolved in dependency order |
| `NOISE_CATEGORICAL_ROWS` | Int32 | 1000 | src/gcm/noise_test.mbt:48 | resolved in dependency order |
| `NOISE_CATEGORICAL_SEED` | UInt64 | 2070 | src/gcm/noise_test.mbt:44 | resolved in dependency order |
| `NUMPY_RANDOM_STATE_LEN` | Int32 | 624 | src/utils/numpy_random.mbt:35 | resolved in dependency order |
| `STOCHASTIC_DETECT_ROWS` | Int32 | 2000 | src/gcm/stochastic_models_test.mbt:70 | resolved in dependency order |
| `STOCHASTIC_SCALED_ROWS` | Int32 | 10000 | src/gcm/stochastic_models_test.mbt:88 | resolved in dependency order |
| `STOCHASTIC_SEED_DETECT` | UInt64 | 2037 | src/gcm/stochastic_models_test.mbt:48 | resolved in dependency order |
| `STOCHASTIC_SEED_SCALED` | UInt64 | 2033 | src/gcm/stochastic_models_test.mbt:31 | resolved in dependency order |
| `ANOMALY_TOTAL_AGREEMENT` | Double | 1.8 | src/gcm/anomaly_attribution_test.mbt:41 | resolved in dependency order |
| `CHANGE_ATTRIBUTION_SEED` | UInt64 | 2024 | src/gcm/distribution_change_robust_test.mbt:35 | resolved in dependency order |
| `FOREST_MIN_SAMPLES_LEAF` | Int32 | 1 | src/refuters/dummy_outcome_models.mbt:26 | resolved in dependency order |
| `KERNEL_CATEGORICAL_ROWS` | Int32 | 200 | src/gcm/kernel_testdata.mbt:17 | resolved in dependency order |
| `KERNEL_CATEGORICAL_SEED` | UInt64 | 20240201 | src/gcm/kernel_testdata.mbt:9 | resolved in dependency order |
| `KERNEL_DETERMINISM_ROWS` | Int32 | 1000 | src/gcm/kernel_testdata.mbt:21 | resolved in dependency order |
| `KERNEL_RIT_PERMUTATIONS` | Int32 | 20 | src/gcm/kernel_test.mbt:764 | resolved in dependency order |
| `MAX_BACKDOOR_ITERATIONS` | Int32 | 100000 | src/identifiers/identify.mbt:77 | resolved in dependency order |
| `MIXTURE_SILHOUETTE_ROWS` | Int32 | 1000 | src/gcm/mixture.mbt:26 | resolved in dependency order |
| `NUMPY_RANDOM_LOWER_MASK` | UInt64 | 2147483647 | src/utils/numpy_random.mbt:51 | resolved in dependency order |
| `NUMPY_RANDOM_TWO_POW_53` | Double | 9007199254740992 | src/utils/numpy_random.mbt:59 | resolved in dependency order |
| `NUMPY_RANDOM_UPPER_MASK` | UInt64 | -2147483648 | src/utils/numpy_random.mbt:47 | resolved in dependency order |
| `TWO_STAGE_OUTCOME_ERROR` | String | "The estimator cannot handle more than..." | src/estimators/two_stage.mbt:61 | resolved in dependency order |
| `UPSTREAM_ROWS_TOLERANCE` | Double | 1e-12 | src/tests/upstream_rows.mbt:24 | resolved in dependency order |
| `UPSTREAM_STANDARD_ERROR` | Double | 0.0005210415232464042 | src/tests/upstream_estimator_testdata.mbt:32 | resolved in dependency order |
| `VALIDATION_EDGE_P_VALUE` | Double | 0.001 | src/gcm/validation_test.mbt:32 | resolved in dependency order |
| `WHATIF_CATEGORICAL_ROWS` | Int32 | 5000 | src/gcm/whatif_test.mbt:28 | resolved in dependency order |
| `WHATIF_CATEGORICAL_SEED` | UInt64 | 20261032 | src/gcm/whatif_test.mbt:36 | resolved in dependency order |
| `CAUSAL_MODEL_NUM_SAMPLES` | Int32 | 100 | src/tests/causal_model_graph_test.mbt:24 | resolved in dependency order |
| `DEFAULT_CONFIDENCE_LEVEL` | Double | 0.95 | src/estimators/estimator.mbt:191 | resolved in dependency order |
| `DISTRIBUTION_CHANGE_SEED` | UInt64 | 2025 | src/gcm/distribution_change_test.mbt:33 | resolved in dependency order |
| `EVALUATION_NUM_ROWS_EVAL` | Int32 | 500 | src/gcm/model_evaluation_test.mbt:32 | resolved in dependency order |
| `FALSIFY_MAX_PERMUTATIONS` | Int64 | ? | src/gcm/falsify.mbt:1105 | resolved in dependency order |
| `FEATURE_RELEVANCE_INPUTS` | Int32 | 5 | src/gcm/feature_relevance_test.mbt:58 | resolved in dependency order |
| `FOREST_MIN_SAMPLES_SPLIT` | Int32 | 2 | src/refuters/dummy_outcome_models.mbt:30 | resolved in dependency order |
| `INDEPENDENCE_NUM_SAMPLES` | Int32 | 1000 | src/gcm/independence_test.mbt:33 | resolved in dependency order |
| `MODEL_SELECTION_MAX_ROWS` | Int32 | 20000 | src/gcm/auto_selection.mbt:40 | resolved in dependency order |
| `SHAPLEY_NUM_FEATURES_FEW` | Int32 | 4 | src/gcm/shapley_test.mbt:28 | resolved in dependency order |
| `STATS_SHAPE_FEATURE_ROWS` | Int32 | 123 | src/gcm/stats_test.mbt:54 | resolved in dependency order |
| `STOCHASTIC_SELECTED_ROWS` | Int32 | 1000 | src/gcm/stochastic_models_test.mbt:74 | resolved in dependency order |
| `TWO_STAGE_MEDIATOR_ERROR` | String | "Only singleton mediator variables are..." | src/estimators/two_stage.mbt:71 | resolved in dependency order |
| `ANOMALY_MAD_NORMALISATION` | Double | 0.6744897501960817 | src/gcm/anomaly.mbt:21 | resolved in dependency order |
| `ANOMALY_NUM_ROWS_GAUSSIAN` | Int32 | 5000 | src/gcm/anomaly_attribution_test.mbt:467 | resolved in dependency order |
| `GRAPH_REFUTER_NUM_SAMPLES` | Int32 | 5000 | src/tests/causal_model_graph_test.mbt:508 | resolved in dependency order |
| `ICC_ONLY_CATEGORICAL_SEED` | UInt64 | 2063 | src/gcm/intrinsic_influence_test.mbt:51 | resolved in dependency order |
| `ICC_RANDOMIZATION_SAMPLES` | Int32 | 250 | src/gcm/intrinsic_influence_test.mbt:34 | resolved in dependency order |
| `MIXTURE_KMEANS_ITERATIONS` | Int32 | 100 | src/gcm/mixture.mbt:31 | resolved in dependency order |
| `NETWORK_LINE_SEARCH_STEPS` | Int32 | 40 | src/refuters/dummy_outcome_network.mbt:52 | resolved in dependency order |
| `STATS_SHAPE_BASELINE_ROWS` | Int32 | 34 | src/gcm/stats_test.mbt:51 | resolved in dependency order |
| `STOCHASTIC_EMPIRICAL_ROWS` | Int32 | 1000 | src/gcm/stochastic_models_test.mbt:92 | resolved in dependency order |
| `STOCHASTIC_SEED_AUTO_DRAW` | UInt64 | 2032 | src/gcm/stochastic_models_test.mbt:27 | resolved in dependency order |
| `STOCHASTIC_SEED_EMPIRICAL` | UInt64 | 2034 | src/gcm/stochastic_models_test.mbt:35 | resolved in dependency order |
| `TWO_STAGE_ERROR_TOLERANCE` | Double | 0.1 | src/tests/two_stage_estimator.mbt:30 | resolved in dependency order |
| `TWO_STAGE_FRONTDOOR_ERROR` | String | "Only singleton frontdoor variables ar..." | src/estimators/two_stage.mbt:81 | resolved in dependency order |
| `TWO_STAGE_TREATMENT_ERROR` | String | "The estimator cannot handle more than..." | src/estimators/two_stage.mbt:54 | resolved in dependency order |
| `BACKDOOR_MINCOST_EFFICIENT` | String | "efficient-mincost-adjustment" | src/identifiers/identify.mbt:72 | resolved in dependency order |
| `FALSIFY_SIGNIFICANCE_LEVEL` | Double | 0.05 | src/gcm/falsify_test.mbt:21 | resolved in dependency order |
| `FEATURE_RELEVANCE_BASELINE` | Int32 | 20 | src/gcm/feature_relevance_test.mbt:62 | resolved in dependency order |
| `RULE_COEFFICIENT_TOLERANCE` | Double | 1e-9 | src/overrule/boolean_rule.mbt:41 | resolved in dependency order |
| `WHATIF_CATEGORICAL_SAMPLES` | Int32 | 100 | src/gcm/whatif_test.mbt:32 | resolved in dependency order |
| `ANOMALY_NUM_ROWS_NON_LINEAR` | Int32 | 10000 | src/gcm/anomaly_attribution_test.mbt:293 | resolved in dependency order |
| `CHANGE_ATTRIBUTION_NUM_ROWS` | Int32 | 10000 | src/gcm/distribution_change_robust_test.mbt:39 | resolved in dependency order |
| `EVALUATION_NUM_PERMUTATIONS` | Int32 | 5 | src/gcm/model_evaluation_test.mbt:36 | resolved in dependency order |
| `FALSIFY_PERMUTATION_COUNT_4` | Int64 | 24 | src/gcm/falsify_testdata.mbt:15 | resolved in dependency order |
| `FEATURE_RELEVANCE_TOLERANCE` | Double | 1 | src/gcm/feature_relevance_test.mbt:66 | resolved in dependency order |
| `KERNEL_ALMOST_CONSTANT_ROWS` | Int32 | 100 | src/gcm/kernel_testdata.mbt:25 | resolved in dependency order |
| `STOCHASTIC_SEED_DETECT_DRAW` | UInt64 | 2038 | src/gcm/stochastic_models_test.mbt:53 | resolved in dependency order |
| `TWO_STAGE_NO_MEDIATOR_ERROR` | String | "No mediator variable present. Two sta..." | src/estimators/two_stage.mbt:66 | resolved in dependency order |
| `TWO_STAGE_UPSTREAM_ESTIMATE` | Double | 7.358245425999947 | src/tests/two_stage_estimator.mbt:38 | resolved in dependency order |
| `TWO_STAGE_UPSTREAM_EXPECTED` | Double | 0.45 | src/tests/two_stage_estimator.mbt:46 | resolved in dependency order |
| `FALSIFY_PERMUTATION_COUNT_13` | Int64 | ? | src/gcm/falsify_testdata.mbt:25 | resolved in dependency order |
| `FALSIFY_PERMUTATION_COUNT_17` | Int64 | ? | src/gcm/falsify_testdata.mbt:35 | resolved in dependency order |
| `FALSIFY_PERMUTATION_COUNT_20` | Int64 | ? | src/gcm/falsify_testdata.mbt:45 | resolved in dependency order |
| `ICC_COMPLEX_CATEGORICAL_SEED` | UInt64 | 2062 | src/gcm/intrinsic_influence_test.mbt:47 | resolved in dependency order |
| `TWO_STAGE_NO_FRONTDOOR_ERROR` | String | "No front-door variable present. Two s..." | src/estimators/two_stage.mbt:76 | resolved in dependency order |
| `TWO_STAGE_UPSTREAM_TOLERANCE` | Double | 0.025 | src/tests/two_stage_estimator.mbt:50 | resolved in dependency order |
| `UNIT_CHANGE_MECHANISM_COLUMN` | String | "f" | src/gcm/unit_change.mbt:16 | resolved in dependency order |
| `CATEGORICAL_INDEPENDENCE_SEED` | UInt64 | 2080 | src/gcm/independence_categorical_test.mbt:17 | resolved in dependency order |
| `FEATURE_RELEVANCE_PARENT_SEED` | UInt64 | 2052 | src/gcm/feature_relevance_test.mbt:26 | resolved in dependency order |
| `INDEPENDENCE_CATEGORICAL_SEED` | UInt64 | 2024 | src/gcm/independence_test.mbt:211 | resolved in dependency order |
| `STATS_SEED_MARGINAL_NONLINEAR` | UInt64 | 2027 | src/gcm/stats_test.mbt:62 | resolved in dependency order |
| `STOCHASTIC_SEED_SELECTED_DRAW` | UInt64 | 2039 | src/gcm/stochastic_models_test.mbt:57 | resolved in dependency order |
| `UNCERTAINTY_NUM_ROWS_DISCRETE` | Int32 | 1000 | src/gcm/uncertainty_test.mbt:34 | resolved in dependency order |
| `VALIDATION_SIGNIFICANCE_LEVEL` | Double | 0.05 | src/gcm/validation_test.mbt:28 | resolved in dependency order |
| `STATS_FTEST_NOISE_MULTIVARIATE` | Double | 3 | src/gcm/stats_test.mbt:47 | resolved in dependency order |
| `STOCHASTIC_SEED_EMPIRICAL_DRAW` | UInt64 | 2035 | src/gcm/stochastic_models_test.mbt:39 | resolved in dependency order |
| `VALIDATION_CONDITIONAL_P_VALUE` | Double | 0.5 | src/gcm/validation_test.mbt:36 | resolved in dependency order |
| `DEFAULT_NUMBER_OF_SIMULATIONS_CI` | Int32 | 399 | src/estimators/estimator.mbt:183 | resolved in dependency order |
| `EFFICIENT_BACKDOOR_NEGATIVE_COST` | String | "the costs of the variables have to be..." | src/identifiers/efficient_backdoor.mbt:38 | resolved in dependency order |
| `FEATURE_RELEVANCE_PARENT_SAMPLES` | Int32 | 1000 | src/gcm/feature_relevance_test.mbt:151 | resolved in dependency order |
| `CHANGE_ATTRIBUTION_MEAN_TOLERANCE` | Double | 0.004 | src/gcm/distribution_change_robust_test.mbt:49 | resolved in dependency order |
| `DISTRIBUTION_CHANGE_NUM_ROWS_DATA` | Int32 | 100 | src/gcm/distribution_change_test.mbt:42 | resolved in dependency order |
| `DISTRIBUTION_CHANGE_NUM_ROWS_TEST` | Int32 | 100 | src/gcm/distribution_change_test.mbt:38 | resolved in dependency order |
| `EFFICIENT_BACKDOOR_NO_OPTIMAL_SET` | String | "the conditions that guarantee the exi..." | src/identifiers/efficient_backdoor.mbt:26 | resolved in dependency order |
| `FEATURE_RELEVANCE_PARENT_BASELINE` | Int32 | 200 | src/gcm/feature_relevance_test.mbt:155 | resolved in dependency order |
| `INFLUENCE_NUM_SAMPLES_CONDITIONAL` | Int32 | 200 | src/gcm/influence_test.mbt:37 | resolved in dependency order |
| `UNCERTAINTY_NUM_ROWS_MULTIVARIATE` | Int32 | 100000 | src/gcm/uncertainty_test.mbt:26 | resolved in dependency order |
| `FEATURE_RELEVANCE_CATEGORICAL_ROWS` | Int32 | 200 | src/gcm/feature_relevance_test.mbt:35 | resolved in dependency order |
| `FEATURE_RELEVANCE_CATEGORICAL_SEED` | UInt64 | 2053 | src/gcm/feature_relevance_test.mbt:30 | resolved in dependency order |
| `FEATURE_RELEVANCE_COEFFICIENT_SEED` | UInt64 | 2051 | src/gcm/feature_relevance_test.mbt:22 | resolved in dependency order |
| `AUTO_MISSING_INTERVENTIONAL_SAMPLES` | Int32 | 100 | src/gcm/auto_test.mbt:56 | resolved in dependency order |
| `CATEGORICAL_INDEPENDENCE_NUM_SAMPLES` | Int32 | 5000 | src/gcm/independence_categorical_test.mbt:21 | resolved in dependency order |
| `EFFICIENT_BACKDOOR_INFINITE_CAPACITY` | Double | 1000000000000000 | src/identifiers/efficient_backdoor.mbt:49 | resolved in dependency order |
| `EFFICIENT_BACKDOOR_NO_ADJUSTMENT_SET` | String | "an adjustment set formed by observabl..." | src/identifiers/efficient_backdoor.mbt:21 | resolved in dependency order |
| `FALSIFY_PERMUTATION_COUNT_4_EXCLUDED` | Int64 | 23 | src/gcm/falsify_testdata.mbt:10 | resolved in dependency order |
| `UNCERTAINTY_NUM_COLUMNS_MULTIVARIATE` | Int32 | 3 | src/gcm/uncertainty_test.mbt:30 | resolved in dependency order |
| `CHANGE_ATTRIBUTION_VARIANCE_TOLERANCE` | Double | 0.048 | src/gcm/distribution_change_robust_test.mbt:57 | resolved in dependency order |
| `FALSIFY_PERMUTATION_COUNT_13_EXCLUDED` | Int64 | ? | src/gcm/falsify_testdata.mbt:20 | resolved in dependency order |
| `FALSIFY_PERMUTATION_COUNT_17_EXCLUDED` | Int64 | ? | src/gcm/falsify_testdata.mbt:30 | resolved in dependency order |
| `FALSIFY_PERMUTATION_COUNT_20_EXCLUDED` | Int64 | ? | src/gcm/falsify_testdata.mbt:40 | resolved in dependency order |
| `FEATURE_RELEVANCE_CATEGORICAL_PARENTS` | Int32 | 5 | src/gcm/feature_relevance_test.mbt:40 | resolved in dependency order |
| `NUM_QUANTILES_TO_DISCRETIZE_CONT_COLS` | Int32 | 5 | src/estimators/estimator.mbt:195 | resolved in dependency order |
| `TWO_STAGE_UPSTREAM_FRONTDOOR_ESTIMATE` | Double | 0.4564057950509473 | src/tests/two_stage_estimator.mbt:42 | resolved in dependency order |
| `FEATURE_RELEVANCE_CATEGORICAL_BASELINE` | Int32 | 20 | src/gcm/feature_relevance_test.mbt:50 | resolved in dependency order |
| `DEFAULT_NUMBER_OF_SIMULATIONS_STAT_TEST` | Int32 | 1000 | src/estimators/estimator.mbt:187 | resolved in dependency order |
| `EFFICIENT_BACKDOOR_MULTIVARIATE_OUTCOME` | String | "the efficient backdoor search is only..." | src/identifiers/efficient_backdoor.mbt:34 | resolved in dependency order |
| `AUTO_MISSING_MIXED_INTERVENTIONAL_SAMPLES` | Int32 | 10 | src/gcm/auto_test.mbt:161 | resolved in dependency order |
| `EFFICIENT_BACKDOOR_MULTIVARIATE_TREATMENT` | String | "the efficient backdoor search is only..." | src/identifiers/efficient_backdoor.mbt:30 | resolved in dependency order |
| `EFFICIENT_BACKDOOR_UNOBSERVED_CONDITIONAL` | String | "some of the conditional variables are..." | src/identifiers/efficient_backdoor.mbt:42 | resolved in dependency order |
| `FEATURE_RELEVANCE_CATEGORICAL_RANDOMIZATION` | Int32 | 100 | src/gcm/feature_relevance_test.mbt:45 | resolved in dependency order |


### 5.5 Where the allocations live

MoonBit has no addresses: there is no pointer type, no address arithmetic and no address space, so a hardware memory model -- frames at fixed addresses, a heap, MMIO registers -- has nothing to model here. What there IS to model is placement. A **global** binding lives in the module's global region. An allocation that does not **escape** the function that made it could live in that function's frame. An allocation that **escapes** -- returned, stored into another object, handed to a call the analyzer cannot see into -- outlives the frame, so it is heap-allocated. A value from **outside** the analysed module has a region the analyzer cannot name.

The classification is STATIC: it is computed over the AST, so it does not depend on which inputs a run sampled.

Allocation sites: 1486 — HEAP 1116, FRAME 370.

| Allocation | Kind | Region | Location | Why |
| --- | --- | --- | --- | --- |
| Cpdag::directed_edges | array literal | **HEAP** — heap (escapes the frame) | src/cm/pc.mbt:157 | returned as the last expression of the function, so it outlives the frame |
| Cpdag::undirected_edges | array literal | **HEAP** — heap (escapes the frame) | src/cm/pc.mbt:172 | returned as the last expression of the function, so it outlives the frame |
| Cpdag::v_structures | array literal | **HEAP** — heap (escapes the frame) | src/cm/pc.mbt:215 | returned as the last expression of the function, so it outlives the frame |
| complete_graph | array literal | **HEAP** — heap (escapes the frame) | src/cm/pc.mbt:271 | returned as the last expression of the function, so it outlives the frame |
| complete_graph | array literal | **HEAP** — heap (escapes the frame) | src/cm/pc.mbt:273 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| bool_matrix | array literal | **HEAP** — heap (escapes the frame) | src/cm/pc.mbt:285 | returned as the last expression of the function, so it outlives the frame |
| bool_matrix | array literal | **HEAP** — heap (escapes the frame) | src/cm/pc.mbt:287 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| neighbours | array literal | **HEAP** — heap (escapes the frame) | src/cm/pc.mbt:299 | returned as the last expression of the function, so it outlives the frame |
| combinations | array literal | **HEAP** — heap (escapes the frame) | src/cm/pc.mbt:322 | returned, so it outlives the frame |
| combinations | array literal | **HEAP** — heap (escapes the frame) | src/cm/pc.mbt:330 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| orient | array literal | **FRAME** — frame (does not escape) | src/cm/pc.mbt:432 | bound to the local v_structures and never leaves the frame |
| linear_gaussian_dag | array literal | **HEAP** — heap (escapes the frame) | src/cm/pc_test.mbt:11 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| linear_gaussian_dag | array literal | **HEAP** — heap (escapes the frame) | src/cm/pc_test.mbt:12 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| linear_gaussian_dag | array literal | **HEAP** — heap (escapes the frame) | src/cm/pc_test.mbt:13 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| linear_gaussian_dag | array literal | **HEAP** — heap (escapes the frame) | src/cm/pc_test.mbt:14 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| OneHotEncoder::fit | array literal | **FRAME** — frame (does not escape) | src/api/encoding.mbt:32 | bound to the local categories and never leaves the frame |
| OneHotEncoder::get_feature_names_out | array literal | **HEAP** — heap (escapes the frame) | src/api/encoding.mbt:67 | returned as the last expression of the function, so it outlives the frame |
| OneHotEncoder::transform | array literal | **HEAP** — heap (escapes the frame) | src/api/encoding.mbt:90 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| OneHotEncoder::transform | array literal | **HEAP** — heap (escapes the frame) | src/api/encoding.mbt:117 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| discrete_columns | array literal | **HEAP** — heap (escapes the frame) | src/api/encoding.mbt:169 | returned as the last expression of the function, so it outlives the frame |
| Encoders::names | array literal | **HEAP** — heap (escapes the frame) | src/api/encoding.mbt:210 | returned as the last expression of the function, so it outlives the frame |
| sorted_distinct | array literal | **HEAP** — heap (escapes the frame) | src/api/encoding.mbt:250 | returned as the last expression of the function, so it outlives the frame |
| DataFrame::numeric_feature_indices | array literal | **HEAP** — heap (escapes the frame) | src/api/features.mbt:18 | returned as the last expression of the function, so it outlives the frame |
| DataFrame::numeric_column_names | array literal | **HEAP** — heap (escapes the frame) | src/api/data_frame.mbt:115 | returned as the last expression of the function, so it outlives the frame |
| DataFrame::complete_rows | array literal | **HEAP** — heap (escapes the frame) | src/api/data_frame.mbt:160 | returned as the last expression of the function, so it outlives the frame |
| DataFrame::with_column | copy | **FRAME** — frame (does not escape) | src/api/data_frame.mbt:310 | bound to the local columns and never leaves the frame |
| DataFrame::with_column | copy | **FRAME** — frame (does not escape) | src/api/data_frame.mbt:315 | bound to the local extended and never leaves the frame |
| DataFrame::mask_eq | array literal | **HEAP** — heap (escapes the frame) | src/api/data_frame.mbt:407 | returned as the last expression of the function, so it outlives the frame |
| DataFrame::mask_ne | array literal | **HEAP** — heap (escapes the frame) | src/api/data_frame.mbt:422 | returned as the last expression of the function, so it outlives the frame |
| DataFrame::mask_range | array literal | **HEAP** — heap (escapes the frame) | src/api/data_frame.mbt:438 | returned as the last expression of the function, so it outlives the frame |
| DataFrame::design_matrix | array literal | **HEAP** — heap (escapes the frame) | src/api/data_frame.mbt:451 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| DataFrame::qcut | array literal | **HEAP** — heap (escapes the frame) | src/api/data_frame.mbt:473 | returned as the last expression of the function, so it outlives the frame |
| DataFrame::group_by | array literal | **HEAP** — heap (escapes the frame) | src/api/data_frame.mbt:493 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| DataFrame::group_by | array literal | **HEAP** — heap (escapes the frame) | src/api/data_frame.mbt:494 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| DataFrame::group_by | array literal | **HEAP** — heap (escapes the frame) | src/api/data_frame.mbt:503 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| DataFrame::group_by | array literal | **FRAME** — frame (does not escape) | src/api/data_frame.mbt:510 | bound to the local order and never leaves the frame |
| DataFrame::group_by | array literal | **FRAME** — frame (does not escape) | src/api/data_frame.mbt:515 | bound to the local sorted_keys and never leaves the frame |
| DataFrame::group_by | array literal | **FRAME** — frame (does not escape) | src/api/data_frame.mbt:516 | bound to the local sorted_groups and never leaves the frame |
| mixed_frame | array literal | **HEAP** — heap (escapes the frame) | src/api/encoding_test.mbt:12 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| PredictionModel::fit | array literal | **HEAP** — heap (escapes the frame) | src/gcm/ml.mbt:276 | passed to a call the analyzer cannot see into, so it may outlive the frame |

_Showing the first 40 of 1486 allocation sites._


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
| `<fn@src/identifiers/identify.mbt:675>` | `all` | no | 1 | 0 | `src/identifiers/identify.mbt:675` |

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

1290 claim(s) could not be decided. They are listed here rather than being absent: an absent claim and a claim that was decided and found clean are NOT the same thing, and only the second is good news.

| Family | Severity | Function | Location | What could not be decided |
| --- | --- | --- | --- | --- |
| BUDGET-EXCEEDED | warning | PC::compute | src/cm/pc.mbt:112 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Cpdag::adjacency_matrix | src/cm/pc.mbt:138 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Cpdag::directed_edges | src/cm/pc.mbt:156 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Cpdag::undirected_edges | src/cm/pc.mbt:171 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | complete_graph | src/cm/pc.mbt:270 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | bool_matrix | src/cm/pc.mbt:284 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | collect_combinations | src/cm/pc.mbt:352 | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided |
| BUDGET-EXCEEDED | warning | combinations | src/cm/pc.mbt:321 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | collect_combinations | src/cm/pc.mbt:337 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | pc_skeleton | src/cm/pc.mbt:363 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | orient | src/cm/pc.mbt:417 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | build_cpdag | src/cm/pc.mbt:565 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | FisherZ::partial_correlation | src/cm/independence.mbt:94 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | GraphLearner::learn_graph | src/cm/graph_learner.mbt:63 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | correlation_matrix | src/cm/graph_learner.mbt:88 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | OneHotEncoder::get_feature_names_out | src/api/encoding.mbt:64 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | OneHotEncoder::transform | src/api/encoding.mbt:86 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | evaluate_equation | src/gcm/equation_parser.mbt:841 | the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided |
| BUDGET-EXCEEDED | warning | PredictionModel::predict | src/gcm/ml.mbt:310 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | fit_one_versus_rest | src/gcm/ml.mbt:726 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | polynomial_features | src/gcm/ml.mbt:993 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | with_intercept_column | src/gcm/ml.mbt:1051 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | merge_p_values_average | src/gcm/stats.mbt:54 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | marginal_expectation | src/gcm/stats.mbt:277 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | marginal_expectation_matrix | src/gcm/stats.mbt:313 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | estimate_ftest_pvalue | src/gcm/stats.mbt:403 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | estimate_ftest_pvalue_of_targets | src/gcm/stats.mbt:435 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | predictions_of | src/gcm/stats.mbt:550 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kernel_based | src/gcm/kernel.mbt:44 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kernel_based_unconditional | src/gcm/kernel.mbt:84 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kernel_based_conditional | src/gcm/kernel.mbt:126 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kernel_evaluate | src/gcm/kernel.mbt:171 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kernel_zscore | src/gcm/kernel.mbt:224 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kernel_width_median | src/gcm/kernel.mbt:249 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kernel_gaussian_kernel | src/gcm/kernel.mbt:289 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kernel_center_kernel_matrix | src/gcm/kernel.mbt:307 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kernel_center_kernel_matrix_regression | src/gcm/kernel.mbt:341 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kernel_uu_product | src/gcm/kernel.mbt:437 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kernel_descending_eigen | src/gcm/kernel.mbt:470 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kernel_product_sum | src/gcm/kernel.mbt:509 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kernel_sum_of_squares | src/gcm/kernel.mbt:521 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kernel_scale_matrix | src/gcm/kernel.mbt:544 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kernel_randomised_test | src/gcm/kernel.mbt:730 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kernel_randomised_conditional_test | src/gcm/kernel.mbt:760 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kernel_random_features | src/gcm/kernel.mbt:835 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | estimate_shapley_values | src/gcm/shapley.mbt:213 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | shapley_values_exact | src/gcm/shapley.mbt:290 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | evaluate_all_subsets | src/gcm/shapley.mbt:328 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | shapley_values_with_early_stopping | src/gcm/shapley.mbt:404 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | shapley_values_with_least_squares | src/gcm/shapley.mbt:498 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | weighted_least_squares | src/gcm/shapley.mbt:710 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | estimate_kl_divergence_categorical | src/gcm/divergence.mbt:67 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | estimate_kl_divergence_continuous_knn | src/gcm/divergence.mbt:143 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | auto_estimate_kl_divergence | src/gcm/divergence.mbt:339 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | distinct_values | src/gcm/divergence.mbt:390 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | count_value | src/gcm/divergence.mbt:414 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kth_distance | src/gcm/divergence.mbt:432 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kfold_splits | src/gcm/divergence.mbt:565 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | unit_change_row | src/gcm/unit_change.mbt:273 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | generalised_cov_based | src/gcm/independence.mbt:272 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | generalised_cov_based_with_categorical | src/gcm/independence.mbt:359 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | residuals_of | src/gcm/independence.mbt:384 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | linear_regression | src/gcm/independence.mbt:416 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | nystroem_fit | src/gcm/independence.mbt:459 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | nystroem_transform | src/gcm/independence.mbt:494 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | rbf_kernel | src/gcm/independence.mbt:507 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | k_folds_split | src/gcm/independence.mbt:533 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | setdiff2d | src/gcm/util_general.mbt:35 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | geometric_median | src/gcm/util_general.mbt:161 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | predict_equation | src/gcm/equation_parser.mbt:807 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | evaluate_equation | src/gcm/equation_parser.mbt:822 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kernel_categorical_frame | src/gcm/kernel_testdata.mbt:39 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kernel_determinism_frame | src/gcm/kernel_testdata.mbt:69 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kernel_conditional_determinism_frame | src/gcm/kernel_testdata.mbt:93 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | evaluate_root_performance | src/gcm/model_evaluation.mbt:1197 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | evaluate_continuous_performance | src/gcm/model_evaluation.mbt:1273 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | evaluate_categorical_performance | src/gcm/model_evaluation.mbt:1373 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | find_suitable_continuous_distribution | src/gcm/causal_mechanisms.mbt:511 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | CausalMechanism::evaluate_categorical | src/gcm/causal_mechanisms.mbt:925 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | mechanism_change_test | src/gcm/distribution_change.mbt:250 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | distribution_change | src/gcm/distribution_change.mbt:349 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | distribution_change_of_graphs | src/gcm/distribution_change.mbt:400 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | difference_of | src/gcm/distribution_change.mbt:487 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | estimate_marginal_distribution_change | src/gcm/distribution_change.mbt:570 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | intrinsic_causal_influence | src/gcm/intrinsic_influence.mbt:251 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | estimate_geometric_median | src/gcm/confidence_intervals.mbt:72 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | parse_dot | src/graph/dot.mbt:22 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | parse_dot_edges | src/graph/dot.mbt:54 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | dot_statements | src/graph/dot.mbt:102 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | parse_gml | src/graph/gml.mbt:27 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | notebook_gcm_data | src/tests/notebooks.mbt:47 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | wfx_noise | src/tests/gcm_whatif.mbt:124 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | wfx_treatment_frame | src/tests/gcm_whatif.mbt:164 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | wfx_treatment_model | src/tests/gcm_whatif.mbt:203 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | wfx_categorical_frame | src/tests/gcm_whatif.mbt:233 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | wfx_categorical_model | src/tests/gcm_whatif.mbt:269 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | visual_frame | src/tests/interpreters.mbt:14 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | notebook_do_sampler_frame | src/tests/notebook_cases.mbt:281 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | notebook_iv_frame | src/tests/notebook_cases.mbt:460 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | ruleset_text | src/tests/assess_overlap_refuter.mbt:79 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | psm_case | src/tests/propensity_score_matching.mbt:67 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | solve_lp | src/utils/lp.mbt:38 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | partial_corr | src/utils/cit.mbt:66 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | hermitian_pinv | src/utils/cit.mbt:305 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | glm_fit | src/utils/glm.mbt:114 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | gaussian_fit | src/utils/glm.mbt:140 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | irls_fit | src/utils/glm.mbt:160 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | weighted_least_squares | src/utils/glm.mbt:243 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | weighted_covariance | src/utils/glm.mbt:258 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | scale_rows | src/utils/glm.mbt:266 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | jacobi_eigen | src/utils/linalg.mbt:137 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | mat_pinv | src/utils/linalg.mbt:220 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | lstsq | src/utils/linalg.mbt:257 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | ols_fit | src/utils/linalg.mbt:312 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | logistic_predict | src/utils/linalg.mbt:497 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Matrix::from_rows | src/utils/matrix.mbt:35 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Matrix::from_columns | src/utils/matrix.mbt:60 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Matrix::take_rows | src/utils/matrix.mbt:121 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Matrix::transpose | src/utils/matrix.mbt:142 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Matrix::mul | src/utils/matrix.mbt:154 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Matrix::matvec | src/utils/matrix.mbt:172 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Matrix::matvec_t | src/utils/matrix.mbt:186 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | NumpyRandom::new | src/utils/numpy_random.mbt:82 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | outcome_at | src/datasets/datasets.mbt:732 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | linear_dataset | src/datasets/datasets.mbt:793 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | confounded_dataset | src/datasets/datasets.mbt:1440 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | confounded_data | src/datasets/datasets.mbt:1446 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | no_confounding_dataset | src/datasets/datasets.mbt:1456 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | no_confounding_data | src/datasets/datasets.mbt:1462 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | effect_modifier_dataset | src/datasets/datasets.mbt:1472 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | effect_modifier_data | src/datasets/datasets.mbt:1478 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | frontdoor_dataset | src/datasets/datasets.mbt:1505 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | frontdoor_data | src/datasets/datasets.mbt:1511 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | OverlapAnalyzer::fit | src/overrule/analyzer.mbt:190 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | propensity_overlap | src/overrule/analyzer.mbt:362 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | cross_fitted_propensity_scores | src/overrule/analyzer.mbt:382 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | take_rows | src/overrule/analyzer.mbt:435 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | FeatureBinarizer::fit | src/overrule/binarizer.mbt:42 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | FeatureBinarizer::transform | src/overrule/binarizer.mbt:90 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | PricingInstance::eval_singletons | src/overrule/beam_search.mbt:40 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | conjunction_coverage | src/overrule/boolean_rule.mbt:75 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | BooleanRule::solve_program | src/overrule/boolean_rule.mbt:171 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | BooleanRule::fit | src/overrule/boolean_rule.mbt:253 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | BooleanRule::predict | src/overrule/boolean_rule.mbt:701 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | process_transformations | src/refuters/dummy_outcome.mbt:765 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | design_of | src/refuters/dummy_outcome.mbt:947 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | linear_regression_fit | src/refuters/dummy_outcome.mbt:963 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | linear_regression_predict | src/refuters/dummy_outcome.mbt:981 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | knn_predict | src/refuters/dummy_outcome.mbt:994 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | infer_default_kappa_t | src/refuters/kappa_inference.mbt:42 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | infer_default_kappa_y | src/refuters/kappa_inference.mbt:66 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kappa_common_causes | src/refuters/kappa_inference.mbt:93 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kappa_from_flips | src/refuters/kappa_inference.mbt:126 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kappa_design | src/refuters/kappa_inference.mbt:239 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kappa_classes | src/refuters/kappa_inference.mbt:256 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | svm_fit | src/refuters/dummy_outcome_svm.mbt:169 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | svm_predict | src/refuters/dummy_outcome_svm.mbt:380 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | linear_sensitivity_analyzer | src/refuters/linear_sensitivity.mbt:246 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | design_of_columns | src/refuters/linear_sensitivity.mbt:595 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | network_initial | src/refuters/dummy_outcome_network.mbt:143 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | network_forward | src/refuters/dummy_outcome_network.mbt:192 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | network_loss_and_gradient | src/refuters/dummy_outcome_network.mbt:248 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | network_direction | src/refuters/dummy_outcome_network.mbt:383 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | network_fit | src/refuters/dummy_outcome_network.mbt:445 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | network_predict | src/refuters/dummy_outcome_network.mbt:568 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | CausalEstimator::generalized_linear_model_standard_error | src/estimators/fit.mbt:488 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | CausalEstimator::group_by_effect_modifiers | src/estimators/conditional.mbt:66 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | CausalEstimator::estimate_propensity_score_weighting | src/estimators/propensity_score.mbt:65 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | CausalEstimator::estimate_propensity_score_matching | src/estimators/propensity_score.mbt:161 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | CausalEstimator::estimate_propensity_score_stratification | src/estimators/propensity_score.mbt:329 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | CausalEstimator::strata_labels | src/estimators/propensity_score.mbt:549 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | create_graph_from_networkx_array | src/timeseries/temporal_graph.mbt:343 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | create_graph_from_csv_text | src/timeseries/temporal_readers.mbt:23 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | text_lines | src/timeseries/temporal_readers.mbt:154 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | DoSampler::disrupt_causes_weighting | src/do_samplers/samplers.mbt:23 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | DoSampler::sample_kernel | src/do_samplers/samplers.mbt:169 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | state_propensity_score | src/do_samplers/propensity_score.mbt:68 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | categorical_treatment_model | src/do_samplers/propensity_score.mbt:158 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | build_design | src/do_samplers/propensity_score.mbt:330 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | DimensionalityReducer::components | src/data_transformers/reducer.mbt:174 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | DimensionalityReducer::reduce_pca | src/data_transformers/reducer.mbt:194 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | DimensionalityReducer::prepare | src/data_transformers/reducer.mbt:217 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | covariance_matrix | src/data_transformers/reducer.mbt:243 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | flip_signs | src/data_transformers/reducer.mbt:276 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| TAINT-INDEX | error | neighbours | src/cm/pc.mbt:302 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | collect_combinations | src/cm/pc.mbt:351 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | adjacent | src/cm/pc.mbt:560 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | mean_of_range | src/gcm/stats.mbt:612 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | kernel_sample_indices | src/gcm/kernel.mbt:617 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | random_order | src/gcm/falsify.mbt:1267 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | relabel_nodes | src/gcm/falsify.mbt:1302 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | relabel_nodes | src/gcm/falsify.mbt:1306 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | choose_without_replacement | src/gcm/shapley.mbt:696 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | kth_distance | src/gcm/divergence.mbt:443 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | kfold_splits | src/gcm/divergence.mbt:592 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | indices_between | src/gcm/independence.mbt:581 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | shuffle_indices_of | src/gcm/auto_selection.mbt:610 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | tree_counts | src/gcm/decision_tree.mbt:320 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | tree_counts | src/gcm/decision_tree.mbt:321 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | selection_k_folds | src/gcm/auto_selection.mbt:391 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | chars_to_string | src/gcm/equation_parser.mbt:533 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | EqParser::parse_value | src/gcm/equation_parser.mbt:753 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | EqParser::kind | src/gcm/equation_parser.mbt:798 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | select_values | src/gcm/model_evaluation.mbt:1898 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | select_labels | src/gcm/model_evaluation.mbt:1911 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | StochasticModel::draw_category_samples | src/gcm/causal_mechanisms.mbt:594 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | rows_without_replacement | src/gcm/feature_relevance.mbt:339 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | inverse_scatter | src/gcm/density_estimators.mbt:593 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | inverse_scatter | src/gcm/density_estimators.mbt:594 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | expected_precision | src/gcm/density_estimators.mbt:576 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | shuffle_split | src/gcm/auto_linear_relationship.mbt:225 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | train_regressions | src/gcm/distribution_change_robust.mbt:630 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | compute_alphas | src/gcm/distribution_change_robust.mbt:762 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | group_columns | src/gcm/distribution_change_robust.mbt:867 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | select_array_values | src/gcm/distribution_change_robust.mbt:910 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | dot_handle_name | src/graph/dot.mbt:143 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | dot_read_identifier | src/graph/dot.mbt:188 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | dot_chars_to_string | src/graph/dot.mbt:380 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | dot_starts_with | src/graph/dot.mbt:350 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | read_gml_block | src/graph/gml.mbt:115 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | gml_chars_to_string | src/graph/gml.mbt:279 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | resampled_design | src/tests/gcm.mbt:78 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | resampled_effect | src/tests/gcm.mbt:102 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | randomize_discrete_column | src/tests/glm.mbt:100 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | sample_text_with_replacement | src/tests/estimators.mbt:167 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | join_values | src/utils/cit.mbt:185 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | complete_columns | src/utils/cit.mbt:208 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | complete_columns | src/utils/cit.mbt:214 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | complete_columns | src/utils/cit.mbt:228 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | complete_columns | src/utils/cit.mbt:236 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | percentile | src/utils/stats.mbt:118 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | Matrix::get | src/utils/matrix.mbt:87 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | Matrix::row | src/utils/matrix.mbt:101 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | Matrix::col | src/utils/matrix.mbt:111 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | Matrix::transpose | src/utils/matrix.mbt:146 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | Matrix::mul | src/utils/matrix.mbt:158 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | Matrix::mul | src/utils/matrix.mbt:161 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | Matrix::mul | src/utils/matrix.mbt:162 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | Matrix::matvec | src/utils/matrix.mbt:177 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | Matrix::matvec_t | src/utils/matrix.mbt:191 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | Random::shuffle | src/utils/random.mbt:116 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | Random::sample_with_replacement | src/utils/random.mbt:132 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | OrderedSet::at | src/utils/ordered_set.mbt:79 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | NumpyRandom::next_uint32 | src/utils/numpy_random.mbt:101 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | NumpyRandom::permutation | src/utils/numpy_random.mbt:308 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | sample_event_days | src/datasets/sales.mbt:318 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | sales_dataset | src/datasets/sales.mbt:154 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | sales_dataset | src/datasets/sales.mbt:181 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | sales_dataset | src/datasets/sales.mbt:208 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | sales_dataset | src/datasets/sales.mbt:242 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | sales_dataset | src/datasets/sales.mbt:278 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | numeric_column | src/datasets/datasets.mbt:676 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | discrete_column | src/datasets/datasets.mbt:690 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | node_name | src/datasets/random_graph.mbt:237 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | parent_value | src/datasets/random_graph.mbt:727 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | PricingInstance::eval_singletons | src/overrule/beam_search.mbt:50 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | PricingInstance::eval_singletons | src/overrule/beam_search.mbt:53 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | PricingInstance::eval_singletons | src/overrule/beam_search.mbt:57 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | remaining_literals | src/overrule/beam_search.mbt:272 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | remaining_literals | src/overrule/beam_search.mbt:273 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | remaining_literals | src/overrule/beam_search.mbt:274 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | remaining_literals | src/overrule/beam_search.mbt:277 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | rows_holding | src/overrule/beam_search.mbt:304 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | rows_holding | src/overrule/beam_search.mbt:307 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | select_rows | src/overrule/beam_search.mbt:319 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | take_values | src/overrule/beam_search.mbt:332 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | literals_of | src/overrule/boolean_rule.mbt:584 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | scores_of | src/overrule/boolean_rule.mbt:600 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | choose_variables | src/refuters/refuters.mbt:335 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | placebo_categories | src/refuters/refuters.mbt:681 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | permute_categories | src/refuters/refuters.mbt:719 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | permute_values | src/refuters/refuters.mbt:732 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | perturb_categories | src/refuters/refuters.mbt:983 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | take_values | src/refuters/dummy_outcome.mbt:740 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | take_values | src/gcm/auto_selection.mbt:623 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | permute_outcome | src/refuters/dummy_outcome.mbt:928 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | svm_kernel | src/refuters/dummy_outcome_svm.mbt:71 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | strength_of | src/refuters/linear_sensitivity.mbt:571 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | forest_best_split | src/refuters/dummy_outcome_models.mbt:278 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | forest_mean | src/refuters/dummy_outcome_models.mbt:366 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | forest_predict_row | src/refuters/dummy_outcome_models.mbt:385 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | forest_predict_row | src/refuters/dummy_outcome_models.mbt:387 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | effect_modifier_key | src/estimators/conditional.mbt:185 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | nearest_rows | src/estimators/distance_matching.mbt:140 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | FlowNetwork::add_edge | src/identifiers/efficient_backdoor.mbt:641 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | FlowNetwork::add_edge | src/identifiers/efficient_backdoor.mbt:644 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | maximum_flow_residual | src/identifiers/efficient_backdoor.mbt:675 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | maximum_flow_residual | src/identifiers/efficient_backdoor.mbt:683 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | blocking_flow | src/identifiers/efficient_backdoor.mbt:767 | tainted value reaches an array index / buffer offset |
| TAINT-INDEX | error | blocking_flow | src/identifiers/efficient_backdoor.mbt:768 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | blocking_flow | src/identifiers/efficient_backdoor.mbt:769 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | blocking_flow | src/identifiers/efficient_backdoor.mbt:770 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | blocking_flow | src/identifiers/efficient_backdoor.mbt:771 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | blocking_flow | src/identifiers/efficient_backdoor.mbt:776 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | residual_reachable | src/identifiers/efficient_backdoor.mbt:802 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | residual_reachable | src/identifiers/efficient_backdoor.mbt:807 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | HittingSetAlgorithm::count_vars | src/identifiers/optimized_backdoor.mbt:382 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | HittingSetAlgorithm::modify_count | src/identifiers/optimized_backdoor.mbt:401 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | HittingSetAlgorithm::indices_covered | src/identifiers/optimized_backdoor.mbt:441 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | neighbours | src/cm/pc.mbt:302 | tainted value from parameter `x` may reach an array index / buffer offset |
| ... | ... | ... | ... | (truncated: showing the first 300 of 1290 claims) |

_This table shows the first 300 of 1290 undecided claims, in the order the analysis produced them. The count above is the whole set, and every finding -- the 990 not shown here among them -- is in the report's `_findings.jsonl` sidecar._


### 5.11 Which dimension found which rule

| Family | L2-EVA | L2-abstract | dynamic | dynamic+symbolic | Total |
| --- | ---: | ---: | ---: | ---: | ---: |
| INDEX-OOB | 454 | · | · | · | 454 |
| TAINT-INDEX | · | 292 | · | 115 | 407 |
| BUDGET-EXCEEDED | · | · | 184 | · | 184 |
| INTEGER-OVERFLOW | 132 | · | · | · | 132 |
| TAINT-ABORT | · | 111 | · | · | 111 |
| UNREACHABLE | · | 2 | · | · | 2 |
| NONE-DEREF | 1 | · | · | · | 1 |
| INFINITE-LOOP | · | 1 | · | · | 1 |
| DIVISION-BY-ZERO | 1 | · | · | · | 1 |
| **Total** | **588** | **406** | **184** | **115** | **1293** |

9 families over 4 method(s); 1 of them were found by MORE THAN ONE method and so rest on more than one kind of evidence: TAINT-INDEX.


### 5.12 Counterexamples: the smallest input that reproduces each finding

_The counterexample minimisation was not run._ Pass `--counterexamples` to re-run each finding an execution produced on its own input, and to shrink that input to the smallest one that still reproduces it.


## 6. Value ranges

Ranges are the union of concrete samples across synthesized input trials. They are *observed* intervals, not abstract-interpretation fixpoints: a missing input can hide a wider interval.

### 6.1 Per-program-point observations

Every definition event is keyed by function, source line and variable, so a value can be inspected at the exact program point that produced it (the full stream is in the JSONL trace).

| Function | Line | Variable | Observed values |
| --- | --- | --- | --- |
| cov | 67 | n | 0, 1 |
| dot | 706 | i | 0 |
| mean | 17 | s | 0 |
| mean | 19 | s | 0, 1.5, 3, 4.5, 6, 7.5 |
| dot | 705 | sum | 0 |
| dot | 707 | sum | ?, 0 |
| erfc | 210 | ax | ? |
| t_cdf | 442 | x | 1, 0.5, 0.9990243902439024, ? |
| betacf | 330 | c | 1 |
| betacf | 331 | d | 1, 0, 2.5, -1023, 0.6666666666666667, 0.6666666666666663 |
| betacf | 333 | d | 1.0000000000000007 |
| betacf | 335 | d | 0.9999999999999993 |
| betacf | 336 | h | 0.9999999999999993 |
| betacf | 337 | m | 1 |
| betacf | 341 | d | ? |
| betacf | 343 | d | 1.0000000000000007 |
| betacf | 345 | c | ? |
| betacf | 347 | c | 1.0000000000000007 |
| betacf | 349 | d | 0.9999999999999993 |
| betacf | 350 | h | 0.9999999999999993 |
| betacf | 355 | d | ? |
| betacf | 357 | d | 1.0000000000000007 |
| betacf | 359 | c | ? |
| betacf | 361 | c | 1.0000000000000007 |
| betacf | 363 | d | 0.9999999999999993 |
| betacf | 365 | h | 0.9999999999999993 |
| fixture | 35 | u | ? |
| fixture | 36 | t | ? |
| fixture | 41 | u | ? |
| fixture | 44 | u | ? |
| hstack | 601 | m | -1, 0, 1 |
| m_step | 416 | k | 0, 1, 2, 3, 4 |
| select | 882 | i | 0 |
| select | 883 | j | 0, 1, 2 |
| t_cdf | 443 | ib | 1, (), 0 |
| betacf | 339 | m2 | ? |
| betacf | 340 | aa | ? |
| betacf | 351 | aa | ? |
| eqp_data | 28 | _ | 0, 1, 2, 3, 4, 5 |
| eqp_data | 34 | i | 0, 1, 2, 3, 4, 5 |
| fixture | 33 | x1 | ? |
| fixture | 34 | x2 | ? |
| gammainc | 30 | n | 0 |
| gammainc | 32 | n | 1 |
| icc_data | 76 | _ | 0, 1, 2, 3, 4, 5 |
| icc_data | 80 | i | 0, 1, 2, 3, 4, 5 |
| main | 17 | model | ? |
| ols_fit | 313 | n | ? |
| ols_fit | 314 | p | ? |
| pearson | 109 | n | 0, 1 |
| power_of | 90 | _ | 0, 1, 2, 3, 4 |
| sigmoid | 490 | e | ? |
| solve_lp | 43 | m | ? |
| solve_lp | 44 | n | ? |
| svm_fit | 176 | l | ? |
| svm_fit | 177 | n | ? |
| svm_fit | 203 | i | -1 |
| svm_fit | 208 | i | 0 |
| svm_fit | 212 | i | 0 |
| svm_rho | 127 | n | 0 |
| variance | 27 | n | 0, 1, 3, 2 |
| variance | 31 | m | 0, () |
| variance | 32 | s | 0 |
| variance | 34 | d | ? |
| variance | 35 | s | ? |
| wfx_dot | 111 | i | 0 |
| <global> | 7 | EPS | 2.220446049250313 |
| Rng::step | 44 | x | -1, 0, 1, 2, 5 |
| Rng::step | 45 | x | ? |
| Rng::step | 46 | x | ? |
| Rng::step | 47 | x | ? |
| betacf | 327 | qab | 0, 1, 512.5 |
| betacf | 328 | qap | 1, 1.5 |
| betacf | 329 | qam | -1, -0.5 |
| betacf | 364 | del | 1 |
| crps | 968 | std_y | 1 |
| crps | 970 | std_y | ? |
| crps | 972 | std_y | 1 |
| digitize | 632 | i | 0 |
| digitize | 637 | i | 1, 2, 3, 4, 5, 6 |
| eqp_data | 27 | x0 | [] |
| eqp_data | 31 | x1 | [] |
| eqp_data | 32 | x2 | [] |
| eqp_data | 33 | x3 | [] |
| fixture | 25 | rng | ? |
| icc_data | 75 | x0 | [] |
| icc_data | 79 | x1 | [] |
| irls_fit | 167 | n | ? |
| irls_fit | 168 | p | ? |
| irls_fit | 203 | w | () |
| is_binary | 32 | i | 0 |
| is_binary | 37 | i | 1 |
| linspace | 281 | i | 0, 1, 2, 3, 4 |
| ln_gamma | 377 | g | 7 |
| ln_gamma | 378 | c | [0.9999999999998099, 676.5203681218851, -1259.13921672240... |
| ln_gamma | 387 | z | 0, 1.5, 1023, -0.5, 511.5, 511 |
| ln_gamma | 388 | a | 0.9999999999998099 |
| ln_gamma | 389 | t | 7.5, 9, 1030.5, 7, 519, 518.5 |
| ln_gamma | 390 | i | 1 |
| ln_gamma | 392 | a | ? |
| ln_gamma | 393 | i | 2, 3, 4, 5, 6, 7 |
| log_loss | 452 | n | 0, 1 |
| log_loss | 457 | i | 0 |
| main | 48 | random | ? |
| main | 56 | binary | ? |
| main | 9 | dataset | ? |
| names_of | 349 | i | 0 |
| names_of | 354 | i | 1, 2, 3, 4, 5, 6 |
| names_of | 358 | i | 4, 17, 65 |
| nmse | 921 | y_std | ? |
| nmse | 922 | error | 0 |
| nmse | 924 | error | ? |
| prepend | 48 | row | [0], [1] |
| row_key | 60 | key | "" |
| row_key | 65 | key | """"?"", """""?"""?"", """"""?"""?"""?"", """""""?"""?"""... |
| select | 881 | out | ? |
| split_by | 200 | i | 0 |
| split_by | 206 | i | 1, 2, 3, 4, 5, 6 |
| to_set | 366 | set | ? |
| union | 402 | name | "", "x" |
| wfx_frame | 45 | i | 0, 1, 2, 3, 4, 5 |
| wfx_frame | 46 | r | 0, 1, 2, 3, 4, 5 |
| betacf | 326 | tiny | 1.0000000000000007 |
| compute_ci | 43 | z | ? |
| crps | 975 | values | [] |
| design_of | 949 | n | ? |
| dgp_add | 463 | out | ? |
| eqp_data | 26 | rng | ? |
| est_theta | 392 | n | ? |
| fixture | 45 | rate | ? |
| gammainc | 28 | sum | 1, 2, 0.001953125 |
| gammainc | 34 | sum | ? |
| icc_data | 74 | rng | ? |
| irls_fit | 202 | mu | () |
| link_array | 77 | i | ? |
| link_array | 78 | j | ? |
| link_array | 79 | t | ? |
| lstsq | 258 | p_inv | () |
| m_step | 424 | mean | [] |
| mat_pinv | 221 | at | ? |
| names_key | 136 | i | 0, 1, 2 |
| prepend | 49 | item | 0, 1.5, -2 |
| r2_score | 1772 | i | 0 |
| rows_with | 919 | i | 0, 1, 2 |
| solve_lp | 48 | tab | [] |
| solve_lp | 50 | row | [] |
| to_set | 367 | name | "", "x" |
| unblocked | 533 | _ | ? |
| wfx_dot | 110 | sum | 0 |
| wfx_dot | 112 | sum | ?, 0 |
| wfx_frame | 41 | x0 | [] |
| wfx_frame | 42 | x1 | [] |
| wfx_frame | 43 | x2 | [] |
| wfx_frame | 44 | x3 | [] |
| wfx_noise | 130 | _ | 0, 1, 2, 3, 4, 5 |
| wfx_noise | 134 | i | 0, 1, 2, 3, 4, 5 |
| <global> | 13 | ROWS | 800 |
| <global> | 26 | SEED | 2024 |
| anomaly_sum | 71 | i | 0 |
| auto_graph | 422 | g | ? |
| compute_ci | 44 | se | ? |
| d_separated | 32 | _ | ? |
| deal_rows | 1041 | i | 0 |
| dgp_ones | 551 | out | ? |
| dgp_ones | 552 | row | 0, 1, 2, 3, 4 |
| discretise | 648 | j | 0 |
| discretise | 652 | i | 0 |
| discretise | 655 | i | 1, 2, 3, 4, 5 |
| discretise | 658 | k | 0 |
| discretise | 661 | k | 1, 2, 3, 4, 5 |
| discretise | 664 | j | 1, 2, 3, 4, 5, 6 |
| est_scores | 436 | n | 0 |
| fixture | 28 | first | [] |
| fixture | 31 | count | [] |
| forest_fit | 100 | _ | 0, 1, 2, 3, 4, 5 |
| forest_fit | 103 | _ | 0 |
| gammainc | 29 | term | 1, 2, 0.001953125 |
| gammainc | 33 | term | ? |
| icc_of | 234 | entry | 0 |
| id_graph | 23 | node | "", "x" |
| id_graph | 26 | edge | "" |
| irls_fit | 201 | eta | ? |
| irls_fit | 204 | cov | () |
| is_blocked | 199 | i | 0 |
| is_blocked | 201 | a | "" |
| is_blocked | 202 | b | "x" |
| is_blocked | 203 | c | "" |
| is_blocked | 221 | i | 1 |
| linspace | 272 | out | [] |
| m_step | 412 | means | [] |
| m_step | 417 | count | 0 |
| m_step | 474 | total | 0 |
| m_step | 475 | count | 0 |
| m_step | 476 | total | 1, 2, 3, 4, 5 |
| m_step | 478 | count | 0 |
| main | 29 | estimand | ? |
| main | 34 | estimate | ? |
| main | 71 | binomial | ? |
| mask_of | 390 | mask | ? |
| mask_of | 391 | mask | ? |
| mask_of | 392 | mask | ? |
| mask_of | 393 | mask | ? |
| mask_of | 394 | mask | ? |
| mask_of | 395 | mask | ? |
| mask_of | 856 | mask | 0 |
| mask_of | 858 | mask | -2147483648, 1, 2 |
| masked_mean | 47 | i | 0 |
| masked_mean | 53 | i | 1 |
| mat_inverse | 17 | n | ? |
| model_data | 41 | x0 | [] |
| model_data | 45 | x1 | [] |
| model_data | 46 | x2 | [] |
| model_data | 47 | x3 | [] |
| normal_ppf | 246 | x | 0 |
| normal_ppf | 247 | e | ? |
| normal_ppf | 248 | u | ? |
| ols_fit | 315 | beta | () |
| one_hot_of | 536 | i | 0 |
| one_hot_of | 537 | k | 0, 1, 2 |
| outcome_at | 733 | y | [] |
| outcome_at | 734 | i | 0 |
| outcome_at | 739 | f | 0 |
| outcome_at | 742 | k | 0 |
| outcome_at | 745 | k | 1, 2, 3, 4, 5, 6 |
| outcome_at | 748 | f | 1, 2, 3, 4, 5, 6 |
| rule_text | 67 | out | "" |
| rule_text | 72 | out | """""?"":""?", """"""""?"":""?"?"":""?", """""""""""?"":"... |
| rule_text | 82 | out | "" |
| rule_text | 87 | out | """""?"":""?", """"""""?"":""?"?"":""?", """""""""""?"":"... |
| same_set | 62 | name | "" |
| same_values | 19 | i | 0 |
| same_values | 24 | i | 1 |
| scale_rows | 271 | n | ? |
| scale_rows | 272 | p | ? |
| svm_rho | 128 | free | 0 |
| text_lines | 158 | i | 0 |
| text_lines | 164 | i | 1, 2, 3, 4, 5, 6 |
| text_of | 36 | value | 0, 1.5, -2 |
| union | 401 | result | [], [""] |
| whatif_dot | 160 | i | 0 |
| zeros_of | 890 | out | [] |
| <global> | 14 | EULER | 2.718281828459045 |
| Matrix::mul | 158 | a | ? |
| Rng::new | 26 | state | ? |
| Rng::new | 30 | round | 0 |
| Rng::new | 32 | state | ? |
| Rng::new | 33 | round | 1, 2, 3, 4, 5, 6 |
| Rng::new | 36 | state | ? |
| Rng::normal | 75 | u1 | ? |
| Rng::normal | 76 | u2 | ? |
| add_noise | 938 | out | [] |
| after_trials | 61 | _ | 0, 1, 2, 3, 4 |
| after_trials | 62 | _ | ? |
| bar_plot | 139 | bars | [] |
| beam_search | 360 | z | [] |
| betainc | 314 | lbeta | ? |
| betainc | 315 | front | ? |
| build_model | 141 | _ | ? |
| compare_rows | 73 | n | 0, 1 |
| digamma | 414 | value | 0, 1, -1.5, 1024 |
| digamma | 418 | value | 1, 2, 3, 4, 5, 6 |
| digamma | 423 | sixth | 0.0000010000000000000006, 7.462153966366272e-7, 8.6736173... |
| digamma | 425 | tenth | 1.0000000000000011e-10, 6.139132535407588e-11, 7.88860905... |
| entropy | 124 | value | "", "x", () |
| entropy | 125 | count | ? |
| entropy | 131 | total | ? |
| est_scores | 437 | n0 | () |
| est_scores | 438 | n1 | () |
| est_theta | 393 | sum | 0 |
| exact_ate | 538 | ate | 0 |
| fit_mixture | 383 | _ | 1 |
| fit_mixture | 395 | k | 0, 1, 2, 3, 4 |
| fixture | 29 | second | [] |
| fixture | 30 | binary | [] |
| frame_of | 325 | name | "", "x" |
| id_graph | 22 | graph | ? |
| id_graph | 27 | parts | ? |
| irls_fit | 169 | beta | [] |
| irls_fit | 174 | iter | 0 |
| join_values | 181 | i | 0, 1, 2 |
| kendall_tau | 236 | n | 0, 1 |
| kendall_tau | 245 | i | 0 |
| kendall_tau | 247 | j | 1 |
| kendall_tau | 265 | i | 1 |
| kernel_based | 56 | _ | 0 |
| linspace | 280 | step | ? |
| m_step | 414 | counts | [] |
| mad_of | 939 | centre | (), 0, 1.5 |
| mask_of | 857 | index | -1 |
| mat_pinv | 222 | gram | ? |
| model_data | 40 | rng | ? |
| names_key | 135 | out | "" |
| names_key | 138 | out | """""""","", """""""""","""x""","", """""x""","" |
| names_key | 140 | out | """""", """"""""","""x"", """"""""""","""x""",""""", """"... |
| parse_gml | 38 | name | ? |
| partial_corr | 75 | n | 0 |
| partial_corr | 76 | k | ? |
| percentile | 115 | lo | ? |
| percentile | 116 | hi | ? |
| same_set | 355 | name | "" |
| ... | ... | ... | (truncated at 300 rows) |

### 6.2 Function-level range union (L1)

| Function | Variable | Min | Max | Samples | Observed values | First site |
| --- | --- | --- | --- | --- | --- | --- |
| cov | n | 0 | 1 | 8 | 0, 1 | src/utils/stats.mbt:67:3 |
| dot | i | 0 | 0 | 4 | 0 | src/gcm/density_estimators.mbt:706:3-708:4 |
| mean | s | 0 | 96 | 2015 | 0, 1.5, 3, 4.5, 6, 7.5, 9, 10.5, 12, 13.5, 15... | src/utils/stats.mbt:17:3 |
| dot | sum | 0 | 0 | 11 | 0 | src/gcm/density_estimators.mbt:705:3 |
| t_cdf | x | 0.5 | 1 | 4 | 1, 0.5, 0.9990243902439024 | src/utils/stats.mbt:442:3 |
| betacf | c | 1 | 1.0000000000000007 | 30 | 1, 1.0000000000000007 | src/utils/stats.mbt:330:3 |
| betacf | d | -1023 | 2.5 | 70 | 1, 1.0000000000000007, 0.9999999999999993, 0,... | src/utils/stats.mbt:331:3 |
| betacf | h | 0.9999999999999993 | 0.9999999999999993 | 30 | 0.9999999999999993 | src/utils/stats.mbt:336:3 |
| betacf | m | 1 | 1 | 10 | 1 | src/utils/stats.mbt:337:3 |
| hstack | m | -1 | 1 | 6 | -1, 0, 1 | src/gcm/independence.mbt:601:3-605:4 |
| m_step | k | 0 | 4 | 25 | 0, 1, 2, 3, 4 | src/gcm/density_estimators.mbt:416:3-472:4 |
| select | i | 0 | 0 | 4 | 0 | src/gcm/distribution_change_robust.mbt:882:3-886:4 |
| select | j | 0 | 2 | 6 | 0, 1, 2 | src/gcm/distribution_change_robust.mbt:883:5-885:6 |
| t_cdf | ib | 0 | 1 | 6 | 1, 0 | src/utils/stats.mbt:443:3 |
| cov | <ret> | 0 | 0 | 8 | 0 | src/utils/stats.mbt:66:5-78:2 |
| dot | <ret> | 0 | 0 | 7 | 0 | src/gcm/density_estimators.mbt:704:1-710:2 |
| erf | <ret> | 0 | 0 | 4 | 0 | src/utils/stats.mbt:224:5-226:2 |
| pearson | n | 0 | 1 | 8 | 0, 1 | src/cm/graph_learner.mbt:109:3-113:4 |
| svm_fit | i | -1 | 0 | 1032 | -1, 0 | src/refuters/dummy_outcome_svm.mbt:203:5 |
| svm_rho | n | 0 | 0 | 8 | 0 | src/refuters/dummy_outcome_svm.mbt:127:3 |
| wfx_dot | i | 0 | 0 | 4 | 0 | src/tests/gcm_whatif.mbt:111:3-113:4 |
| betacf | del | 1 | 1 | 10 | 1 | src/utils/stats.mbt:364:5 |
| betacf | qab | 0 | 512.5 | 10 | 0, 1, 512.5 | src/utils/stats.mbt:327:3 |
| betacf | qam | -1 | -0.5 | 10 | -1, -0.5 | src/utils/stats.mbt:329:3 |
| betacf | qap | 1 | 1.5 | 10 | 1, 1.5 | src/utils/stats.mbt:328:3 |
| crps | std_y | 1 | 1 | 12 | 1 | src/gcm/model_evaluation.mbt:968:3 |
| digitize | i | 0 | 64 | 16650 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/datasets/datasets.mbt:632:3 |
| eqp_data | _ | 0 | 99 | 100 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/equation_parser_test.mbt:28:3-30:4 |
| eqp_data | i | 0 | 99 | 100 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/equation_parser_test.mbt:34:3-38:4 |
| erfc | <ret> | 1 | 1 | 4 | 1 | src/utils/stats.mbt:209:5-220:2 |
| f_sf | <ret> | 1 | 1 | 8 | 1 | src/utils/distributions.mbt:158:5-163:2 |
| gammainc | n | 0 | 1 | 12 | 0, 1 | src/utils/distributions.mbt:30:5 |
| icc_data | _ | 0 | 999 | 1000 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/intrinsic_influence_test.mbt:76:3-78:4 |
| icc_data | i | 0 | 994 | 995 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/intrinsic_influence_test.mbt:80:3-82:4 |
| linspace | i | 0 | 4 | 7 | 0, 1, 2, 3, 4 | src/gcm/uncertainty.mbt:281:3-283:4 |
| ln_gamma | a | 0.9999999999998099 | 0.9999999999998099 | 26 | 0.9999999999998099 | src/utils/stats.mbt:388:5 |
| ln_gamma | g | 7 | 7 | 32 | 7 | src/utils/stats.mbt:377:3 |
| ln_gamma | i | 1 | 9 | 234 | 1, 2, 3, 4, 5, 6, 7, 8, 9 | src/utils/stats.mbt:390:5 |
| ln_gamma | t | 7 | 1030.5 | 26 | 7.5, 9, 1030.5, 7, 519, 518.5 | src/utils/stats.mbt:389:5 |
| ln_gamma | z | -0.5 | 1023 | 26 | 0, 1.5, 1023, -0.5, 511.5, 511 | src/utils/stats.mbt:387:5 |
| log_loss | i | 0 | 0 | 4 | 0 | src/gcm/auto_selection.mbt:457:3-467:4 |
| log_loss | n | 0 | 1 | 8 | 0, 1 | src/gcm/auto_selection.mbt:452:3 |
| mean | <ret> | 0 | 0 | 1 | 0 | src/utils/stats.mbt:13:5-22:2 |
| names_of | i | 0 | 65 | 180 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/equation_parser.mbt:349:3 |
| nmse | <ret> | 0 | 0 | 4 | 0 | src/gcm/model_evaluation.mbt:907:5-934:2 |
| nmse | error | 0 | 0 | 8 | 0 | src/gcm/model_evaluation.mbt:922:3 |
| power_of | _ | 0 | 4 | 9 | 0, 1, 2, 3, 4 | src/utils/regression.mbt:90:3-92:4 |
| r2_score | i | 0 | 0 | 4 | 0 | src/gcm/model_evaluation.mbt:1772:3-1777:4 |
| split_by | i | 0 | 64 | 475 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/timeseries/temporal_readers.mbt:200:3 |
| variance | m | 0 | 0 | 1 | 0 | src/utils/stats.mbt:31:3 |
| variance | n | 0 | 3 | 24 | 0, 1, 3, 2 | src/utils/stats.mbt:27:3 |
| variance | s | 0 | 0 | 13 | 0 | src/utils/stats.mbt:32:3 |
| Rng::step | x | -1 | 5 | 5 | -1, 0, 1, 2, 5 | src/datasets/datasets.mbt:44:3 |
| betacf | tiny | 1.0000000000000007 | 1.0000000000000007 | 10 | 1.0000000000000007 | src/utils/stats.mbt:326:3 |
| deal_rows | i | 0 | 0 | 4 | 0 | src/gcm/distribution_change_robust.mbt:1041:3-1043:4 |
| f_cdf | <ret> | 0 | 0 | 8 | 0 | src/utils/distributions.mbt:149:5-154:2 |
| f_ppf | <ret> | 0 | 0 | 8 | 0 | src/utils/distributions.mbt:167:5-190:2 |
| is_binary | i | 0 | 1 | 6 | 0, 1 | src/datasets/datasets_test.mbt:32:3 |
| names_key | i | 0 | 2 | 82 | 0, 1, 2 | src/gcm/falsify.mbt:136:3-141:4 |
| rows_with | i | 0 | 2 | 16 | 0, 1, 2 | src/gcm/distribution_change_robust.mbt:919:3-923:4 |
| t_cdf | <ret> | 1 | 1 | 4 | 1 | src/utils/stats.mbt:438:5-449:2 |
| wfx_dot | sum | 0 | 0 | 11 | 0 | src/tests/gcm_whatif.mbt:110:3 |
| wfx_frame | i | 0 | 63 | 128 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tests/gcm_whatif.mbt:45:3-53:4 |
| wfx_frame | r | 0 | 7 | 128 | 0, 1, 2, 3, 4, 5, 6, 7 | src/tests/gcm_whatif.mbt:46:5 |
| wfx_noise | _ | 0 | 999 | 11934 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tests/gcm_whatif.mbt:130:3-132:4 |
| wfx_noise | i | 0 | 995 | 7968 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tests/gcm_whatif.mbt:134:3-136:4 |
| betacf | <ret> | 0.9999999999999993 | 0.9999999999999993 | 8 | 0.9999999999999993 | src/utils/stats.mbt:325:1-372:2 |
| dgp_ones | row | 0 | 4 | 48 | 0, 1, 2, 3, 4 | src/datasets/dgp.mbt:552:3-556:4 |
| discretise | i | 0 | 5 | 510 | 0, 1, 2, 3, 4, 5 | src/datasets/datasets.mbt:652:7 |
| discretise | j | 0 | 7 | 246 | 0, 1, 2, 3, 4, 5, 6, 7 | src/datasets/datasets.mbt:648:3 |
| discretise | k | 0 | 5 | 438 | 0, 1, 2, 3, 4, 5 | src/datasets/datasets.mbt:658:7 |
| est_scores | n | 0 | 0 | 16 | 0 | src/gcm/distribution_change_robust.mbt:436:3 |
| forest_fit | _ | 0 | 99 | 1600 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/refuters/dummy_outcome_models.mbt:100:3-105:4 |
| gammainc | sum | 0.001953125 | 2 | 6 | 1, 2, 0.001953125 | src/utils/distributions.mbt:28:5 |
| icc_of | entry | 0 | 0 | 4 | 0 | src/gcm/intrinsic_influence_test.mbt:234:3-239:4 |
| is_blocked | i | 0 | 1 | 32 | 0, 1 | src/graph/d_separation.mbt:199:3 |
| is_nan | <ret> | 0 | 0 | 4 | false | src/utils/stats.mbt:182:5-184:2 |
| m_step | count | 0 | 0 | 75 | 0 | src/gcm/density_estimators.mbt:417:5 |
| m_step | total | 0 | 5 | 47 | 0, 1, 2, 3, 4, 5 | src/gcm/density_estimators.mbt:474:3 |
| mad_of | <ret> | 0 | 1.5 | 3 | 0, 1.5 | src/gcm/anomaly.mbt:938:1-948:2 |
| mask_of | mask | -2147483648 | 2 | 23 | 0, -2147483648, 1, 2 | src/gcm/shapley.mbt:856:3 |
| median | <ret> | 0 | 0 | 2 | 0 | src/gcm/causal_mechanisms.mbt:1079:1-1091:2 |
| normal_ppf | x | 0 | 0 | 2 | 0 | src/utils/stats.mbt:246:3 |
| one_hot_of | i | 0 | 0 | 4 | 0 | src/gcm/intrinsic_influence.mbt:536:3-542:4 |
| one_hot_of | k | 0 | 2 | 6 | 0, 1, 2 | src/gcm/intrinsic_influence.mbt:537:5-541:6 |
| outcome_at | f | 0 | 14 | 60 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/datasets/datasets.mbt:739:7 |
| outcome_at | i | 0 | 0 | 4 | 0 | src/datasets/datasets.mbt:734:3 |
| outcome_at | k | 0 | 64 | 3900 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/datasets/datasets.mbt:742:9 |
| prepend | item | -2 | 1.5 | 12 | 0, 1.5, -2 | src/utils/regression.mbt:49:3-51:4 |
| svm_rho | free | 0 | 0 | 8 | 0 | src/refuters/dummy_outcome_svm.mbt:128:3 |
| text_lines | i | 0 | 64 | 174 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/timeseries/temporal_readers.mbt:158:3 |
| whatif_dot | i | 0 | 0 | 4 | 0 | src/gcm/whatif_test.mbt:160:3-162:4 |
| xy_dataset | i | 0 | 0 | 560 | 0 | src/datasets/datasets.mbt:1289:3 |
| xy_dataset | j | 0 | 64 | 2080 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/datasets/datasets.mbt:1332:5 |
| anomaly_sum | i | 0 | 0 | 4 | 0 | src/gcm/anomaly_test.mbt:71:3-73:4 |
| betainc | <ret> | 0 | 1 | 8 | 0, 1 | src/utils/stats.mbt:307:5-321:2 |
| chi2_sf | <ret> | 1 | 1 | 4 | 1 | src/utils/distributions.mbt:110:5-115:2 |
| digamma | sixth | 8.673617379884035e-19 | 0.0000010000000000000006 | 4 | 0.0000010000000000000006, 7.462153966366272e-... | src/utils/stats.mbt:423:3 |
| digamma | tenth | 7.888609052210118e-31 | 1.0000000000000011e-10 | 4 | 1.0000000000000011e-10, 6.139132535407588e-11... | src/utils/stats.mbt:425:3 |
| digamma | value | -1.5 | 1024 | 35 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, -1.5 | src/utils/stats.mbt:414:3 |
| entropy | <ret> | 0 | 0 | 4 | 0 | src/utils/cit.mbt:122:5-142:2 |
| est_theta | sum | 0 | 0 | 8 | 0 | src/gcm/distribution_change_robust.mbt:393:3 |
| exact_ate | ate | 0 | 0 | 24 | 0 | src/datasets/random_graph.mbt:538:3 |
| fit_mixture | _ | 1 | 1 | 7 | 1 | src/gcm/density_estimators.mbt:383:3-392:4 |
| fit_mixture | k | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/gcm/density_estimators.mbt:395:3-397:4 |
| gammainc | term | 0.001953125 | 2 | 6 | 1, 2, 0.001953125 | src/utils/distributions.mbt:29:5 |
| irls_fit | iter | 0 | 0 | 8 | 0 | src/utils/glm.mbt:174:3 |
| join_values | i | 0 | 2 | 13 | 0, 1, 2 | src/utils/cit.mbt:181:3-186:4 |
| kendall_tau | i | 0 | 1 | 12 | 0, 1 | src/utils/distributions.mbt:245:3 |
| kendall_tau | j | 1 | 1 | 4 | 1 | src/utils/distributions.mbt:247:5 |
| kendall_tau | n | 0 | 1 | 8 | 0, 1 | src/utils/distributions.mbt:236:3 |
| mad_of | centre | 0 | 1.5 | 3 | 0, 1.5 | src/gcm/anomaly.mbt:939:3 |
| mask_of | <ret> | -2147483648 | 2 | 8 | 0, -2147483648, 1, 2 | src/gcm/shapley.mbt:855:1-861:2 |
| mask_of | index | -1 | -1 | 3 | -1 | src/gcm/shapley.mbt:857:3-859:4 |
| masked_mean | i | 0 | 1 | 12 | 0, 1 | src/datasets/datasets_test.mbt:47:3 |
| median | middle | 0 | 1 | 3 | 0, 1 | src/gcm/causal_mechanisms.mbt:1085:3 |
| pearson | <ret> | 0 | 0 | 8 | 0 | src/cm/graph_learner.mbt:108:1-133:2 |
| repeat_text | _ | 0 | 102 | 2234 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/falsify.mbt:1663:3-1665:4 |
| roc_auc | <ret> | 0 | 0 | 8 | 0 | src/overrule/boolean_rule.mbt:612:1-649:2 |
| same_values | i | 0 | 1 | 3 | 0, 1 | src/datasets/datasets_test.mbt:19:3 |
| stats_zeros | _ | 0 | 199 | 808 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/stats_test.mbt:103:3-105:4 |
| svm_fit | gamma | 1 | 1 | 8 | 1 | src/refuters/dummy_outcome_svm.mbt:197:3 |
| svm_rho | total | 0 | 0 | 8 | 0 | src/refuters/dummy_outcome_svm.mbt:129:3 |
| take_rows | row | -2 | 1.5 | 6 | 0, 1.5, -2 | src/refuters/refuters.mbt:859:3-861:4 |
| text_of | value | -2 | 1.5 | 6 | 0, 1.5, -2 | src/utils/cit_test.mbt:36:3-38:4 |
| tree_encode | k | 0 | 0 | 3 | 0 | src/gcm/decision_tree.mbt:178:5-184:6 |
| var_pop | <ret> | 0 | 0 | 1 | 0 | src/utils/stats.mbt:42:5-44:2 |
| wfx_dot | <ret> | 0 | 0 | 7 | 0 | src/tests/gcm_whatif.mbt:109:1-115:2 |
| Rng::new | round | 0 | 8 | 45 | 0, 1, 2, 3, 4, 5, 6, 7, 8 | src/datasets/datasets.mbt:30:3 |
| adjacent | <ret> | 0 | 0 | 8 | false | src/cm/pc.mbt:554:1-561:2 |
| after_trials | _ | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/utils/numpy_random_test.mbt:61:3-63:4 |
| average_rank | i | 0 | 3 | 33 | 0, 1, 3, 2 | src/utils/stats.mbt:139:3 |
| average_rank | j | 0 | 2 | 22 | 0, 1, 2 | src/utils/stats.mbt:141:5 |
| average_rank | n | 0 | 3 | 20 | 0, 1, 3, 2 | src/utils/stats.mbt:129:3 |
| binomial | <ret> | 0 | 1 | 8 | 0, 1 | src/gcm/shapley.mbt:867:1-877:2 |
| chi2_cdf | <ret> | 0 | 0 | 6 | 0 | src/utils/distributions.mbt:101:5-106:2 |
| chi2_ppf | <ret> | 0 | 0 | 4 | 0 | src/utils/distributions.mbt:121:5-145:2 |
| combinations | i | 0 | 0 | 1 | 0 | src/causal_model.mbt:939:3-941:4 |
| compare_rows | n | 0 | 1 | 8 | 0, 1 | src/gcm/util_general.mbt:73:3 |
| count_events | i | 0 | 64 | 65 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/datasets/datasets_test.mbt:295:3 |
| digamma | eighth | 8.271806125530277e-25 | 1.0000000000000008e-8 | 4 | 1.0000000000000008e-8, 6.768393620286867e-9, ... | src/utils/stats.mbt:424:3 |
| digamma | fourth | 9.094947017729282e-13 | 0.00010000000000000005 | 4 | 0.00010000000000000005, 0.0000822702474791881... | src/utils/stats.mbt:422:3 |
| digamma | result | -2.8289682539682537 | 2.6666666666666665 | 25 | 0, -1, -1.5, -1.8333333333333333, -2.08333333... | src/utils/stats.mbt:415:3 |
| digamma | square | 9.5367431640625e-7 | 0.010000000000000002 | 4 | 0.010000000000000002, 0.009070294784580497, 9... | src/utils/stats.mbt:421:3 |
| digitize | <ret> | 0 | 2 | 8 | 0, 1, 2 | src/datasets/datasets.mbt:630:1-640:2 |
| digitize | index | 0 | 64 | 16653 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/datasets/datasets.mbt:631:3 |
| empty_levels | _ | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/identifiers/efficient_backdoor.mbt:712:3-714:4 |
| entropy | result | 0 | 0 | 20 | 0 | src/utils/cit.mbt:132:3 |
| f1_score | <ret> | 0 | 0 | 8 | 0 | src/gcm/model_evaluation.mbt:1794:1-1845:2 |
| gammainc | <ret> | 0 | 0 | 6 | 0 | src/utils/distributions.mbt:19:5-44:2 |
| is_blank | <ret> | 0 | 1 | 4 | true, false | src/timeseries/temporal_readers.mbt:142:1-150:2 |
| kernel_based | _ | 0 | 0 | 8 | 0 | src/gcm/kernel.mbt:56:3-70:4 |
| link_inverse | e | -2 | 1.5 | 6 | 0, 1.5, -2 | src/utils/glm.mbt:217:3-223:4 |
| link_weights | m | -2 | 1.5 | 6 | 0, 1.5, -2 | src/utils/glm.mbt:231:3-237:4 |
| log_loss | <ret> | 0 | 0 | 4 | 0 | src/gcm/auto_selection.mbt:447:1-469:2 |
| log_loss | total | 0 | 0 | 4 | 0 | src/gcm/auto_selection.mbt:456:3 |
| map_size | <ret> | 0 | 0 | 4 | 0 | src/do_samplers/do_sampler.mbt:290:1-297:2 |
| map_size | count | 0 | 0 | 20 | 0 | src/do_samplers/do_sampler.mbt:291:3 |
| names_of | start | 0 | 0 | 6 | 0 | src/gcm/equation_parser.mbt:352:7 |
| partial_corr | n | 0 | 0 | 8 | 0 | src/utils/cit.mbt:75:3 |
| pearson_corr | n | 0 | 1 | 8 | 0, 1 | src/utils/distributions.mbt:195:3 |
| poisson_draw | k | 0 | 64 | 130 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/datasets/sales.mbt:351:5 |
| power_of | <ret> | 0 | 1 | 8 | 1, 0 | src/utils/regression.mbt:88:1-94:2 |
| r2_score | <ret> | 0 | 1 | 8 | 0, 1 | src/gcm/model_evaluation.mbt:1756:1-1785:2 |
| r2_score | total | 0 | 0 | 4 | 0 | src/gcm/model_evaluation.mbt:1771:3 |
| random_graph | _ | 0 | 9 | 130 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 | src/datasets/random_graph.mbt:184:3-191:4 |
| random_order | i | 0 | 4 | 16 | 0, 1, 2, 3, 4 | src/gcm/falsify.mbt:1261:3-1263:4 |
| reachable | head | 0 | 0 | 32 | 0 | src/identifiers/identify.mbt:594:3 |
| repeated_row | _ | 0 | 4 | 9 | 0, 1, 2, 3, 4 | src/gcm/model_evaluation.mbt:1884:3-1886:4 |
| row_count | rows | 0 | 0 | 1 | 0 | src/api/data_frame.mbt:326:3 |
| rows_between | i | -1 | 5 | 46 | 0, -1, 1, 2, 3, 4, 5 | src/gcm/intrinsic_influence.mbt:656:3 |
| same_set | <ret> | 0 | 1 | 16 | true, false | src/identifiers/id_identifier.mbt:351:1-361:2 |
| sampled_rows | i | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/gcm/mixture.mbt:393:5-395:6 |
| shift_values | n | 0 | 1 | 8 | 0, 1 | src/timeseries/temporal_shift.mbt:178:3 |
| tokenize_gml | i | 0 | 64 | 32 | 0, 1, 2, 3, 4, 16, 64 | src/graph/gml.mbt:204:3 |
| tree_fixture | _ | 0 | 199 | 200 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/decision_tree.mbt:436:3-444:4 |
| tree_fixture | i | 0 | 199 | 200 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/decision_tree.mbt:446:3-452:4 |
| variance | <ret> | 0 | 0 | 5 | 0 | src/utils/stats.mbt:26:5-38:2 |
| visual_frame | t | 0 | 1 | 362 | 1, 0 | src/tests/interpreters.mbt:25:5 |
| wfx_centered | i | 0 | 2 | 6 | 0, 1, 2 | src/tests/gcm_whatif.mbt:101:3-103:4 |
| whatif_dot | sum | 0 | 0 | 11 | 0 | src/gcm/whatif_test.mbt:159:3 |
| add_noise | value | 0 | 0 | 4 | 0 | src/refuters/refuters.mbt:939:3-941:4 |
| after_doubles | _ | 0 | 5 | 14 | 0, 1, 2, 3, 4, 5 | src/utils/numpy_random_test.mbt:25:3-27:4 |
| after_normals | _ | 0 | 4 | 18 | 0, 1, 2, 3, 4 | src/utils/numpy_random_test.mbt:49:3-51:4 |
| auto_features | _ | 0 | 119 | 605 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/auto_test.mbt:462:3-468:4 |
| binomial | result | 1 | 1 | 1 | 1 | src/gcm/shapley.mbt:872:3 |
| compare_names | n | 0 | 3 | 8 | 0, 3 | src/graph/causal_graph_test.mbt:71:3 |
| deviations_of | n | 0 | 1 | 16 | 0, 1 | src/gcm/util_general.mbt:143:3-147:4 |
| digamma | inverse | 0.0009765625 | 0.1 | 4 | 0.1, 0.09523809523809523, 0.0009765625 | src/utils/stats.mbt:420:3 |
| discretise | cols | 0 | 64 | 80 | 0, 1, 64 | src/datasets/datasets.mbt:647:3 |
| discretise | rows | 0 | 5 | 80 | 0, 1, 2, 5 | src/datasets/datasets.mbt:646:3 |
| exact_ate | <ret> | 0 | 0 | 8 | 0 | src/datasets/random_graph.mbt:532:1-559:2 |
| factorial | <ret> | 1 | 1 | 3 | 1 | src/gcm/shapley.mbt:883:1-889:2 |
| fdr_bh_adjust | _ | 0 | 0 | 4 | 0 | src/gcm/validation.mbt:364:3-366:4 |
| fdr_bh_adjust | i | 0 | 0 | 4 | 0 | src/gcm/validation.mbt:373:3-376:4 |
| fdr_bh_adjust | k | 0 | 0 | 24 | 0 | src/gcm/validation.mbt:323:3-325:4 |
| fdr_bh_adjust | m | 0 | 1 | 23 | 0, 1 | src/gcm/validation.mbt:316:3 |
| first_columns | i | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/gcm/feature_relevance.mbt:306:3-308:4 |
| flip_signs | best | 0 | 1 | 1182 | 0, 1 | src/data_transformers/reducer.mbt:278:5 |
| forest_mean | row | -1 | 1 | 12 | -1, 0, 1 | src/refuters/dummy_outcome_models.mbt:365:3-367:4 |
| gammaincc | <ret> | 1 | 1 | 4 | 1 | src/utils/distributions.mbt:53:5-66:2 |
| group_columns | k | 0 | 5 | 15 | 0, 1, 2, 3, 4, 5 | src/gcm/distribution_change_robust.mbt:866:3-870:4 |
| influence_add | i | 0 | 0 | 4 | 0 | src/gcm/influence_test.mbt:110:3-112:4 |
| is_binary | <ret> | 0 | 1 | 4 | true, false | src/datasets/datasets_test.mbt:31:1-40:2 |
| is_finite | <ret> | 1 | 1 | 4 | true | src/gcm/divergence.mbt:382:1-384:2 |
| kernel_hstack | m | -1 | 1 | 6 | -1, 0, 1 | src/gcm/kernel.mbt:558:3-562:4 |
| kmeans_labels | _ | 0 | 0 | 11 | 0 | src/gcm/mixture.mbt:257:3-304:4 |
| level_index | low | 0 | 0 | 8 | 0 | src/do_samplers/propensity_score.mbt:458:3 |
| linear_values | _ | 0 | 4 | 9 | 0, 1, 2, 3, 4 | src/datasets/random_graph.mbt:704:3-706:4 |
| masked_mean | sum | 0 | 0 | 11 | 0 | src/datasets/datasets_test.mbt:45:3 |
| median_of | <ret> | 0 | 1.5 | 3 | 0, 1.5 | src/gcm/anomaly.mbt:925:1-932:2 |
| nearest_score | m | 0 | 0 | 8 | 0 | src/estimators/propensity_score.mbt:285:3 |
| network_zeros | _ | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/refuters/dummy_outcome_network.mbt:358:3-360:4 |
| noise_columns | _ | 0 | 999 | 7977 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/noise_test.mbt:98:3-100:4 |
| normal_around | _ | 0 | 99 | 249 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/util_general_test.mbt:42:3-44:4 |
| normal_column | _ | 0 | 999 | 2008 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/independence_test.mbt:59:3-61:4 |
| normal_ppf | plow | 0.02425 | 0.02425 | 2 | 0.02425 | src/utils/stats.mbt:244:3 |
| normal_sample | _ | 0 | 1995 | 7992 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/divergence_test.mbt:64:3-66:4 |
| power_of | result | 0 | 1 | 17 | 1, 0 | src/utils/regression.mbt:89:3 |
| row_count | <ret> | 0 | 0 | 1 | 0 | src/api/data_frame.mbt:325:1-341:2 |
| rows_of_class | i | 0 | 0 | 4 | 0 | src/gcm/auto_linear_relationship.mbt:357:3-361:4 |
| sales_dataset | _ | 0 | 4 | 180 | 0, 1, 2, 3, 4 | src/datasets/sales.mbt:146:3-148:4 |
| sales_dataset | i | 0 | 4 | 144 | 0, 1, 2, 3, 4 | src/datasets/sales.mbt:153:3-156:4 |
| scores_of | score | 0 | 1 | 1152 | 0, 1 | src/overrule/boolean_rule.mbt:598:5 |
| shuffle_split | i | -1 | 3 | 9 | -1, 0, 1, 2, 3 | src/gcm/auto_linear_relationship.mbt:223:3-227:4 |
| strata_groups | i | 0 | 845 | 106 | 0, 65, 130, 195, 260, 325, 390, 455, 520, 585... | src/estimators/propensity_score.mbt:443:3 |
| strata_groups | j | 0 | 909 | 4554 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/estimators/propensity_score.mbt:445:5 |
| strata_groups | n | 0 | 1 | 32 | 0, 1 | src/estimators/propensity_score.mbt:424:3 |
| strata_labels | n | 0 | 1 | 40 | 0, 1 | src/estimators/propensity_score.mbt:407:3 |
| subset_of_all | _ | 0 | 4 | 9 | 0, 1, 2, 3, 4 | src/gcm/shapley.mbt:841:3-843:4 |
| svm_gamma | <ret> | 1 | 1 | 8 | 1 | src/refuters/dummy_outcome_svm.mbt:83:1-89:2 |
| take_labels | row | -1 | 1 | 12 | -1, 0, 1 | src/gcm/auto_selection.mbt:633:3-637:4 |
| take_values | row | -1 | 1 | 36 | -1, 0, 1 | src/gcm/auto_selection.mbt:621:3-625:4 |
| tree_gini | <ret> | 0 | 0 | 4 | 0 | src/gcm/decision_tree.mbt:373:1-383:2 |
| tree_subtract | k | 0 | 0 | 4 | 0 | src/gcm/decision_tree.mbt:340:3-342:4 |
| upper_bound | low | 0 | 1 | 11 | 0, 1 | src/gcm/uncertainty.mbt:292:3 |
| wfx_frame | child | -0.475 | 0.6 | 128 | -0.4, -0.475, -0.15, -0.225, 0.02499999999999... | src/tests/gcm_whatif.mbt:48:5 |
| wfx_frame | value | -1 | 1 | 128 | -1, -0.75, -0.5, -0.25, 0.25, 0.5, 0.75, 1 | src/tests/gcm_whatif.mbt:47:5 |
| wfx_treatment | i | 0 | 999 | 5000 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tests/gcm_whatif.mbt:151:3-153:4 |
| xy_dataset | rows | 0 | 0 | 8 | 0 | src/datasets/datasets.mbt:1284:3 |
| DataFrame::new | n | 0 | 0 | 8 | 0 | src/api/data_frame.mbt:53:3 |
| DataFrame::sum | s | 0 | 0 | 4 | 0 | src/api/data_frame.mbt:233:3 |
| Matrix::matvec | s | 0 | 0 | 120 | 0 | src/utils/matrix.mbt:175:5 |
| after_integers | _ | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/utils/numpy_random_test.mbt:74:3-76:4 |
| after_uniforms | _ | 0 | 4 | 13 | 0, 1, 2, 3, 4 | src/utils/numpy_random_test.mbt:37:3-39:4 |
| binomial | smaller | 0 | 0 | 1 | 0 | src/gcm/shapley.mbt:871:3 |
| class_index_of | i | 0 | 0 | 4 | 0 | src/gcm/feature_relevance.mbt:350:3-354:4 |
| compare_string | n | 0 | 3 | 8 | 0, 3 | src/overrule/beam_search.mbt:241:3 |
| csv_column | <ret> | 0 | 0 | 4 | 0 | src/timeseries/temporal_readers.mbt:122:1-129:2 |
| d_separated | head | 0 | 0 | 36 | 0 | src/graph/d_separation.mbt:64:3 |
| design_columns | n | 0 | 3 | 20 | 0, 1, 3 | src/overrule/analyzer.mbt:420:3 |
| dot_statements | i | 0 | 0 | 12 | 0 | src/graph/dot.mbt:105:3 |
| empirical_crps | a | 0 | 0 | 4 | 0 | src/gcm/model_evaluation.mbt:1864:3-1868:4 |
| empirical_crps | b | 0 | 0 | 4 | 0 | src/gcm/model_evaluation.mbt:1865:5-1867:6 |
| empty_pointers | _ | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/identifiers/efficient_backdoor.mbt:725:3-727:4 |
| evaluation_sum | i | 0 | 0 | 4 | 0 | src/gcm/model_evaluation_test.mbt:81:3-83:4 |
| factorial | result | 1 | 1 | 17 | 1 | src/gcm/shapley.mbt:884:3 |
| index_of_class | i | 0 | 0 | 4 | 0 | src/gcm/ml.mbt:1066:3-1070:4 |
| indexed_labels | i | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/graph/operations.mbt:56:3-58:4 |
| insert_ordered | i | 0 | 12 | 741 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/divergence.mbt:548:3 |
| is_blocked | <ret> | 0 | 0 | 8 | false | src/graph/d_separation.mbt:188:5-224:2 |
| join_names | first | 0 | 1 | 170 | true, false | src/identifiers/identify.mbt:1019:3 |
| kernel_trace | sum | 0 | 0 | 1 | 0 | src/gcm/kernel.mbt:535:3 |
| level_count | code | -1 | 1 | 6 | -1, 0, 1 | src/do_samplers/propensity_score.mbt:447:3-451:4 |
| level_index | high | -1 | 0 | 8 | -1, 0 | src/do_samplers/propensity_score.mbt:459:3 |
| linear_dataset | i | 0 | 5 | 153 | 0, 1, 2, 3, 4, 5 | src/datasets/datasets.mbt:827:5 |
| linear_dataset | j | 0 | 64 | 5184 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/datasets/datasets.mbt:821:5 |
| linear_dataset | k | 0 | 64 | 36497 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/datasets/datasets.mbt:842:7 |
| linear_fixture | _ | 0 | 49 | 50 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tests/gcm.mbt:16:3-18:4 |
| median_of | sample | 0 | 1.5 | 6 | 0, 1.5 | src/gcm/anomaly.mbt:926:3-930:4 |
| nearest_rows | row | -1 | -1 | 3 | -1 | src/estimators/distance_matching.mbt:136:3-146:4 |
| nearest_score | hi | 0 | 0 | 8 | 0 | src/estimators/propensity_score.mbt:288:3 |
| nearest_score | lo | 0 | 0 | 8 | 0 | src/estimators/propensity_score.mbt:287:3 |
| neighbours | count | 0 | 1 | 532 | 0, 1 | src/cm/pc.mbt:300:3 |
| noise_index_of | i | 0 | 0 | 4 | 0 | src/gcm/noise_test.mbt:77:3-81:4 |
| normal_cdf | <ret> | 0.5 | 0.5 | 4 | 0.5 | src/utils/stats.mbt:230:5-232:2 |
| normal_ppf | phigh | 0.97575 | 0.97575 | 2 | 0.97575 | src/utils/stats.mbt:245:3 |
| percentile | <ret> | 0 | 0 | 7 | 0 | src/utils/stats.mbt:102:5-122:2 |
| placebo_binary | _ | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/refuters/refuters.mbt:650:3-652:4 |
| random_order | tmp | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/gcm/falsify.mbt:1266:5 |
| residuals_of | row | -1 | -1 | 4 | -1 | src/overrule/boolean_rule.mbt:383:3-385:4 |
| same_names | <ret> | 0 | 1 | 8 | true, false | src/tests/causal_model_graph_test.mbt:134:1-144:2 |
| scores_of | column | -1 | 1 | 768 | -1, 0, 1 | src/overrule/boolean_rule.mbt:599:5-603:6 |
| shift_discrete | n | 0 | 1 | 8 | 0, 1 | src/timeseries/temporal_shift.mbt:197:3 |
| sorted_indices | i | 0 | 2 | 10 | 0, 1, 2 | src/gcm/validation.mbt:420:3-422:4 |
| svm_kernel | total | 0 | 0 | 111 | 0 | src/refuters/dummy_outcome_svm.mbt:69:3 |
| swap_first_row | i | 1 | 1 | 4 | 1 | src/tests/glm.mbt:55:3 |
| swap_first_row | j | 1 | 65 | 260 | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 | src/tests/glm.mbt:67:3 |
| tokenize_gml | end | 4 | 64 | 150 | 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15 | src/graph/gml.mbt:217:7 |
| tree_total | <ret> | -1 | 0 | 4 | 0, -1 | src/gcm/decision_tree.mbt:348:1-354:2 |
| tree_total | count | -1 | 1 | 12 | -1, 0, 1 | src/gcm/decision_tree.mbt:350:3-352:4 |
| tree_total | total | -1 | 0 | 20 | 0, -1 | src/gcm/decision_tree.mbt:349:3 |
| upper_bound | high | 0 | 1 | 9 | 0, 1 | src/gcm/uncertainty.mbt:293:3 |
| var_sample | <ret> | 0 | 0 | 2 | 0 | src/utils/stats.mbt:48:5-50:2 |
| variables_of | set | -1 | 1 | 6 | -1, 0, 1 | src/identifiers/identify_test.mbt:76:3-78:4 |
| whatif_dot | <ret> | 0 | 0 | 7 | 0 | src/gcm/whatif_test.mbt:158:1-164:2 |
| Random::new | state | -1 | 5 | 4 | -1, 1, 2, 5 | src/utils/random.mbt:16:3 |
| Random::shuffle | i | -1 | 2 | 7 | -1, 0, 2, 1 | src/utils/random.mbt:112:3 |
| Random::shuffle | n | 0 | 3 | 4 | 0, 1, 3, 2 | src/utils/random.mbt:111:3 |
| all_are_nan | <ret> | 0 | 1 | 4 | true, false | src/gcm/stats.mbt:570:1-577:2 |
| all_are_nan | value | 0 | 1.5 | 10 | 0, 1.5 | src/gcm/stats.mbt:571:3-575:4 |
| all_indices | index | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/identifiers/optimized_backdoor.mbt:366:3-368:4 |
| anomaly_normals | _ | 0 | 1994 | 11916 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/anomaly_test.mbt:51:3-53:4 |
| arrow_width | <ret> | 4.1 | 4.1 | 2 | 4.1 | src/plotting/graphviz.mbt:137:1-142:2 |
| auto_num_strata | n | 0 | 1 | 16 | 0, 1 | src/estimators/propensity_score.mbt:470:3 |
| ball_passes | <ret> | 0 | 0 | 8 | false | src/identifiers/identify.mbt:641:1-654:2 |
| beam_search | bound | 0 | 0 | 8 | 0 | src/overrule/beam_search.mbt:394:3 |
| beam_search | total | 0 | 0 | 8 | 0 | src/overrule/beam_search.mbt:366:3 |
| brute_force_ate | n | 0 | 1 | 8 | 0, 1 | src/tests/propensity_score_matching.mbt:22:3 |
| build_cpdag | count | 0 | 1 | 8 | 0, 1 | src/cm/pc.mbt:570:3 |
| chars_to_string | i | -1 | 63 | 243 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/equation_parser.mbt:532:3-534:4 |
| choose_weighted | i | 0 | 0 | 3 | 0 | src/datasets/random_graph.mbt:644:3-649:4 |
| chosen_count | flag | -1 | 1 | 6 | -1, 0, 1 | src/refuters/dummy_outcome.mbt:727:3-731:4 |
| civil_from_days | d | 1 | 31 | 5 | 31, 1, 2, 3, 6 | src/datasets/sales.mbt:410:3 |
| civil_from_days | m | 1 | 12 | 5 | 12, 1 | src/datasets/sales.mbt:411:3 |
| civil_from_days | y | 1969 | 1969 | 5 | 1969 | src/datasets/sales.mbt:407:3 |
| civil_from_days | z | 719467 | 719473 | 5 | 719467, 719468, 719469, 719470, 719473 | src/datasets/sales.mbt:403:3 |
| complement_of | row | -1 | 1 | 12 | -1, 0, 1 | src/gcm/auto_selection.mbt:571:3-575:4 |
| count_value | count | 0 | 991 | 3968 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/divergence.mbt:415:3 |
| d_separated | <ret> | 0 | 1 | 8 | true, false | src/graph/d_separation.mbt:16:5-112:2 |
| days_from_civil | y | -2 | -2 | 8 | -2 | src/datasets/sales.mbt:391:3 |
| dgp_argsort | index | 0 | 2 | 6 | 0, 1, 2 | src/datasets/dgp.mbt:451:3-453:4 |
| dgp_rows_of | index | 0 | 0 | 3 | 0 | src/datasets/dgp.mbt:433:3-437:4 |
| dot_handle_name | j | -1 | 0 | 16 | -1, 0 | src/graph/dot.mbt:142:3 |
| dot_starts_with | i | 0 | 0 | 3 | 0 | src/graph/dot.mbt:348:3 |
| fixture_columns | i | 0 | 49 | 50 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/utils/cit_test.mbt:21:3-28:4 |
| flip_values | value | 0 | 0 | 4 | 0 | src/refuters/refuters.mbt:953:3-959:4 |
| forest_grow | <ret> | 0 | 7 | 8 | 0, 1, 2, 3, 4, 5, 6, 7 | src/refuters/dummy_outcome_models.mbt:204:1-260:2 |
| forest_grow | index | 0 | 7 | 808 | 0, 1, 2, 3, 4, 5, 6, 7 | src/refuters/dummy_outcome_models.mbt:214:3 |
| forest_mean | <ret> | 0 | 0 | 2 | 0 | src/refuters/dummy_outcome_models.mbt:360:1-369:2 |
| forest_mean | total | 0 | 0 | 7 | 0 | src/refuters/dummy_outcome_models.mbt:364:3 |
| indices_between | i | -1 | 64 | 3640 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/independence.mbt:579:3 |
| is_accepted | <ret> | 0 | 1 | 8 | false, true | src/tests/assess_overlap_refuter.mbt:107:1-114:2 |
| is_discrete | <ret> | 0 | 1 | 4 | true, false | src/gcm/util_general.mbt:219:5-226:2 |
| is_discrete | value | 0 | 1.5 | 6 | 0, 1.5 | src/gcm/util_general.mbt:220:3-224:4 |
| k_folds_split | end | -1 | 0 | 56 | -1, 0 | src/gcm/independence.mbt:542:5 |
| kendall_tau | <ret> | 0 | 0 | 8 | 0 | src/utils/distributions.mbt:235:5-274:2 |
| kernel_based | runs | 1 | 1 | 8 | 1 | src/gcm/kernel.mbt:54:3 |
| kernel_constant | _ | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/gcm/kernel_test.mbt:59:3-61:4 |
| kfold_splits | stop | -29 | 0 | 221 | -1, -2, -3, -4, -5, -6, -7, -8, -9, -10, -11,... | src/gcm/divergence.mbt:579:5 |
| level_count | <ret> | 0 | 2 | 4 | 0, 2, 1 | src/do_samplers/propensity_score.mbt:445:1-453:2 |
| level_count | count | 0 | 2 | 11 | 0, 1, 2 | src/do_samplers/propensity_score.mbt:446:3 |
| level_index | <ret> | 0 | 0 | 8 | 0 | src/do_samplers/propensity_score.mbt:457:1-469:2 |
| linear_values | row | 0 | 4 | 9 | 0, 1, 2, 3, 4 | src/datasets/random_graph.mbt:708:3-715:4 |
| logistic_fit | iter | 0 | 0 | 8 | 0 | src/utils/linalg.mbt:416:3 |
| mask_of_all | <ret> | -2147483648 | 31 | 5 | -2147483648, 0, 1, 3, 31 | src/gcm/shapley.mbt:849:1-851:2 |
| masked_mean | count | 0 | 1 | 11 | 0, 1 | src/datasets/datasets_test.mbt:46:3 |
| mean_of_range | sum | 0 | 0 | 120 | 0 | src/gcm/stats.mbt:610:3 |
| meek_orient | <ret> | 0 | 0 | 8 | false | src/cm/pc.mbt:496:1-550:2 |
| meek_orient | count | 0 | 0 | 8 | 0 | src/cm/pc.mbt:502:3 |
| nearest_rows | last | -2 | -1 | 2 | -2, -1 | src/estimators/distance_matching.mbt:141:7 |
| nearest_score | pos | 0 | 0 | 8 | 0 | src/estimators/propensity_score.mbt:297:3 |
| network_dot | <ret> | 0 | 0 | 7 | 0 | src/refuters/dummy_outcome_network.mbt:346:1-352:2 |
| network_dot | total | 0 | 0 | 3142 | 0 | src/refuters/dummy_outcome_network.mbt:347:3 |
| numbered_labels | i | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/graph/operations.mbt:45:3-47:4 |
| partial_r2 | square | 0 | 1 | 8 | 0, 1 | src/refuters/linear_sensitivity.mbt:508:3 |
| pc_skeleton | level | 0 | 1 | 14 | 0, 1 | src/cm/pc.mbt:369:3 |
| r2_score | residual | 0 | 2.25 | 7 | 0, 2.25 | src/gcm/model_evaluation.mbt:1770:3 |
| roc_auc | negatives | 0 | 64 | 264 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/overrule/boolean_rule.mbt:614:3 |
| roc_auc | positives | 0 | 0 | 8 | 0 | src/overrule/boolean_rule.mbt:613:3 |
| same_values | <ret> | 0 | 1 | 8 | true, false | src/datasets/datasets_test.mbt:15:1-27:2 |
| select_rows | index | -1 | 1 | 6 | -1, 0, 1 | src/gcm/independence.mbt:591:3-593:4 |
| shapley_fixture | _ | 0 | 99 | 1816 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/shapley_test.mbt:38:3-44:4 |
| shuffle_indices | i | 0 | 4 | 22 | 0, 1, 2, 3, 4 | src/gcm/auto_selection.mbt:589:3-591:4 |
| shuffled_labels | n | 0 | 3 | 4 | 0, 1, 3, 2 | src/gcm/independence_test.mbt:260:3 |
| simplify_change | i | 0 | 3 | 32 | 0, 1, 2, 3 | src/gcm/distribution_change_robust.mbt:836:5 |
| strength_of | <ret> | 1 | 1 | 5 | 1 | src/refuters/linear_sensitivity.mbt:566:1-575:2 |
| svm_fit | iteration | 0 | 0 | 8 | 0 | src/refuters/dummy_outcome_svm.mbt:198:3 |
| svm_predict | total | 0 | 0 | 1 | 0 | src/refuters/dummy_outcome_svm.mbt:387:5 |
| tree_counts | index | -1 | -1 | 3 | -1 | src/gcm/decision_tree.mbt:319:3-322:4 |
| tree_encode | found | 0 | 1 | 13 | false, true | src/gcm/decision_tree.mbt:177:5 |
| tree_encode | index | 0 | 0 | 13 | 0 | src/gcm/decision_tree.mbt:176:5 |
| trimmed_chars | end | 0 | 64 | 8 | 0, 3, 16, 64 | src/timeseries/temporal_readers.mbt:308:3 |
| unit_change_sum | i | 0 | 0 | 4 | 0 | src/gcm/unit_change_test.mbt:71:3-73:4 |
| upper_bound | <ret> | 0 | 1 | 8 | 0, 1 | src/gcm/uncertainty.mbt:291:1-303:2 |
| validate_pd | count | 0 | 2 | 8 | 0, 1, 2 | src/gcm/falsify.mbt:849:3 |
| whatif_centered | i | 0 | 2 | 6 | 0, 1, 2 | src/gcm/whatif_test.mbt:150:3-152:4 |
| FisherZ::check | eps | 1 | 1 | 8 | 1 | src/cm/independence.mbt:133:3 |
| Matrix::matvec_t | s | 0 | 0 | 120 | 0 | src/utils/matrix.mbt:189:5 |
| NumpyRandom::new | i | 1 | 500 | 2500 | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 | src/utils/numpy_random.mbt:84:3-89:4 |
| anomaly_uniforms | _ | 0 | 999 | 6008 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/anomaly_test.mbt:41:3-43:4 |
| arrays_close | <ret> | 0 | 1 | 8 | true, false | src/utils/glm_test.mbt:69:1-79:2 |
| beam_search | degree | 0 | 0 | 8 | 0 | src/overrule/beam_search.mbt:395:3 |
| bubble_match | index | -1 | 7 | 19 | -1, 0, 1, 2, 3, 4, 5, 6, 7 | src/estimators/distance_matching.mbt:174:3 |
| centered_text | left | 0 | 46 | 18 | 41, 46, 0, 1, 2 | src/gcm/falsify.mbt:1676:3 |
| chosen_count | <ret> | 0 | 2 | 4 | 0, 1, 2 | src/refuters/dummy_outcome.mbt:725:1-733:2 |
| chosen_count | count | 0 | 2 | 8 | 0, 1, 2 | src/refuters/dummy_outcome.mbt:726:3 |
| civil_from_days | mp | 9 | 10 | 5 | 9, 10 | src/datasets/sales.mbt:409:3 |
| combinations | count | 0 | 1 | 8 | 0, 1 | src/identifiers/identify.mbt:1049:3 |
| combinations | index | 0 | 1 | 3 | 0, 1 | src/identifiers/identify.mbt:1054:3 |
| compare_rows | <ret> | -1 | -1 | 1 | -1 | src/gcm/util_general.mbt:72:1-89:2 |
| compute_alphas | sum | 0 | 0 | 8 | 0 | src/gcm/distribution_change_robust.mbt:763:3 |
| conditional_mi | row | 0 | 2 | 5 | 0, 1, 2 | src/utils/cit.mbt:167:3-169:4 |
| count_events | <ret> | 64 | 64 | 1 | 64 | src/datasets/datasets_test.mbt:292:1-303:2 |
| count_events | count | 0 | 64 | 65 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/datasets/datasets_test.mbt:294:3 |
| est_theta | variance | 0 | 0 | 8 | 0 | src/gcm/distribution_change_robust.mbt:398:3 |
| fdr_bh_adjust | rank | -1 | -1 | 4 | -1 | src/gcm/validation.mbt:350:3 |
| fitting_repeated | _ | 0 | 4 | 9 | 0, 1, 2, 3, 4 | src/gcm/fitting_sampling_test.mbt:53:3-55:4 |
| forest_bootstrap | _ | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/refuters/dummy_outcome_models.mbt:158:3-160:4 |
| geometric_median | _ | 0 | 0 | 2 | 0 | src/gcm/util_general.mbt:172:3-211:4 |
| initial_means | best | 0 | 0 | 293 | 0 | src/gcm/density_estimators.mbt:660:5 |
| irls_fit | converged | 0 | 0 | 8 | false | src/utils/glm.mbt:173:3 |
| is_connected | <ret> | 1 | 1 | 1 | true | src/graph/operations.mbt:253:5-271:2 |
| jacobi_eigen | total | 0 | 0 | 31 | 0 | src/utils/linalg.mbt:144:3 |
| kendall_tau | ties_x | 0 | 0 | 8 | 0 | src/utils/distributions.mbt:242:3 |
| kendall_tau | ties_y | 0 | 0 | 8 | 0 | src/utils/distributions.mbt:243:3 |
| labels_of_rows | row | -1 | 1 | 12 | -1, 0, 1 | src/gcm/fitting_sampling.mbt:272:3-276:4 |
| literal_count | held | -1 | 1 | 7 | -1, 0, 1 | src/overrule/boolean_rule.mbt:97:3-101:4 |
| logistic_predict | e | 0 | 0 | 116 | 0 | src/utils/linalg.mbt:500:5 |
| marginal_fixture | _ | 0 | 199 | 1600 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/stats_test.mbt:271:3-277:4 |
| mixed_design | label | -2 | 1.5 | 12 | 0, 1.5, -2 | src/gcm/divergence_test.mbt:221:3-227:4 |
| ml_max_error | <ret> | 0 | 0 | 4 | 0 | src/gcm/ml_test.mbt:29:1-41:2 |
| ml_max_error | worst | 0 | 0 | 8 | 0 | src/gcm/ml_test.mbt:33:3 |
| network_sizes | size | -1 | 1 | 16 | -1, 0, 1 | src/refuters/dummy_outcome_network.mbt:74:3-76:4 |
| parse_digits | <ret> | 0 | 0 | 1 | 0 | src/timeseries/temporal_readers.mbt:295:1-301:2 |
| parse_digits | value | 0 | 0 | 4 | 0 | src/timeseries/temporal_readers.mbt:296:3 |
| parse_gml | position | 0 | 1 | 8 | 0, 1 | src/graph/gml.mbt:31:3 |
| pearson_corr | <ret> | 0 | 0 | 8 | 0 | src/utils/distributions.mbt:194:5-216:2 |
| pearson_corr | sum_x | 0 | 0 | 16 | 0 | src/utils/distributions.mbt:202:3 |
| pearson_corr | sum_y | 0 | 0 | 16 | 0 | src/utils/distributions.mbt:203:3 |
| permute_values | row | -2 | 1.5 | 12 | 0, 1.5, -2 | src/refuters/refuters.mbt:731:3-733:4 |
| placebo_constant | _ | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/refuters/refuters.mbt:662:3-664:4 |
| poisson_draw | <ret> | 0 | 64 | 4 | 0, 63, 64 | src/datasets/sales.mbt:343:1-378:2 |
| rbf_kernel | squared | 0 | 0 | 451 | 0 | src/gcm/independence.mbt:515:7 |
| resampled_effect | _ | 0 | 0 | 3 | 0 | src/tests/gcm.mbt:99:3-103:4 |
| resampled_effect | n | 0 | 1 | 8 | 0, 1 | src/tests/gcm.mbt:96:3 |
| rows_of_matrix | row | -1 | 1 | 6 | -1, 0, 1 | src/gcm/fitting_sampling.mbt:248:3-252:4 |
| sales_dataset | rows | 0 | 5 | 16 | 0, 1, 2, 5 | src/datasets/sales.mbt:134:3 |
| shuffled_indices | i | 0 | 4 | 17 | 0, 1, 2, 3, 4 | src/gcm/distribution_change.mbt:325:3-327:4 |
| squared_distance | j | 0 | 0 | 3 | 0 | src/gcm/ml.mbt:1327:3-1333:4 |
| stratified_folds | _ | 0 | 2 | 88 | 0, 1, 2 | src/gcm/distribution_change_robust.mbt:1007:3-1009:4 |
| stratified_folds | i | 0 | 2 | 72 | 0, 1, 2 | src/gcm/distribution_change_robust.mbt:1013:3-1029:4 |
| stratified_folds | j | 0 | 2 | 32 | 0, 1, 2 | src/gcm/distribution_change_robust.mbt:1023:5-1027:6 |
| stratified_folds | n | 0 | 3 | 28 | 0, 1, 3, 2 | src/gcm/distribution_change_robust.mbt:976:3 |
| tokenize_gml | start | 4 | 64 | 12 | 4, 16, 64 | src/graph/gml.mbt:216:7 |
| tree_zero_counts | _ | 0 | 4 | 17 | 0, 1, 2, 3, 4 | src/gcm/decision_tree.mbt:330:3-332:4 |
| upper_bound | middle | 0 | 0 | 4 | 0 | src/gcm/uncertainty.mbt:295:5 |
| values_of_rows | row | -1 | 1 | 12 | -1, 0, 1 | src/gcm/fitting_sampling.mbt:260:3-264:4 |
| visual_frame | index | 0 | 181 | 364 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tests/interpreters.mbt:20:3-34:4 |
| visual_frame | state | 42 | 42 | 2 | 42 | src/tests/interpreters.mbt:19:3 |
| whatif_ace_noise | _ | 0 | 999 | 11932 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/whatif_test.mbt:179:3-181:4 |
| whatif_ace_noise | i | 0 | 995 | 7968 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/whatif_test.mbt:183:3-185:4 |
| whatif_treatment | i | 0 | 999 | 5000 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/whatif_test.mbt:139:3-141:4 |
| Matrix::from_rows | n | 0 | 3 | 4 | 0, 1, 3, 2 | src/utils/matrix.mbt:36:3 |
| Random::shuffle | tmp | -2 | 1.5 | 3 | -2, 1.5, 0 | src/utils/random.mbt:115:5 |
| anomaly_argmax | best | 0 | 0 | 5 | 0 | src/gcm/anomaly_attribution_test.mbt:521:3 |
| binary_column | value | -2 | 1.5 | 12 | 0, 1.5, -2 | src/datasets/random_graph.mbt:663:3-666:4 |
| blocking_flow | <ret> | -1.5 | 1024 | 4 | 0, 1, -1.5, 1024 | src/identifiers/efficient_backdoor.mbt:755:1-784:2 |
| brute_force_ate | row | 0 | 0 | 263 | 0 | src/tests/propensity_score_matching.mbt:46:3-57:4 |
| centered_text | right | 1 | 46 | 18 | 41, 46, 1, 3 | src/gcm/falsify.mbt:1677:3 |
| centered_text | total | -4 | 92 | 23 | 82, 92, -1, 0, 1, 2, 5, -4, -3, -2 | src/gcm/falsify.mbt:1672:3 |
| civil_from_days | doe | 135079 | 135085 | 5 | 135079, 135080, 135081, 135082, 135085 | src/datasets/sales.mbt:405:3 |
| civil_from_days | doy | 305 | 311 | 5 | 305, 306, 307, 308, 311 | src/datasets/sales.mbt:408:3 |
| civil_from_days | era | 4 | 4 | 5 | 4 | src/datasets/sales.mbt:404:3 |
| civil_from_days | yoe | 369 | 369 | 5 | 369 | src/datasets/sales.mbt:406:3 |
| compare_names | <ret> | -1 | -1 | 3 | -1 | src/graph/causal_graph_test.mbt:70:1-89:2 |
| compute_alphas | last | -2 | -2 | 8 | -2 | src/gcm/distribution_change_robust.mbt:761:3 |
| concat_scores | value | -2 | 1.5 | 12 | 0, 1.5, -2 | src/gcm/distribution_change_robust.mbt:955:3-957:4 |
| conditional_mi | rows | 0 | 3 | 4 | 0, 1, 3 | src/utils/cit.mbt:166:3 |
| covariance_matrix | i | 0 | 2 | 6 | 0, 1, 2 | src/utils/cit.mbt:266:3-272:4 |
| covariance_matrix | j | 0 | 2 | 10 | 0, 1, 2 | src/utils/cit.mbt:267:5-271:6 |
| covariance_matrix | n | 0 | 3 | 12 | 0, 1, 3, 2 | src/utils/cit.mbt:260:3 |
| days_from_civil | doe | 145609 | 145641 | 8 | 145609, 145610, 145611, 145612, 145615, 14563... | src/datasets/sales.mbt:396:3 |
| days_from_civil | doy | 243 | 275 | 8 | 243, 244, 245, 246, 249, 273, 274, 275 | src/datasets/sales.mbt:395:3 |
| days_from_civil | era | -1 | -1 | 8 | -1 | src/datasets/sales.mbt:392:3 |
| days_from_civil | yoe | 398 | 398 | 8 | 398 | src/datasets/sales.mbt:393:3 |
| dgp_column_is | <ret> | 0 | 0 | 8 | false | src/datasets/dgp_test.mbt:46:1-61:2 |
| do_operator_frame | i | 0 | 59 | 60 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tests/estimators.mbt:68:3-75:4 |
| dot_read_quoted | end | 0 | 64 | 258 | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 | src/graph/dot.mbt:171:3 |
| encode_labels | index | 0 | 0 | 6 | 0 | src/gcm/model_evaluation.mbt:1945:5 |
| evaluate_equation | _ | 0 | 4 | 820 | 0, 1, 2, 3, 4 | src/gcm/equation_parser.mbt:830:7-832:8 |
| evalue_to_smd | <ret> | 0 | 0 | 4 | 0 | src/refuters/evalue.mbt:597:1-599:2 |
| falsify_factorial | i | 1 | 1 | 3 | 1 | src/gcm/falsify.mbt:1203:3-1209:4 |
| falsify_table | width | 105 | 105 | 9 | 105 | src/gcm/falsify.mbt:1611:3 |
| find_c_components | i | 0 | 1 | 3 | 0, 1 | src/graph/operations.mbt:188:3-201:4 |
| find_c_components | j | 1 | 2 | 4 | 1, 2 | src/graph/operations.mbt:189:5-200:6 |
| first_indices | limit | -1 | 1 | 8 | -1, 0, 1 | src/gcm/independence.mbt:563:3 |
| forest_best_split | n | 0 | 1 | 8 | 0, 1 | src/refuters/dummy_outcome_models.mbt:274:3 |
| has_estimator | <ret> | 0 | 1 | 4 | false, true | src/refuters/dummy_outcome.mbt:205:1-216:2 |
| index_of_name | <ret> | -1 | 0 | 8 | -1, 0 | src/overrule/assess_overlap.mbt:9:1-16:2 |
| influence_normals | _ | 0 | 299 | 900 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/influence_test.mbt:71:3-73:4 |
| interpreter_frame | i | 0 | 59 | 60 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/interpreters/textual_test.mbt:16:3-23:4 |
| is_name_start | <ret> | 0 | 0 | 4 | false | src/gcm/equation_parser.mbt:514:1-516:2 |
| is_original_order | i | 0 | 1 | 4 | 0, 1 | src/gcm/falsify.mbt:1276:3-1280:4 |
| k_folds_split | start | 0 | 0 | 56 | 0 | src/gcm/independence.mbt:541:5 |
| kappa_classes | value | 0 | 1.5 | 87 | 0, 1.5 | src/refuters/kappa_inference.mbt:259:5 |
| largest_index | <ret> | -1 | 1 | 4 | 0, -1, 1 | src/gcm/distribution_change_robust.mbt:852:1-857:2 |
| linear_dataset | rows | 0 | 5 | 72 | 0, 1, 2, 5 | src/datasets/datasets.mbt:799:3 |
| literal_count | count | 0 | 2 | 20 | 0, 1, 2 | src/overrule/boolean_rule.mbt:96:3 |
| nearest_score | <ret> | -1 | -1 | 8 | -1 | src/estimators/propensity_score.mbt:279:1-317:2 |
| nearest_score | above | -1 | -1 | 8 | -1 | src/estimators/propensity_score.mbt:299:3 |
| nearest_score | below | -1 | -1 | 8 | -1 | src/estimators/propensity_score.mbt:298:3 |
| normal_ppf_acklam | q | -0.5 | 0 | 5 | 0, -0.5 | src/utils/stats.mbt:287:5 |
| normal_ppf_acklam | r | 0 | 0.25 | 5 | 0, 0.25 | src/utils/stats.mbt:288:5 |
| notebook_gcm_data | i | 0 | 498 | 499 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tests/notebooks.mbt:54:3-59:4 |
| notebook_iv_frame | _ | 0 | 284 | 285 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tests/notebook_cases.mbt:465:3-477:4 |
| pc_skeleton | removed | 0 | 1 | 16 | true, false | src/cm/pc.mbt:370:3 |
| pearson_corr | mean_x | 0 | 0 | 12 | 0 | src/utils/distributions.mbt:199:3 |
| pearson_corr | mean_y | 0 | 0 | 10 | 0 | src/utils/distributions.mbt:200:3 |
| r2_score | difference | -1.5 | 0 | 3 | 0, -1.5 | src/gcm/model_evaluation.mbt:1773:5 |
| relabel_nodes | index | -1 | 1 | 12 | -1, 0, 1 | src/gcm/falsify.mbt:1301:3-1303:4 |
| sample_event_days | _ | 0 | 4 | 18 | 0, 1, 2, 3, 4 | src/datasets/sales.mbt:305:3-307:4 |
| sample_event_days | i | 0 | 4 | 18 | 0, 1, 2, 3, 4 | src/datasets/sales.mbt:311:3-313:4 |
| sample_event_days | k | 0 | 64 | 1048 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/datasets/sales.mbt:314:3 |
| select_labels | index | -1 | 1 | 12 | -1, 0, 1 | src/gcm/model_evaluation.mbt:1910:3-1912:4 |
| select_values | index | -1 | 1 | 12 | -1, 0, 1 | src/gcm/model_evaluation.mbt:1897:3-1899:4 |
| selected_rows | index | -1 | 1 | 6 | -1, 0, 1 | src/gcm/feature_relevance.mbt:319:3-321:4 |
| selection_k_folds | i | 0 | 63 | 384 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/auto_selection.mbt:390:5-392:6 |
| shift_values | source | -1 | 1 | 192 | 1, 0, -1 | src/timeseries/temporal_shift.mbt:180:5 |
| simple_iv_dataset | i | 0 | 5 | 153 | 0, 1, 2, 3, 4, 5 | src/datasets/datasets.mbt:1216:3 |
| sort_distribution | _ | 0 | 2 | 6 | 0, 1, 2 | src/gcm/anomaly.mbt:872:3-874:4 |
| sort_performances | i | 1 | 3 | 7 | 1, 2, 3 | src/gcm/auto_selection.mbt:647:3 |
| sort_performances | j | -1 | 1 | 7 | 0, -1, 1 | src/gcm/auto_selection.mbt:650:5 |
| sorted_labels | label | -1 | 1 | 18 | -1, 0, 1 | src/interpreters/propensity_balance.mbt:164:3-168:4 |
| spearman_corr | <ret> | 0 | 0 | 8 | 0 | src/utils/distributions.mbt:223:5-228:2 |
| tokenize_equation | i | 0 | 64 | 92 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/equation_parser.mbt:628:3 |
| train_classifiers | i | 0 | 2 | 12 | 0, 1, 2 | src/gcm/distribution_change_robust.mbt:671:3-674:4 |
| tree_distinct | <ret> | 0 | 1 | 4 | 0, 1 | src/gcm/decision_tree.mbt:358:1-366:2 |
| tree_distinct | count | -1 | 1 | 6 | -1, 0, 1 | src/gcm/decision_tree.mbt:360:3-364:4 |
| trimmed_chars | start | 0 | 64 | 174 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/timeseries/temporal_readers.mbt:307:3 |
| validate_cm | n_tests | 0 | 0 | 4 | 0 | src/gcm/falsify.mbt:978:3 |
| NumpyRandom::twist | i | 0 | 128 | 129 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/utils/numpy_random.mbt:348:3 |
| Random::next_gamma | d | 0.6666666666666667 | 0.6666666666666667 | 4 | 0.6666666666666667 | src/utils/random.mbt:88:3 |
| anomaly_argmax | <ret> | 0 | 0 | 5 | 0 | src/gcm/anomaly_attribution_test.mbt:520:1-528:2 |
| anomaly_largest | best | -9.999999999999998e+307 | -9.999999999999998e+307 | 4 | -9.999999999999998e+307 | src/gcm/anomaly_test.mbt:148:3 |
| anomaly_scaled | value | 0 | 0 | 4 | 0 | src/gcm/anomaly_test.mbt:61:3-63:4 |
| anomaly_sum_of | <ret> | 0 | 0 | 8 | 0 | src/gcm/anomaly_attribution_test.mbt:121:1-130:2 |
| anomaly_sum_of | total | 0 | 0 | 8 | 0 | src/gcm/anomaly_attribution_test.mbt:125:3 |
| at_the_high_trials | _ | 0 | 9 | 10 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 | src/utils/numpy_random_test.mbt:99:3-101:4 |
| auto_linear_labels | i | 0 | 119 | 480 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/auto_test.mbt:524:3-535:4 |
| auto_linear_labels | j | 0 | 4 | 2400 | 0, 1, 2, 3, 4 | src/gcm/auto_test.mbt:526:5-528:6 |
| auto_linear_target | i | 0 | 119 | 480 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/auto_test.mbt:485:3-491:4 |
| auto_linear_target | j | 0 | 4 | 2400 | 0, 1, 2, 3, 4 | src/gcm/auto_test.mbt:487:5-489:6 |
| auto_missing_frame | _ | 0 | 199 | 200 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/auto_test.mbt:71:3-90:4 |
| brute_force_ate | best | 0 | 0 | 432 | 0 | src/tests/propensity_score_matching.mbt:34:5 |
| categorical_sample | _ | 0 | 221 | 231 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/divergence_test.mbt:99:3-111:4 |
| centred_covariance | i | 0 | 2 | 14 | 0, 1, 2 | src/utils/cit.mbt:292:3-294:4 |
| centred_covariance | n | 0 | 3 | 18 | 1, 3, 2, 0 | src/utils/cit.mbt:287:3 |
| centred_covariance | s | 0 | 0 | 5 | 0 | src/utils/cit.mbt:291:3 |
| civil_from_days | year | 1969 | 1970 | 5 | 1969, 1970 | src/datasets/sales.mbt:412:3 |
| class_index_of | <ret> | 0 | 0 | 4 | 0 | src/gcm/feature_relevance.mbt:349:1-356:2 |
| column_matches | <ret> | 0 | 0 | 8 | false | src/datasets/datasets_test.mbt:404:1-422:2 |
| compare_string | <ret> | -1 | -1 | 3 | -1 | src/overrule/beam_search.mbt:240:1-259:2 |
| complete_columns | row | 0 | 0 | 2 | 0 | src/utils/cit.mbt:215:5-220:6 |
| conjunction_key | held | -1 | 1 | 646 | -1, 0, 1 | src/overrule/beam_search.mbt:185:3-187:4 |
| convert_column | value | -2 | 1.5 | 6 | 0, 1.5, -2 | src/datasets/random_graph.mbt:681:7-683:8 |
| discrete_ate | control | 0 | 0 | 1 | 0 | src/do_samplers/do_samplers_test.mbt:108:3 |
| discrete_ate | treated | 0 | 0 | 1 | 0 | src/do_samplers/do_samplers_test.mbt:106:3 |
| dot_read_quoted | next | 0 | 64 | 17 | 3, 16, 64, 0, 1, 2, 6 | src/graph/dot.mbt:176:3 |
| empirical_crps | <ret> | 0 | 0 | 4 | 0 | src/gcm/model_evaluation.mbt:1854:1-1877:2 |
| empirical_crps | value | 0 | 0 | 4 | 0 | src/gcm/model_evaluation.mbt:1859:3-1861:4 |
| equal_score_groups | i | 0 | 845 | 68 | 0, 65, 130, 195, 260, 325, 390, 455, 520, 585... | src/estimators/propensity_score.mbt:258:3 |
| equal_score_groups | j | 0 | 854 | 3424 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/estimators/propensity_score.mbt:260:5 |
| equal_score_groups | m | 0 | 1 | 8 | 0, 1 | src/estimators/propensity_score.mbt:256:3 |
| evaluation_normals | _ | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/gcm/model_evaluation_test.mbt:48:3-50:4 |
| exponential_sample | _ | 0 | 399 | 409 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/divergence_test.mbt:80:3-84:4 |
| has_self_cycle | <ret> | 0 | 0 | 1 | false | src/plotting/networkx.mbt:71:5-80:2 |
| icc_of | _destructured | 0 | 0 | 4 | 0 | src/gcm/intrinsic_influence_test.mbt:235:5 |
| index_of_class | <ret> | -1 | 0 | 8 | -1, 0 | src/gcm/ml.mbt:1065:1-1072:2 |
| index_of_value | <ret> | -1 | 0 | 8 | -1, 0 | src/overrule/types.mbt:109:1-116:2 |
| is_binary_text | <ret> | 0 | 1 | 4 | true, false | src/refuters/graph_refuter.mbt:447:1-454:2 |
| is_categorical | <ret> | 0 | 0 | 1 | false | src/gcm/encoding.mbt:23:5-34:2 |
| is_dot_keyword | <ret> | 0 | 0 | 4 | false | src/graph/dot.mbt:91:1-98:2 |
| jacobi_eigen | epsilon | 2.220446049250313 | 2.220446049250313 | 31 | 2.220446049250313 | src/utils/linalg.mbt:143:3 |
| kfold_splits | current | -28 | 0 | 244 | 0, -1, -2, -3, -4, -5, -6, -7, -8, -9, -10, -11 | src/gcm/divergence.mbt:577:3 |
| knn_neighbour_rows | n | 0 | 0 | 8 | 0 | src/gcm/ml.mbt:1234:3 |
| log_loss | probability | 2.2204460492503136e-16 | 2.2204460492503136e-16 | 4 | 2.2204460492503136e-16 | src/gcm/auto_selection.mbt:461:7 |
| mean_squared_error | i | 0 | 0 | 4 | 0 | src/gcm/model_evaluation.mbt:1743:3-1746:4 |
| mixture_distance | sum | 0 | 0 | 8 | 0 | src/gcm/mixture.mbt:429:3 |
| noise_index_of | <ret> | 0 | 0 | 4 | 0 | src/gcm/noise_test.mbt:76:1-83:2 |
| normal_density | <ret> | 0 | 0 | 4 | 0 | src/do_samplers/propensity_score.mbt:305:1-311:2 |
| permutation_orders | i | -3 | 4 | 122 | -3, -2, 0, -1, 1, 2, 3, 4 | src/gcm/falsify.mbt:1228:5 |
| permutation_orders | j | 1 | 4 | 84 | 1, 4, 3, 2 | src/gcm/falsify.mbt:1235:7 |
| placebo_categories | _ | 0 | 4 | 9 | 0, 1, 2, 3, 4 | src/refuters/refuters.mbt:677:3-683:4 |
| poisson_draw | product | 1 | 1 | 1 | 1 | src/datasets/sales.mbt:350:5 |
| predictions_of | value | -1.5 | 1024 | 184 | 0, 1, -1.5, 1024 | src/gcm/stats.mbt:557:5 |
| propensity_overlap | n | 0 | 1 | 8 | 0, 1 | src/overrule/analyzer.mbt:367:3 |
| read_gml_block | depth | 0 | 64 | 1486 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/graph/gml.mbt:113:3 |
| read_gml_block | index | -1 | 65 | 272 | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 | src/graph/gml.mbt:112:3 |
| read_gml_block | token | -1 | -1 | 2 | -1 | src/graph/gml.mbt:115:5 |
| sales_dataset | change | 1 | 1 | 18 | 1 | src/datasets/sales.mbt:230:7 |
| sales_dataset | demand | 1 | 1 | 18 | 1 | src/datasets/sales.mbt:229:7 |
| select_matrix_rows | i | 0 | 2 | 6 | 0, 1, 2 | src/gcm/distribution_change_robust.mbt:894:3-898:4 |
| select_rows | position | -1 | 1 | 12 | -1, 0, 1 | src/overrule/beam_search.mbt:318:3-320:4 |
| shuffle_indices_of | i | -1 | 4 | 58 | -1, 0, 2, 1, 4, 3 | src/gcm/auto_selection.mbt:606:3 |
| shuffle_indices_of | n | 0 | 5 | 42 | 0, 1, 3, 2, 5 | src/gcm/auto_selection.mbt:605:3 |
| take_values | position | -1 | 1 | 12 | -1, 0, 1 | src/overrule/beam_search.mbt:331:3-333:4 |
| total_variance | total | 0 | 0 | 1 | 0 | src/data_transformers/reducer_test.mbt:188:3 |
| unit_change_linear | j | 0 | 2 | 12 | 0, 1, 2 | src/gcm/unit_change.mbt:53:3-61:4 |
| validate_lmc | n_tests | 0 | 0 | 8 | 0 | src/gcm/falsify.mbt:794:3 |
| validate_tpa | n_tests | 0 | 0 | 8 | 0 | src/gcm/falsify.mbt:1014:3 |
| whatif_simple_data | i | 0 | 284 | 568 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/whatif_test.mbt:84:3-92:4 |
| whatif_simple_data | r | 0 | 7 | 568 | 0, 1, 2, 3, 4, 5, 6, 7 | src/gcm/whatif_test.mbt:85:5 |
| Matrix::take_rows | row | -1 | 0 | 158 | -1, 0 | src/utils/matrix.mbt:124:5 |
| add_lagged_edges | head | 0 | 1 | 8 | 0, 1 | src/timeseries/temporal_shift.mbt:135:3 |
| add_white_noise | value | 0 | 0 | 4 | 0 | src/refuters/dummy_outcome.mbt:907:3-909:4 |
| adjusted_difference | n | 0 | 0 | 8 | 0 | src/interpreters/propensity_balance.mbt:120:3 |
| anomaly_row_sum | <ret> | 0 | 0 | 5 | 0 | src/gcm/anomaly_attribution_test.mbt:532:1-538:2 |
| anomaly_row_sum | total | 0 | 0 | 5 | 0 | src/gcm/anomaly_attribution_test.mbt:533:3 |
| anomaly_squared | value | -2 | 1.5 | 6 | 0, 1.5, -2 | src/gcm/anomaly_attribution_test.mbt:299:3-301:4 |
| auto_ml_labels_of | row | -1 | 1 | 12 | -1, 0, 1 | src/gcm/ml_autogluon_test.mbt:113:3-115:4 |
| auto_ml_values_of | row | -1 | 1 | 12 | -1, 0, 1 | src/gcm/ml_autogluon_test.mbt:100:3-102:4 |
| auto_num_strata | found | 0 | 1 | 33 | false, true | src/estimators/propensity_score.mbt:472:3 |
| binary_dataset | effect | 5 | 5 | 8 | 5 | src/do_samplers/do_samplers_test.mbt:77:3 |
| book_same_names | <ret> | 0 | 1 | 8 | true, false | src/tests/book_test.mbt:60:1-70:2 |
| boolean_buckets | value | -2 | 1.5 | 6 | 0, 1.5, -2 | src/refuters/dummy_outcome.mbt:606:3-608:4 |
| choose_weighted | <ret> | -6 | -5 | 4 | -6, -5 | src/datasets/random_graph.mbt:638:1-651:2 |
| cms_same_result | <ret> | 0 | 1 | 8 | true, false | src/gcm/confidence_intervals_cms_test.mbt:138:1-148:2 |
| combinations | position | -1 | 0 | 5 | 0, -1 | src/identifiers/identify.mbt:1061:5-1063:6 |
| complete_columns | rows | 0 | 1 | 3 | 0, 1 | src/utils/cit.mbt:207:3-211:4 |
| cost_of | newly_covered | 0 | 0 | 8 | 0 | src/overrule/boolean_rule.mbt:560:3 |
| count_indicator | <ret> | 0 | 1 | 8 | 0, 1 | src/gcm/distribution_change_robust.mbt:929:1-937:2 |
| count_indicator | count | 0 | 1 | 41 | 0, 1 | src/gcm/distribution_change_robust.mbt:930:3 |
| count_indicator | entry | 0 | 0 | 4 | 0 | src/gcm/distribution_change_robust.mbt:931:3-935:4 |
| covariance_matrix | sum | 0 | 0 | 30 | 0 | src/data_transformers/reducer.mbt:250:7 |
| covariate_matrix | rows | 0 | 0 | 19 | 0 | src/refuters/dummy_outcome_network.mbt:175:3 |
| days_from_civil | <ret> | -719956 | -719924 | 8 | -719956, -719955, -719954, -719953, -719950, ... | src/datasets/sales.mbt:390:1-398:2 |
| distinct_values | value | -2 | 1.5 | 6 | 0, 1.5, -2 | src/overrule/types.mbt:98:3-102:4 |
| dot_attribute_block | i | 0 | 6 | 9 | 0, 1, 2, 3, 6 | src/graph/dot.mbt:205:3 |
| dot_chars_to_string | i | -1 | 63 | 259 | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 | src/graph/dot.mbt:379:3-381:4 |
| dot_handle_name | <ret> | -1 | -1 | 8 | -1 | src/graph/dot.mbt:136:1-165:2 |
| dot_read_quoted | start | 0 | 6 | 17 | 1, 0, 2, 3, 6 | src/graph/dot.mbt:170:3 |
| dot_starts_with | <ret> | 0 | 1 | 8 | true, false | src/graph/dot.mbt:340:1-356:2 |
| draw_subset_size | size | 1 | 1 | 25 | 1 | src/gcm/shapley.mbt:670:3 |
| effect_modifier_key | i | 0 | 64 | 473 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/estimators/conditional.mbt:180:3 |
| empirical_crps | spread | 0 | 0 | 4 | 0 | src/gcm/model_evaluation.mbt:1863:3 |
| evaluation_rows | index | -1 | 1 | 6 | -1, 0, 1 | src/gcm/model_evaluation.mbt:1920:3-1922:4 |
| falsify_factorial | out | 1 | 1 | 13 | 1 | src/gcm/falsify.mbt:1202:3 |
| fit_one_versus_rest | k | 0 | 0 | 6 | 0 | src/gcm/ml.mbt:734:3-757:4 |
| fitting_linear_data | i | 0 | 239 | 240 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/fitting_sampling_test.mbt:66:3-70:4 |
| forest_best_split | row | -1 | -1 | 4 | -1 | src/refuters/dummy_outcome_models.mbt:277:3-281:4 |
| glm_link_derivative | m | -2 | 1.5 | 6 | 0, 1.5, -2 | src/utils/glm.mbt:99:3-105:4 |
| gml_chars_to_string | i | -1 | 63 | 157 | 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15 | src/graph/gml.mbt:278:3-280:4 |
| graph_refuter_frame | i | 0 | 59 | 60 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tests/causal_model_graph_test.mbt:524:3-534:4 |
| has_categorical | <ret> | 0 | 0 | 1 | false | src/gcm/encoding.mbt:41:5-48:2 |
| holds_graph_bracket | i | 0 | 0 | 8 | 0 | src/causal_model.mbt:228:3 |
| icc_sign_labels | value | -2 | 1.5 | 6 | 0, 1.5, -2 | src/gcm/intrinsic_influence_test.mbt:182:3-188:4 |
| indices_between | limit | -1 | 0 | 8 | -1, 0 | src/gcm/independence.mbt:578:3 |
| kappa_from_flips | ones | 0 | 0 | 8 | 0 | src/refuters/kappa_inference.mbt:134:3 |
| kappa_list_near | <ret> | 0 | 1 | 8 | true, false | src/tests/kappa_inference.mbt:76:1-90:2 |
| kendall_tau | ties_both | 0 | 0 | 8 | 0 | src/utils/distributions.mbt:244:3 |
| kmeans_labels | changed | 0 | 0 | 11 | false | src/gcm/mixture.mbt:259:5 |
| knn_neighbour_rows | hi | 0 | 0 | 8 | 0 | src/gcm/ml.mbt:1242:3 |
| knn_neighbour_rows | lo | 0 | 0 | 16 | 0 | src/gcm/ml.mbt:1241:3 |
| largest_layer | largest | 0 | 0 | 4 | 0 | src/plotting/networkx.mbt:402:3 |
| mat_determinant | <ret> | 0 | 0 | 1 | 0 | src/utils/linalg.mbt:75:5-122:2 |
| mixed_design | category | 0 | 0 | 6 | 0 | src/gcm/divergence_test.mbt:223:5-225:6 |
| network_max_abs | <ret> | 0 | 0 | 1 | 0 | src/refuters/dummy_outcome_network.mbt:429:1-438:2 |
| network_max_abs | value | -2 | 1.5 | 6 | 0, 1.5, -2 | src/refuters/dummy_outcome_network.mbt:431:3-436:4 |
| noise_model_call | open | -1 | -1 | 4 | -1 | src/gcm/equation_parser.mbt:232:3 |
| number_of_class | <ret> | 0 | 1 | 8 | 0, 1 | src/gcm/auto_linear_relationship.mbt:367:1-375:2 |
| number_of_class | count | 0 | 1 | 12 | 0, 1 | src/gcm/auto_linear_relationship.mbt:368:3 |
| sample_event_days | tmp | 0 | 4 | 18 | 0, 1, 2, 3, 4 | src/datasets/sales.mbt:317:5 |
| scm_constant_column | _ | 0 | 4 | 9 | 0, 1, 2, 3, 4 | src/tests/gcm_scm.mbt:192:3-194:4 |
| search_cumulative | low | 0 | 32 | 136 | 0, 32 | src/do_samplers/samplers.mbt:111:3 |
| shift_discrete | source | -1 | 1 | 192 | 1, 0, -1 | src/timeseries/temporal_shift.mbt:199:5 |
| simple_ordered_tree | i | 0 | 4 | 26 | 0, 1, 2, 3, 4 | src/datasets/random_graph.mbt:201:3-203:4 |
| simplify_change | value | -1 | 1 | 18 | -1, 0, 1 | src/gcm/distribution_change_robust.mbt:838:7 |
| sorted_p_values | value | -2 | 1.5 | 22 | 0, 1.5, -2 | src/gcm/stats.mbt:583:3-587:4 |
| stats_normal_column | _ | 0 | 199 | 4008 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/stats_test.mbt:79:3-81:4 |
| strip_parentheses | end | 0 | 64 | 8 | 0, 3, 16, 64 | src/timeseries/temporal_readers.mbt:347:3 |
| swap_first_row | target | -1 | 1 | 8 | -1, 1 | src/tests/glm.mbt:54:3 |
| tree_best_split | total | 0 | 0 | 16 | 0 | src/gcm/decision_tree.mbt:261:3 |
| uncertainty_normals | _ | 0 | 4 | 12 | 0, 1, 2, 3, 4 | src/gcm/uncertainty_test.mbt:46:3-48:4 |
| unit_change_normals | _ | 0 | 99 | 1408 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/unit_change_test.mbt:48:3-50:4 |
| whatif_count_of | <ret> | 0 | 1 | 8 | 0, 1 | src/gcm/whatif_test.mbt:258:1-266:2 |
| whatif_count_of | count | 0 | 1 | 12 | 0, 1 | src/gcm/whatif_test.mbt:259:3 |
| Matrix::from_columns | n | 0 | 3 | 4 | 0, 1, 3 | src/utils/matrix.mbt:62:3 |
| Matrix::from_columns | p | 0 | 3 | 4 | 0, 1, 3, 2 | src/utils/matrix.mbt:61:3 |
| Matrix::from_rows | cols | 0 | 3 | 4 | 0, 1, 3 | src/utils/matrix.mbt:37:3 |
| NumpyRandom::new | mixed | 0 | 5 | 5 | 0, 1, 2, 5 | src/utils/numpy_random.mbt:86:5 |
| Random::next_int | <ret> | 0 | 0 | 2 | 0 | src/utils/random.mbt:40:5-45:2 |
| apply_to_numbers | value | -2 | 1.5 | 12 | 0, 1.5, -2 | src/gcm/intervention.mbt:89:3-95:4 |
| auto_has_message | <ret> | 0 | 0 | 4 | false | src/gcm/auto_test.mbt:714:1-724:2 |
| auto_selection_frame | j | 0 | 4 | 20 | 0, 1, 2, 3, 4 | src/gcm/auto_test.mbt:566:3-570:4 |
| auto_selection_graph | j | 0 | 4 | 5 | 0, 1, 2, 3, 4 | src/gcm/auto_test.mbt:581:3-583:4 |
| catboost_same_values | i | 0 | 0 | 1 | 0 | src/gcm/catboost_encoder_test.mbt:56:3-60:4 |
| collect_combinations | i | -1 | 78 | 4970 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/cm/pc.mbt:349:3 |
| complete_columns | index | -1 | 1 | 25 | -1, 0, 1 | src/utils/cit.mbt:213:3-224:4 |
| cost_of | negative_cover | 0 | 0 | 8 | 0 | src/overrule/boolean_rule.mbt:544:3 |
| cost_of | positive_cover | 0 | 0 | 8 | 0 | src/overrule/boolean_rule.mbt:566:3 |
| draw_subset_size | <ret> | 1 | 1 | 4 | 1 | src/gcm/shapley.mbt:664:1-679:2 |
| evalue_threshold | value | 0 | 1 | 20 | 0, 1 | src/refuters/evalue.mbt:579:3 |
| geometric_median | total | 0 | 0 | 2 | 0 | src/gcm/util_general.mbt:177:5 |
| icc_categorical_data | _ | 0 | 999 | 1000 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/intrinsic_influence_test.mbt:106:3-108:4 |
| icc_categorical_data | i | 0 | 994 | 995 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/intrinsic_influence_test.mbt:110:3-112:4 |
| index_of_feature | <ret> | 0 | 0 | 4 | 0 | src/refuters/linear_sensitivity.mbt:579:1-590:2 |
| influence_scaled | value | 0 | 0 | 4 | 0 | src/gcm/influence_test.mbt:97:3-99:4 |
| interpretation_frame | i | 0 | 59 | 120 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tests/causal_model.mbt:32:3-39:4 |
| is_binary_column | <ret> | 0 | 1 | 4 | false, true | src/refuters/refuters.mbt:915:1-925:2 |
| is_binary_column | value | 0 | 1.5 | 4 | 0, 1.5 | src/refuters/refuters.mbt:919:3-923:4 |
| kappa_from_flips | zeros | 0 | 0 | 8 | 0 | src/refuters/kappa_inference.mbt:133:3 |
| kendall_tau | concordant | 0 | 0 | 8 | 0 | src/utils/distributions.mbt:240:3 |
| kendall_tau | discordant | 0 | 0 | 8 | 0 | src/utils/distributions.mbt:241:3 |
| kernel_product_sum | sum | 0 | 0 | 1 | 0 | src/gcm/kernel.mbt:510:3 |
| kfold_splits | fold_size | -1 | 1 | 6 | 1, -1, 0 | src/gcm/divergence.mbt:574:3 |
| kfold_splits | remainder | -1 | 0 | 6 | 0, -1 | src/gcm/divergence.mbt:575:3 |
| logistic_fit | converged | 0 | 0 | 8 | false | src/utils/linalg.mbt:415:3 |
| network_forward | fan_in | -1 | -1 | 32 | -1 | src/refuters/dummy_outcome_network.mbt:202:5 |
| network_initial | fan_in | -1 | 0 | 31 | -1, 0 | src/refuters/dummy_outcome_network.mbt:149:5 |
| noise_features_frame | j | 0 | 2 | 6 | 0, 1, 2 | src/gcm/intrinsic_influence.mbt:575:3-577:4 |
| pearson_corr | numerator | 0 | 0 | 16 | 0 | src/utils/distributions.mbt:201:3 |
| permutation_orders | low | 1 | 4 | 99 | 1, 4, 3, 2 | src/gcm/falsify.mbt:1243:7 |
| permutation_orders | tmp | 0 | 3 | 65 | 0, 3, 2, 1 | src/gcm/falsify.mbt:1239:7 |
| permute_categories | row | -2 | 1.5 | 12 | 0, 1.5, -2 | src/refuters/refuters.mbt:718:3-720:4 |
| powered_distance | <ret> | 0 | 0 | 8 | 0 | src/estimators/distance_matching.mbt:58:1-77:2 |
| powered_distance | total | 0 | 0 | 41 | 0 | src/estimators/distance_matching.mbt:65:3 |
| print_expression | first | 1 | 1 | 9 | true | src/identifiers/id_identifier.mbt:152:3 |
| resampled_design | index | -1 | 1 | 12 | -1, 0, 1 | src/tests/gcm.mbt:77:3-79:4 |
| residual_differences | n | 0 | 1 | 8 | 0, 1 | src/gcm/causal_mechanisms.mbt:1066:3-1070:4 |
| robustness_value | <ret> | 0 | 0 | 8 | 0 | src/refuters/linear_sensitivity.mbt:520:1-545:2 |
| rows_between | remaining | -1 | 5 | 46 | -1, 0, 1, 2, 5, 4, 3 | src/gcm/intrinsic_influence.mbt:657:3 |
| sample_event_days | take | -1 | 0 | 8 | 0, -1 | src/datasets/sales.mbt:308:3 |
| search_cumulative | high | -1 | 63 | 136 | 63, 31, -1, 0 | src/do_samplers/samplers.mbt:112:3 |
| selected_columns | index | -1 | 1 | 16 | -1, 0, 1 | src/utils/cit.mbt:194:3-196:4 |
| selection_k_folds | size | 0 | 1 | 576 | 0, 1 | src/gcm/auto_selection.mbt:388:5 |
| shuffle_indices_of | tmp | -1 | 4 | 16 | 2, 1, 4, 3, 0, -1 | src/gcm/auto_selection.mbt:609:5 |
| silhouette_score | <ret> | 0 | 0 | 4 | 0 | src/gcm/mixture.mbt:319:1-383:2 |
| silhouette_score | total | 0 | 0 | 10 | 0 | src/gcm/mixture.mbt:329:3 |
| simple_iv_dataset | beta | 10 | 10 | 24 | 10 | src/datasets/datasets.mbt:1209:3 |
| simple_iv_dataset | rows | 0 | 5 | 24 | 0, 1, 2, 5 | src/datasets/datasets.mbt:1208:3 |
| squared_distance | <ret> | 0 | 0 | 8 | 0 | src/gcm/ml.mbt:1321:1-1335:2 |
| squared_distance | total | 0 | 0 | 23 | 0 | src/gcm/ml.mbt:1326:3 |
| stratified_folds | folds | -1 | 2 | 36 | 2, -1 | src/gcm/distribution_change_robust.mbt:984:7 |
| stratified_folds | share | -0.0009775171065493646 | 1 | 3 | 1, 0.4, -0.0009775171065493646 | src/gcm/distribution_change_robust.mbt:981:5 |
| string_level_index | low | 0 | 0 | 8 | 0 | src/do_samplers/propensity_score.mbt:474:3 |
| train_regressions | last | -2 | -2 | 8 | -2 | src/gcm/distribution_change_robust.mbt:628:3 |
| tree_distinct | distinct | 0 | 1 | 13 | 0, 1 | src/gcm/decision_tree.mbt:359:3 |
| weight_of_subset | <ret> | -1.5 | 1024 | 4 | 0, 1, -1.5, 1024 | src/gcm/shapley.mbt:581:1-595:2 |
| whatif_discrete_data | _ | 0 | 999 | 3982 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/whatif_test.mbt:333:3-335:4 |
| DataFrame::group_by | idx | 0 | 0 | 256 | 0 | src/api/data_frame.mbt:517:3-520:4 |
| NumpyRandom::twist | last | 623 | 623 | 1 | 623 | src/utils/numpy_random.mbt:367:3 |
| RulesetEstimator::fit | n | 0 | 0 | 8 | 0 | src/overrule/ruleset.mbt:81:3 |
| adjustment_registry | set | -1 | -1 | 260 | -1 | src/identifiers/identify.mbt:674:3-681:4 |
| anomaly_range_samples | i | 0 | 19 | 20 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/anomaly_test.mbt:181:3-183:4 |
| anomaly_tenth_samples | i | 0 | 19 | 20 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/anomaly_test.mbt:192:3-194:4 |
| anomaly_uniforms_five | _ | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/gcm/anomaly_attribution_test.mbt:309:3-311:4 |
| approximate_mode | needed | -1 | 5 | 24 | -1, 0, 1, 2, 5 | src/gcm/auto_linear_relationship.mbt:300:3 |
| auto_multiclass_frame | _ | 0 | 99 | 200 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/auto_test.mbt:1758:3-1769:4 |
| auto_multiclass_frame | i | 0 | 99 | 200 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/auto_test.mbt:1771:3-1791:4 |
| auto_multiclass_graph | j | 0 | 3 | 4 | 0, 1, 2, 3 | src/gcm/auto_test.mbt:1739:3-1741:4 |
| auto_statistics_frame | _ | 0 | 166 | 668 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/auto_test.mbt:1640:3-1651:4 |
| brute_force_ate | atc_sum | 0 | 0 | 8 | 0 | src/tests/propensity_score_matching.mbt:45:3 |
| brute_force_ate | att_sum | 0 | 0 | 9 | 0 | src/tests/propensity_score_matching.mbt:32:3 |
| check_convergence | <ret> | 1 | 1 | 8 | true | src/gcm/shapley.mbt:806:1-823:2 |
| connected_through | <ret> | 1 | 1 | 8 | true | src/identifiers/efficient_backdoor.mbt:397:1-431:2 |
| covariance_matrix | value | 0 | 0 | 5 | 0 | src/utils/cit.mbt:268:7 |
| data_covers_graph | <ret> | 1 | 1 | 1 | true | src/gcm/falsify.mbt:1749:5-1759:2 |
| days_from_civil | shifted | 8 | 9 | 8 | 8, 9 | src/datasets/sales.mbt:394:3 |
| dot_read_identifier | end | -1 | 5 | 12 | -1, 0, 1, 2, 5 | src/graph/dot.mbt:187:3 |
| empirical_crps | distance | 0 | 0 | 4 | 0 | src/gcm/model_evaluation.mbt:1858:3 |
| estimate_variance | <ret> | 0 | 0 | 1 | 0 | src/gcm/uncertainty.mbt:51:5-65:2 |
| evaluation_labels | value | -2 | 1.5 | 6 | 0, 1.5, -2 | src/gcm/model_evaluation_test.mbt:92:3-98:4 |
| evaluation_offset | value | 0 | 0 | 4 | 0 | src/gcm/model_evaluation_test.mbt:68:3-70:4 |
| evaluation_scaled | value | 0 | 0 | 4 | 0 | src/gcm/model_evaluation_test.mbt:58:3-60:4 |
| evalue_rr | null_interval | 0 | 0 | 80 | false | src/refuters/evalue.mbt:423:3 |
| fdr_bonferroni_adjust | m | 0 | 1 | 23 | 0, 1 | src/gcm/validation.mbt:394:3 |
| forest_best_split | total | 0 | 0 | 8 | 0 | src/refuters/dummy_outcome_models.mbt:275:3 |
| has_directed_path | <ret> | 0 | 1 | 8 | true, false | src/graph/d_separation.mbt:254:5-272:2 |
| identify_frontdoor | size | 1 | 65 | 520 | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 | src/identifiers/identify.mbt:417:3 |
| is_dot_name_start | <ret> | 0 | 0 | 4 | false | src/graph/dot.mbt:258:1-260:2 |
| is_original_order | <ret> | 0 | 1 | 4 | true, false | src/gcm/falsify.mbt:1275:1-1282:2 |
| is_word_character | <ret> | 0 | 0 | 4 | false | src/gcm/equation_parser.mbt:506:1-510:2 |
| knn_neighbour_rows | done | 0 | 1 | 32 | false, true | src/gcm/ml.mbt:1253:3 |
| knn_neighbour_rows | left | -1 | -1 | 8 | -1 | src/gcm/ml.mbt:1251:3 |
| mechanism_change_test | i | 0 | 1 | 12 | 0, 1 | src/gcm/distribution_change.mbt:277:3-280:4 |
| network_direction | count | 0 | 1 | 8 | 0, 1 | src/refuters/dummy_outcome_network.mbt:388:3 |
| network_direction | index | 0 | 0 | 60 | 0 | src/refuters/dummy_outcome_network.mbt:392:5 |
| network_initial | fan_out | -1 | 0 | 24 | 0, -1 | src/refuters/dummy_outcome_network.mbt:150:5 |
| network_max_abs | largest | 0 | 0 | 4 | 0 | src/refuters/dummy_outcome_network.mbt:430:3 |
| normal_ppf_acklam | <ret> | -3.2133581245873453 | -3.2133581245873453 | 3 | -3.2133581245873453 | src/utils/stats.mbt:263:1-303:2 |
| normal_ppf_acklam | value | -3.2133581245873453 | 0 | 5 | 0, -3.2133581245873453 | src/utils/stats.mbt:289:5-293:75 |
| permutation_orders | high | 1 | 4 | 99 | 1, 4, 3, 2 | src/gcm/falsify.mbt:1244:7 |
| permute_features | column | -1 | 1 | 460 | -1, 0, 1 | src/gcm/stats.mbt:248:5-253:6 |
| quantile_is_valid | <ret> | 0 | 1 | 4 | false, true | src/gcm/stats.mbt:619:1-621:2 |
| search_cumulative | <ret> | 0 | 0 | 8 | 0 | src/do_samplers/samplers.mbt:110:1-122:2 |
| select_array_values | row | -1 | 1 | 12 | -1, 0, 1 | src/gcm/distribution_change_robust.mbt:909:3-911:4 |
| state_key | _destructured | 0 | 1 | 2 | false, true | src/identifiers/identify.mbt:625:3 |
| string_level_index | high | -1 | 0 | 8 | -1, 0 | src/do_samplers/propensity_score.mbt:475:3 |
| strip_parentheses | start | 0 | 0 | 8 | 0 | src/timeseries/temporal_readers.mbt:346:3 |
| tokenize_equation | start | 8 | 64 | 6 | 8, 16, 64 | src/gcm/equation_parser.mbt:655:7 |
| unadjusted_difference | n | 0 | 1 | 8 | 0, 1 | src/interpreters/propensity_balance.mbt:81:3 |
| unit_change_nonlinear | j | 0 | 2 | 12 | 0, 1, 2 | src/gcm/unit_change.mbt:142:3-144:4 |
| wfx_categorical_frame | i | 0 | 153 | 307 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tests/gcm_whatif.mbt:239:3-256:4 |
| NumpyRandom::randint | rng | 1 | 4 | 2 | 1, 4 | src/utils/numpy_random.mbt:277:3 |
| OverlapAnalyzer::fit | row | 0 | 0 | 6990 | 0 | src/overrule/analyzer.mbt:227:3-229:4 |
| Random::next_gamma | value | 0 | 0 | 4 | 0 | src/utils/random.mbt:90:3 |
| apply_meek_rules | changed | 0 | 1 | 24 | true, false | src/cm/pc.mbt:474:3 |
| auto_linear_labels | value | 0 | 0 | 480 | 0 | src/gcm/auto_test.mbt:525:5 |
| auto_linear_target | value | 0 | 0 | 480 | 0 | src/gcm/auto_test.mbt:486:5 |
| auto_non_linear_labels | i | 0 | 119 | 480 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/auto_test.mbt:548:3-554:4 |
| auto_non_linear_target | i | 0 | 119 | 480 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/auto_test.mbt:500:3-506:4 |
| auto_non_linear_target | j | 0 | 4 | 2400 | 0, 1, 2, 3, 4 | src/gcm/auto_test.mbt:502:5-504:6 |
| centred_covariance | <ret> | 0 | 0 | 8 | 0 | src/utils/cit.mbt:281:1-296:2 |
| contains_component | <ret> | 0 | 0 | 8 | false | src/identifiers/id_identifier.mbt:337:1-347:2 |
| correlation_matrix | count | 0 | 3 | 4 | 0, 1, 3, 2 | src/cm/graph_learner.mbt:92:3 |
| correlation_matrix | value | 1 | 1 | 1588 | 1 | src/cm/graph_learner.mbt:98:7 |
| cost_of | background_cover | 0 | 0 | 8 | 0 | src/overrule/boolean_rule.mbt:552:3 |
| discrete_probabilities | i | 0 | 10 | 121 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 | src/datasets/random_graph.mbt:627:3-629:4 |
| discrete_sample_column | _ | 0 | 4 | 16 | 0, 1, 2, 3, 4 | src/datasets/random_graph.mbt:609:3-611:4 |
| distance_between | squared | 0 | 0 | 120 | 0 | src/gcm/divergence.mbt:537:3 |
| efficient_same_set | <ret> | 0 | 1 | 8 | true, false | src/identifiers/efficient_backdoor_test.mbt:37:1-47:2 |
| fdr_bh_adjust | reject_max | -1 | 0 | 8 | -1, 0 | src/gcm/validation.mbt:332:3 |
| forest_best_split | best_k | -1 | -1 | 8 | -1 | src/refuters/dummy_outcome_models.mbt:286:3 |
| geometric_median | squared | 0 | 0 | 28 | 0 | src/gcm/util_general.mbt:179:7 |
| is_boolean_treatment | one | 0 | 0 | 4 | false | src/refuters/dummy_outcome.mbt:585:3 |
| is_valid_frontdoor | <ret> | 0 | 0 | 8 | false | src/identifiers/identify.mbt:433:1-465:2 |
| kernel_rit_statistic | sum | 0 | 0 | 14 | 0 | src/gcm/kernel.mbt:907:3 |
| kernel_select_rows | index | -1 | 1 | 6 | -1, 0, 1 | src/gcm/kernel.mbt:632:3-634:4 |
| knn_neighbour_rows | count | -1 | 0 | 8 | -1, 0 | src/gcm/ml.mbt:1235:3 |
| knn_neighbour_rows | right | 0 | 0 | 8 | 0 | src/gcm/ml.mbt:1252:3 |
| kth_distance_in_column | n | 0 | 1 | 8 | 0, 1 | src/gcm/divergence.mbt:480:3 |
| mean_of_column_range | sum | 0 | 0 | 8 | 0 | src/gcm/stats.mbt:600:3 |
| mean_squared_error | <ret> | 0 | 0 | 4 | 0 | src/gcm/model_evaluation.mbt:1729:1-1748:2 |
| mean_squared_error | total | 0 | 2.25 | 7 | 0, 2.25 | src/gcm/model_evaluation.mbt:1742:3 |
| median_cdf_scores | sample | -2 | 1.5 | 36 | 0, 1.5, -2 | src/gcm/anomaly.mbt:312:3-319:4 |
| mediation_same_set | <ret> | 0 | 1 | 8 | true, false | src/identifiers/mediation_test.mbt:29:1-39:2 |
| merge_p_values_average | u | 1 | 1 | 2 | 1 | src/gcm/stats.mbt:68:3 |
| ml_categorical_fixture | _ | 0 | 4 | 16 | 0, 1, 2, 3, 4 | src/gcm/ml_test.mbt:56:3-58:4 |
| ml_categorical_fixture | i | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/gcm/ml_test.mbt:73:3-82:4 |
| noise_categorical_data | _ | 0 | 999 | 1332 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/noise_test.mbt:152:3-154:4 |
| noise_columns_near | <ret> | 0 | 1 | 8 | true, false | src/gcm/noise_test.mbt:58:1-72:2 |
| noise_dependent_values | j | 0 | 2 | 12 | 0, 1, 2 | src/gcm/anomaly.mbt:819:3-836:4 |
| number_of_clusters | <ret> | 0 | 2 | 4 | 0, 2, 1 | src/gcm/mixture.mbt:415:1-423:2 |
| number_of_clusters | label | -1 | 1 | 12 | -1, 0, 1 | src/gcm/mixture.mbt:417:3-421:4 |
| permutation_orders | value | 1 | 4 | 34 | 4, 3, 2, 1 | src/gcm/falsify.mbt:1246:9 |
| rank_based_scores | sample | -2 | 1.5 | 18 | 0, 1.5, -2 | src/gcm/anomaly.mbt:359:3-372:4 |
| reduced_distance | largest | 0 | 0 | 11 | 0 | src/estimators/distance_matching.mbt:93:7 |
| regression_score_of | fold | -1 | 1 | 12 | -1, 0, 1 | src/gcm/auto_selection.mbt:487:3-499:4 |
| relative_frequency | count | 0 | 2 | 8 | 0, 1, 2 | src/gcm/anomaly.mbt:698:3 |
| sample_reference | counter | -1 | 5 | 8 | -1, 0, 1, 2, 5 | src/overrule/binarizer.mbt:187:3 |
| search_cumulative | middle | 31 | 31 | 64 | 31 | src/do_samplers/samplers.mbt:114:5 |
| shapley_set_function | sum | 0 | 0 | 4 | 0 | src/gcm/shapley_test.mbt:101:3 |
| silhouette_score | counted | 0 | 0 | 10 | 0 | src/gcm/mixture.mbt:330:3 |
| sort_distribution | sample | -2 | 1.5 | 6 | 0, 1.5, -2 | src/gcm/anomaly.mbt:864:3-870:4 |
| stats_predict_with | value | 0 | 1.5 | 90 | 0, 1.5 | src/gcm/stats_test.mbt:380:5 |
| stochastic_normal_rows | _ | 0 | 4 | 9 | 0, 1, 2, 3, 4 | src/gcm/stochastic_models_test.mbt:121:3-123:4 |
| string_level_index | <ret> | 0 | 0 | 8 | 0 | src/do_samplers/propensity_score.mbt:473:1-485:2 |
| uncertainty_scaled | value | 0 | 0 | 4 | 0 | src/gcm/uncertainty_test.mbt:56:3-58:4 |
| unique_conjunctions | seen | 0 | 1 | 762 | false, true | src/overrule/beam_search.mbt:204:5 |
| unit_change_scaled | value | 0 | 0 | 4 | 0 | src/gcm/unit_change_test.mbt:58:3-60:4 |
| validate_cm | n_violations | 0 | 0 | 4 | 0 | src/gcm/falsify.mbt:977:3 |
| validate_pd | n_violations | 0 | 0 | 8 | 0 | src/gcm/falsify.mbt:861:3 |
| BooleanRule::covers | <ret> | 0 | 1 | 8 | true, false | src/overrule/boolean_rule.mbt:687:5-697:2 |
| EqParser::parse_sum | going | 0 | 1 | 2 | true, false | src/gcm/equation_parser.mbt:702:3 |
| KnnModel::predict_row | sum | 0 | 0 | 4 | 0 | src/gcm/ml.mbt:1209:3 |
| NumpyRandom::new | previous | -1 | 5 | 5 | -1, 0, 1, 2, 5 | src/utils/numpy_random.mbt:85:5 |
| RulesetEstimator::fit | dim | 0 | 0 | 8 | 0 | src/overrule/ruleset.mbt:82:3 |
| adjusted_difference | <ret> | 0 | 0 | 8 | 0 | src/interpreters/propensity_balance.mbt:115:1-158:2 |
| adjusted_difference | total | 0 | 0 | 8 | 0 | src/interpreters/propensity_balance.mbt:122:3 |
| anomaly_total_score | count | 0 | 0 | 4 | 0 | src/gcm/anomaly_attribution_test.mbt:98:3 |
| brute_force_ate | candidate | 0 | 0 | 425 | 0 | src/tests/propensity_score_matching.mbt:36:5-42:6 |
| change_attribution_data | _ | 0 | 1995 | 2012 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/distribution_change_robust_test.mbt:72:3-74:4 |
| change_attribution_data | i | 0 | 4 | 32 | 0, 1, 2, 3, 4 | src/gcm/distribution_change_robust_test.mbt:76:3-78:4 |
| cms_bootstrap_subset | size | 0 | 0 | 8 | 0 | src/gcm/confidence_intervals_cms.mbt:95:5 |
| combine_equation_values | i | 0 | 2 | 10 | 0, 1, 2 | src/gcm/equation_parser.mbt:899:3-902:4 |
| complete_columns | complete | 0 | 1 | 20 | true, false | src/utils/cit.mbt:212:3 |
| correct_classifications | i | 0 | 2 | 12 | 0, 1, 2 | src/gcm/auto_linear_relationship.mbt:398:3-402:4 |
| covariate_matrix | features | 0 | 0 | 19 | 0 | src/refuters/dummy_outcome_network.mbt:174:3 |
| distance_matching_frame | t | 0 | 1 | 30 | 1, 0 | src/tests/distance_matching.mbt:32:5 |
| distinct_categories | found | 0 | 1 | 13 | false, true | src/refuters/refuters.mbt:697:5 |
| distribution_change_add | i | 0 | 0 | 4 | 0 | src/gcm/distribution_change_test.mbt:88:3-90:4 |
| dot_attribute_block | start | 0 | 0 | 1 | 0 | src/graph/dot.mbt:217:5 |
| dot_read_identifier | start | -1 | 5 | 8 | -1, 0, 1, 2, 5 | src/graph/dot.mbt:186:3 |
| evalue_of_estimator | index | 0 | 0 | 16 | 0 | src/refuters/evalue.mbt:328:3 |
| evalue_threshold | baseline | -1.5 | 1024 | 14 | 0, 1, -1.5, -0.6666666666666666, 1024, 0.0009... | src/refuters/evalue.mbt:580:3 |
| every_node_observed | <ret> | 0 | 0 | 4 | false | src/identifiers/identify.mbt:1088:1-1106:2 |
| forest_best_split | feature | -1 | 1 | 12 | -1, 0, 1 | src/refuters/dummy_outcome_models.mbt:288:3-319:4 |
| forest_max_features | <ret> | 1 | 2 | 5 | 1, 2 | src/refuters/dummy_outcome_models.mbt:143:1-149:2 |
| forest_max_features | count | 1 | 65 | 526 | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 | src/refuters/dummy_outcome_models.mbt:144:3 |
| forest_sorted_samples | row | -1 | -1 | 9 | -1 | src/refuters/dummy_outcome_models.mbt:343:3-345:4 |
| get_simple_ordered_tree | i | 0 | 4 | 13 | 0, 1, 2, 3, 4 | src/graph/operations.mbt:238:3-240:4 |
| holds_graph_bracket | <ret> | 0 | 0 | 8 | false | src/causal_model.mbt:226:1-246:2 |
| is_boolean_treatment | zero | 0 | 1 | 6 | false, true | src/refuters/dummy_outcome.mbt:584:3 |
| is_unknown_equation | <ret> | 0 | 0 | 8 | false | src/gcm/equation_parser.mbt:271:1-291:2 |
| kernel_mean_p_value | total | -0.5 | 1.5 | 10 | 0, 1.5, -0.5 | src/gcm/kernel_test.mbt:451:3 |
| kernel_sample_indices | tmp | 0 | 0 | 26 | 0 | src/gcm/kernel.mbt:616:5 |
| kernel_sum_of_squares | sum | 0 | 0 | 1 | 0 | src/gcm/kernel.mbt:522:3 |
| map_equation_values | value | -2 | 1.5 | 204 | 0, 1.5, -2 | src/gcm/equation_parser.mbt:885:3-887:4 |
| network_layer_count | <ret> | -1 | 2 | 4 | -1, 0, 2, 1 | src/refuters/dummy_outcome_network.mbt:83:1-85:2 |
| normal_significance | <ret> | 1 | 1 | 2 | 1 | src/refuters/refuters.mbt:221:5-236:2 |
| permutation_summary | count | 0 | 3 | 10 | 0, 1, 2, 3 | src/gcm/falsify.mbt:1882:3 |
| predictions_of_subset | all | 1 | 1 | 8 | true | src/gcm/intrinsic_influence.mbt:593:3 |
| rank_based_scores | p_value | 1 | 1 | 18 | 1 | src/gcm/anomaly.mbt:369:7 |
| regression_score_of | <ret> | 0 | 0 | 2 | 0 | src/gcm/auto_selection.mbt:478:1-504:2 |
| regression_score_of | count | 0 | 3 | 20 | 0, 1, 2, 3 | src/gcm/auto_selection.mbt:486:3 |
| regression_score_of | total | 0 | 0 | 20 | 0 | src/gcm/auto_selection.mbt:485:3 |
| remaining_literals | column | -1 | -1 | 3 | -1 | src/overrule/beam_search.mbt:276:3-293:4 |
| selection_k_folds | current | 0 | 64 | 585 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/auto_selection.mbt:386:3 |
| sort_performances | current | -1 | 1 | 3 | 0, 1, -1 | src/gcm/auto_selection.mbt:649:5 |
| test_significance | p_value | 1 | 1 | 548 | 1 | src/refuters/refuters.mbt:165:3-175:4 |
| unique_conjunctions | index | 0 | 0 | 384 | 0 | src/overrule/beam_search.mbt:231:5 |
| validate_lmc | n_violations | 0 | 0 | 8 | 0 | src/gcm/falsify.mbt:793:3 |
| validate_tpa | n_violations | 0 | 0 | 8 | 0 | src/gcm/falsify.mbt:1013:3 |
| whatif_categorical_data | _ | 0 | 1996 | 3984 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/whatif_test.mbt:278:3-280:4 |
| BooleanRule::predict | holds | 0 | 1 | 1134 | true, false | src/overrule/boolean_rule.mbt:712:7 |
| NumpyRandom::permutation | i | -2 | 4 | 18 | -2, -1, 0, 1, 2, 3, 4 | src/utils/numpy_random.mbt:304:3 |
| NumpyRandom::randint | <ret> | 0 | 0 | 3 | 0 | src/utils/numpy_random.mbt:273:5-289:2 |
| NumpyRandom::randint | found | 0 | 1 | 4 | false, true | src/utils/numpy_random.mbt:280:3 |
| auto_missing_mixed_frame | _ | 0 | 142 | 143 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/auto_test.mbt:126:3-147:4 |
| auto_ml_train_test_split | i | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/gcm/ml_autogluon_test.mbt:83:3-85:4 |
| binary_logistic_fit | lambda | 1 | 1 | 13 | 1 | src/do_samplers/propensity_score.mbt:214:3 |
| catboost_same_values | <ret> | 0 | 1 | 8 | true, false | src/gcm/catboost_encoder_test.mbt:52:1-62:2 |
| choose_weighted | cumulative | 0 | 1.5 | 23 | 0, 1.5 | src/datasets/random_graph.mbt:643:3 |
| column_distance | difference | -1024 | 2.5 | 9 | 0, -1, 1.5, -1024, 1, 2.5, -1023 | src/gcm/divergence.mbt:525:3 |
| conjunction_coverage | holds | 0 | 1 | 350 | true, false | src/overrule/boolean_rule.mbt:81:5 |
| deviations_from_mean | value | -2 | 1.5 | 6 | 0, 1.5, -2 | src/gcm/independence.mbt:405:3-407:4 |
| discrete_ate | control_count | 0 | 64 | 65 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/do_samplers/do_samplers_test.mbt:109:3 |
| discrete_ate | treated_count | 0 | 64 | 65 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/do_samplers/do_samplers_test.mbt:107:3 |
| distribution_change_four | _ | 0 | 99 | 100 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/distribution_change_test.mbt:602:3-604:4 |
| e_step | total_concentration | 0 | 0 | 15 | 0 | src/gcm/density_estimators.mbt:494:3 |
| feature_relevance_sample | _ | -1 | 5 | 32 | -1, 0, 1, 2, 5 | src/gcm/feature_relevance.mbt:62:3 |
| fitting_categorical_data | i | 0 | 239 | 240 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/fitting_sampling_test.mbt:87:3-93:4 |
| flip_with_confounder | alpha | 1 | 2047 | 24 | 1, 4, 2047 | src/refuters/add_unobserved.mbt:162:3-166:4 |
| forest_best_split | left_sum | 0 | 0 | 12 | 0 | src/refuters/dummy_outcome_models.mbt:290:5 |
| geometric_median_fixture | _ | 0 | 99 | 120 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/stats_test.mbt:295:3-297:4 |
| gml_graph_of_the_letters | i | 0 | 9 | 10 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 | src/graph/graph_readers_test.mbt:57:3-60:4 |
| graphviz_plot | max_strength | 0 | 0 | 18 | 0 | src/plotting/graphviz.mbt:82:3 |
| is_backdoor_strategy | <ret> | 0 | 0 | 4 | false | src/identifiers/identify.mbt:85:5-93:2 |
| is_boolean_treatment | <ret> | 0 | 1 | 4 | false, true | src/refuters/dummy_outcome.mbt:583:1-596:2 |
| is_boolean_treatment | value | 0 | 1.5 | 4 | 0, 1.5 | src/refuters/dummy_outcome.mbt:586:3-594:4 |
| kernel_categorical_frame | _ | 0 | 166 | 167 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/kernel_testdata.mbt:45:3-52:4 |
| kernel_determinism_frame | _ | 0 | 665 | 666 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/kernel_testdata.mbt:73:3-77:4 |
| kernel_first_p_value | <ret> | 0 | 1.5 | 3 | 0, 1.5 | src/gcm/kernel_test.mbt:106:1-108:2 |
| kth_distance_in_column | low | 0 | 0 | 8 | 0 | src/gcm/divergence.mbt:482:3 |
| maximum_flow_residual | head | 0 | 1 | 16 | 0, 1 | src/identifiers/efficient_backdoor.mbt:671:5 |
| network_weight_count | <ret> | 0 | 0 | 2 | 0 | src/refuters/dummy_outcome_network.mbt:89:1-95:2 |
| network_weight_count | count | 0 | 0 | 2106 | 0 | src/refuters/dummy_outcome_network.mbt:90:3 |
| number_of_categories | <ret> | 0 | 0 | 1 | 0 | src/gcm/catboost_encoder.mbt:265:5-274:2 |
| number_of_categories | total | 0 | 0 | 52 | 0 | src/gcm/catboost_encoder.mbt:269:3 |
| number_of_clusters | largest | -1 | 1 | 20 | -1, 0, 1 | src/gcm/mixture.mbt:416:3 |
| parse_equation_number | sign | 1 | 1 | 7 | 1 | src/gcm/equation_parser.mbt:398:3 |
| permutation_orders | running | 0 | 1 | 9 | true, false | src/gcm/falsify.mbt:1224:3 |
| permutation_summary | result | -1 | 1 | 6 | -1, 0, 1 | src/gcm/falsify.mbt:1867:3-1874:4 |
| polynomial_max_error | <ret> | 0 | 0 | 4 | 0 | src/gcm/ml_polynomial_test.mbt:31:1-43:2 |
| polynomial_max_error | worst | 0 | 0 | 8 | 0 | src/gcm/ml_polynomial_test.mbt:35:3 |
| predictions_of_subset | flag | -1 | -1 | 4 | -1 | src/gcm/intrinsic_influence.mbt:595:3-601:4 |
| predictions_of_subset | none | 0 | 1 | 12 | true, false | src/gcm/intrinsic_influence.mbt:594:3 |
| rows_without_replacement | i | 0 | 4 | 9 | 0, 1, 2, 3, 4 | src/gcm/feature_relevance.mbt:338:3-340:4 |
| run_validations | validation | -1 | 1 | 6 | -1, 0, 1 | src/gcm/falsify.mbt:1045:3-1097:4 |
| same_effect_modifier_row | i | 0 | 0 | 16 | 0 | src/estimators/conditional.mbt:166:3 |
| shapley_set_function | model | 0 | 0 | 114 | 0 | src/gcm/shapley_test.mbt:103:5 |
| shapley_values_agree | <ret> | 0 | 1 | 8 | true, false | src/gcm/shapley_test.mbt:145:1-159:2 |
| significance_simulations | i | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/tests/significance_test.mbt:21:3-23:4 |
| stratified_shuffle_split | n | 0 | 0 | 8 | 0 | src/gcm/auto_linear_relationship.mbt:244:3 |
| tree_best_split | best_score | 0 | 0 | 16 | 0 | src/gcm/decision_tree.mbt:263:3 |
| two_stage_same_names | <ret> | 0 | 1 | 8 | true, false | src/tests/two_stage_estimator.mbt:151:1-161:2 |
| unit_change_row | num_inputs | 0 | 0 | 8 | 0 | src/gcm/unit_change.mbt:281:3 |
| weighted_least_squares | sum | 0 | 0 | 459 | 0 | src/gcm/shapley.mbt:723:5 |
| KnnModel::predict_row | <ret> | 0 | 0 | 4 | 0 | src/gcm/ml.mbt:1207:1-1217:2 |
| NumpyRandom::randint | result | 0 | 0 | 2 | 0 | src/utils/numpy_random.mbt:279:3 |
| Random::next_gamma | accepted | 0 | 1 | 8 | false, true | src/utils/random.mbt:91:3 |
| auto_has_message_with | <ret> | 0 | 0 | 4 | false | src/gcm/auto_test.mbt:728:1-738:2 |
| auto_relationship_normals | _ | 0 | 997 | 998 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/auto_test.mbt:1346:3-1349:4 |
| auto_relationship_uniform | _ | 0 | 999 | 1000 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/auto_test.mbt:1333:3-1335:4 |
| bootstrap_significance | half | 0 | 1.5 | 21 | 0, 0.5, 1.5, 1 | src/refuters/refuters.mbt:198:3 |
| categorical_sample | category | -1 | 3 | 454 | -1, 0, 3 | src/gcm/divergence_test.mbt:102:5 |
| clip_propensity_score | <ret> | 0 | 1 | 8 | 0, 1 | src/estimators/propensity_score.mbt:35:1-44:2 |
| clip_propensity_score | value | -1.5 | 1 | 15 | 0, -1.5, 1 | src/estimators/propensity_score.mbt:36:3 |
| draw_subset_size | cumulative | 0 | 1.5 | 15 | 0, 1.5 | src/gcm/shapley.mbt:669:3 |
| forest_best_split | best_gain | 0 | 0 | 8 | 0 | src/refuters/dummy_outcome_models.mbt:285:3 |
| frame_row_is_complete | <ret> | 1 | 1 | 5 | true | src/api/data_frame.mbt:171:1-182:2 |
| gammaq_continued_fraction | b | -1.5 | 1027 | 20 | 1024, 1026, 1, 3, 2, 4, -0.5, 1.5, 1025, 1027... | src/utils/distributions.mbt:72:3 |
| gammaq_continued_fraction | c | 0.9999999999999993 | 1.0000000000000007 | 20 | 0.9999999999999993, 1.0000000000000007 | src/utils/distributions.mbt:73:3 |
| gammaq_continued_fraction | d | -2 | 1.0000000000000007 | 29 | 0.0009765625, 1.0000000000000007, 0.999999999... | src/utils/distributions.mbt:74:3 |
| gammaq_continued_fraction | h | -2 | 1 | 18 | 0.0009765625, 1, 0.5, -2, 0.00097560975609756... | src/utils/distributions.mbt:75:3 |
| gammaq_continued_fraction | i | 1 | 1 | 10 | 1 | src/utils/distributions.mbt:76:3 |
| icc_only_categorical_data | _ | 0 | 999 | 1000 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/intrinsic_influence_test.mbt:201:3-203:4 |
| icc_only_categorical_data | i | 0 | 994 | 995 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/intrinsic_influence_test.mbt:205:3-207:4 |
| initial_means | best_distance | -1 | -1 | 293 | -1 | src/gcm/density_estimators.mbt:661:5 |
| is_blocked | collider_blocked | 0 | 0 | 6 | false | src/graph/d_separation.mbt:207:9 |
| is_dot_name_character | <ret> | 0 | 0 | 4 | false | src/graph/dot.mbt:264:1-269:2 |
| is_probability_matrix | <ret> | 0 | 0 | 1 | false | src/gcm/divergence.mbt:28:5-42:2 |
| is_probability_vector | total | 0 | 0 | 4 | 0 | src/gcm/divergence.mbt:53:3 |
| is_probability_vector | value | -2 | 1.5 | 6 | 0, 1.5, -2 | src/gcm/divergence.mbt:54:3-56:4 |
| is_vertical_neighbour | <ret> | 0 | 0 | 8 | false | src/plotting/networkx.mbt:373:1-387:2 |
| kernel_gamma_p_value | k_appr | -0.6666666666666666 | 1 | 6 | 0, 1, -0.6666666666666666, 0.0009765625 | src/gcm/kernel.mbt:212:3 |
| kernel_mean_p_value | p_value | -2 | 1.5 | 6 | 0, 1.5, -2 | src/gcm/kernel_test.mbt:452:3-454:4 |
| kernel_sample_indices | limit | -1 | 0 | 9 | -1, 0 | src/gcm/kernel.mbt:613:3 |
| knn_distances_of_a_column | _ | 0 | 0 | 3 | 0 | src/gcm/uncertainty.mbt:384:3-386:4 |
| knn_distances_of_a_column | i | 0 | 0 | 3 | 0 | src/gcm/uncertainty.mbt:365:3-367:4 |
| knn_distances_of_a_column | n | 0 | 1 | 8 | 0, 1 | src/gcm/uncertainty.mbt:363:3 |
| kth_distance_in_column | high | 0 | 1 | 11 | 0, 1 | src/gcm/divergence.mbt:483:3 |
| kth_distance_in_column | left | -1 | -1 | 8 | -1 | src/gcm/divergence.mbt:492:3 |
| mechanism_arrays_near | <ret> | 0 | 1 | 8 | true, false | src/gcm/causal_mechanisms_test.mbt:15:1-29:2 |
| mechanism_change_test | <ret> | 1 | 1 | 5 | 1 | src/gcm/distribution_change.mbt:250:5-319:2 |
| network_weight_offset | <ret> | 0 | 0 | 4 | 0 | src/refuters/dummy_outcome_network.mbt:99:1-105:2 |
| nonlinear_set_function | size | 0 | 64 | 132 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/shapley_test.mbt:133:3 |
| notebook_do_sampler_frame | _ | 0 | 284 | 285 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tests/notebook_cases.mbt:286:3-296:4 |
| parse_equation_number | <ret> | 0 | 0 | 1 | 0 | src/gcm/equation_parser.mbt:395:1-423:2 |
| parse_equation_number | index | 0 | 129 | 477 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/equation_parser.mbt:397:3 |
| parse_equation_number | place | 1.0000000000000037e-65 | 0.1 | 195 | 0.1, 0.010000000000000002, 0.0010000000000000... | src/gcm/equation_parser.mbt:412:5 |
| parse_equation_number | value | 0 | 0 | 7 | 0 | src/gcm/equation_parser.mbt:405:3 |
| permutation_summary | p_value | 0 | 0 | 1 | 0 | src/gcm/falsify.mbt:1888:3-1892:4 |
| permute_outcome | probability | -0.75 | 512 | 6 | 0, -0.75, 512 | src/refuters/dummy_outcome.mbt:932:3 |
| polynomial_normal_columns | _ | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/gcm/ml_polynomial_test.mbt:53:3-56:4 |
| selection_k_folds | fold_size | 0 | 1 | 9 | 0, 1 | src/gcm/auto_selection.mbt:384:3 |
| selection_k_folds | remainder | -1 | 3 | 9 | 0, 1, 3, 2, -1 | src/gcm/auto_selection.mbt:385:3 |
| shapley_values_exact | others | -2 | -1 | 8 | -2, -1 | src/gcm/shapley.mbt:299:3 |
| unadjusted_difference | <ret> | 0 | 0 | 8 | 0 | src/interpreters/propensity_balance.mbt:77:1-105:2 |
| unit_change_assert_column | i | 0 | 0 | 4 | 0 | src/gcm/unit_change_test.mbt:260:3-262:4 |
| BooleanRule::predict | covered | 0 | 0 | 10 | false | src/overrule/boolean_rule.mbt:707:5 |
| auto_ml_fit_regression | found | 0 | 0 | 4 | false | src/gcm/ml_autogluon.mbt:236:3 |
| auto_ml_three_class_labels | _ | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/gcm/ml_autogluon_test.mbt:129:3-131:4 |
| auto_non_linear_target | value | 0 | 0 | 480 | 0 | src/gcm/auto_test.mbt:501:5 |
| bootstrap_significance | <ret> | 1 | 1 | 2 | 1 | src/refuters/refuters.mbt:191:5-213:2 |
| bootstrap_significance | value | -2 | 1.5 | 16 | 0, 1.5, -2 | src/refuters/refuters.mbt:199:3-205:4 |
| change_attribution_are | <ret> | 1 | 1 | 8 | true | src/gcm/distribution_change_robust_test.mbt:186:1-196:2 |
| change_of_responsibilities | i | 0 | 0 | 4 | 0 | src/gcm/density_estimators.mbt:691:3-698:4 |
| change_of_responsibilities | k | 0 | 0 | 4 | 0 | src/gcm/density_estimators.mbt:692:5-697:6 |
| check_convergence | converging | 1 | 1 | 8 | true | src/gcm/shapley.mbt:811:3 |
| classification_score_of | fold | -1 | 1 | 12 | -1, 0, 1 | src/gcm/auto_selection.mbt:521:3-541:4 |
| collect_combinations | missing | -1926 | 1 | 156 | -1, -2, -3, -4, -5, -6, -9, -14, -15, -26, -4... | src/cm/pc.mbt:348:3 |
| conditional_anomaly_scores | _ | 0 | 4 | 576 | 0, 1, 2, 3, 4 | src/gcm/anomaly.mbt:449:5-451:6 |
| discrete_probabilities | total | 0 | 0 | 11 | 0 | src/datasets/random_graph.mbt:619:3 |
| discrete_probabilities | value | -5 | 5 | 121 | -5, -4, -3, -2, -1, 0, 1, 2, 3, 4, 5 | src/datasets/random_graph.mbt:620:3-626:4 |
| evaluate_prefix_subsets | mask | 0 | 0 | 3 | 0 | src/gcm/shapley.mbt:758:5 |
| has_estimator | transformation | -1 | 0 | 3 | -1, 0 | src/refuters/dummy_outcome.mbt:206:3-214:4 |
| has_valid_causal_model | <ret> | 0 | 0 | 1 | false | src/gcm/causal_models.mbt:306:5-316:2 |
| intrinsic_causal_influence | _ | -1 | 5 | 8 | -1, 0, 1, 2, 5 | src/gcm/intrinsic_influence.mbt:265:3 |
| kernel_permutation_p_value | _ | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/gcm/kernel.mbt:886:3-895:4 |
| kernel_random_features | gamma | 1 | 1 | 21 | 1 | src/gcm/kernel.mbt:840:3 |
| kth_distance_in_column | <ret> | 0 | 0 | 4 | 0 | src/gcm/divergence.mbt:475:1-517:2 |
| kth_distance_in_column | right | 0 | 5 | 17 | 0, 1, 2, 3, 4, 5 | src/gcm/divergence.mbt:493:3 |
| kth_distance_in_column | taken | 0 | 5 | 17 | 0, 1, 2, 3, 4, 5 | src/gcm/divergence.mbt:494:3 |
| marginal_nonlinear_fixture | _ | 0 | 199 | 800 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/stats_test.mbt:327:3-333:4 |
| mean_deviation_scores | sample | -2 | 1.5 | 24 | 0, 1.5, -2 | src/gcm/anomaly.mbt:387:3-389:4 |
| mechanism_factorial_column | a | -1 | 1 | 3 | -1, 0, 1 | src/gcm/causal_mechanisms_test.mbt:52:3-57:4 |
| mechanism_factorial_column | b | -1 | 1 | 9 | -1, 0, 1 | src/gcm/causal_mechanisms_test.mbt:53:5-56:6 |
| merge_p_values_average | <ret> | 0 | 0 | 2 | 0 | src/gcm/stats.mbt:54:5-88:2 |
| mixture_squared_distance | sum | 0 | 0 | 8 | 0 | src/gcm/mixture.mbt:445:3 |
| network_weight_offset | offset | 0 | 0 | 177 | 0 | src/refuters/dummy_outcome_network.mbt:100:3 |
| nonlinear_set_function | value | 0 | 0 | 4 | 0 | src/gcm/shapley_test.mbt:132:3 |
| relative_frequency | condition | -1 | 1 | 6 | -1, 0, 1 | src/gcm/anomaly.mbt:699:3-703:4 |
| replace_keyword_and_commas | i | 0 | 64 | 1048 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/graph/dot.mbt:315:3 |
| state_propensity_score | total | 0 | 0 | 256 | 0 | src/do_samplers/propensity_score.mbt:109:5 |
| unit_change_assert_columns | i | 0 | 2 | 6 | 0, 1, 2 | src/gcm/unit_change_test.mbt:273:3-275:4 |
| variable_kinds | _destructured | -1.5 | 1024 | 8 | 0, 1, -1.5, 1024 | src/datasets/random_graph.mbt:297:3 |
| without_missing_values | value | -2 | 1.5 | 6 | 0, 1.5, -2 | src/gcm/fitting_sampling.mbt:284:3-288:4 |
| DensityEstimator::density | sum | 0 | 0 | 6 | 0 | src/gcm/density.mbt:71:5 |
| DoSampler::sample_kernel | mean | 0 | 0 | 26 | 0 | src/do_samplers/samplers.mbt:176:5 |
| EqParser::parse_product | going | 0 | 1 | 2 | true, false | src/gcm/equation_parser.mbt:721:3 |
| NumpyRandom::permutation | held | 1 | 4 | 5 | 1, 4, 3, 2 | src/utils/numpy_random.mbt:307:5 |
| Rng::three_level_category | low | -818.4000000000001 | 2 | 4 | 0.8, 0, 2, -818.4000000000001 | src/datasets/datasets.mbt:95:3 |
| auto_ml_regression_score | fold | -1 | 1 | 12 | -1, 0, 1 | src/gcm/ml_autogluon.mbt:314:3-321:4 |
| binary_logistic_fit | iteration | 0 | 1 | 34 | 0, 1 | src/do_samplers/propensity_score.mbt:219:3 |
| categorical_sample | cumulative | 0 | 0.25 | 454 | 0, 0.25 | src/gcm/divergence_test.mbt:101:5 |
| classification_score_of | <ret> | 0 | 0 | 8 | 0 | src/gcm/auto_selection.mbt:512:1-546:2 |
| classification_score_of | count | 0 | 0 | 8 | 0 | src/gcm/auto_selection.mbt:520:3 |
| classification_score_of | total | 0 | 0 | 8 | 0 | src/gcm/auto_selection.mbt:519:3 |
| combine_equation_values | other | 0 | 0 | 8 | 0 | src/gcm/equation_parser.mbt:900:5 |
| continuous_relationship | <ret> | 1 | 1 | 8 | true | src/gcm/auto_linear_relationship.mbt:58:1-85:2 |
| correct_classifications | <ret> | 0 | 1 | 8 | 0, 1 | src/gcm/auto_linear_relationship.mbt:393:1-404:2 |
| correct_classifications | count | 0 | 1 | 43 | 0, 1 | src/gcm/auto_linear_relationship.mbt:397:3 |
| decode_noise_features | feature | -1 | 1 | 6 | -1, 0, 1 | src/gcm/intrinsic_influence.mbt:208:3-229:4 |
| distance_matching_frame | index | 0 | 29 | 30 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tests/distance_matching.mbt:27:3-36:4 |
| distance_matching_frame | state | 42 | 42 | 1 | 42 | src/tests/distance_matching.mbt:26:3 |
| distribution_change_exp | value | -2 | 1.5 | 6 | 0, 1.5, -2 | src/gcm/distribution_change_test.mbt:592:3-594:4 |
| distribution_change_normals | _ | 0 | 99 | 800 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/distribution_change_test.mbt:75:3-77:4 |
| encode_noise_features | feature | -1 | 1 | 6 | -1, 0, 1 | src/gcm/intrinsic_influence.mbt:174:3-187:4 |
| estimate_entropy_kmeans | <ret> | 0 | 0 | 1 | 0 | src/gcm/uncertainty.mbt:170:5-188:2 |
| fdr_bonferroni_adjust | p_value | 0 | 0 | 4 | 0 | src/gcm/validation.mbt:401:3-409:4 |
| forest_best_split | left_square | 0 | 0 | 12 | 0 | src/refuters/dummy_outcome_models.mbt:291:5 |
| gammaq_continued_fraction | del | 1 | 1 | 10 | 1 | src/utils/distributions.mbt:89:5 |
| has_data_for_every_node | <ret> | 1 | 1 | 1 | true | src/gcm/fitting_sampling.mbt:232:5-242:2 |
| icc_entropy_attribution | <ret> | 0 | 0 | 1 | 0 | src/gcm/intrinsic_influence.mbt:89:5-95:2 |
| kernel_median_precision | <ret> | 1 | 1 | 1 | 1 | src/gcm/kernel.mbt:851:1-866:2 |
| kernel_rit_mean_p_value | total | -0.5 | 1.5 | 10 | 0, 1.5, -0.5 | src/gcm/kernel_test.mbt:776:3 |
| kernel_smallest_p_value | <ret> | -2 | 0 | 3 | 0, -2 | src/gcm/kernel_test.mbt:112:1-120:2 |
| kth_distance_in_column | middle | 0 | 0 | 3 | 0 | src/gcm/divergence.mbt:485:5 |
| kth_distance_in_column | result | 0 | 0 | 8 | 0 | src/gcm/divergence.mbt:495:3 |
| mean_squared_error | difference | -1.5 | 0 | 3 | 0, -1.5 | src/gcm/model_evaluation.mbt:1744:5 |
| merge_p_values_average | result | 1 | 1 | 4 | 1 | src/gcm/stats.mbt:71:3 |
| refute_causal_structure | index | 0 | 0 | 4 | 0 | src/gcm/validation.mbt:569:3 |
| relationship_test_size | wanted | -1 | 0 | 8 | 0, -1 | src/gcm/auto_linear_relationship.mbt:195:3 |
| sampled_subsets_and_weights | _ | 0 | 4 | 10 | 0, 1, 2, 3, 4 | src/gcm/shapley.mbt:618:3-634:4 |
| unit_change_linear | num_inputs | 0 | 3 | 8 | 0, 1, 3, 2 | src/gcm/unit_change.mbt:50:3 |
| variance_of_matching_values | n | 0 | 1 | 8 | 0, 1 | src/gcm/util_general.mbt:125:3-129:4 |
| weighted_least_squares | weight | -2 | 1.5 | 12 | 0, 1.5, -2 | src/gcm/shapley.mbt:718:3-720:4 |
| all_predecessors_changed | <ret> | 1 | 1 | 8 | true | src/datasets/random_graph.mbt:734:1-745:2 |
| auto_ml_regression_score | <ret> | 0 | 0 | 2 | 0 | src/gcm/ml_autogluon.mbt:306:1-326:2 |
| auto_ml_regression_score | count | 0 | 3 | 20 | 0, 1, 2, 3 | src/gcm/ml_autogluon.mbt:313:3 |
| auto_ml_regression_score | total | 0 | 0 | 20 | 0 | src/gcm/ml_autogluon.mbt:312:3 |
| compare_effect_modifier_rows | i | 0 | 0 | 8 | 0 | src/estimators/conditional.mbt:144:3 |
| count_nodes_vertically | largest | 0 | 0 | 4 | 0 | src/plotting/networkx.mbt:421:3 |
| distribution_change_uniforms | _ | 0 | 99 | 400 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/distribution_change_test.mbt:60:3-62:4 |
| entropy_of_probabilities | <ret> | 0 | 0 | 2 | 0 | src/gcm/uncertainty.mbt:22:1-41:2 |
| entropy_of_probabilities | total | -0.5 | 1.5 | 11 | 0, 1.5, -0.5 | src/gcm/uncertainty.mbt:23:3 |
| estimate_direct_strength | <ret> | 0 | 0 | 8 | 0 | src/gcm/influence.mbt:243:1-313:2 |
| falsify_permutation_graph_of | i | 0 | 3 | 8 | 0, 1, 2, 3 | src/gcm/falsify_test.mbt:202:3-204:4 |
| feature_relevance_first_rows | i | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/gcm/feature_relevance_test.mbt:143:3-145:4 |
| forest_best_split | best_feature | -1 | -1 | 8 | -1 | src/refuters/dummy_outcome_models.mbt:283:3 |
| forest_best_split | total_square | 0 | 0 | 8 | 0 | src/refuters/dummy_outcome_models.mbt:276:3 |
| gammaq_continued_fraction | tiny | 1.0000000000000007 | 1.0000000000000007 | 10 | 1.0000000000000007 | src/utils/distributions.mbt:71:3 |
| icc_complex_categorical_data | _ | 0 | 999 | 1000 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/intrinsic_influence_test.mbt:142:3-144:4 |
| icc_complex_categorical_data | i | 0 | 994 | 995 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/intrinsic_influence_test.mbt:146:3-148:4 |
| icc_variance_attribution | <ret> | 0 | 0 | 1 | 0 | src/gcm/intrinsic_influence.mbt:74:5-80:2 |
| initial_responsibilities | scale | 1 | 1 | 12 | 1 | src/gcm/density_estimators.mbt:617:5 |
| kernel_almost_constant_frame | i | 0 | 99 | 100 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/kernel_testdata.mbt:125:3-129:4 |
| kernel_gaussian_kernel | squared | 0 | 0 | 64 | 0 | src/gcm/kernel.mbt:294:7 |
| kernel_rit_dependent_fixture | _ | 0 | 199 | 200 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/kernel_test.mbt:869:3-874:4 |
| knn_distances_of_a_column | left | -1 | -1 | 3 | -1 | src/gcm/uncertainty.mbt:389:5 |
| median_deviation_scores | sample | -2 | 1.5 | 24 | 0, 1.5, -2 | src/gcm/anomaly.mbt:404:3-406:4 |
| mixture_squared_distance | <ret> | 0 | 0 | 8 | 0 | src/gcm/mixture.mbt:439:1-451:2 |
| polynomial_correct_count | <ret> | 0 | 0 | 8 | 0 | src/gcm/ml_polynomial_test.mbt:327:1-344:2 |
| same_effect_modifier_row | <ret> | 1 | 1 | 8 | true | src/estimators/conditional.mbt:161:1-174:2 |
| sample_text_with_replacement | _ | 0 | 4 | 9 | 0, 1, 2, 3, 4 | src/tests/estimators.mbt:166:3-168:4 |
| selection_stratified_k_folds | _ | 0 | 4 | 60 | 0, 1, 2, 3, 4 | src/gcm/auto_selection.mbt:411:3-413:4 |
| selection_stratified_k_folds | f | 0 | 4 | 60 | 0, 1, 2, 3, 4 | src/gcm/auto_selection.mbt:434:3-437:4 |
| selection_stratified_k_folds | n | 0 | 3 | 12 | 0, 1, 3, 2 | src/gcm/auto_selection.mbt:409:3 |
| symbolic_discontinuity_frame | t | 0 | 1 | 40 | 1, 0 | src/tests/symbolic_estimators.mbt:152:5 |
| uncertainty_discrete_fixture | i | 0 | 0 | 1 | 0 | src/gcm/uncertainty_test.mbt:109:3-112:4 |
| CausalGraph::all_observed | <ret> | 0 | 1 | 4 | true, false | src/graph/causal_graph.mbt:191:5-201:2 |
| DensityEstimator::density | value | -2 | 1.5 | 6 | 0, 1.5, -2 | src/gcm/density.mbt:70:3-77:4 |
| DoSampler::weighted_bootstrap | n | 0 | 1 | 8 | 0, 1 | src/do_samplers/samplers.mbt:89:3 |
| PricingInstance::compute_LB | rp0 | 0 | 0 | 8 | 0 | src/overrule/beam_search.mbt:80:3 |
| check_valid_mediation_set | <ret> | 0 | 1 | 8 | false, true | src/graph/d_separation.mbt:232:5-250:2 |
| cms_mechanism_count_query | count | 0 | 0 | 1 | 0 | src/gcm/confidence_intervals_cms_test.mbt:102:3 |
| confidence_intervals | dimensions | -1 | -1 | 8 | -1 | src/gcm/confidence_intervals.mbt:42:3 |
| discrete_level_indices | position | 0 | 2 | 6 | 0, 1, 2 | src/estimators/conditional.mbt:126:9 |
| estimate_entropy_discrete | <ret> | 0 | 0 | 1 | 0 | src/gcm/uncertainty.mbt:215:5-233:2 |
| feature_relevance_parent_data | _ | 0 | 999 | 1995 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/feature_relevance_test.mbt:190:3-192:4 |
| forest_candidate_features | count | -1 | 0 | 8 | -1, 0 | src/refuters/dummy_outcome_models.mbt:171:3-175:4 |
| has_valid_neighbour_count | <ret> | 0 | 1 | 5 | false, true | src/utils/neighbour.mbt:23:5-25:2 |
| has_valid_query_arguments | <ret> | 0 | 1 | 4 | false, true | src/gcm/whatif.mbt:199:5-204:2 |
| kernel_center_kernel_matrix | sum | 0 | 0 | 30 | 0 | src/gcm/kernel.mbt:311:5 |
| kernel_gamma_p_value | theta_appr | -1.5 | 1024 | 4 | 0, 1, -1.5, 1024 | src/gcm/kernel.mbt:213:3 |
| kernel_pseudo_inverse | max_value | 0 | 0 | 6 | 0 | src/gcm/kernel.mbt:400:3 |
| kernel_pseudo_inverse | tolerance | 0 | 0 | 6 | 0 | src/gcm/kernel.mbt:407:3 |
| kernel_rit_mean_p_value | p_value | -2 | 1.5 | 6 | 0, 1.5, -2 | src/gcm/kernel_test.mbt:777:3-779:4 |
| kernel_smallest_p_value | p_value | -2 | 1.5 | 6 | 0, 1.5, -2 | src/gcm/kernel_test.mbt:114:3-118:4 |
| knn_distances_of_a_column | right | 1 | 1 | 3 | 1 | src/gcm/uncertainty.mbt:390:5 |
| knn_distances_of_a_column | taken | 0 | 0 | 3 | 0 | src/gcm/uncertainty.mbt:391:5 |
| knn_distances_of_a_column | value | 0 | 0 | 3 | 0 | src/gcm/uncertainty.mbt:388:5 |
| marginal_nonlinear_labels | total | -0.5 | 1.5 | 10 | 0, 1.5, -0.5 | src/gcm/stats_test.mbt:346:3 |
| marginal_nonlinear_labels | value | -2 | 1.5 | 12 | 0, 1.5, -2 | src/gcm/stats_test.mbt:347:3-349:4 |
| shapley_values_of_permutation | _ | 0 | 4 | 9 | 0, 1, 2, 3, 4 | src/gcm/shapley.mbt:784:3-786:4 |
| subset_size_probabilities | total | 0 | 0 | 16 | 0 | src/gcm/shapley.mbt:645:3 |
| unit_change_linear_input_only | j | 0 | 2 | 12 | 0, 1, 2 | src/gcm/unit_change.mbt:101:3-108:4 |
| upstream_refutation_gml_graph | i | 0 | 9 | 10 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 | src/tests/causal_model_graph_test.mbt:571:3-578:4 |
| Rng::three_level_category | middle | 0.7999999999999545 | 0.8 | 4 | 0.8, 0.7999999999999998, 0.7999999999999545 | src/datasets/datasets.mbt:96:3 |
| auto_ml_fit_classification | found | 0 | 0 | 8 | false | src/gcm/ml_autogluon.mbt:277:3 |
| change_of_responsibilities | <ret> | 0 | 0 | 4 | 0 | src/gcm/density_estimators.mbt:686:1-700:2 |
| create_graph_from_csv_text | index | 0 | 65 | 185 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/timeseries/temporal_readers.mbt:25:3 |
| create_polynomial_function | power | 0 | 5 | 12 | 0, 1, 2, 3, 4, 5 | src/utils/regression.mbt:71:5 |
| cross_fitted_propensity_scores | n | 0 | 3 | 16 | 0, 1, 3, 2 | src/overrule/analyzer.mbt:386:3 |
| distribution_change_scaled | value | 0 | 0 | 4 | 0 | src/gcm/distribution_change_test.mbt:101:3-103:4 |
| entropy_of_probabilities | entropy | 0 | 0 | 2 | 0 | src/gcm/uncertainty.mbt:33:3 |
| estimate_direct_strength | average | 0 | 0 | 8 | 0 | src/gcm/influence.mbt:264:3 |
| feature_relevance_coefficients | _ | 0 | 4 | 9 | 0, 1, 2, 3, 4 | src/gcm/feature_relevance_test.mbt:102:3-104:4 |
| find_valid_adjustment_sets | <ret> | 1 | 1 | 8 | true | src/identifiers/identify.mbt:310:1-365:2 |
| find_valid_adjustment_sets | count | 0 | 0 | 8 | 0 | src/identifiers/identify.mbt:320:3 |
| find_valid_adjustment_sets | found | 0 | 1 | 520 | false, true | src/identifiers/identify.mbt:322:3 |
| forest_best_split | best_threshold | 0 | 0 | 8 | 0 | src/refuters/dummy_outcome_models.mbt:284:3 |
| kernel_rit_categorical_fixture | _ | 0 | 199 | 200 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/kernel_test.mbt:907:3-917:4 |
| kernel_rit_conditional_fixture | _ | 0 | 199 | 200 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/kernel_test.mbt:842:3-848:4 |
| kernel_rit_independent_fixture | _ | 0 | 199 | 200 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/kernel_test.mbt:889:3-892:4 |
| kernel_smallest_p_value | smallest | -2 | 1.5 | 5 | 0, -2, 1.5 | src/gcm/kernel_test.mbt:113:3 |
| observed_covariate_e_value | limit | 0 | 1 | 8 | 0, 1 | src/refuters/evalue.mbt:555:3 |
| observed_covariate_e_value | other | -1.5 | 1024 | 11 | 0, 1, -1.5, -0.6666666666666666, 1024, 0.0009... | src/refuters/evalue.mbt:556:3 |
| observed_covariate_e_value | ratio | -0.6666666666666666 | 1024 | 3 | 1, -0.6666666666666666, 1024 | src/refuters/evalue.mbt:561:3 |
| polynomial_categorical_fixture | _ | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/gcm/ml_polynomial_test.mbt:84:3-88:4 |
| polynomial_correct_count | correct | 0 | 0 | 8 | 0 | src/gcm/ml_polynomial_test.mbt:332:3 |
| sampled_subsets_and_weights | size | 1 | 1 | 10 | 1 | src/gcm/shapley.mbt:619:5 |
| unit_change_nonlinear | num_inputs | 0 | 3 | 8 | 0, 1, 3, 2 | src/gcm/unit_change.mbt:139:3 |
| FeatureBinarizer::transform | index | 0 | 0 | 20 | 0 | src/overrule/binarizer.mbt:108:9 |
| FeatureBinarizer::transform | value | -2 | 1.5 | 20 | 0, 1.5, -2 | src/overrule/binarizer.mbt:107:7-110:8 |
| NumpyRandom::bernoulli_repeated | _ | 0 | 4 | 9 | 0, 1, 2, 3, 4 | src/utils/numpy_random.mbt:239:3-241:4 |
| auto_ml_classification_score | fold | -1 | 1 | 12 | -1, 0, 1 | src/gcm/ml_autogluon.mbt:342:3-357:4 |
| auto_ml_fit_regression | best_score | 0 | 0 | 4 | 0 | src/gcm/ml_autogluon.mbt:235:3 |
| change_of_responsibilities | change | 0 | 0 | 15 | 0 | src/gcm/density_estimators.mbt:690:3 |
| create_polynomial_function | degree | 0 | 5 | 12 | 0, 1, 2, 3, 4, 5 | src/utils/regression.mbt:70:3-79:4 |
| difference_of_probabilities | <ret> | 0 | 0 | 1 | 0 | src/gcm/influence.mbt:223:1-228:2 |
| evalue_sensitivity_analyzer | index | 0 | 0 | 8 | 0 | src/refuters/evalue.mbt:240:3 |
| feature_relevance_of_parent | entry | 0 | 0 | 4 | 0 | src/gcm/feature_relevance_test.mbt:275:3-280:4 |
| fitting_categorical_data | category | 0 | 2 | 240 | 0, 1, 2 | src/gcm/fitting_sampling_test.mbt:89:5 |
| initial_responsibilities | variance | 0 | 0 | 12 | 0 | src/gcm/density_estimators.mbt:611:3 |
| kernel_euclidean_distance | squared | 0 | 0 | 32 | 0 | src/gcm/kernel.mbt:276:3 |
| mechanism_change_test | num_samples | 0 | 1 | 8 | 0, 1 | src/gcm/distribution_change.mbt:264:3-268:4 |
| noise_feature_layout | first_column | 0 | 0 | 12 | 0 | src/gcm/intrinsic_influence.mbt:127:3 |
| optimal_number_of_components | best | 0 | 0 | 2 | 0 | src/gcm/mixture.mbt:222:3 |
| rows_with_duplicated_singletons | i | 0 | 2 | 6 | 0, 1, 2 | src/gcm/auto_linear_relationship.mbt:341:3-343:4 |
| unadjusted_difference | control_sum | 0 | 0 | 200 | 0 | src/interpreters/propensity_balance.mbt:84:3 |
| unadjusted_difference | treated_sum | 0 | 0 | 72 | 0 | src/interpreters/propensity_balance.mbt:82:3 |
| FeatureBinarizer::transform | n_rows | 0 | 3 | 4 | 0, 1, 3 | src/overrule/binarizer.mbt:97:3 |
| InvertibleFunction::evaluate | value | -2 | 1.5 | 6 | 0, 1.5, -2 | src/gcm/ml.mbt:951:3-957:4 |
| auto_ml_classification_score | <ret> | 0 | 0 | 8 | 0 | src/gcm/ml_autogluon.mbt:334:1-362:2 |
| auto_ml_classification_score | count | 0 | 0 | 8 | 0 | src/gcm/ml_autogluon.mbt:341:3 |
| auto_ml_classification_score | total | 0 | 0 | 8 | 0 | src/gcm/ml_autogluon.mbt:340:3 |
| auto_ml_train_test_split | test_size | 0 | 3 | 5 | 0, 1, 3 | src/gcm/ml_autogluon_test.mbt:81:3 |
| categorical_independence_fixture | _ | 0 | 1996 | 1997 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/independence_categorical_test.mbt:47:3-49:4 |
| compare_effect_modifier_rows | <ret> | 0 | 0 | 8 | 0 | src/estimators/conditional.mbt:139:1-157:2 |
| create_graph_from_networkx_array | n | 0 | 1 | 8 | 0, 1 | src/timeseries/temporal_graph.mbt:347:3 |
| estimate_gaussian_entropy | variance | 0 | 0 | 1 | 0 | src/gcm/uncertainty.mbt:75:3 |
| is_blocked | blocked_by_conditioning | 0 | 0 | 26 | false | src/graph/d_separation.mbt:197:3 |
| kernel_permutation_p_value | smaller | 0 | 5 | 13 | 0, 1, 2, 3, 4, 5 | src/gcm/kernel.mbt:885:3 |
| knn_distances_of_a_column | distance | 0 | 0 | 3 | 0 | src/gcm/uncertainty.mbt:392:5 |
| knn_distances_of_a_column | has_left | 0 | 0 | 1 | false | src/gcm/uncertainty.mbt:394:7 |
| knn_distances_of_a_column | position | 0 | 0 | 3 | 0 | src/gcm/uncertainty.mbt:387:3-419:4 |
| optimal_number_of_components | <ret> | 1 | 1 | 1 | 1 | src/gcm/mixture.mbt:214:1-242:2 |
| optimal_number_of_components | score | 0 | 0 | 6 | 0 | src/gcm/mixture.mbt:228:5 |
| regression_based_of_matrices | limit | 0 | 5 | 18 | 0, 1, 2, 5 | src/gcm/independence.mbt:144:3 |
| shapley_values_of_permutation | mask | 0 | 0 | 42 | 0 | src/gcm/shapley.mbt:787:3 |
| sort_distribution | num_not_a_number | 0 | 3 | 10 | 0, 1, 2, 3 | src/gcm/anomaly.mbt:863:3 |
| symbolic_discontinuity_frame | index | 0 | 39 | 40 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/tests/symbolic_estimators.mbt:150:3-157:4 |
| unadjusted_difference | control_mean | 0 | 0 | 1 | 0 | src/interpreters/propensity_balance.mbt:99:3 |
| unadjusted_difference | treated_mean | 0 | 0 | 1 | 0 | src/interpreters/propensity_balance.mbt:98:3 |
| unit_change_nonlinear_input_only | j | 0 | 2 | 12 | 0, 1, 2 | src/gcm/unit_change.mbt:182:3-184:4 |
| DataFrame::has_missing_values | <ret> | 0 | 0 | 1 | false | src/api/data_frame.mbt:136:5-149:2 |
| DirectedGraph::topological_order | qi | 0 | 0 | 1 | 0 | src/graph/directed_graph.mbt:338:3 |
| DoSampler::weighted_bootstrap | total | 0 | 0 | 195 | 0 | src/do_samplers/samplers.mbt:94:3 |
| auto_ml_classification_labels | value | -2 | 1.5 | 6 | 0, 1.5, -2 | src/gcm/ml_autogluon_test.mbt:60:3-66:4 |
| entropy_of_probabilities | normalised | -3 | 1 | 2 | -3, 1 | src/gcm/uncertainty.mbt:36:7 |
| estimate_direct_strength | aggregated | 0 | 0 | 8 | 0 | src/gcm/influence.mbt:263:3 |
| knn_distances_of_a_column | has_right | 0 | 0 | 1 | false | src/gcm/uncertainty.mbt:395:7 |
| unadjusted_difference | control_count | 0 | 64 | 200 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/interpreters/propensity_balance.mbt:85:3 |
| unadjusted_difference | treated_count | 0 | 64 | 72 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/interpreters/propensity_balance.mbt:83:3 |
| weighted_least_squares | total_weight | -0.5 | 1.5 | 28 | 0, 1.5, -0.5 | src/gcm/shapley.mbt:717:3 |
| BooleanRule::greedy_round | iterations | 0 | 0 | 8 | 0 | src/overrule/boolean_rule.mbt:476:3 |
| CausalGraph::check_dseparation | <ret> | 0 | 0 | 4 | false | src/graph/causal_graph.mbt:331:5-343:2 |
| CausalGraph::has_directed_path | <ret> | 0 | 0 | 7 | false | src/graph/causal_graph.mbt:447:5-453:2 |
| DimensionalityReducer::prepare | scale | 1 | 1 | 28 | 1 | src/data_transformers/reducer.mbt:226:5 |
| PricingInstance::compute_LB | smallest | 0 | 0 | 8 | 0 | src/overrule/beam_search.mbt:108:3 |
| continuous_relationship | linear_error | 0 | 0 | 16 | 0 | src/gcm/auto_linear_relationship.mbt:79:3 |
| entropy_of_probabilities | probability | -2 | 1.5 | 11 | 0, 1.5, -2 | src/gcm/uncertainty.mbt:24:3-29:4 |
| feature_relevance_categorical_data | _ | 0 | 199 | 1005 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/feature_relevance_test.mbt:217:3-223:4 |
| feature_relevance_categorical_data | i | 0 | 199 | 205 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/feature_relevance_test.mbt:225:3-227:4 |
| is_efficient_backdoor_strategy | <ret> | 0 | 0 | 4 | false | src/identifiers/identify.mbt:111:5-115:2 |
| kernel_has_more_than_one_value | <ret> | 0 | 1 | 4 | false, true | src/gcm/kernel.mbt:581:1-592:2 |
| kernel_has_more_than_one_value | first | 0 | 1.5 | 3 | 0, 1.5 | src/gcm/kernel.mbt:585:3 |
| notebook_conditional_independences | i | 0 | 0 | 3 | 0 | src/tests/notebook_cases.mbt:637:3-659:4 |
| refute_causal_structure | is_dag_valid | 1 | 1 | 4 | true | src/gcm/validation.mbt:568:3 |
| shapley_values_with_early_stopping | _ | 0 | 4 | 60 | 0, 1, 2, 3, 4 | src/gcm/shapley.mbt:431:5-433:6 |
| GraphRefuter::refute_model | constraint | -1 | 1 | 6 | -1, 0, 1 | src/refuters/graph_refuter.mbt:269:3-271:4 |
| HittingSetAlgorithm::count_vars | index | -1 | 1 | 6 | -1, 0, 1 | src/identifiers/optimized_backdoor.mbt:381:3-391:4 |
| auto_ml_fit_classification | best_score | 0 | 0 | 8 | 0 | src/gcm/ml_autogluon.mbt:276:3 |
| can_evaluate_unit_change_linear | <ret> | 1 | 1 | 1 | true | src/gcm/unit_change.mbt:343:5-345:2 |
| create_graph_from_csv_text | lag_column | 0 | 0 | 3 | 0 | src/timeseries/temporal_readers.mbt:40:3 |
| feature_relevance_categorical_model | i | 0 | 4 | 10 | 0, 1, 2, 3, 4 | src/gcm/feature_relevance_test.mbt:249:3-251:4 |
| find_valid_adjustment_sets | iterations | 0 | 64 | 520 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/identifiers/identify.mbt:323:3 |
| is_blocked | has_unconditioned_collider | 0 | 1 | 32 | false, true | src/graph/d_separation.mbt:198:3 |
| BooleanRule::solve_program | num_avoided | 0 | 1 | 8 | 0, 1 | src/overrule/boolean_rule.mbt:185:3 |
| BooleanRule::solve_program | num_columns | 0 | 0 | 8 | 0 | src/overrule/boolean_rule.mbt:179:3 |
| PricingInstance::compute_LB | cumulative | 0 | 0 | 8 | 0 | src/overrule/beam_search.mbt:87:3 |
| PricingInstance::eval_singletons | sum_n | 0 | 0 | 60 | 0 | src/overrule/beam_search.mbt:55:5 |
| PricingInstance::eval_singletons | sum_p | 0 | 0 | 60 | 0 | src/overrule/beam_search.mbt:51:5 |
| default_adjustment_set_id | default_size | 0 | 0 | 6 | 0 | src/identifiers/identify.mbt:712:3 |
| estimate_direct_strength | converged_run | 0 | 0 | 8 | 0 | src/gcm/influence.mbt:265:3 |
| estimate_ftest_pvalue_of_targets | ssr_a | 0 | 0 | 9 | 0 | src/gcm/stats.mbt:450:3 |
| kernel_conditional_determinism_frame | _ | 0 | 498 | 499 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/kernel_testdata.mbt:98:3-103:4 |
| linear_sensitivity_analyzer | robustness | 0 | 0 | 8 | 0 | src/refuters/linear_sensitivity.mbt:266:3-268:4 |
| merge_p_values_quantile_is_valid | <ret> | 0 | 0 | 8 | false | src/gcm/stats.mbt:169:5-177:2 |
| process_transformations | transformation | -1 | 0 | 6 | -1, 0 | src/refuters/dummy_outcome.mbt:775:3-851:4 |
| shapley_values_of_permutation | previous | 0 | 1 | 8 | 0, 1 | src/gcm/shapley.mbt:788:3 |
| DataGeneratingProcess::generate_cubic | _ | 0 | 2 | 15 | 0, 1, 2 | src/datasets/dgp_cubic.mbt:23:3-67:4 |
| HittingSetAlgorithm::modify_count | index | -1 | 1 | 6 | -1, 0, 1 | src/identifiers/optimized_backdoor.mbt:400:3-410:4 |
| KernelDensityEstimator1D::density | total | 0 | 0 | 64 | 0 | src/gcm/density_estimators.mbt:126:5 |
| average_treatment_effect | all_continuous | 1 | 1 | 16 | true | src/datasets/random_graph.mbt:487:3 |
| continuous_relationship | neighbour_error | 0 | 0 | 16 | 0 | src/gcm/auto_linear_relationship.mbt:80:3-83:4 |
| estimate_distribution_change_score | runs | 0 | 0 | 4 | 0 | src/gcm/distribution_change.mbt:534:3 |
| estimate_entropy_of_probabilities | <ret> | 0 | 0 | 1 | 0 | src/gcm/uncertainty.mbt:197:5-207:2 |
| evaluate_invertibility_assumptions | runs | 1 | 1 | 2 | 1 | src/gcm/model_evaluation.mbt:1095:5 |
| find_valid_adjustment_sets | all_observed | 0 | 0 | 8 | false | src/identifiers/identify.mbt:321:3 |
| has_valid_causal_model_assignment | <ret> | 0 | 0 | 4 | false | src/gcm/causal_models.mbt:229:5-241:2 |
| optimal_number_of_components | components | 2 | 4 | 6 | 2, 3, 4 | src/gcm/mixture.mbt:225:3 |
| shapley_values_with_early_stopping | mask | 0 | 0 | 60 | 0 | src/gcm/shapley.mbt:437:7 |
| NumpyRandom::bernoulli_array | probability | -2 | 1.5 | 6 | 0, 1.5, -2 | src/utils/numpy_random.mbt:223:3-225:4 |
| Random::sample_without_replacement | count | -1 | 1 | 8 | -1, 0, 1 | src/utils/random.mbt:148:3 |
| StochasticModel::draw_category_samples | _ | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/gcm/causal_mechanisms.mbt:593:3-595:4 |
| attribute_anomalies | expectation_of_score | 0 | 0 | 5 | 0 | src/gcm/anomaly.mbt:643:3-650:4 |
| create_graph_from_csv_text | source_column | 0 | 0 | 3 | 0 | src/timeseries/temporal_readers.mbt:38:3 |
| create_graph_from_csv_text | target_column | 0 | 0 | 3 | 0 | src/timeseries/temporal_readers.mbt:39:3 |
| estimate_distribution_change_score | <ret> | 0 | 0 | 4 | 0 | src/gcm/distribution_change.mbt:506:1-565:2 |
| estimate_distribution_change_score | total | 0 | 0 | 4 | 0 | src/gcm/distribution_change.mbt:533:3 |
| estimate_kl_divergence_categorical | total | 0 | 0 | 11 | 0 | src/gcm/divergence.mbt:72:3 |
| exact_subsets_and_weights | num_iterations | 0 | 0 | 13 | 0 | src/gcm/shapley.mbt:536:3 |
| unit_change_linear_input_only | num_inputs | 0 | 3 | 8 | 0, 1, 3, 2 | src/gcm/unit_change.mbt:98:3 |
| CausalMechanism::draw_categorical_noise | _ | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/gcm/causal_mechanisms.mbt:989:3-991:4 |
| feature_relevance_of_parent | _destructured | 0 | 0 | 4 | 0 | src/gcm/feature_relevance_test.mbt:276:5 |
| numeric_noise_feature_layout | first_column | 0 | 3 | 38 | 0, 1, 2, 3 | src/gcm/intrinsic_influence.mbt:155:3 |
| BooleanRule::greedy_round | covered_positive | 0 | 0 | 8 | 0 | src/overrule/boolean_rule.mbt:478:5 |
| HittingSetAlgorithm::indices_covered | index | -1 | 1 | 12 | -1, 0, 1 | src/identifiers/optimized_backdoor.mbt:440:3-444:4 |
| InvertibleFunction::evaluate_inverse | value | -2 | 1.5 | 6 | 0, 1.5, -2 | src/gcm/ml.mbt:968:3-974:4 |
| OptimizedBackdoorSearch::is_backdoor | <ret> | 0 | 0 | 2 | false | src/identifiers/optimized_backdoor.mbt:286:1-294:2 |
| default_adjustment_set_id | instrument_count | 0 | 0 | 12 | 0 | src/identifiers/identify.mbt:715:5 |
| shapley_values_with_early_stopping | running | 1 | 1 | 12 | true | src/gcm/shapley.mbt:427:3 |
| summarise_baselines | total_number_baselines | 0 | 0 | 8 | 0 | src/gcm/model_evaluation.mbt:1490:3 |
| CausalMechanism::evaluate_categorical | found | 0 | 1 | 120 | false, true | src/gcm/causal_mechanisms.mbt:940:5 |
| CausalMechanism::evaluate_categorical | index | 0 | 0 | 120 | 0 | src/gcm/causal_mechanisms.mbt:938:5 |
| DataGeneratingProcess::generate_quadratic | _ | 0 | 1 | 10 | 0, 1 | src/datasets/dgp_quadratic.mbt:31:3-67:4 |
| GraphRefuter::test_implication | all_discrete | 1 | 1 | 1 | true | src/refuters/graph_refuter.mbt:298:3-300:51 |
| NumpyRandom::multivariate_normal_identity | _ | 0 | 4 | 9 | 0, 1, 2, 3, 4 | src/utils/numpy_random.mbt:332:3-338:4 |
| NumpyRandom::multivariate_normal_identity | j | 0 | 0 | 1 | 0 | src/utils/numpy_random.mbt:334:5-336:6 |
| estimate_entropy_using_discretization | <ret> | 0 | 0 | 4 | 0 | src/gcm/uncertainty.mbt:92:5-159:2 |
| estimate_kl_divergence_continuous_clf | <ret> | 0 | 0 | 8 | 0 | src/gcm/divergence.mbt:247:5-321:2 |
| estimate_kl_divergence_continuous_clf | total | 0 | 0 | 8 | 0 | src/gcm/divergence.mbt:308:3 |
| estimate_kl_divergence_continuous_knn | <ret> | 0 | 0 | 4 | 0 | src/gcm/divergence.mbt:143:5-220:2 |
| linear_sensitivity_analyzer | treatment_index | 0 | 0 | 8 | 0 | src/refuters/linear_sensitivity.mbt:259:3 |
| unit_change_nonlinear_input_only | num_inputs | 0 | 3 | 8 | 0, 1, 3, 2 | src/gcm/unit_change.mbt:179:3 |
| CausalEstimator::effect_on_the_control | total | 0 | 0 | 8 | 0 | src/estimators/distance_matching.mbt:339:3 |
| CausalEstimator::effect_on_the_treated | total | 0 | 0 | 8 | 0 | src/estimators/distance_matching.mbt:307:3 |
| CausalEstimator::estimate_regression | p_value | 0 | 0 | 4 | 0 | src/estimators/fit.mbt:415:3 |
| CausalEstimator::group_by_effect_modifiers | i | 0 | 0 | 8 | 0 | src/estimators/conditional.mbt:79:3 |
| CausalEstimator::group_by_effect_modifiers | j | 0 | 0 | 8 | 0 | src/estimators/conditional.mbt:83:5 |
| CausalGraph::check_valid_frontdoor_set | <ret> | 0 | 0 | 6 | false | src/graph/causal_graph.mbt:386:5-415:2 |
| CausalGraph::check_valid_mediation_set | <ret> | 1 | 1 | 6 | true | src/graph/causal_graph.mbt:419:5-433:2 |
| EvaluationResult::can_evaluate_summary | <ret> | 0 | 0 | 1 | false | src/gcm/falsify.mbt:1728:1-1741:2 |
| kernel_rit_categorical_independent_fixture | _ | 0 | 199 | 200 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/kernel_test.mbt:935:3-942:4 |
| optimal_number_of_components | best_components | 1 | 1 | 2 | 1 | src/gcm/mixture.mbt:223:3 |
| CausalEstimator::estimate_regression | ci_lower | 0 | 0 | 4 | 0 | src/estimators/fit.mbt:412:3 |
| CausalEstimator::estimate_regression | ci_upper | 0 | 0 | 4 | 0 | src/estimators/fit.mbt:413:3 |
| GraphRefuter::test_implication | all_continuous | 1 | 1 | 1 | true | src/refuters/graph_refuter.mbt:295:3-297:53 |
| attribute_anomaly_scores | expectation_of_score | 0 | 0 | 8 | 0 | src/gcm/anomaly.mbt:740:3 |
| default_adjustment_set_id | default_instruments | 0 | 0 | 18 | 0 | src/identifiers/identify.mbt:711:3 |
| estimate_kl_divergence_of_probabilities | <ret> | 0 | 0 | 1 | 0 | src/gcm/divergence.mbt:89:5-117:2 |
| shapley_values_with_least_squares | high_weight | 100000000000000000000 | 100000000000000000000 | 8 | 100000000000000000000 | src/gcm/shapley.mbt:505:3 |
| CausalEstimator::group_by_effect_modifiers | row | 0 | 0 | 8 | 0 | src/estimators/conditional.mbt:81:5 |
| DataGeneratingProcess::convert_to_binary | count | 0 | 3 | 8 | 0, 1, 3, 2 | src/datasets/dgp.mbt:273:3 |
| DataGeneratingProcess::convert_to_binary | value | -2 | 1.5 | 12 | 0, 1.5, -2 | src/datasets/dgp.mbt:277:5-279:6 |
| find_suitable_continuous_distribution | smallest | 9.999999999999998e+307 | 9.999999999999998e+307 | 8 | 9.999999999999998e+307 | src/gcm/causal_mechanisms.mbt:527:3 |
| independent_categorical_independence_fixture | _ | 0 | 1996 | 1997 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/gcm/independence_categorical_test.mbt:82:3-84:4 |
| shapley_values_with_early_stopping | run_counter | 0 | 1 | 24 | 0, 1 | src/gcm/shapley.mbt:425:3 |
| NumpyRandom::multivariate_normal_identity | width | 0 | 1 | 8 | 0, 1 | src/utils/numpy_random.mbt:330:3 |
| OptimizedBackdoorSearch::path_search_util | index | 0 | 1 | 8 | 0, 1 | src/identifiers/optimized_backdoor.mbt:215:5-229:6 |
| linear_sensitivity_analyzer | robustness_at_level | 0 | 0 | 8 | 0 | src/refuters/linear_sensitivity.mbt:269:3-271:4 |
| CausalMechanism::evaluate_categorical | cumulative | 0 | 0 | 60 | 0 | src/gcm/causal_mechanisms.mbt:939:5 |
| estimate_kl_divergence_continuous_clf | divergence | 0 | 0 | 8 | 0 | src/gcm/divergence.mbt:312:3-316:4 |
| optimal_number_of_components | without_improvement | 0 | 3 | 8 | 0, 1, 2, 3 | src/gcm/mixture.mbt:224:3 |
| OptimizedBackdoorSearch::path_search_util | blocked | 0 | 0 | 4 | false | src/identifiers/optimized_backdoor.mbt:254:7 |
| shapley_values_with_early_stopping | converged_runs | 0 | 0 | 12 | 0 | src/gcm/shapley.mbt:426:3 |
| HittingSetAlgorithm::max_occurrence_var | best_count | 0 | 0 | 1 | 0 | src/identifiers/optimized_backdoor.mbt:419:3 |
| OptimizedBackdoorSearch::path_search_util | position | 1 | 1 | 1 | 1 | src/identifiers/optimized_backdoor.mbt:222:7-224:8 |
| BayesianGaussianMixtureDistribution::draw_samples | _ | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/gcm/mixture.mbt:168:3-195:4 |
| CausalEstimator::estimate_doubly_robust | control_sum | 0 | 0 | 4 | 0 | src/estimators/propensity_score.mbt:621:3 |
| CausalEstimator::estimate_doubly_robust | treated_sum | 0 | 0 | 4 | 0 | src/estimators/propensity_score.mbt:620:3 |
| CausalEstimator::estimate_regression | standard_error | 0 | 0 | 4 | 0 | src/estimators/fit.mbt:414:3 |
| CausalGraph::add_unobserved_common_cause | create_new | 1 | 1 | 1 | true | src/graph/causal_graph.mbt:499:3 |
| OptimizedBackdoorSearch::is_free_of_endpoints | <ret> | 0 | 1 | 4 | true, false | src/identifiers/optimized_backdoor.mbt:298:1-308:2 |
| OptimizedBackdoorSearch::is_free_of_endpoints | index | 1 | 1 | 1 | 1 | src/identifiers/optimized_backdoor.mbt:302:3-306:4 |
| ProbabilisticCausalModel::has_causal_mechanism | <ret> | 0 | 0 | 4 | false | src/gcm/causal_models.mbt:120:5-125:2 |
| CausalEstimator::estimate_instrumental_variable | value | 0 | 0 | 1 | 0 | src/estimators/instrumental_variable.mbt:39:3 |
| DimensionalityReducer::explained_variance_ratio | total | 0 | 0 | 1 | 0 | src/data_transformers/reducer.mbt:157:3 |
| CausalEstimator::estimate_instrumental_variable | x0_sum | 0 | 0 | 1 | 0 | src/estimators/instrumental_variable.mbt:48:5 |
| CausalEstimator::estimate_instrumental_variable | x1_sum | 0 | 0 | 1 | 0 | src/estimators/instrumental_variable.mbt:46:5 |
| CausalEstimator::estimate_instrumental_variable | y0_sum | 0 | 0 | 1 | 0 | src/estimators/instrumental_variable.mbt:44:5 |
| CausalEstimator::estimate_instrumental_variable | y1_sum | 0 | 0 | 1 | 0 | src/estimators/instrumental_variable.mbt:42:5 |
| CausalEstimator::estimate_distance_matching | fit_control | 0 | 0 | 4 | false | src/estimators/distance_matching.mbt:371:3 |
| CausalEstimator::estimate_distance_matching | fit_treated | 0 | 0 | 4 | false | src/estimators/distance_matching.mbt:370:3 |
| GraphRefuter::test_implication | all_continuous_or_binary | 1 | 1 | 1 | true | src/refuters/graph_refuter.mbt:301:3-303:63 |
| shapley_values_with_early_stopping | permutations_per_run | 5 | 5 | 12 | 5 | src/gcm/shapley.mbt:411:3 |
| BayesianGaussianMixtureDistribution::draw_samples | chosen | 0 | 0 | 8 | 0 | src/gcm/mixture.mbt:171:5 |
| CausalEstimator::estimate_instrumental_variable | x0_count | 0 | 64 | 65 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/estimators/instrumental_variable.mbt:49:5 |
| CausalEstimator::estimate_instrumental_variable | x1_count | 0 | 64 | 65 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/estimators/instrumental_variable.mbt:47:5 |
| CausalEstimator::estimate_instrumental_variable | y0_count | 0 | 64 | 65 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/estimators/instrumental_variable.mbt:45:5 |
| CausalEstimator::estimate_instrumental_variable | y1_count | 0 | 64 | 65 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/estimators/instrumental_variable.mbt:43:5 |
| CausalEstimator::estimate_distance_matching | control_effect | 0 | 0 | 4 | 0 | src/estimators/distance_matching.mbt:389:3 |
| CausalEstimator::estimate_distance_matching | treated_effect | 0 | 0 | 4 | 0 | src/estimators/distance_matching.mbt:383:3 |
| CausalEstimator::estimate_generalized_linear_model | p_value | 0 | 0 | 4 | 0 | src/estimators/fit.mbt:467:3 |
| evaluate_invertibility_assumptions | max_num_samples_per_run | 2000 | 2000 | 2 | 2000 | src/gcm/model_evaluation.mbt:1093:3 |
| CausalEstimator::estimate_propensity_score_weighting | sum_dy | 0 | 0 | 4 | 0 | src/estimators/propensity_score.mbt:129:3 |
| CausalEstimator::estimate_propensity_score_weighting | ipsc_sum | 0 | 0 | 4 | 0 | src/estimators/propensity_score.mbt:79:3 |
| CausalEstimator::estimate_propensity_score_weighting | ipst_sum | 0 | 0 | 4 | 0 | src/estimators/propensity_score.mbt:78:3 |
| shapley_values_with_early_stopping | num_generated_permutations | 0 | 3 | 46 | 0, 1, 2, 3 | src/gcm/shapley.mbt:424:3 |
| CausalEstimator::estimate_propensity_score_weighting | sum_dbary | 0 | 0 | 4 | 0 | src/estimators/propensity_score.mbt:130:3 |
| shapley_values_with_early_stopping | num_consecutive_converged_runs | 2 | 2 | 12 | 2 | src/gcm/shapley.mbt:412:3 |
| CausalEstimator::estimate_propensity_score_weighting | treated_units | 0 | 0 | 4 | 0 | src/estimators/propensity_score.mbt:84:3 |
| CausalEstimator::estimate_propensity_score_weighting | sum_dy_weights | 0 | 0 | 4 | 0 | src/estimators/propensity_score.mbt:131:3 |
| CausalEstimator::estimate_propensity_score_weighting | ipsc_for_atc_sum | 0 | 0 | 4 | 0 | src/estimators/propensity_score.mbt:83:3 |
| CausalEstimator::estimate_propensity_score_weighting | ipsc_for_att_sum | 0 | 0 | 4 | 0 | src/estimators/propensity_score.mbt:81:3 |
| CausalEstimator::estimate_propensity_score_weighting | ipst_for_atc_sum | 0 | 0 | 4 | 0 | src/estimators/propensity_score.mbt:82:3 |
| CausalEstimator::estimate_propensity_score_weighting | ipst_for_att_sum | 0 | 0 | 4 | 0 | src/estimators/propensity_score.mbt:80:3 |
| CausalEstimator::estimate_propensity_score_weighting | sum_dbary_weights | 0 | 0 | 4 | 0 | src/estimators/propensity_score.mbt:132:3 |

### 6.3 Abstract may-ranges (L2)

These intervals are the abstract interpreter's fixpoint approximation at widening, not observed samples; they cover the whole input abstraction and therefore over-approximate.

| Function | Variable | May-range | Observations |
| --- | --- | --- | --- |
| ln | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| cov | n | [0, 2147483647] | 1 |
| cov | s | [0, 0] | 1 |
| erf | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| exp | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| erfc | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| f_sf | f | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| mean | s | [0, 0] | 1 |
| near | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| near | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| close | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| close | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| dot | sum | [0, 0] | 1 |
| f_cdf | f | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| f_ppf | p | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| t_cdf | t | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| t_ppf | p | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| agrees | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| agrees | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| betacf | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| betacf | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| betacf | c | [1, 1.0000000000000007] | 11 |
| betacf | d | [1.0000000000000007, 1.0000000000000007] | 11 |
| betacf | m | [1, 300] | 6 |
| betacf | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| f_sf | df1 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| f_sf | df2 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| is_nan | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| t_cdf | df | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| t_ppf | df | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| t_ppf | hi | [-1000000, 1000000] | 6 |
| t_ppf | lo | [-1000000, 1000000] | 6 |
| PC::new | n | [-2147483648, 2147483647] | 1 |
| betainc | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| betainc | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| betainc | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| chi2_sf | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| ci_near | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| ci_near | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| digamma | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| f_cdf | df1 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| f_cdf | df2 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| f_ppf | df1 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| f_ppf | df2 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| fixture | t | [0, 1] | 6 |
| ml_near | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| ml_near | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| pearson | n | [0, 2147483647] | 1 |
| sigmoid | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| svm_fit | c | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| svm_fit | i | [-1, 0] | 25 |
| svm_fit | j | [-1, 0] | 25 |
| svm_rho | c | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| svm_rho | l | [-2147483648, 2147483647] | 1 |
| svm_rho | n | [0, 2147483647] | 1 |
| t_ppf | mid | [-1000000, 1000000] | 5 |
| adjacent | x | [-2147483648, 2147483647] | 1 |
| adjacent | y | [-2147483648, 2147483647] | 1 |
| betacf | qab | [-Infinity, Infinity] | 1 |
| betacf | qam | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| betacf | qap | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| binomial | k | [-2147483648, 2147483647] | 1 |
| binomial | n | [-2147483648, 2147483647] | 1 |
| chi2_cdf | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| chi2_ppf | p | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| chi2_sf | df | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| cost_of | xi | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| crps | std_y | [1, 1] | 2 |
| digitize | i | [0, 1000001] | 6 |
| do_value | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| e_step | sum | [0, 0] | 6 |
| edge_key | x | [-2147483648, 2147483647] | 1 |
| edge_key | y | [-2147483648, 2147483647] | 1 |
| gammainc | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| gammainc | n | [0, 1000] | 6 |
| gammainc | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| is_close | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| is_close | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| ln_gamma | g | [7, 7] | 1 |
| ln_gamma | i | [1, 9] | 6 |
| ln_gamma | t | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| ln_gamma | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| ln_gamma | z | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| log_loss | n | [0, 2147483647] | 1 |
| m_step | sum | [0, 0] | 7 |
| names_of | i | [0, 1000006] | 37 |
| scm_near | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| scm_near | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| sign | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| split_by | i | [0, 1000002] | 13 |
| t_ppf | iter | [0, 200] | 6 |
| t_pvalue | t | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| variance | n | [0, 2147483647] | 1 |
| variance | s | [0, 0] | 1 |
| wfx_near | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| wfx_near | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| zeros_of | n | [-2147483648, 2147483647] | 1 |
| betacf | tiny | [1.0000000000000007, 1.0000000000000007] | 1 |
| chi2_cdf | df | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| chi2_ppf | df | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| cost_of | sum | [0, 0] | 3 |
| f_ppf | lower | [-1000000, 1000000] | 6 |
| f_ppf | upper | [-2000000, 2000000] | 11 |
| factorial | n | [-2147483648, 2147483647] | 1 |
| gammaincc | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| gammaincc | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| glm_fit | tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| is_binary | i | [0, 1000001] | 6 |
| mask_of | rng | [-2147483648, 2147483647] | 1 |
| ols_fit | rss | [0, 0] | 1 |
| roc_auc | sum | [-999999.5, 1000004] | 21 |
| t_pvalue | df | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| wfx_dot | sum | [0, 0] | 1 |
| wfx_frame | r | [0, 7] | 6 |
| compute_ci | r | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| counts_of | lo | [0, 0] | 1 |
| dgp_agrees | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| dgp_agrees | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| discretise | i | [0, 1000001] | 35 |
| discretise | j | [0, 1000001] | 6 |
| discretise | k | [0, 1000001] | 30 |
| est_scores | n | [0, 2147483647] | 1 |
| f_ppf | middle | [-1000000, 1000000] | 5 |
| irls_fit | tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| is_blocked | i | [0, 1000001] | 6 |
| kappa_near | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kappa_near | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| link_array | n | [-2147483648, 2147483647] | 1 |
| m_step | count | [0, 0] | 6 |
| m_step | total | [0, 0] | 1 |
| mask_of | mask | [0, 0] | 1 |
| neighbours | x | [-2147483648, 2147483647] | 1 |
| noise_near | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| noise_near | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| normal_cdf | z | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| normal_ppf | p | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| numpy_near | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| numpy_near | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| ols_fit | rank | [0, 1000001] | 6 |
| orient | count | [-2147483648, 2147483647] | 1 |
| outcome_at | f | [0, 1000001] | 36 |
| outcome_at | i | [0, 1000001] | 7 |
| outcome_at | j | [0, 1000001] | 72 |
| outcome_at | k | [0, 1000001] | 180 |
| percentile | q | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| stats_near | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| stats_near | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| svm_rho | free | [0, 1000001] | 6 |
| svm_rho | sign | [-1, 1] | 5 |
| text_lines | i | [0, 1000002] | 13 |
| xy_dataset | i | [0, 1000001] | 84 |
| xy_dataset | j | [0, 1000001] | 106 |
| xy_dataset | n | [-2147483648, 2147483647] | 1 |
| Matrix::col | j | [-2147483648, 2147483647] | 1 |
| Matrix::get | i | [-2147483648, 2147483647] | 1 |
| Matrix::get | j | [-2147483648, 2147483647] | 1 |
| Matrix::row | i | [-2147483648, 2147483647] | 1 |
| Matrix::set | i | [-2147483648, 2147483647] | 1 |
| Matrix::set | j | [-2147483648, 2147483647] | 1 |
| Matrix::set | v | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| PC::new | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Rng::new | seed | [-2147483648, 2147483647] | 1 |
| bar_plot | plus | [0, 0] | 6 |
| beam_search | b | [-2147483648, 2147483647] | 1 |
| beam_search | d | [-2147483648, 2147483647] | 1 |
| beam_search | k | [-2147483648, 2147483647] | 1 |
| compute_ci | nx | [-2147483648, 2147483647] | 1 |
| dgp_ones | cols | [-2147483648, 2147483647] | 1 |
| dgp_ones | rows | [-2147483648, 2147483647] | 1 |
| digamma | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 3 |
| est_theta | sum | [0, 0] | 1 |
| evalue_near | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_near | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| exact_ate | ate | [0, 0] | 1 |
| irls_fit | iter | [0, 1000001] | 6 |
| kendall_tau | i | [0, 1000001] | 6 |
| kendall_tau | j | [1, 1000005] | 30 |
| kendall_tau | n | [0, 2147483647] | 1 |
| kernel_same | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kernel_same | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| knn_predict | b | [-1, 0] | 21 |
| knn_predict | k | [-2147483648, 2147483647] | 1 |
| masked_mean | i | [0, 1000001] | 6 |
| meek_orient | a | [-2147483648, 2147483647] | 2 |
| meek_orient | b | [-2147483648, 2147483647] | 2 |
| pad_two | value | [-2147483648, 2147483647] | 1 |
| padding | count | [-2147483648, 2147483647] | 1 |
| prepend | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| round_count | n | [-2147483648, 2147483647] | 2 |
| same_values | i | [0, 1000001] | 6 |
| solve_lp | best | [1e-9, 1e-9] | 6 |
| svm_rho | total | [0, 0] | 1 |
| variance | ddof | [-2147483648, 2147483647] | 1 |
| whatif_near | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| whatif_near | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| FisherZ::new | n | [-2147483648, 2147483647] | 1 |
| Rng::new | round | [0, 8] | 6 |
| average_rank | i | [0, 1000001] | 4 |
| average_rank | j | [0, 1000005] | 18 |
| average_rank | n | [0, 2147483647] | 1 |
| bar_plot | minus | [0, 0] | 6 |
| beam_search | ub | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| chi2_ppf | lower | [-1000000, 1000000] | 6 |
| chi2_ppf | upper | [-2000000, 2000000] | 11 |
| close_enough | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| close_enough | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| combinations | j | [1, 2147483647] | 12 |
| combinations | k | [-2147483648, 2147483647] | 19 |
| compare_rows | n | [0, 2147483647] | 1 |
| const_column | n | [-2147483648, 2147483647] | 1 |
| cost_of | column | [-2147483648, 2147483647] | 1 |
| count_events | i | [0, 1000001] | 6 |
| dgp_zeros | cols | [-2147483648, 2147483647] | 1 |
| dgp_zeros | rows | [-2147483648, 2147483647] | 1 |
| digamma | result | [0, 0] | 1 |
| digitize | index | [0, 1000001] | 6 |
| digitize | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| e_step | largest | [0, 0] | 6 |
| edge_key | count | [-2147483648, 2147483647] | 1 |
| entropy | result | [0, 0] | 1 |
| eq_token | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| est_theta | crop | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| falsify_near | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| falsify_near | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| fitting_near | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| fitting_near | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| index_column | n | [-2147483648, 2147483647] | 1 |
| irls_fit | delta | [0, 0] | 5 |
| kfold_splits | n | [-2147483648, 2147483647] | 1 |
| kth_distance | i | [-2147483648, 2147483647] | 2 |
| kth_distance | k | [-2147483648, 2147483647] | 2 |
| limit_of | value | [-2147483648, 2147483647] | 1 |
| link_array | tau | [-2147483648, 2147483647] | 1 |
| linspace | count | [-2147483648, 2147483647] | 1 |
| log_loss | total | [0, 0] | 1 |
| logistic_fit | c | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| map_size | count | [0, 1000001] | 6 |
| names_of | start | [0, 1000002] | 6 |
| nearly_equal | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| nearly_equal | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| partial_corr | r | [0, 0] | 1 |
| partial_corr | x | [-2147483648, 2147483647] | 1 |
| partial_corr | y | [-2147483648, 2147483647] | 1 |
| pearson_corr | n | [0, 2147483647] | 1 |
| poisson_draw | k | [0, 1000001] | 7 |
| pow10 | exponent | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| power_of | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| r2_score | total | [0, 0] | 1 |
| reachable | head | [0, 1000001] | 7 |
| row_count | rows | [0, 0] | 1 |
| rows_between | i | [-2147483648, 2147483647] | 7 |
| same_density | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| same_density | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| shift_values | n | [0, 2147483647] | 1 |
| svm_fit | i_sign | [-1, 1] | 5 |
| svm_fit | j_sign | [-1, 1] | 5 |
| take_rows | fold | [-2147483648, 2147483647] | 1 |
| tokenize_gml | i | [0, 1000008] | 91 |
| visual_frame | t | [0, 1] | 6 |
| whatif_dot | sum | [0, 0] | 1 |
| KnnModel::new | k | [-2147483648, 2147483647] | 1 |
| add_noise | noise | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| beam_search | eps | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| binomial | result | [1, 1] | 1 |
| catboost_same | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| catboost_same | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| chi2_ppf | middle | [-1000000, 1000000] | 5 |
| close_to | actual | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| complement_of | n | [-2147483648, 2147483647] | 1 |
| cost_of | lambda1 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| csv_field | index | [-2147483648, 2147483647] | 1 |
| deviations_of | n | [0, 2147483647] | 1 |
| discretise | rows | [0, 2147483647] | 1 |
| est_scores | crop | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_or | lower | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_or | upper | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_rr | lower | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_rr | upper | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| f_ppf | iteration | [0, 200] | 6 |
| fdr_bh_adjust | m | [0, 2147483647] | 1 |
| flip_signs | best | [0, 1] | 6 |
| format_date | day | [-2147483648, 2147483647] | 1 |
| half_normal | loc | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| is_finite | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| join_values | row | [-2147483648, 2147483647] | 2 |
| k_folds_split | n | [-2147483648, 2147483647] | 1 |
| knn_distances | k | [-2147483648, 2147483647] | 1 |
| larger_of | other | [-2147483648, 2147483647] | 1 |
| larger_of | value | [-2147483648, 2147483647] | 1 |
| letter_at | index | [-2147483648, 2147483647] | 2 |
| level_index | low | [0, 1073741824] | 3 |
| masked_mean | sum | [0, 0] | 1 |
| mat_inverse | piv | [0, 1] | 6 |
| max_double | left | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| nearest_score | m | [0, 2147483647] | 1 |
| node_name | index | [-2147483648, 2147483647] | 1 |
| normal_ppf | plow | [0.02425, 0.02425] | 1 |
| ols_fit | max_val | [0, 0] | 1 |
| poisson_draw | mu | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| power_of | degree | [-2147483648, 2147483647] | 1 |
| power_of | result | [-Infinity, Infinity] | 4 |
| reverse_of | edge | [-2147483648, 2147483647] | 1 |
| rows_with | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| sales_data | days | [-2147483648, 2147483647] | 1 |
| sales_data | seed | [-2147483648, 2147483647] | 1 |
| scores_of | score | [0, 1] | 18 |
| shuffle_split | n | [-2147483648, 2147483647] | 1 |
| solve_lp | pivots | [0, 1000001] | 7 |
| strata_groups | i | [0, 1000001] | 7 |
| strata_groups | j | [0, 1000005] | 36 |
| strata_groups | n | [0, 2147483647] | 1 |
| strata_labels | n | [0, 2147483647] | 1 |
| svm_fit | epsilon | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| upper_bound | low | [0, 1073741824] | 3 |
| upstream_data | n | [-2147483648, 2147483647] | 1 |
| wfx_noise | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| xy_dataset | rows | [0, 2147483647] | 1 |
| xy_dataset | seed | [-2147483648, 2147483647] | 1 |
| DataFrame::new | n | [0, 0] | 1 |
| DataFrame::sum | s | [0, 0] | 1 |
| FisherZ::check | x | [-2147483648, 2147483647] | 1 |
| FisherZ::check | y | [-2147483648, 2147483647] | 1 |
| Matrix::matvec | s | [0, 0] | 6 |
| Rng::bernoulli | p | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Rng::uniform | low | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| add_number | delta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| beam_search | w_lb | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| binary_dataset | n | [-2147483648, 2147483647] | 1 |
| binomial | smaller | [-2147483648, 2147483647] | 1 |
| column_matches | i | [0, 1000001] | 6 |
| compare_double | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| compare_double | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| counts_of | sample | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| d_separated | head | [0, 1000001] | 7 |
| dot_statements | i | [0, 1] | 2 |
| encoding_row | row | [-2147483648, 2147483647] | 1 |
| evalue_to_smd | sd | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| factorial | result | [1, 1] | 1 |
| first_rows | count | [-2147483648, 2147483647] | 1 |
| fixture | y_binary | [0, 1] | 6 |
| float_text | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| format_date | year | [-2147483648, 2147483647] | 1 |
| frontdoor_data | n | [-2147483648, 2147483647] | 1 |
| glm_fit | max_iter | [-2147483648, 2147483647] | 1 |
| group_rows | found | [-1, 0] | 32 |
| insert_match | row | [-2147483648, 2147483647] | 1 |
| insert_ordered | i | [0, 2147483647] | 2 |
| jacobi_eigen | off | [0, 0] | 5 |
| kernel_trace | sum | [0, 0] | 1 |
| level_index | high | [-1, 2147483646] | 3 |
| limit_of | maximum | [-2147483648, 2147483647] | 1 |
| linear_dataset | c | [0, 1000001] | 222 |
| linear_dataset | f | [0, 1000001] | 218 |
| linear_dataset | i | [0, 1000001] | 49 |
| linear_dataset | j | [0, 1000001] | 380 |
| linear_dataset | k | [0, 1000001] | 785 |
| linear_dataset | n | [-2147483648, 2147483647] | 1 |
| logistic_fit | tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| mat_pinv | max_val | [0, 0] | 1 |
| max_double | right | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| mechanism_near | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| mechanism_near | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| nearest_score | hi | [-2147483648, 2147483647] | 6 |
| nearest_score | lo | [-2147483647, 2147483647] | 6 |
| neighbours | count | [0, 2147483647] | 1 |
| network_fit | step | [-500000, 500000] | 36 |
| normal_ppf | phigh | [0.97575, 0.97575] | 1 |
| outcome_at | value | [0, 1] | 6 |
| parent_value | row | [-2147483648, 2147483647] | 2 |
| parse_time_lag | i | [0, 1000006] | 20 |
| placebo_binary | n | [-2147483648, 2147483647] | 1 |
| rbf_kernel | gamma | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| repeated_row | row | [-2147483648, 2147483647] | 2 |
| set_number | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| shift_discrete | n | [0, 2147483647] | 1 |
| shift_values | lag | [-2147483648, 2147483647] | 1 |
| solve_lp | leaving | [-1, 0] | 18 |
| svm_kernel | a_row | [-2147483648, 2147483647] | 2 |
| svm_kernel | b_row | [-2147483648, 2147483647] | 2 |
| svm_kernel | gamma | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| svm_kernel | total | [0, 0] | 2 |
| svm_signed_row | l | [-2147483648, 2147483647] | 1 |
| swap_first_row | i | [1, 1000001] | 6 |
| swap_first_row | j | [1, 1000001] | 7 |
| tokenize_gml | end | [1, 1000008] | 36 |
| tree_total | total | [0, 0] | 1 |
| upper_bound | high | [0, 2147483647] | 3 |
| xy_dataset | tterm | [0, 0] | 6 |
| xy_dataset | yterm | [0, 0] | 6 |
| DataFrame::qcut | q | [-2147483648, 2147483647] | 1 |
| Rng::uniform | high | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| all_indices | count | [-2147483648, 2147483647] | 1 |
| auto_num_strata | n | [0, 2147483647] | 1 |
| beam_search | added | [0, 1000001] | 210 |
| beam_search | bound | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| beam_search | total | [0, 0] | 1 |
| bool_matrix | count | [-2147483648, 2147483647] | 1 |
| brute_force_ate | n | [0, 2147483647] | 1 |
| build_cpdag | count | [0, 2147483647] | 1 |
| civil_from_days | d | [-2147483647, 2147483647] | 1 |
| civil_from_days | m | [-14035849, 14035843] | 1 |
| civil_from_days | y | [-11761516, 11763116] | 1 |
| civil_from_days | z | [-2146764180, 2147483647] | 1 |
| close_to | expected | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| column_distance | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| column_distance | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| combinations | next | [0, 1000001] | 36 |
| combinations | size | [-2147483648, 2147483647] | 3 |
| confounded_data | n | [-2147483648, 2147483647] | 1 |
| count_value | count | [0, 1000004] | 11 |
| count_value | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| days_from_civil | y | [-2147483648, 2147483647] | 1 |
| dot_handle_name | i | [-2147483646, 2147483647] | 2 |
| dot_handle_name | j | [-2147483648, 2147483647] | 2 |
| dot_starts_with | i | [0, 1000001] | 6 |
| exact_ate | weights | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| f1_score | observed | [-999999, 1000001] | 36 |
| forest_grow | depth | [-2147483648, 2147483647] | 2 |
| forest_grow | index | [0, 2147483647] | 2 |
| forest_mean | total | [0, 0] | 1 |
| format_date | month | [-2147483648, 2147483647] | 1 |
| half_normal | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| indices_between | i | [-2147483648, 2147483647] | 7 |
| initial_means | sum | [0, 0] | 24 |
| inverse_scatter | k | [-2147483648, 2147483647] | 1 |
| irls_fit | max_iter | [-2147483648, 2147483647] | 1 |
| kernel_based | runs | [-2147483648, 2147483647] | 1 |
| kfold_splits | stop | [-2147483648, 1000002] | 12 |
| knn_predict | total | [0, 0] | 42 |
| level_count | count | [0, 0] | 1 |
| level_index | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| logistic_fit | iter | [0, 1000001] | 6 |
| m_step | components | [-2147483648, 2147483647] | 1 |
| masked_mean | count | [0, 1000001] | 6 |
| mean_of_range | end | [-2147483648, 2147483647] | 2 |
| mean_of_range | sum | [0, 0] | 2 |
| meek_orient | count | [0, 2147483647] | 2 |
| ml_near | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| nearest_rows | last | [-2147483648, 2147483646] | 2 |
| nearest_score | mid | [-2147483648, 2147483647] | 5 |
| nearest_score | pos | [-1000000, 2147483647] | 1 |
| network_dot | total | [0, 0] | 1 |
| network_fit | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| network_step | step | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| normal_survival | z | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| partial_r2 | square | [-Infinity, Infinity] | 1 |
| pc_skeleton | count | [-2147483648, 2147483647] | 1 |
| pc_skeleton | level | [0, 1000001] | 6 |
| polynomial_near | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| polynomial_near | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| r2_score | residual | [0, 0] | 1 |
| repeat_text | count | [-2147483648, 2147483647] | 1 |
| roc_auc | negatives | [0, 1000001] | 6 |
| roc_auc | positives | [0, 1000001] | 6 |
| round_half_even | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| shuffle_indices | n | [-2147483648, 2147483647] | 1 |
| simplify_change | i | [0, 1000004] | 37 |
| solve_lp | entering | [-1, 0] | 20 |
| stats_zeros | count | [-2147483648, 2147483647] | 2 |
| stochastic_near | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| stochastic_near | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| strength_of | index | [-2147483648, 2147483647] | 2 |
| svm_fit | iteration | [0, 1000001] | 6 |
| svm_predict | total | [0, 0] | 6 |
| tree_encode | index | [0, 2147483646] | 18 |
| tree_gini | squares | [0, 0] | 1 |
| upper_bound | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| validate_pd | count | [0, 2147483647] | 1 |
| validation_near | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| validation_near | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| BooleanRule::new | b | [-2147483648, 2147483647] | 1 |
| BooleanRule::new | d | [-2147483648, 2147483647] | 1 |
| BooleanRule::new | k | [-2147483648, 2147483647] | 1 |
| FisherZ::check | eps | [1, 1] | 1 |
| FisherZ::new | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Matrix::identity | n | [-2147483648, 2147483647] | 1 |
| Matrix::matvec_t | s | [0, 0] | 6 |
| Matrix::zeros | cols | [-2147483648, 2147483647] | 1 |
| Matrix::zeros | rows | [-2147483648, 2147483647] | 1 |
| after_trials | count | [-2147483648, 2147483647] | 1 |
| apply_moment | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| assign_layers | best | [-1, -1] | 2 |
| beam_search | degree | [0, 1000001] | 6 |
| blocking_flow | node | [-2147483648, 2147483647] | 1 |
| blocking_flow | sink | [-2147483648, 2147483647] | 1 |
| bubble_match | index | [-1, 2147483646] | 3 |
| causal_effect_of | n | [-2147483648, 2147483647] | 2 |
| chi2_ppf | iteration | [0, 200] | 6 |
| chosen_count | count | [0, 1000001] | 6 |
| civil_from_days | mp | [-14035840, 14035840] | 1 |
| close_enough | truth | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| close_to | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| combinations | count | [0, 2147483647] | 1 |
| combinations | index | [0, 1000001] | 7 |
| compute_alphas | sum | [0, 0] | 1 |
| count_events | count | [0, 1000001] | 6 |
| dgp_rows_of | wanted | [-2147483648, 2147483647] | 2 |
| distance_between | i | [-2147483648, 2147483647] | 2 |
| distance_between | j | [-2147483648, 2147483647] | 2 |
| e_step | expectation | [0, 0] | 6 |
| empty_levels | count | [-2147483648, 2147483647] | 1 |
| est_theta | variance | [0, 0] | 1 |
| evalue_is_absent | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_md | estimate | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_or | estimate | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_rr | estimate | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_threshold | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| f1_score | predicted | [-999999, 1000001] | 36 |
| fdr_bh_adjust | rank | [-1, 2147483645] | 2 |
| forest_bootstrap | n | [-2147483648, 2147483647] | 1 |
| group_columns | last | [-2147483648, 2147483647] | 2 |
| initial_means | best | [0, 1000000] | 18 |
| jacobi_eigen | sweep | [0, 100] | 6 |
| jacobi_eigen | total | [0, 0] | 1 |
| kendall_tau | ties_x | [0, 1000004] | 26 |
| kendall_tau | ties_y | [0, 1000004] | 26 |
| level_index | middle | [0, 1073741823] | 2 |
| linear_dataset | ate | [0, 0] | 1 |
| linspace | max_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| linspace | min_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| literals_of | column | [-2147483648, 2147483647] | 1 |
| logistic_fit | delta | [0, 0] | 5 |
| logistic_predict | e | [0, 0] | 6 |
| ml_max_error | worst | [0, 0] | 1 |
| nearest_rows | query | [-2147483648, 2147483647] | 1 |
| normal_around | mean | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| normal_sample | mean | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| nystroem_fit | gamma | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| outcome_at | product | [0, 1] | 6 |
| parse_digits | value | [0, 0] | 1 |
| parse_gml | position | [0, 1] | 2 |
| pearson | covariance | [0, 0] | 1 |
| pearson_corr | sum_x | [0, 0] | 1 |
| pearson_corr | sum_y | [0, 0] | 1 |
| placebo_constant | n | [-2147483648, 2147483647] | 1 |
| powered_distance | i | [-2147483648, 2147483647] | 1 |
| powered_distance | j | [-2147483648, 2147483647] | 1 |
| random_order | count | [-2147483648, 2147483647] | 1 |
| rbf_kernel | squared | [0, 0] | 3 |
| reduced_distance | i | [-2147483648, 2147483647] | 1 |
| reduced_distance | j | [-2147483648, 2147483647] | 1 |
| repeated_row | count | [-2147483648, 2147483647] | 2 |
| resampled_effect | n | [0, 2147483647] | 1 |
| rows_between | count | [-2147483648, 2147483647] | 1 |
| rows_between | start | [-2147483648, 2147483647] | 1 |
| sales_dataset | days | [-2147483648, 2147483647] | 1 |
| sales_dataset | rows | [0, 2147483647] | 1 |
| sales_dataset | seed | [-2147483648, 2147483647] | 1 |
| sample_reference | n | [-2147483648, 2147483647] | 1 |
| scm_near | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| selected_columns | x | [-2147483648, 2147483647] | 1 |
| selected_columns | y | [-2147483648, 2147483647] | 1 |
| shift_discrete | lag | [-2147483648, 2147483647] | 1 |
| silhouette_score | b | [-1, -1] | 5 |
| stratified_folds | n | [0, 2147483647] | 1 |
| svm_gamma | features | [-2147483648, 2147483647] | 1 |
| tokenize_gml | start | [0, 1000004] | 18 |
| upper_bound | middle | [0, 1073741823] | 2 |
| visual_frame | state | [42, 42] | 1 |
| wfx_near | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Matrix::from_rows | n | [0, 2147483647] | 1 |
| add_effect | strength | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| after_doubles | count | [-2147483648, 2147483647] | 2 |
| after_normals | count | [-2147483648, 2147483647] | 2 |
| anomaly_argmax | best | [0, 1000000] | 3 |
| argument_of | default | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| bar_plot | bar_width~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| beam_search | lambda0 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| beam_search | lambda1 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| blocking_flow | limit | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| candidates_of | limit | [-2147483648, 2147483647] | 1 |
| centered_text | width | [-2147483648, 2147483647] | 2 |
| chars_to_string | end | [-2147483648, 2147483647] | 2 |
| civil_from_days | doe | [-2147483648, 2147483647] | 1 |
| civil_from_days | doy | [-2147483648, 2147483647] | 1 |
| civil_from_days | era | [-14695, 14699] | 1 |
| civil_from_days | yoe | [-5883516, 5883516] | 1 |
| compute_alphas | crop | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| compute_alphas | last | [-2147483648, 2147483646] | 1 |
| covariance_matrix | n | [0, 2147483647] | 1 |
| coverage_column | row | [-2147483648, 2147483647] | 1 |
| days_from_civil | day | [-2147483648, 2147483647] | 1 |
| days_from_civil | doe | [-2147483648, 2147483647] | 1 |
| days_from_civil | doy | [-2147483648, 2147483646] | 1 |
| days_from_civil | era | [-5368709, 5368709] | 1 |
| days_from_civil | yoe | [-2147483648, 2147483647] | 1 |
| dot_read_quoted | end | [-2147483647, 2147483647] | 2 |
| encode_labels | index | [0, 1000000] | 18 |
| evalue_ols | estimate | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_to_smd | delta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| falsify_factorial | n | [-2147483648, 2147483647] | 1 |
| falsify_table | width | [105, 105] | 1 |
| fdr_bh_adjust | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| feature_matrix | rows | [-2147483648, 2147483647] | 1 |
| first_columns | count | [-2147483648, 2147483647] | 1 |
| first_indices | count | [-2147483648, 2147483647] | 1 |
| first_indices | limit | [-2147483648, 2147483647] | 1 |
| fold_p_values | limit | [-2147483648, 2147483647] | 2 |
| forest_best_split | n | [0, 2147483647] | 1 |
| format_double | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| frontdoor_data | seed | [-2147483648, 2147483647] | 1 |
| frontdoor_dataset | n | [-2147483648, 2147483647] | 1 |
| indices_between | end | [-2147483648, 2147483647] | 1 |
| kept_strata | smaller | [0, 1000000] | 6 |
| knn_distances | index | [-2147483648, 2147483646] | 12 |
| linear_dataset | rows | [0, 2147483647] | 1 |
| linear_dataset | seed | [-2147483648, 2147483647] | 1 |
| literal_count | count | [0, 1000001] | 6 |
| mask_of | num_players | [-2147483648, 2147483647] | 1 |
| mat_determinant | piv | [0, 1] | 6 |
| mean_of_range | start | [-2147483648, 2147483647] | 2 |
| nearest_score | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| normal_around | count | [-2147483648, 2147483647] | 2 |
| normal_column | count | [-2147483648, 2147483647] | 1 |
| normal_ppf_acklam | p | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| normal_ppf_acklam | q | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| normal_ppf_acklam | r | [-Infinity, Infinity] | 1 |
| normal_sample | count | [-2147483648, 2147483647] | 2 |
| outcome_at | modifier | [0, 0] | 6 |
| sample_event_days | k | [0, 1000001] | 12 |
| scale_number | factor | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| selection_k_folds | n | [-2147483648, 2147483647] | 2 |
| shift_values | source | [-2147483647, 2147483647] | 6 |
| simple_iv_dataset | i | [0, 1000001] | 21 |
| simple_iv_dataset | n | [-2147483648, 2147483647] | 1 |
| solve_lp | best_ratio | [0, 0] | 6 |
| sort_performances | i | [1, 1000001] | 6 |
| sort_performances | j | [-1, 999999] | 15 |
| subset_of_mask | mask | [-2147483648, 2147483647] | 1 |
| svm_kernel | features | [-2147483648, 2147483647] | 2 |
| tokenize_equation | i | [0, 1000006] | 145 |
| trimmed_chars | start | [0, 1000001] | 6 |
| unit_change_row | row | [-2147483648, 2147483647] | 2 |
| validate_cm | n_tests | [0, 1000001] | 6 |
| validate_pd | n_pairs | [-2147483648, 2147483647] | 1 |
| weight_of | treatment | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| BooleanRule::fit | sum | [0, 0] | 12 |
| BooleanRule::new | eps | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| KnnClassifier::new | k | [-2147483648, 2147483647] | 1 |
| NumpyRandom::twist | i | [0, 1000004] | 11 |
| OrderedSet::at | index | [-2147483648, 2147483647] | 1 |
| PathVar::update | from | [-2147483648, 2147483647] | 1 |
| Random::next_gamma | d | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| after_integers | count | [-2147483648, 2147483647] | 1 |
| after_uniforms | count | [-2147483648, 2147483647] | 2 |
| anomaly_argmax | index | [-2147483648, 2147483647] | 1 |
| anomaly_close | actual | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| anomaly_largest | best | [-9.999999999999998e+307, -9.999999999999998e+307] | 1 |
| anomaly_sum_of | index | [-2147483648, 2147483647] | 1 |
| anomaly_sum_of | total | [0, 0] | 1 |
| arrow_width | strength | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| centred_covariance | n | [0, 2147483647] | 1 |
| centred_covariance | s | [0, 0] | 1 |
| civil_from_days | days | [-2147483648, 2147483647] | 1 |
| civil_from_days | year | [-11761516, 11763117] | 1 |
| complete_graph | count | [-2147483648, 2147483647] | 1 |
| compute_alphas | ratio | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| confounded_data | seed | [-2147483648, 2147483647] | 1 |
| confounded_dataset | n | [-2147483648, 2147483647] | 1 |
| days_from_civil | year | [-2147483648, 2147483647] | 1 |
| discrete_ate | control | [0, 0] | 1 |
| discrete_ate | treated | [0, 0] | 1 |
| dot_read_quoted | next | [-2147483647, 2147483647] | 1 |
| empty_pointers | count | [-2147483648, 2147483647] | 1 |
| equal_score_groups | i | [0, 1000001] | 7 |
| equal_score_groups | j | [0, 1000005] | 36 |
| equal_score_groups | m | [0, 2147483647] | 1 |
| evalue_option_near | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_option_near | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| exact_ate | multiplier | [1, 1] | 3 |
| expected_precision | k | [-2147483648, 2147483647] | 2 |
| forest_fit | max_depth | [-2147483648, 2147483647] | 1 |
| forest_predict | total | [0, 0] | 6 |
| index_of_value | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| indexed_labels | count | [-2147483648, 2147483647] | 1 |
| insert_ordered | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| jacobi_eigen | epsilon | [2.220446049250313, 2.220446049250313] | 1 |
| kappa_near | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kernel_run_indices | n | [-2147483648, 2147483647] | 1 |
| kfold_splits | current | [-2147483648, 1000002] | 7 |
| knn_neighbour_rows | k | [-2147483648, 2147483647] | 1 |
| knn_neighbour_rows | n | [0, 2147483647] | 1 |
| linear_dataset | value | [0, 1] | 6 |
| log_loss | probability | [2.2204460492503136e-16, 0.9999999999999998] | 4 |
| mixture_distance | sum | [0, 0] | 1 |
| network_forward | rows | [-2147483648, 2147483647] | 1 |
| network_zeros | length | [-2147483648, 2147483647] | 1 |
| noise_near | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| normal_density | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| numeric_column | index | [-2147483648, 2147483647] | 2 |
| outcome_at | treatment | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| permutation_orders | i | [-2147483648, 2147483645] | 12 |
| permutation_orders | j | [-2147483648, 2147483646] | 12 |
| placebo_categories | n | [-2147483648, 2147483647] | 1 |
| poisson_draw | product | [1, 1] | 1 |
| predictions_of | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 6 |
| propensity_overlap | n | [0, 2147483647] | 1 |
| random_permutation | n | [-2147483648, 2147483647] | 1 |
| read_gml_block | depth | [-1000001, 1000001] | 11 |
| read_gml_block | index | [-2147483648, 2147483647] | 36 |
| round_count | fraction | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| rows_holding | literal | [-2147483648, 2147483647] | 1 |
| sales_dataset | change | [1, 1] | 6 |
| sales_dataset | demand | [1, 1] | 6 |
| sampled_rows | samples | [-2147483648, 2147483647] | 1 |
| squared_distance | row | [-2147483648, 2147483647] | 1 |
| stage_outcomes | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| svm_signed_row | gamma | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| svm_signed_row | index | [-2147483648, 2147483647] | 1 |
| total_variance | total | [0, 0] | 1 |
| tree_build | n_classes | [-2147483648, 2147483647] | 1 |
| tree_leaf_counts | row | [-2147483648, 2147483647] | 2 |
| validate_lmc | n_tests | [0, 1000001] | 6 |
| validate_tpa | n_tests | [0, 1000001] | 6 |
| weight_of | propensity | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| whatif_simple_data | r | [0, 7] | 6 |
| xy_dataset | sd_error~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| add_lagged_edges | head | [0, 1000001] | 7 |
| adjusted_difference | n | [0, 2147483647] | 1 |
| anomaly_normals | count | [-2147483648, 2147483647] | 2 |
| anomaly_row_sum | index | [-2147483648, 2147483647] | 1 |
| anomaly_row_sum | total | [0, 0] | 1 |
| anomaly_scaled | factor | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| argument_of | arguments | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| binary_dataset | effect | [5, 5] | 1 |
| binary_logistic_fit | c | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| centred_covariance | mx | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| centred_covariance | my | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| chars_to_string | start | [-2147483648, 2147483647] | 2 |
| close_enough | estimate | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| combinations | position | [-1, 2147483646] | 36 |
| compute_ci | confidence | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| constant_column | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| constant_test | p_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| cost_of | newly_covered | [0, 1000001] | 6 |
| count_indicator | count | [0, 1000001] | 6 |
| count_indicator | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| covariance_matrix | sum | [0, 0] | 4 |
| days_from_civil | month | [-2147483648, 2147483647] | 1 |
| discrete_column | index | [-2147483648, 2147483647] | 2 |
| dot_attribute_block | i | [-2147483647, 2147483647] | 17 |
| dot_read_quoted | start | [-2147483647, 2147483647] | 1 |
| draw_subset_size | size | [1, 1] | 3 |
| effect_modifier_key | i | [0, 1000001] | 6 |
| empirical_crps | spread | [0, 0] | 1 |
| evalue_near | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_ols | outcome_sd | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| falsify_factorial | out | [1, 1] | 1 |
| fold_p_values | k_folds | [-2147483648, 2147483647] | 2 |
| forest_grow | max_depth | [-2147483648, 2147483647] | 2 |
| holds_graph_bracket | i | [0, 1000001] | 6 |
| holds_graph_bracket | j | [5, 1000009] | 30 |
| indices_between | limit | [-2147483648, 2147483647] | 1 |
| indices_between | start | [-2147483648, 2147483647] | 1 |
| insert_match | distance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| jacobi_eigen | previous | [0, 0] | 1 |
| k_folds_split | k_folds | [-2147483648, 2147483647] | 1 |
| kappa_from_flips | ones | [0, 1000001] | 7 |
| kappa_range | len_kappa | [-2147483648, 2147483647] | 1 |
| kendall_tau | ties_both | [0, 1000004] | 26 |
| kfold_splits | n_splits | [-2147483648, 2147483647] | 1 |
| kmeans_labels | nearest | [0, 2147483646] | 24 |
| knn_distances | squared | [0, 0] | 36 |
| knn_neighbour_rows | hi | [-2147483648, 2147483647] | 6 |
| knn_neighbour_rows | lo | [-2147483647, 2147483647] | 6 |
| largest_layer | largest | [0, 0] | 1 |
| linear_values | weights | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| logistic_fit | max_iter | [-2147483648, 2147483647] | 1 |
| mixture_distance | left | [-2147483648, 2147483647] | 1 |
| network_uniform | bound | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| no_confounding_data | n | [-2147483648, 2147483647] | 1 |
| noise_model_call | open | [-1, 1000000] | 3 |
| number_of_class | count | [0, 1000001] | 6 |
| numbered_labels | count | [-2147483648, 2147483647] | 1 |
| pearson | variance_left | [0, 0] | 1 |
| plot | causal_strengths | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| random_graph | num_vars | [-2147483648, 2147483647] | 1 |
| sample_reference | seed | [-2147483648, 2147483647] | 1 |
| search_cumulative | low | [0, 1073741824] | 3 |
| shift_discrete | source | [-2147483647, 2147483647] | 6 |
| swap_first_row | target | [-1, 1000000] | 6 |
| tree_best_split | total | [0, 2147483647] | 1 |
| tree_counts | n_classes | [-2147483648, 2147483647] | 1 |
| weight_of_subset | size | [-2147483648, 2147483647] | 1 |
| whatif_count_of | count | [0, 1000001] | 6 |
| whatif_near | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| BooleanRule::new | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoSampler::do_sample | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| GraphLearner::of | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Matrix::from_columns | p | [0, 2147483647] | 1 |
| Matrix::from_flat | cols | [-2147483648, 2147483647] | 1 |
| Matrix::from_flat | rows | [-2147483648, 2147483647] | 1 |
| NumStrata::fixed | count | [-2147483648, 2147483647] | 1 |
| Random::next_int | bound | [-2147483648, 2147483647] | 1 |
| anomaly_close | expected | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| anomaly_uniforms | count | [-2147483648, 2147483647] | 2 |
| apply_meek_rules | count | [-2147483648, 2147483647] | 1 |
| approximate_mode | draws | [-2147483648, 2147483647] | 2 |
| approximate_mode | total | [-2147483648, 2147483647] | 2 |
| bar_plot | uncertainties | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| beam_search | next_bound | [9.999999999999998e+307, 9.999999999999998e+307] | 5 |
| collect_combinations | i | [-2147483648, 2147483647] | 6 |
| cost_of | negative_cover | [0, 0] | 1 |
| cost_of | positive_cover | [0, 0] | 1 |
| effect_modifier_data | n | [-2147483648, 2147483647] | 1 |
| evalue_threshold | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_to_smd | estimate | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| fit_mixture | components | [-2147483648, 2147483647] | 1 |
| fitting_near | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| fitting_repeated | count | [-2147483648, 2147483647] | 1 |
| fitting_repeated | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| forest_predict_row | row | [-2147483648, 2147483647] | 2 |
| frontdoor_dataset | seed | [-2147483648, 2147483647] | 1 |
| geometric_median | moved | [0, 0] | 2 |
| geometric_median | total | [0, 0] | 2 |
| group_rows | num_columns | [-2147483648, 2147483647] | 2 |
| hermitian_pinv | largest | [0, 0] | 1 |
| influence_uniforms | low | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| initial_means | distance | [-1, -1] | 12 |
| kappa_from_flips | zeros | [0, 1000001] | 7 |
| kendall_tau | concordant | [0, 1000004] | 26 |
| kendall_tau | discordant | [0, 1000004] | 26 |
| kernel_constant | length | [-2147483648, 2147483647] | 1 |
| kernel_product_sum | sum | [0, 0] | 1 |
| kfold_splits | fold_size | [-2147483648, 1] | 1 |
| kfold_splits | remainder | [-2147483646, 2147483646] | 1 |
| kmeans_labels | clusters | [-2147483648, 2147483647] | 2 |
| knn_neighbour_rows | mid | [-2147483648, 2147483647] | 5 |
| knn_predict | neighbours | [-2147483648, 2147483647] | 1 |
| linear_dataset | product | [1, 1] | 6 |
| mixture_distance | right | [-2147483648, 2147483647] | 1 |
| network_direction | last | [0, 2147483646] | 1 |
| network_sizes | features | [-2147483648, 2147483647] | 1 |
| normal_ppf_acklam | plow | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| partial_r2 | t_statistic | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| pearson | variance_right | [0, 0] | 1 |
| pearson_corr | numerator | [0, 0] | 1 |
| permutation_orders | low | [1, 2147483646] | 13 |
| powered_distance | total | [0, 0] | 1 |
| residual_differences | n | [0, 2147483647] | 1 |
| robustness_value | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rows_between | remaining | [-2147483648, 2147483647] | 7 |
| sample_event_days | days | [-2147483648, 2147483647] | 2 |
| sample_event_days | take | [-2147483648, 2147483647] | 2 |
| search_cumulative | high | [-1, 2147483646] | 3 |
| selection_k_folds | size | [-429496729, 429496730] | 12 |
| shuffle_split | num_test | [-2147483648, 2147483647] | 1 |
| shuffled_indices | count | [-2147483648, 2147483647] | 2 |
| silhouette_score | total | [0, 0] | 1 |
| simple_iv_dataset | beta | [10, 10] | 1 |
| simple_iv_dataset | rows | [0, 2147483647] | 1 |
| simple_iv_dataset | seed | [-2147483648, 2147483647] | 1 |
| smallest_indices | limit | [-2147483648, 2147483647] | 1 |
| squared_distance | total | [0, 0] | 7 |
| stats_scaled_sum | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| stratified_folds | folds | [-2147483648, 2147483647] | 3 |
| string_level_index | low | [0, 1073741824] | 3 |
| train_regressions | last | [-2147483648, 2147483646] | 1 |
| tree_best_split | column | [0, 1000000] | 2 |
| tree_best_split | left_n | [1, 2147483646] | 3 |
| tree_distinct | distinct | [0, 1000001] | 6 |
| whatif_ace_noise | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| within_tolerance | truth | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| GraphLearner::new | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| LinearConfig::new | beta~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| NumpyRandom::normal | loc | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| NumpyRandom::randn | cols | [-2147483648, 2147483647] | 1 |
| NumpyRandom::randn | rows | [-2147483648, 2147483647] | 1 |
| NumpyRandom::twist | last | [623, 623] | 1 |
| StochasticModel::beta | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| StochasticModel::beta | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| add_white_noise | std_dev | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| anomaly_close | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| approximate_mode | needed | [-2147483648, 2147483647] | 2 |
| arrow_width_of | strength | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| binary_logistic_fit | tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| brute_force_ate | atc_sum | [0, 0] | 1 |
| brute_force_ate | att_sum | [0, 0] | 1 |
| candidates_of | threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| compute_columns | weights | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| confounded_dataset | seed | [-2147483648, 2147483647] | 1 |
| days_from_civil | shifted | [-2147483648, 2147483647] | 1 |
| dot_chars_to_string | end | [-2147483648, 2147483647] | 1 |
| dot_read_identifier | end | [-2147483648, 2147483647] | 2 |
| effect_modifier_key | row | [-2147483648, 2147483647] | 1 |
| empirical_crps | distance | [0, 0] | 1 |
| empirical_crps | observed | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evaluate_equation | nrows | [-2147483648, 2147483647] | 1 |
| evaluation_close | actual | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_is_present | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| f1_score | true_positives | [-999999, 1000001] | 36 |
| fdr_bonferroni_adjust | m | [0, 2147483647] | 1 |
| forest_best_split | total | [0, 0] | 1 |
| gml_chars_to_string | end | [-2147483648, 2147483647] | 2 |
| identify_frontdoor | size | [1, 1000001] | 6 |
| influence_normals | count | [-2147483648, 2147483647] | 2 |
| influence_normals | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| influence_scaled | factor | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| influence_uniforms | high | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kernel_sample_indices | n | [-2147483648, 2147483647] | 1 |
| knn_neighbour_rows | left | [-1000002, 2147483646] | 4 |
| linear_dataset | modifier | [0, 0] | 6 |
| mask_of_all | num_players | [-2147483648, 2147483647] | 1 |
| network_direction | count | [0, 2147483647] | 1 |
| network_direction | index | [-1, 2147483646] | 6 |
| network_max_abs | largest | [0, 0] | 1 |
| normal_density | variance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| normal_ppf_acklam | phigh | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| parse_time_lag | exponent | [0, 0] | 1 |
| parse_time_lag | fraction | [0, 1000001] | 6 |
| parse_time_lag | mantissa | [0, 0] | 1 |
| permutation_orders | high | [-2147483648, 2147483646] | 13 |
| perturb_variables | noise | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| read_gml_block | position | [-2147483648, 2147483647] | 1 |
| refute_bootstrap | noise~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| root_column | num_samples | [-2147483648, 2147483647] | 1 |
| sample_covariance | total | [0, 0] | 4 |
| sample_event_days | count | [-2147483648, 2147483647] | 2 |
| shuffle_split | num_train | [-2147483648, 2147483647] | 1 |
| silhouette_score | within | [0, 0] | 5 |
| strength_label | strength | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| string_level_index | high | [-1, 2147483646] | 3 |
| strip_parentheses | start | [0, 1000001] | 6 |
| svm_signed_row | features | [-2147483648, 2147483647] | 1 |
| svm_signed_row | row_sign | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| tokenize_equation | start | [0, 1000002] | 12 |
| train_regressions | group | [-2147483648, 2147483645] | 2 |
| tree_best_split | right_n | [-2147483646, 2147483646] | 3 |
| unadjusted_difference | n | [0, 2147483647] | 1 |
| with_column_value | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| BooleanRule::new | lambda0 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| BooleanRule::new | lambda1 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CatBoostEncoder::fit | sum | [0, 0] | 2 |
| DataFrame::mask_eq | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DataFrame::mask_ne | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| NumpyRandom::bernoulli | p | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| NumpyRandom::randint | rng | [1, 2147483646] | 1 |
| NumpyRandom::uniform | low | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Random::next_gamma | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Random::next_gamma | shape | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Random::next_gamma | value | [0, 0] | 1 |
| add_subsets_of_size | size | [-2147483648, 2147483647] | 1 |
| arrow_width | max_strength | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| auto_linear_labels | value | [0, 0] | 6 |
| auto_linear_target | value | [0, 0] | 6 |
| binary_dataset | treatment | [0, 1] | 6 |
| categorical_sample | count | [-2147483648, 2147483647] | 2 |
| change_attribution_are | y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| combinations | num_players | [-2147483648, 2147483647] | 1 |
| correlation_matrix | count | [0, 2147483647] | 1 |
| correlation_matrix | value | [1, 1] | 4 |
| cost_of | background_cover | [0, 0] | 1 |
| crps_interpretation | crps | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| distance_between | squared | [0, 0] | 2 |
| dot_handle_name | position | [-2147483648, 2147483647] | 1 |
| dot_read_quoted | position | [-2147483648, 2147483647] | 1 |
| dot_starts_with | position | [-2147483648, 2147483647] | 1 |
| draw_samples | num_samples | [-2147483648, 2147483647] | 1 |
| evaluation_normals | count | [-2147483648, 2147483647] | 1 |
| evaluation_offset | offset | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evaluation_scaled | factor | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_md | standard_error | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_or_to_rr | estimate | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| exponential_sample | count | [-2147483648, 2147483647] | 2 |
| exponential_sample | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| fdr_bh_adjust | reject_max | [-1, 2147483646] | 3 |
| feature_relevance_near | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| feature_relevance_near | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| forest_best_split | best_k | [-1, 1] | 5 |
| forest_best_split | left_n | [1, 1] | 4 |
| forest_grow | max_features | [-2147483648, 2147483647] | 2 |
| geometric_median | squared | [0, 0] | 4 |
| influence_uniforms | count | [-2147483648, 2147483647] | 1 |
| initial_means | components | [-2147483648, 2147483647] | 1 |
| kappa_from_flips | flipped | [0, 1000001] | 36 |
| kernel_rit_statistic | sum | [0, 0] | 1 |
| knn_neighbour_rows | bound | [1.0000000000000002e+300, 1.0000000000000002e+300] | 3 |
| knn_neighbour_rows | count | [-2147483648, 2147483647] | 1 |
| knn_neighbour_rows | right | [-1000000, 2147483647] | 4 |
| kth_distance_in_column | k | [-2147483648, 2147483647] | 1 |
| kth_distance_in_column | n | [0, 2147483647] | 1 |
| linear_gaussian_dag | rows | [-2147483648, 2147483647] | 1 |
| mean_of_column_range | end | [-2147483648, 2147483647] | 2 |
| mean_of_column_range | sum | [0, 0] | 2 |
| mean_squared_error | total | [0, 0] | 1 |
| mechanism_near | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| ml_categorical_row | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| nearest_rows | num_matches | [-2147483648, 2147483647] | 1 |
| no_confounding_data | seed | [-2147483648, 2147483647] | 1 |
| no_confounding_dataset | n | [-2147483648, 2147483647] | 1 |
| noise_model_of | arguments | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| permutation_orders | count | [-2147483648, 2147483647] | 1 |
| permute_outcome | fraction | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| powered_distance | columns | [-2147483648, 2147483647] | 1 |
| predictions_of | intercept | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| reduced_distance | largest | [0, 0] | 1 |
| reestimate | control_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| regression_based | k_folds | [-2147483648, 2147483647] | 1 |
| relationship_test_size | n | [-2147483648, 2147483647] | 1 |
| relative_frequency | count | [-999999, 1000001] | 6 |
| sample_reference | counter | [-2147483648, 2147483647] | 7 |
| search_cumulative | middle | [0, 1073741823] | 2 |
| search_cumulative | target | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| shapley_set_function | sum | [0, 0] | 1 |
| silhouette_score | counted | [0, 1000001] | 6 |
| strata_groups | num_strata | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| strata_labels | num_strata | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| validate_cm | n_violations | [0, 1000001] | 6 |
| validate_pd | n_violations | [0, 1000001] | 6 |
| BooleanRule::fit | smallest | [0, 0] | 6 |
| BooleanRule::new | iter_max | [-2147483648, 2147483647] | 1 |
| CausalEstimate::new | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| FisherZ::is_independent | x | [-2147483648, 2147483647] | 1 |
| FisherZ::is_independent | y | [-2147483648, 2147483647] | 1 |
| KnnModel::predict_row | sum | [0, 0] | 1 |
| NumpyRandom::normal | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| NumpyRandom::randint | high | [-2147483648, 2147483647] | 1 |
| NumpyRandom::uniform | high | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| RulesetEstimator::fit | dim | [0, 2147483647] | 1 |
| adjusted_difference | total | [0, 0] | 1 |
| anomaly_total_score | count | [-999999, 1000001] | 6 |
| auto_ml_linear_data | value | [0, 0] | 6 |
| bar_plot | xticks_rotation~ | [-2147483648, 2147483647] | 1 |
| calc_arrow_width | strength | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| change_attribution_are | x1 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| change_attribution_are | x2 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| clip_propensity_score | low | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| cms_bootstrap_subset | size | [0, 0] | 1 |
| collect_combinations | size | [-2147483648, 2147483647] | 2 |
| compute_alphas | num_groups | [-2147483648, 2147483647] | 1 |
| covariate_matrix | features | [0, 6] | 1 |
| crps_categorical | observed | [0, 1] | 36 |
| distance_matching_frame | t | [0, 1] | 6 |
| dot_attribute_block | start | [-2147483647, 2147483647] | 4 |
| dot_chars_to_string | start | [-2147483648, 2147483647] | 1 |
| dot_read_identifier | start | [-2147483648, 2147483647] | 1 |
| effect_modifier_data | seed | [-2147483648, 2147483647] | 1 |
| effect_modifier_dataset | n | [-2147483648, 2147483647] | 1 |
| estimate_entropy_kmeans | k | [1, 1] | 1 |
| evaluation_close | expected | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_ols | standard_error | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_threshold | baseline | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| forest_max_features | count | [1, 1000001] | 6 |
| frame_row_is_complete | row | [-2147483648, 2147483647] | 2 |
| generalised_cov_based | sum | [0, 0] | 1 |
| gml_chars_to_string | start | [-2147483648, 2147483647] | 2 |
| kappa_list_near | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kappa_range | frac_strength | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kept_strata | control_units | [0, 1000001] | 36 |
| kept_strata | treated_units | [0, 1000001] | 36 |
| kernel_add_diagonal | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kernel_mean_p_value | total | [0, 0] | 1 |
| kernel_sum_of_squares | sum | [0, 0] | 1 |
| linear_values | num_samples | [-2147483648, 2147483647] | 1 |
| network_bias_offset | layer | [-2147483648, 2147483647] | 1 |
| normal_column | num_samples | [-2147483648, 2147483647] | 1 |
| nystroem_fit | n_components | [-2147483648, 2147483647] | 1 |
| permutation_summary | count | [0, 1000001] | 6 |
| polynomial_combinations | n | [-2147483648, 2147483647] | 2 |
| polynomial_features | value | [1, 1] | 3 |
| polynomial_near | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| powered_distance | exponent | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| random_node_pair | num_vars | [-2147483648, 2147483647] | 1 |
| rank_based_scores | p_value | [1, 1] | 6 |
| regression_score_of | count | [0, 1000001] | 6 |
| regression_score_of | total | [0, 0] | 1 |
| scm_constant_column | count | [-2147483648, 2147483647] | 1 |
| scm_constant_column | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| select_pair_indices | count | [-2147483648, 2147483647] | 2 |
| selection_k_folds | current | [-1717986916, 1717986920] | 14 |
| shapley_values_exact | mask | [0, 0] | 8 |
| shapley_values_exact | size | [0, 1000001] | 48 |
| stats_normal_column | count | [-2147483648, 2147483647] | 2 |
| stochastic_near | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| string_level_index | middle | [0, 1073741823] | 2 |
| subset_of_all | num_players | [-2147483648, 2147483647] | 1 |
| tree_best_split | n_classes | [-2147483648, 2147483647] | 1 |
| uncertainty_normals | count | [-2147483648, 2147483647] | 1 |
| uncertainty_scaled | factor | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| unit_change_normals | count | [-2147483648, 2147483647] | 2 |
| unit_change_scaled | factor | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| unobserved_refute | kappa_t | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| unobserved_refute | kappa_y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| validate_lmc | n_violations | [0, 1000001] | 6 |
| validate_tpa | n_violations | [0, 1000001] | 6 |
| within_tolerance | estimate | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| BooleanRule::fit | iteration | [0, 1000001] | 7 |
| CatBoostEncoder::fit | count | [0, 1000001] | 12 |
| CausalModel::do_operator | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DgpConfig::new | percentile~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| NumpyRandom::permutation | i | [-2147483648, 2147483646] | 3 |
| auto_multiclass_frame | cat1 | [-1, 1] | 6 |
| auto_multiclass_frame | cat2 | [-2, 2] | 6 |
| binary_logistic_fit | change | [0, 0] | 10 |
| binary_treatment_dataset | n | [-2147483648, 2147483647] | 1 |
| bootstrap_refutation | noise | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| build_flow_network | cost_of | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| choose_weighted | cumulative | [0, 0] | 1 |
| clip_propensity_score | high | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| clip_propensity_scores | low | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| collect_combinations | start | [-2147483648, 2147483647] | 2 |
| column_distance | difference | [-Infinity, Infinity] | 1 |
| decode_noise_features | best | [0, 1000000] | 108 |
| discrete_ate | control_count | [0, 1000001] | 6 |
| discrete_ate | treated_count | [0, 1000001] | 6 |
| e_step | total_concentration | [0, 0] | 1 |
| evaluation_close | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evaluation_mechanism | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_ols | treatment_delta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| feature_relevance_sample | _ | [-2147483648, 2147483647] | 1 |
| flip_with_confounder | alpha | [-Infinity, Infinity] | 1 |
| forest_best_split | left_sum | [0, 0] | 2 |
| get_random_node_pair | count | [-2147483648, 2147483647] | 1 |
| graphviz_plot | max_strength | [0, 0] | 1 |
| kappa_from_flips | len_kappa | [-2147483648, 2147483647] | 1 |
| kernel_scale_matrix | factor | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kth_distance_in_column | low | [0, 1073741824] | 3 |
| maximum_flow_residual | head | [0, 1000001] | 14 |
| mean_deviation_scores | mean | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| mean_of_column_range | start | [-2147483648, 2147483647] | 2 |
| network_weight_count | count | [0, 0] | 1 |
| networkx_plot | max_strength | [0, 0] | 1 |
| number_of_categories | total | [0, 0] | 1 |
| number_of_clusters | largest | [-1, -1] | 1 |
| parse_equation_number | sign | [-1, 1] | 2 |
| polynomial_features | degree | [-2147483648, 2147483647] | 1 |
| polynomial_max_error | worst | [0, 0] | 1 |
| quantile_is_valid | quantile | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| reestimate | treatment_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| remaining_literals | literal | [-2147483648, 2147483647] | 1 |
| same_effect_modifier_row | a | [-2147483648, 2147483647] | 1 |
| same_effect_modifier_row | b | [-2147483648, 2147483647] | 1 |
| same_effect_modifier_row | i | [0, 1000001] | 6 |
| select_pair_indices | length | [-2147483648, 2147483647] | 2 |
| shapley_set_function | model | [0, 0] | 2 |
| shapley_values_exact | other | [1, 1] | 40 |
| shapley_values_exact | total | [0, 0] | 4 |
| shortest_distance | distance | [0, 1000001] | 6 |
| stage_effect | control_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| stratified_shuffle_split | n | [0, 2147483647] | 1 |
| subset_of_mask | num_players | [-2147483648, 2147483647] | 1 |
| test_significance | estimate | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| tree_best_split | best_score | [0, 0] | 1 |
| tree_zero_counts | n_classes | [-2147483648, 2147483647] | 1 |
| unit_change_row | num_inputs | [0, 2147483647] | 2 |
| weighted_least_squares | sum | [0, 0] | 6 |
| whatif_discrete_data | label | [-1, 1] | 6 |
| within_tolerance | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DataFrame::mask_range | lower | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DataFrame::mask_range | upper | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| KnnClassifier::predict | best | [0, 1] | 18 |
| NumpyRandom::randint | result | [0, 0] | 1 |
| Rng::three_level_category | p | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| SalesConfig::new | start_day~ | [-2147483648, 2147483647] | 1 |
| StochasticModel::normal | loc | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| TemporalGraph::add_edge | lag | [-2147483648, 2147483647] | 1 |
| anomaly_uniforms_five | count | [-2147483648, 2147483647] | 2 |
| arrow_width_of | max_strength | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| bootstrap_significance | half | [-999999.5, 1000001] | 11 |
| categorical_sample | category | [-1, 2147483646] | 36 |
| check_convergence | threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| clip_propensity_score | score | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| clip_propensity_score | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 3 |
| clip_propensity_scores | high | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| compute_columns | num_samples | [-2147483648, 2147483647] | 1 |
| constant_column | num_samples | [-2147483648, 2147483647] | 1 |
| coverage_column | num_columns | [-2147483648, 2147483647] | 1 |
| do_sample | treatment_values~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| draw_subset_size | cumulative | [0, 0] | 1 |
| draw_training_rows | fraction | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| falsify_p_value_near | actual | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| fdr_bonferroni_adjust | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| forest_best_split | best_gain | [0, 0] | 1 |
| gammaq_continued_fraction | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| gammaq_continued_fraction | b | [-Infinity, Infinity] | 6 |
| gammaq_continued_fraction | c | [0.9999999999999993, 1.0000000000000007] | 6 |
| gammaq_continued_fraction | d | [1.0000000000000007, 1.0000000000000007] | 5 |
| gammaq_continued_fraction | i | [1, 1000] | 6 |
| gammaq_continued_fraction | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| has_valid_neighbour_count | k | [-2147483648, 2147483647] | 1 |
| initial_means | best_distance | [-1, -1] | 6 |
| is_probability_matrix | total | [0, 0] | 2 |
| is_probability_vector | total | [0, 0] | 1 |
| kernel_euclidean_distance | i | [-2147483648, 2147483647] | 2 |
| kernel_euclidean_distance | j | [-2147483648, 2147483647] | 2 |
| kernel_sample_indices | count | [-2147483648, 2147483647] | 1 |
| kernel_sample_indices | limit | [-2147483648, 2147483647] | 1 |
| knn_distances_of_a_column | k | [-2147483648, 2147483647] | 1 |
| knn_distances_of_a_column | n | [0, 2147483647] | 1 |
| knn_neighbour_rows | position | [0, 0] | 6 |
| kth_distance_in_column | high | [0, 2147483647] | 3 |
| kth_distance_in_column | left | [-1, 1073741823] | 11 |
| label_and_strength | strength | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| mat_determinant | determinant | [-1, 1] | 2 |
| mean_of_column_range | column | [-2147483648, 2147483647] | 2 |
| median_deviation_scores | mad | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| ml_categorical_fixture | rows | [-2147483648, 2147483647] | 1 |
| network_weight_offset | layer | [-2147483648, 2147483647] | 1 |
| no_confounding_dataset | seed | [-2147483648, 2147483647] | 1 |
| nonlinear_set_function | size | [0, 1000001] | 6 |
| notebook_close_enough | truth | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| parse_equation_number | index | [0, 1000005] | 13 |
| parse_equation_number | place | [-100000, 100000] | 6 |
| parse_equation_number | value | [0, 0] | 1 |
| permute_outcome | probability | [-8.988465674311579e+307, 8.988465674311579e+307] | 1 |
| placebo_dataset | num_samples | [-2147483648, 2147483647] | 1 |
| positive_probabilities | crop | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| selection_k_folds | fold_size | [-429496729, 429496729] | 2 |
| selection_k_folds | remainder | [-4, 4] | 2 |
| shapley_values_exact | others | [-2147483648, 2147483646] | 2 |
| stochastic_normal_rows | rows | [-2147483648, 2147483647] | 1 |
| stratified_folds | train_size | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| stratified_folds | xfit_folds | [-2147483648, 2147483647] | 1 |
| tree_build | min_samples_leaf | [-2147483648, 2147483647] | 1 |
| truncated_strength | strength | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| BooleanRule::greedy_round | xi | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalModel::refute_graph | k~ | [-2147483648, 2147483647] | 1 |
| SalesConfig::new | start_year~ | [-2147483648, 2147483647] | 1 |
| StochasticModel::laplace | loc | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| StochasticModel::uniform | loc | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| adjust_p_values | all_p_values | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| approx_kernel_based | num_runs | [-2147483648, 2147483647] | 1 |
| auto_non_linear_target | value | [0, 0] | 6 |
| binary_logistic_fit | max_iter | [-2147483648, 2147483647] | 2 |
| choose_without_replacement | n | [-2147483648, 2147483647] | 1 |
| collect_combinations | missing | [-2147483648, 2147483647] | 2 |
| crps | num_conditional_samples | [-2147483648, 2147483647] | 1 |
| discrete_probabilities | total | [0, 0] | 1 |
| dot_attribute_block | position | [-2147483648, 2147483647] | 1 |
| dot_read_identifier | position | [-2147483648, 2147483647] | 1 |
| effect_modifier_dataset | seed | [-2147483648, 2147483647] | 1 |
| evaluate_prefix_subsets | mask | [0, 0] | 2 |
| evalue_option_near | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| influence_strength | strengths | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| initial_responsibilities | sum | [0, 0] | 6 |
| instrumental_variable_data | n | [-2147483648, 2147483647] | 1 |
| intrinsic_causal_influence | _ | [-2147483648, 2147483647] | 1 |
| kernel_gaussian_kernel | width | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kth_distance_in_column | right | [0, 1073741828] | 11 |
| kth_distance_in_column | taken | [0, 1000001] | 6 |
| kth_distance_in_column | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| map_equation_values | function | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| mixture_squared_distance | sum | [0, 0] | 2 |
| network_weight_offset | offset | [0, 0] | 1 |
| noise_categorical_data | shift | [0, 1] | 12 |
| noise_columns_near | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| nonlinear_set_function | value | [0, 0] | 1 |
| normal_significance | estimate | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| partial_r2 | degree_of_freedom | [-2147483648, 2147483647] | 1 |
| positive_probabilities | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 12 |
| relationship_training_size | n | [-2147483648, 2147483647] | 1 |
| replace_keyword_and_commas | i | [0, 0] | 2 |
| robustness_value | t_statistic | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| sample_without_replacement | n | [-2147483648, 2147483647] | 1 |
| simple_ordered_tree | num_vars | [-2147483648, 2147483647] | 1 |
| stage_effect | treatment_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| state_propensity_score | total | [0, 0] | 6 |
| train_classifiers | num_groups | [-2147483648, 2147483647] | 1 |
| train_regressions | num_groups | [-2147483648, 2147483647] | 1 |
| tree_build | min_samples_split | [-2147483648, 2147483647] | 1 |
| variable_kinds | _destructured | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| weight_of_subset | high_weight | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| weight_of_subset | num_players | [-2147483648, 2147483647] | 1 |
| CausalEstimate::set_p_value | p | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DensityEstimator::density | sum | [0, 0] | 6 |
| DoSampler::sample_kernel | mean | [0, 0] | 6 |
| Rng::three_level_category | low | [-1.4381545078898526e+308, 1.4381545078898526e+308] | 1 |
| SalesConfig::new | start_month~ | [-2147483648, 2147483647] | 1 |
| StochasticModel::normal | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Transformation::noise | std_dev | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| auto_ml_linear_data | noise_std | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| binary_logistic_fit | iteration | [0, 1000001] | 12 |
| bootstrap_dataset | num_samples | [-2147483648, 2147483647] | 1 |
| calc_arrow_width | max_strength | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| categorical_sample | cumulative | [0, 0] | 12 |
| clamp_probability | probability | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| classification_score_of | count | [0, 1000001] | 6 |
| classification_score_of | total | [0, 0] | 1 |
| cms_bootstrap_subset | fraction | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| correct_classifications | count | [0, 1000001] | 6 |
| distance_matching_frame | state | [42, 42] | 1 |
| evalue_md | no_effect_baseline~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_or | no_effect_baseline~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_rr | no_effect_baseline~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| falsify_graph | significance_ci | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| falsify_p_value_near | expected | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| flip_with_confounder | strength | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| forest_best_split | left_square | [0, 0] | 2 |
| forest_sorted_samples | feature | [-2147483648, 2147483647] | 1 |
| get_simple_ordered_tree | count | [-2147483648, 2147483647] | 1 |
| kernel_gamma_p_value | var_appr | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kernel_rit_mean_p_value | total | [0, 0] | 1 |
| kth_distance_in_column | middle | [0, 1073741823] | 2 |
| kth_distance_in_column | result | [0, 0] | 1 |
| merge_p_values_average | result | [1, 1] | 1 |
| ml_categorical_fixture | effect | [-5, 10] | 6 |
| observed_covariate_e_value | ci | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| polynomial_combinations | start | [-2147483648, 2147483647] | 2 |
| refute_causal_structure | index | [0, 1000004] | 13 |
| relationship_test_size | wanted | [-2147483648, 2147483647] | 1 |
| silhouette_score | within_count | [0, 1000001] | 30 |
| stratified_folds | random_state | [-2147483648, 2147483647] | 1 |
| suite_dataset | num_instruments | [-2147483648, 2147483647] | 1 |
| unit_change_linear | num_inputs | [0, 2147483647] | 1 |
| variance_of_matching_values | n | [0, 2147483647] | 1 |
| xy_dataset | num_common_causes~ | [-2147483648, 2147483647] | 1 |
| BooleanRule::greedy_round | best | [-1, 0] | 18 |
| BooleanRule::solve_program | sum | [0, 0] | 6 |
| CausalEstimator::do_operator | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| FisherZ::partial_correlation | x | [-2147483648, 2147483647] | 1 |
| FisherZ::partial_correlation | y | [-2147483648, 2147483647] | 1 |
| FlowNetwork::add_edge | capacity | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| NumpyRandom::permutation | count | [-2147483648, 2147483647] | 1 |
| Regressor::nearest_neighbour | k | [-2147483648, 2147483647] | 1 |
| RequiredVariables::count | count | [-2147483648, 2147483647] | 1 |
| StochasticModel::laplace | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| StochasticModel::uniform | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| auto_ml_regression_score | count | [0, 1000001] | 6 |
| auto_ml_regression_score | total | [0, 0] | 1 |
| auto_ml_train_test_split | count | [-2147483648, 2147483647] | 1 |
| change_attribution_is | expected | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| compare_effect_modifier_rows | a | [-2147483648, 2147483647] | 1 |
| compare_effect_modifier_rows | b | [-2147483648, 2147483647] | 1 |
| compare_effect_modifier_rows | i | [0, 1000001] | 6 |
| count_nodes_vertically | largest | [0, 0] | 1 |
| entropy_of_probabilities | total | [0, 0] | 1 |
| evalue_ols | no_effect_baseline~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| forest_best_split | best_feature | [-1, -1] | 1 |
| forest_best_split | total_square | [0, 0] | 1 |
| gammaq_continued_fraction | tiny | [1.0000000000000007, 1.0000000000000007] | 1 |
| graphviz_plot | causal_strengths | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| initial_responsibilities | scale | [1, 1] | 1 |
| kappa_from_flips | frac_strength | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kept_strata | clipping_threshold | [-2147483648, 2147483647] | 1 |
| kernel_categorical_frame | klass | [0, 1] | 6 |
| kernel_gamma_p_value | mean_appr | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kernel_gamma_p_value | statistic | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kernel_gaussian_kernel | squared | [0, 0] | 4 |
| kmeans_labels | nearest_distance | [-1, -1] | 8 |
| knn_distances_of_a_column | left | [-1000001, 2147483645] | 12 |
| median_deviation_scores | median | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| mixture_squared_distance | index | [-2147483648, 2147483647] | 2 |
| network_loss_and_gradient | rows | [-2147483648, 2147483647] | 1 |
| networkx_plot | causal_strengths | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| notebook_close_enough | estimate | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| polynomial_combinations | length | [-2147483648, 2147483647] | 2 |
| polynomial_normal_columns | rows | [-2147483648, 2147483647] | 1 |
| propensity_overlap | overlap_eps | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| refute_bootstrap | control_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rows_without_replacement | count | [-2147483648, 2147483647] | 1 |
| selection_stratified_k_folds | n | [0, 2147483647] | 1 |
| shapley_values_agree | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| significance_simulations | count | [-2147483648, 2147483647] | 1 |
| symbolic_discontinuity_frame | t | [0, 1] | 6 |
| validate_cm | significance_level | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| validate_pd | significance_level | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoSampler::weighted_bootstrap | n | [0, 2147483647] | 1 |
| PricingInstance::compute_LB | rp0 | [0, 0] | 1 |
| add_subsets_of_size | high_weight | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| add_subsets_of_size | num_players | [-2147483648, 2147483647] | 1 |
| adjusted_difference | control_sum | [0, 0] | 2 |
| adjusted_difference | treated_sum | [0, 0] | 2 |
| anomaly_assert_scores | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| auto_encode | catboost_threshold~ | [-2147483648, 2147483647] | 1 |
| auto_ml_linear_data | num_samples | [-2147483648, 2147483647] | 1 |
| bootstrap_significance | estimate | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| change_attribution_is | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| choose_without_replacement | size | [-2147483648, 2147483647] | 1 |
| cms_mechanism_count_query | count | [-999999, 1000001] | 6 |
| confidence_intervals | dimensions | [-1, -1] | 1 |
| discrete_level_indices | position | [0, 0] | 6 |
| find_valid_adjustment_sets | size | [0, 2147483647] | 3 |
| forest_candidate_features | count | [-2147483648, 2147483647] | 1 |
| instrumental_variable_data | seed | [-2147483648, 2147483647] | 1 |
| instrumental_variable_dataset | n | [-2147483648, 2147483647] | 1 |
| kernel_based | bootstrap_num_runs | [-2147483648, 2147483647] | 1 |
| kernel_center_kernel_matrix | sum | [0, 0] | 6 |
| kernel_pseudo_inverse | max_value | [0, 0] | 1 |
| knn_distances_of_a_column | right | [1, 2147483647] | 12 |
| knn_distances_of_a_column | taken | [0, 1000001] | 12 |
| marginal_nonlinear_labels | total | [0, 0] | 1 |
| mechanism_arrays_near | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| network_loss_and_gradient | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| network_loss_and_gradient | total | [0, 0] | 5 |
| parent_relevance | max_batch_size | [-2147483648, 2147483647] | 1 |
| stochastic_parameter | parameters | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| subset_size_probabilities | total | [0, 0] | 1 |
| suite_dataset | num_common_causes | [-2147483648, 2147483647] | 1 |
| validate_lmc | significance_level | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| BooleanRule::round_rules | best_xi | [0.01, 0.01] | 1 |
| CausalEstimator::intervene | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalRefutation::new | new_effect | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DimensionalityReducer::new | ndims | [-2147483648, 2147483647] | 1 |
| DimensionalityReducer::pca | ndims | [-2147483648, 2147483647] | 1 |
| PermuteNodes::new | n_permutations | [-2147483648, 2147483647] | 1 |
| Rng::three_level_category | middle | [-Infinity, Infinity] | 1 |
| Transformation::permute | fraction | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| assert_local_markov_test | p_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| auto_ml_three_class_labels | count | [-2147483648, 2147483647] | 1 |
| average_treatment_effect | weights | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| change_attribution_are | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| change_attribution_data | num_rows | [-2147483648, 2147483647] | 2 |
| combine_equation_values | function | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| create_graph_from_csv_text | index | [0, 1000004] | 16 |
| create_polynomial_function | power | [0, 2147483647] | 6 |
| cross_fitted_propensity_scores | n | [0, 2147483647] | 1 |
| distribution_change_uniforms | low | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| entropy_of_probabilities | entropy | [0, 0] | 1 |
| estimate_direct_strength | average | [0, 0] | 1 |
| evaluate_all_subsets | num_players | [-2147483648, 2147483647] | 1 |
| evaluation_mechanism | coefficient | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| falsify_graph | significance_level | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| feature_relevance_near | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| find_valid_adjustment_sets | count | [0, 2147483647] | 1 |
| forest_best_split | best_threshold | [0, 0] | 1 |
| forest_max_features | num_features | [-2147483648, 2147483647] | 1 |
| initial_responsibilities | largest | [0, 0] | 6 |
| kernel_based | max_num_samples_run | [-2147483648, 2147483647] | 1 |
| kernel_rit | num_random_features_x | [-2147483648, 2147483647] | 1 |
| kernel_rit | num_random_features_y | [-2147483648, 2147483647] | 1 |
| kernel_rit | num_random_features_z | [-2147483648, 2147483647] | 1 |
| merge_p_values_quantile | quantile | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| network_loss_and_gradient | values | [0, 0] | 1 |
| observed_covariate_e_value | limit | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| observed_covariate_e_value | other | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| permutation_based | n_permutations | [-2147483648, 2147483647] | 1 |
| polynomial_correct_count | correct | [0, 1000001] | 6 |
| refute_bootstrap | num_simulations | [-2147483648, 2147483647] | 1 |
| refute_bootstrap | treatment_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| refute_data_subset | control_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| relationship_test_size | num_train | [-2147483648, 2147483647] | 1 |
| sample_without_replacement | count | [-2147483648, 2147483647] | 1 |
| shapley_values_exact | num_players | [-2147483648, 2147483647] | 2 |
| simulate_by_bucket | control_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| simulate_by_bucket | test_fraction | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| standard_normal_deviations | count | [-2147483648, 2147483647] | 1 |
| subset_dataset | num_common_causes | [-2147483648, 2147483647] | 1 |
| tree_best_split | min_samples_leaf | [-2147483648, 2147483647] | 1 |
| unit_change_nonlinear | num_inputs | [0, 2147483647] | 1 |
| variable_kinds | prob_type_of_data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| BooleanRule::round_rules | best_auc | [0, 0] | 1 |
| CausalEstimate::new | control_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| ClassificationModel::predict | best | [0, 1] | 18 |
| Config::with_default_n_jobs | value | [-2147483648, 2147483647] | 1 |
| DimensionalityReducer::base | ndims | [-2147483648, 2147483647] | 1 |
| FisherZ::partial_correlation | size | [2, 2147483647] | 1 |
| LinearConfig::new | num_treatments~ | [-2147483648, 2147483647] | 1 |
| NumpyRandom::bernoulli_repeated | p | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| OverlapAnalyzer::new | overlap_eps~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| SalesConfig::new | change_of_price~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| adjusted_difference | control_count | [-999999, 1000001] | 14 |
| adjusted_difference | treated_count | [-999999, 1000001] | 14 |
| anomaly_assert_contribution | index | [-2147483648, 2147483647] | 1 |
| auto_ml_fit_regression | best_score | [0, 0] | 1 |
| categorical_treatment_model | total | [0, 0] | 6 |
| change_attribution_is | attribution | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| change_attribution_of | attribution | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| change_of_responsibilities | change | [0, 0] | 1 |
| distribution_change_normals | count | [-2147483648, 2147483647] | 2 |
| distribution_change_normals | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| distribution_change_scaled | factor | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| distribution_change_uniforms | high | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| dummy_outcome_dataset | num_samples | [-2147483648, 2147483647] | 1 |
| fitting_categorical_data | category | [0, 2] | 6 |
| flip_values | probability_of_change | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| infer_default_kappa_t | len_kappa_t | [-2147483648, 2147483647] | 1 |
| infer_default_kappa_y | len_kappa_y | [-2147483648, 2147483647] | 1 |
| initial_responsibilities | distance | [0, 0] | 36 |
| initial_responsibilities | variance | [0, 0] | 1 |
| kappa_from_correlations | len_kappa | [-2147483648, 2147483647] | 1 |
| kernel_descending_eigen | threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kernel_euclidean_distance | squared | [0, 0] | 2 |
| mechanism_change_test | num_samples | [0, 2147483647] | 1 |
| network_loss_and_gradient | squared | [0, 0] | 1 |
| noise_feature_layout | first_column | [0, 1] | 2 |
| observed_covariate_e_value | new_ci | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| optimal_number_of_components | best | [0, 0] | 1 |
| placebo_dataset | num_common_causes | [-2147483648, 2147483647] | 1 |
| refute_assess_overlap | overlap_eps | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| replace_keyword_and_commas | commas | [0, 1000001] | 72 |
| rows_without_replacement | num_rows | [-2147483648, 2147483647] | 1 |
| sample_text_with_replacement | size | [-2147483648, 2147483647] | 1 |
| selection_stratified_k_folds | size | [0, 2] | 10 |
| stratified_shuffle_split | num_test | [-2147483648, 2147483647] | 1 |
| subset_refutation | num_simulations | [-2147483648, 2147483647] | 1 |
| unadjusted_difference | control_sum | [0, 0] | 1 |
| unadjusted_difference | treated_sum | [0, 0] | 1 |
| uncertainty_discrete_fixture | rows | [-2147483648, 2147483647] | 1 |
| uncertainty_gaussian_fixture | rows | [-2147483648, 2147483647] | 1 |
| weighted_least_squares | target_sum | [0, 0] | 1 |
| DistanceMetric::minkowski | exponent | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoSampler::weighted_bootstrap | size | [-2147483648, 2147483647] | 1 |
| LinearConfig::new | num_instruments~ | [-2147483648, 2147483647] | 1 |
| PValuesMemory::add_p_value | p_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| SalesConfig::new | change_of_demand~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| anomaly_total_score | anomaly_sample | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| auto_ml_classification_score | count | [0, 1000001] | 6 |
| auto_ml_classification_score | total | [0, 0] | 1 |
| auto_ml_train_test_split | test_size | [-1073741823, 1073741823] | 1 |
| auto_num_strata | clipping_threshold | [-2147483648, 2147483647] | 1 |
| binary_treatment_dataset | treatment | [0, 1] | 6 |
| change_attribution_are | attribution | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| create_graph_from_networkx_array | n | [0, 2147483647] | 1 |
| dataset_from_random_graph | num_vars | [-2147483648, 2147483647] | 1 |
| discrete_sample_column | num_samples | [-2147483648, 2147483647] | 1 |
| distribution_change_uniforms | count | [-2147483648, 2147483647] | 2 |
| falsify_kernel_p_value_near | actual | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| falsify_permutation_graph_of | count | [-2147483648, 2147483647] | 2 |
| feature_relevance_first_rows | count | [-2147483648, 2147483647] | 1 |
| instrumental_variable_dataset | seed | [-2147483648, 2147483647] | 1 |
| kernel_center_kernel_matrix | allsum | [0, 0] | 1 |
| kernel_permutation_p_value | smaller | [0, 1000001] | 6 |
| knn_distances_of_a_column | distance | [0, 0] | 2 |
| placebo_refutation | num_simulations | [-2147483648, 2147483647] | 1 |
| refute_data_subset | num_simulations | [-2147483648, 2147483647] | 1 |
| refute_data_subset | subset_fraction | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| refute_data_subset | treatment_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| refute_dummy_outcome | control_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| robustness_value | degree_of_freedom | [-2147483648, 2147483647] | 1 |
| select_regression_model | best_score | [0, 0] | 1 |
| shapley_values_of_permutation | full | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| shapley_values_of_permutation | mask | [0, 0] | 1 |
| simulate_by_bucket | num_simulations | [-2147483648, 2147483647] | 1 |
| simulate_by_bucket | treatment_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| sort_distribution | num_not_a_number | [0, 1000001] | 7 |
| stratified_shuffle_split | num_train | [-2147483648, 2147483647] | 1 |
| uncertainty_discrete_fixture | value | [0, 1] | 2 |
| uncertainty_gaussian_fixture | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| BooleanRule::greedy_round | best_cost | [0, 0] | 6 |
| CausalEstimate::new | treatment_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalGraph::get_adjacency_matrix | i | [0, 1000001] | 12 |
| CausalGraph::get_adjacency_matrix | j | [0, 1000001] | 12 |
| DirectedGraph::topological_order | qi | [0, 1000001] | 7 |
| DoSampler::weighted_bootstrap | total | [0, 0] | 1 |
| NumpyRandom::standard_normal | result | [0, 0] | 1 |
| PredictionModel::polynomial | degree~ | [-2147483648, 2147483647] | 1 |
| PricingInstance::compute_LB | lambda1 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| SalesConfig::new | based_ad_spending~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Transformation::nearest_neighbour | k | [-2147483648, 2147483647] | 1 |
| assert_edge_dependence_test | p_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| baseline_interpretation | count_total | [-2147483648, 2147483647] | 1 |
| bootstrap_dataset | num_common_causes | [-2147483648, 2147483647] | 1 |
| estimate_direct_strength | aggregated | [0, 0] | 1 |
| estimate_shapley_values | num_players | [-2147483648, 2147483647] | 1 |
| evaluate_prefix_subsets | num_players | [-2147483648, 2147483647] | 1 |
| evalue_of_estimator | treatment_delta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evalue_threshold | no_effect_baseline | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| icc_complex_categorical_data | offset | [-5, 10] | 6 |
| initial_responsibilities | components | [-2147483648, 2147483647] | 1 |
| kernel_random_features | n_components | [-2147483648, 2147483647] | 1 |
| polynomial_categorical_fixture | rows | [-2147483648, 2147483647] | 1 |
| refute_dummy_outcome | test_fraction~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| shapley_values_of_permutation | empty | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| summarise_baselines | mechanism_score | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| unadjusted_difference | control_count | [-999999, 1000001] | 6 |
| unadjusted_difference | treated_count | [-999999, 1000001] | 6 |
| unit_change_assert_column | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| weighted_least_squares | total_weight | [0, 0] | 1 |
| BooleanRule::greedy_round | iterations | [0, 1000] | 7 |
| DecisionTreeClassifier::predict | best | [0, 1000000] | 18 |
| DimensionalityReducer::prepare | scale | [1, 1] | 2 |
| FeatureBinarizer::new | num_thresholds | [-2147483648, 2147483647] | 1 |
| LinearConfig::new | num_common_causes~ | [-2147483648, 2147483647] | 1 |
| PricingInstance::compute_LB | smallest | [0, 0] | 1 |
| Random::sample_with_replacement | size | [-2147483648, 2147483647] | 1 |
| Transformation::neural_network | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| anomaly_assert_contribution | expected | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| approx_kernel_based | num_permutations | [-2147483648, 2147483647] | 1 |
| average_treatment_effect | num_samples | [-2147483648, 2147483647] | 1 |
| baseline_interpretation | count_better | [-2147483648, 2147483647] | 1 |
| compute_bias_adjusted_terms | estimate | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| dataset_from_random_graph | prob_edge~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| estimate_direct_strength | old_average | [0, 0] | 1 |
| estimate_entropy_kmeans | sum_log_dist | [0, 0] | 1 |
| falsify_kernel_p_value_near | expected | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| feature_relevance_coefficients | count | [-2147483648, 2147483647] | 1 |
| feature_relevance_normal_matrix | rows | [-2147483648, 2147483647] | 1 |
| marginal_expectation | max_batch_size~ | [-2147483648, 2147483647] | 1 |
| notebook_conditional_independences | k | [-2147483648, 2147483647] | 1 |
| refute_dummy_outcome | num_simulations | [-2147483648, 2147483647] | 1 |
| refute_dummy_outcome | treatment_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| regression_based_of_matrices | k_folds | [-2147483648, 2147483647] | 1 |
| selection_stratified_k_folds | current | [0, 1000002] | 12 |
| simulate_on_whole_data | control_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| uncertainty_discrete_fixture | columns | [-2147483648, 2147483647] | 1 |
| CausalEstimate::set_standard_error | se | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalEstimator::with_treatment | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoSampler::make_treatment_effective | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| NumpyRandom::bernoulli_repeated | count | [-2147483648, 2147483647] | 1 |
| PredictionModel::nearest_neighbour | k~ | [-2147483648, 2147483647] | 1 |
| SalesConfig::new | num_shopping_events~ | [-2147483648, 2147483647] | 1 |
| SalesConfig::new | page_visitor_factor~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| auto_ml_fit_classification | best_score | [0, 0] | 1 |
| auto_strata_groups | clipping_threshold | [-2147483648, 2147483647] | 1 |
| bucket_edges | bucket_size_scale_factor | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| confidence_intervals | confidence_level | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| create_polynomial_function | max_degree | [-2147483648, 2147483647] | 1 |
| exact_subsets_and_weights | high_weight | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| exact_subsets_and_weights | num_players | [-2147483648, 2147483647] | 1 |
| find_valid_adjustment_sets | iterations | [0, 1000004] | 11 |
| kappa_from_correlations | frac_strength | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| parent_relevance | num_samples_baseline | [-2147483648, 2147483647] | 1 |
| refute_bootstrap | sample_size_fraction | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| regression_based | max_samples_per_fold | [-2147483648, 2147483647] | 1 |
| subset_size_probabilities | num_players | [-2147483648, 2147483647] | 1 |
| test_significance | significance_level~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| two_stage_dataset_with | num_treatments | [-2147483648, 2147483647] | 2 |
| uncertainty_multivariate_fixture | rows | [-2147483648, 2147483647] | 1 |
| unobserved_binary_dataset | num_samples | [-2147483648, 2147483647] | 1 |
| BooleanRule::solve_program | num_avoided | [0, 2147483647] | 1 |
| BooleanRule::solve_program | num_columns | [0, 2147483647] | 1 |
| CausalRefutation::new | estimated_effect | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| PricingInstance::compute_LB | cumulative | [0, 0] | 1 |
| PricingInstance::eval_singletons | sum_n | [0, 0] | 6 |
| PricingInstance::eval_singletons | sum_p | [0, 0] | 6 |
| ValidationMethod::with_n_pairs | n_pairs | [-2147483648, 2147483647] | 1 |
| anomaly_scores | num_samples_conditional | [-2147483648, 2147483647] | 1 |
| anomaly_total_relevance | anomaly_sample | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| dataset_from_random_graph | num_samples~ | [-2147483648, 2147483647] | 1 |
| dataset_from_random_graph | random_seed~ | [-2147483648, 2147483647] | 1 |
| default_adjustment_set_id | default_size | [0, 0] | 1 |
| estimate_direct_strength | converged_run | [0, 1000001] | 11 |
| estimate_ftest_pvalue_of_targets | ssr_a | [0, 0] | 1 |
| estimate_ftest_pvalue_of_targets | ssr_b | [0, 0] | 1 |
| forest_candidate_features | max_features | [-2147483648, 2147483647] | 1 |
| forest_candidate_features | num_features | [-2147483648, 2147483647] | 1 |
| noise_samples_of_ancestors | num_samples | [-2147483648, 2147483647] | 1 |
| refute_placebo_treatment | control_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| relationship_test_size | max_num_samples | [-2147483648, 2147483647] | 1 |
| select_classification_model | best_score | [0, 0] | 1 |
| selection_stratified_k_folds | fold_size | [0, 1] | 2 |
| selection_stratified_k_folds | remainder | [0, 4] | 2 |
| shapley_values_of_permutation | previous | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| simulate_on_whole_data | num_simulations | [-2147483648, 2147483647] | 1 |
| simulate_on_whole_data | treatment_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| uncertainty_multivariate_fixture | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| ClassificationModel::polynomial | degree~ | [-2147483648, 2147483647] | 1 |
| KernelDensityEstimator1D::density | total | [0, 0] | 6 |
| LinearConfig::new | num_effect_modifiers~ | [-2147483648, 2147483647] | 1 |
| LinearConfig::new | stddev_outcome_noise~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Random::sample_without_replacement | size | [-2147483648, 2147483647] | 1 |
| Transformation::random_forest | max_depth | [-2147483648, 2147483647] | 1 |
| continuous_relationship | max_num_samples | [-2147483648, 2147483647] | 1 |
| cross_fitted_propensity_scores | position | [0, 1000001] | 12 |
| estimate_distribution_change_score | runs | [0, 1000001] | 6 |
| estimate_entropy_of_probabilities | total | [0, 0] | 1 |
| estimate_kl_divergence_continuous_knn | k | [-2147483648, 2147483647] | 1 |
| evaluate_invertibility_assumptions | runs | [1, 1] | 1 |
| feature_relevance_normal_matrix | columns | [-2147483648, 2147483647] | 1 |
| feature_relevance_sample | max_batch_size | [-2147483648, 2147483647] | 1 |
| kernel_randomised_test | num_permutations | [-2147483648, 2147483647] | 1 |
| optimal_number_of_components | components | [2, 1000001] | 6 |
| perturb_variables | probability_of_change | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| refute_bootstrap | probability_of_change~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| sampled_subsets_and_weights | high_weight | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| sampled_subsets_and_weights | num_players | [-2147483648, 2147483647] | 1 |
| shapley_values_of_permutation | evaluated | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| shapley_values_with_early_stopping | mask | [0, 0] | 20 |
| CausalModel::conditional_independences | k | [-2147483648, 2147483647] | 1 |
| EvaluationResult::new | significance_level | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| PricingInstance::eval_singletons | lambda1 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Random::sample_without_replacement | count | [-2147483648, 2147483647] | 1 |
| SalesConfig::new | original_product_price~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Transformation::support_vector_machine | c | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| anomaly_assert_contribution_within | index | [-2147483648, 2147483647] | 1 |
| anomaly_scores | num_samples_unconditional | [-2147483648, 2147483647] | 1 |
| categorical_relationship | max_num_samples | [-2147483648, 2147483647] | 1 |
| crps_categorical | num_conditional_samples | [-2147483648, 2147483647] | 1 |
| estimate_distribution_change_score | total | [0, 0] | 1 |
| estimate_kl_divergence_categorical | total | [0, 0] | 1 |
| exact_subsets_and_weights | num_iterations | [-1073741823, 1073741823] | 1 |
| has_linear_relationship | max_num_samples~ | [-2147483648, 2147483647] | 1 |
| mean_deviation_scores | standard_deviation | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| perturb_categories | probability_of_change | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| refute_placebo_treatment | num_simulations | [-2147483648, 2147483647] | 1 |
| refute_placebo_treatment | treatment_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| refute_random_common_cause | control_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| resolve_approximation_method | num_players | [-2147483648, 2147483647] | 2 |
| robustness_value | percent_change_estimate | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| two_stage_dataset_with | num_common_causes | [-2147483648, 2147483647] | 2 |
| uncertainty_multivariate_fixture | columns | [-2147483648, 2147483647] | 1 |
| unit_change_linear_input_only | num_inputs | [0, 2147483647] | 1 |
| ArrowStrengthConfig::with_tolerance | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| ClassificationModel::nearest_neighbour | k~ | [-2147483648, 2147483647] | 1 |
| LinearConfig::new | stddev_treatment_noise~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| SalesConfig::new | product_production_cost~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| StochasticModel::draw_samples | num_samples | [-2147483648, 2147483647] | 1 |
| approx_kernel_based | num_random_features_x | [-2147483648, 2147483647] | 1 |
| approx_kernel_based | num_random_features_y | [-2147483648, 2147483647] | 1 |
| approx_kernel_based | num_random_features_z | [-2147483648, 2147483647] | 1 |
| assert_local_markov_test | adjusted_p_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| independence_categorical_fixture | category | [0, 1] | 6 |
| intrinsic_causal_influence | max_batch_size | [-2147483648, 2147483647] | 1 |
| merge_p_values_quantile_is_valid | quantile | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| numeric_noise_feature_layout | first_column | [0, 1000001] | 7 |
| regression_based_with_categorical | k_folds | [-2147483648, 2147483647] | 1 |
| replace_keyword_and_commas | minimum_commas | [-2147483648, 2147483647] | 2 |
| shapley_values_of_permutation | num_players | [-2147483648, 2147483647] | 1 |
| unobserved_continuous_dataset | num_samples | [-2147483648, 2147483647] | 1 |
| BooleanRule::greedy_round | covered_positive | [0, 1000001] | 36 |
| CatBoostEncoder::transform_with_target | sum | [0, 0] | 2 |
| CausalModel::estimate_effect | control_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| LinearConfig::new | num_frontdoor_variables~ | [-2147483648, 2147483647] | 1 |
| ShapleyConfig::with_num_permutations | value | [-2147483648, 2147483647] | 1 |
| bootstrap_refutation | probability_of_change | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| compute_bias_adjusted_terms | standard_error | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| default_adjustment_set_id | instrument_count | [0, 1000001] | 12 |
| kernel_run_indices | num_max_samples_per_run | [-2147483648, 2147483647] | 1 |
| kl_divergence_interpretation | kl_divergence | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| parent_relevance | num_samples_randomization | [-2147483648, 2147483647] | 1 |
| refute_add_unobserved_common_cause | kappa_t | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| refute_add_unobserved_common_cause | kappa_y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| refute_causal_structure | significance_level | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| refute_invertible_model | significance_level | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| refute_random_common_cause | num_simulations | [-2147483648, 2147483647] | 1 |
| refute_random_common_cause | treatment_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| relationship_training_size | max_num_samples | [-2147483648, 2147483647] | 1 |
| summarise_baselines | total_number_baselines | [0, 1000001] | 6 |
| treatment_buckets | bucket_size_scale_factor | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalEstimator::doubly_robust | max_ps_score | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalEstimator::doubly_robust | min_ps_score | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalEstimator::effect_on_the_control | mean | [0, 0] | 2 |
| CausalEstimator::effect_on_the_treated | mean | [0, 0] | 2 |
| CausalEstimator::set_confidence_level | level | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalMechanism::evaluate_categorical | index | [0, 0] | 18 |
| DataGeneratingProcess::bias_of_powers | count | [1, 3] | 1 |
| anomaly_assert_contribution_within | expected | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| approx_kernel_based | num_max_samples_per_run | [-2147483648, 2147483647] | 1 |
| estimate_entropy_using_discretization | index | [0, 0] | 2 |
| estimate_kl_divergence_continuous_clf | total | [0, 0] | 1 |
| estimate_kl_divergence_continuous_knn | total | [0, 0] | 1 |
| estimate_kl_divergence_of_probabilities | row | [0, 0] | 2 |
| fold_p_values | max_num_components_all_inputs | [-2147483648, 2147483647] | 2 |
| infer_default_kappa_y | frac_strength_outcome | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kernel_permutation_p_value | num_permutations | [-2147483648, 2147483647] | 1 |
| marginal_expectation_matrix | max_batch_size~ | [-2147483648, 2147483647] | 1 |
| simulate_by_bucket | bucket_size_scale_factor | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| simulate_by_bucket | min_data_point_threshold | [-2147483648, 2147483647] | 1 |
| unit_change_nonlinear_input_only | num_inputs | [0, 2147483647] | 1 |
| ArrowStrengthConfig::with_max_num_runs | value | [-2147483648, 2147483647] | 1 |
| AttributionState::set_function | anomaly_score | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CatBoostEncoder::transform_with_target | count | [0, 1000001] | 12 |
| CausalEstimator::effect_on_the_control | total | [0, 0] | 1 |
| CausalEstimator::effect_on_the_treated | total | [0, 0] | 1 |
| CausalEstimator::estimate_regression | p_value | [0, 0] | 1 |
| CausalEstimator::group_by_effect_modifiers | i | [0, 1000000] | 7 |
| CausalEstimator::group_by_effect_modifiers | j | [0, 1000004] | 42 |
| CausalModel::estimate_effect | treatment_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalModel::refute_estimate | num_simulations | [-2147483648, 2147483647] | 1 |
| DoSampler::make_treatment_effective_kernel | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| GaussianMixtureDensityEstimator::density | sum | [0, 0] | 6 |
| ShapleyConfig::with_num_subset_samples | value | [-2147483648, 2147483647] | 1 |
| anomaly_assert_contribution_within | tolerance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| anomaly_inverse_density_score | num_components | [-2147483648, 2147483647] | 1 |
| assert_edge_dependence_test | adjusted_p_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| attribute_anomalies | num_distribution_samples | [-2147483648, 2147483647] | 1 |
| categorical_independence_fixture | class_value | [0, 1] | 6 |
| confidence_intervals | num_bootstrap_resamples | [-2147483648, 2147483647] | 1 |
| dataset_from_random_graph | prob_type_of_data~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| distribution_change_attribution | attributions | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| estimate_distribution_change_score | old_total | [0, 0] | 1 |
| estimate_ftest_pvalue_of_targets | f_statistic | [0, 0] | 1 |
| kernel_independence_test | max_num_samples_run | [-2147483648, 2147483647] | 1 |
| kernel_randomised_test | num_random_features_x | [-2147483648, 2147483647] | 1 |
| kernel_randomised_test | num_random_features_y | [-2147483648, 2147483647] | 1 |
| optimal_number_of_components | best_components | [1, 1000000] | 6 |
| shapley_values_with_permutations | num_players | [-2147483648, 2147483647] | 2 |
| CausalEstimate::set_confidence_interval | lower | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalEstimate::set_confidence_interval | upper | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalEstimator::estimate_regression | ci_lower | [0, 0] | 1 |
| CausalEstimator::estimate_regression | ci_upper | [0, 0] | 1 |
| CausalMechanism::draw_categorical_noise | count | [-2147483648, 2147483647] | 1 |
| LinearConfig::new | num_discrete_common_causes~ | [-2147483648, 2147483647] | 1 |
| attribute_anomaly_scores | expectation_of_score | [0, 0] | 1 |
| compute_bias_adjusted_terms | degree_of_freedom | [-2147483648, 2147483647] | 1 |
| default_adjustment_set_id | default_instruments | [0, 1000000] | 3 |
| estimate_entropy_using_discretization | entropy | [0, 0] | 1 |
| estimate_kl_divergence_continuous_clf | epsilon | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| estimate_kl_divergence_of_probabilities | total | [0, 0] | 1 |
| feature_relevance_distribution | max_batch_size | [-2147483648, 2147483647] | 1 |
| infer_default_kappa_t | frac_strength_treatment | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| shapley_values_with_least_squares | high_weight | [100000000000000000000, 100000000000000000000] | 2 |
| shapley_values_with_least_squares | num_players | [-2147483648, 2147483647] | 2 |
| CausalEstimate::add_conditional_estimate | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalEstimator::estimate_effect | control_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalEstimator::interventional_outcomes | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DataGeneratingProcess::convert_to_binary | count | [0, 2147483647] | 1 |
| DataGeneratingProcess::weights_of_powers | count | [1, 3] | 1 |
| NumpyRandom::multivariate_normal_identity | rows | [-2147483648, 2147483647] | 1 |
| Transformation::support_vector_machine | epsilon | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| compute_bias_adjusted_terms | significance_level | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| estimate_kl_divergence_continuous_clf | n_splits | [-2147483648, 2147483647] | 1 |
| find_suitable_continuous_distribution | smallest | [9.999999999999998e+307, 9.999999999999998e+307] | 1 |
| kernel_center_kernel_matrix_regression | epsilon | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kernel_randomised_test | num_max_samples_per_run | [-2147483648, 2147483647] | 1 |
| linear_sensitivity_analyzer | significance_level | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| refute_dummy_outcome | bucket_size_scale_factor~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| refute_dummy_outcome | min_data_point_threshold~ | [-2147483648, 2147483647] | 1 |
| regression_based | max_num_components_all_inputs | [-2147483648, 2147483647] | 1 |
| sampled_subsets_and_weights | num_subset_samples | [-2147483648, 2147483647] | 1 |
| shapley_values_with_early_stopping | num_players | [-2147483648, 2147483647] | 2 |
| shapley_values_with_early_stopping | run_counter | [0, 1000001] | 12 |
| two_stage_dataset_with | num_frontdoor_variables | [-2147483648, 2147483647] | 2 |
| CausalEstimator::estimate_conditional_effects | i | [0, 1000001] | 7 |
| CausalModel::refute_assess_overlap | overlap_eps~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoSampler::make_treatment_effective_weighting | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| NumpyRandom::multivariate_normal_identity | width | [0, 2147483647] | 1 |
| estimate_entropy_using_discretization | bin_width | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| intrinsic_causal_influence | num_samples_baseline | [-2147483648, 2147483647] | 1 |
| intrinsic_causal_influence | num_training_samples | [-2147483648, 2147483647] | 1 |
| CausalEstimator::estimate_effect | treatment_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalMechanism::evaluate_categorical | cumulative | [0, 0] | 6 |
| ClassificationModel::predict_probabilities | total | [0, 0] | 6 |
| DataGeneratingProcess::generate_data | sample_size | [-2147483648, 2147483647] | 1 |
| DistributionChangeConfig::with_num_samples | value | [-2147483648, 2147483647] | 1 |
| GaussianMixtureDensityEstimator::density | largest | [0, 0] | 6 |
| LinearConfig::new | num_discrete_effect_modifiers~ | [-2147483648, 2147483647] | 1 |
| PredictionModel::with_fixed_parameters | intercept | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| intrinsic_causal_influence_sample | max_batch_size | [-2147483648, 2147483647] | 1 |
| merge_p_values_quantile_is_valid | p_values_length | [-2147483648, 2147483647] | 1 |
| optimal_number_of_components | without_improvement | [0, 1000001] | 11 |
| refute_add_unobserved_common_cause | control_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| AnomalyScorer::information_theoretic_scores | count | [-999999, 1000001] | 36 |
| DataGeneratingProcess::generate_cubic | sample_size | [-2147483648, 2147483647] | 1 |
| DoSampler::make_treatment_effective_weighting | row | [0, 1000001] | 12 |
| baseline_interpretation | best_baseline_performance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| regression_based_of_matrices | max_samples_per_fold | [-2147483648, 2147483647] | 1 |
| shapley_values_with_early_stopping | converged_runs | [0, 1000001] | 18 |
| shapley_values_with_permutations | num_permutations | [-2147483648, 2147483647] | 2 |
| CausalEstimator::set_sample_size_fraction | fraction | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DataGeneratingProcess::generate_linear | sample_size | [-2147483648, 2147483647] | 1 |
| HittingSetAlgorithm::max_occurrence_var | best_count | [0, 0] | 1 |
| StochasticModel::draw_category_samples | num_samples | [-2147483648, 2147483647] | 1 |
| compute_bias_adjusted_terms | null_hypothesis_effect | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| conditional_anomaly_scores | num_samples_conditional | [-2147483648, 2147483647] | 1 |
| confounder_distribution_interpretation | treated_sum | [0, 0] | 6 |
| refute_add_unobserved_common_cause | treatment_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalEstimator::estimate_doubly_robust | control_sum | [0, 0] | 1 |
| CausalEstimator::estimate_doubly_robust | treated_sum | [0, 0] | 1 |
| CausalEstimator::estimate_regression | standard_error | [0, 0] | 1 |
| estimate_direct_strength | difference_estimation_func | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| fit_and_compute | bootstrap_data_subset_size_fraction | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kernel_randomised_conditional_test | num_permutations | [-2147483648, 2147483647] | 1 |
| linear_sensitivity_analyzer | percent_change_estimate | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalEstimator::set_num_simulations | num_simulations | [-2147483648, 2147483647] | 1 |
| GaussianMixtureDensityEstimator::new | num_components~ | [-2147483648, 2147483647] | 1 |
| approx_noise_dependent_function | num_training_samples | [-2147483648, 2147483647] | 1 |
| confounder_distribution_interpretation | treated_count | [-999999, 1000001] | 36 |
| confounder_distribution_interpretation | untreated_sum | [0, 0] | 6 |
| estimate_entropy_using_discretization | number_of_bins | [1, 1] | 1 |
| intrinsic_causal_influence | num_samples_randomization | [-2147483648, 2147483647] | 1 |
| shapley_values_with_least_squares | num_subset_samples | [-2147483648, 2147483647] | 2 |
| CausalEstimator::estimate_instrumental_variable | value | [0, 0] | 1 |
| DataGeneratingProcess::generate_quadratic | sample_size | [-2147483648, 2147483647] | 1 |
| DimensionalityReducer::explained_variance_ratio | total | [0, 0] | 1 |
| DistributionChangeRobustConfig::with_xfit_folds | folds | [-2147483648, 2147483647] | 1 |
| EvaluationConfig::with_bootstrap_runs_invertible | runs | [-2147483648, 2147483647] | 1 |
| CausalEstimator::estimate_instrumental_variable | x0_sum | [0, 0] | 1 |
| CausalEstimator::estimate_instrumental_variable | x1_sum | [0, 0] | 1 |
| CausalEstimator::estimate_instrumental_variable | y0_sum | [0, 0] | 1 |
| CausalEstimator::estimate_instrumental_variable | y1_sum | [0, 0] | 1 |
| CausalEstimator::regression_discontinuity | rd_bandwidth | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DistributionChangeConfig::with_num_joint_samples | value | [-2147483648, 2147483647] | 1 |
| ValidationMethod::causal_minimality | significance_level | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| confounder_distribution_interpretation | untreated_count | [-999999, 1000001] | 36 |
| regression_based_with_categorical | max_samples_per_fold | [-2147483648, 2147483647] | 1 |
| ArrowStrengthConfig::with_num_samples_conditional | value | [-2147483648, 2147483647] | 1 |
| feature_relevance_distribution | max_num_baseline_samples | [-2147483648, 2147483647] | 1 |
| shapley_values_with_early_stopping | max_num_permutations | [-2147483648, 2147483647] | 2 |
| shapley_values_with_early_stopping | permutations_per_run | [5, 5] | 2 |
| BayesianGaussianMixtureDistribution::draw_samples | chosen | [0, 1000000] | 18 |
| CausalEstimator::distance_matching | num_matches_per_unit~ | [-2147483648, 2147483647] | 1 |
| CausalEstimator::estimate_instrumental_variable | x0_count | [-999999, 1000001] | 6 |
| CausalEstimator::estimate_instrumental_variable | x1_count | [-999999, 1000001] | 6 |
| CausalEstimator::estimate_instrumental_variable | y0_count | [-999999, 1000001] | 6 |
| CausalEstimator::estimate_instrumental_variable | y1_count | [-999999, 1000001] | 6 |
| CausalEstimator::propensity_score_weighting | max_ps_score | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalEstimator::propensity_score_weighting | min_ps_score | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kernel_randomised_conditional_test | num_random_features_x | [-2147483648, 2147483647] | 1 |
| kernel_randomised_conditional_test | num_random_features_y | [-2147483648, 2147483647] | 1 |
| kernel_randomised_conditional_test | num_random_features_z | [-2147483648, 2147483647] | 1 |
| merge_p_values_quantile_is_valid | p_values_scaling_length | [-2147483648, 2147483647] | 1 |
| CausalModel::refute_linear_sensitivity | significance_level | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| EvaluationConfig::with_mechanism_evaluation_kfolds | kfolds | [-2147483648, 2147483647] | 1 |
| ShapleyConfig::with_min_percentage_change_threshold | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| ArrowStrengthConfig::with_difference_estimation_func | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalEstimator::estimate_distance_matching | control_effect | [0, 0] | 1 |
| CausalEstimator::estimate_distance_matching | treated_effect | [0, 0] | 1 |
| CausalEstimator::estimate_generalized_linear_model | p_value | [0, 0] | 1 |
| EvaluationConfig::with_significance_level_invertible | level | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| ValidationMethod::pairwise_dependencies | significance_level | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evaluate_invertibility_assumptions | max_num_samples_per_run | [2000, 2000] | 1 |
| find_suitable_continuous_distribution | divergence_threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kernel_randomised_conditional_test | num_max_samples_per_run | [-2147483648, 2147483647] | 1 |
| regression_based_of_matrices | max_num_components_all_inputs | [-2147483648, 2147483647] | 1 |
| CausalEstimator::estimate_conditional_effects | control_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalEstimator::estimate_propensity_score_matching | atc_sum | [0, 0] | 1 |
| CausalEstimator::estimate_propensity_score_matching | att_sum | [0, 0] | 1 |
| CausalEstimator::estimate_propensity_score_weighting | sum_dy | [0, 0] | 1 |
| ValidationMethod::local_markov_condition | significance_level | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| intrinsic_causal_influence_sample | num_noise_feature_samples | [-2147483648, 2147483647] | 1 |
| CausalEstimator::regression_discontinuity | rd_threshold_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| feature_relevance_distribution | max_num_samples_randomization | [-2147483648, 2147483647] | 1 |
| BayesianGaussianMixtureDistribution::draw_samples | num_samples | [-2147483648, 2147483647] | 1 |
| CausalEstimator::estimate_conditional_effects | treatment_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalEstimator::estimate_propensity_score_weighting | ipsc_sum | [0, 0] | 1 |
| CausalEstimator::estimate_propensity_score_weighting | ipst_sum | [0, 0] | 1 |
| EvaluationConfig::with_falsify_graph_significance_level | level | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| shapley_values_with_early_stopping | num_generated_permutations | [0, 1000004] | 52 |
| CausalEstimator::estimate_propensity_score_weighting | sum_dbary | [0, 0] | 1 |
| CausalModel::refute_linear_sensitivity | percent_change_estimate | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DistributionChangeConfig::with_early_stopping_percentage | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| CausalEstimator::estimate_propensity_score_stratification | t_sum | [0, 0] | 2 |
| DistributionChangeConfig::with_max_num_evaluation_samples | value | [-2147483648, 2147483647] | 1 |
| GraphRefuter::set_refutation_result | number_of_constraints_model | [-2147483648, 2147483647] | 1 |
| regression_based_with_categorical | max_num_components_all_inputs | [-2147483648, 2147483647] | 1 |
| CausalEstimator::estimate_propensity_score_stratification | atc_sum | [0, 0] | 1 |
| CausalEstimator::estimate_propensity_score_stratification | ate_sum | [0, 0] | 1 |
| CausalEstimator::estimate_propensity_score_stratification | att_sum | [0, 0] | 1 |
| CausalEstimator::estimate_propensity_score_stratification | d_y_sum | [0, 0] | 2 |
| CausalEstimator::generalized_linear_model_standard_error | variance | [0, 0] | 1 |
| shapley_values_with_early_stopping | num_consecutive_converged_runs | [2, 2] | 2 |
| CausalEstimator::estimate_propensity_score_stratification | dbar_sum | [0, 0] | 2 |
| CausalEstimator::estimate_propensity_score_weighting | treated_units | [0, 0] | 1 |
| shapley_values_with_early_stopping | min_percentage_change_threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| CausalEstimator::estimate_propensity_score_weighting | sum_dy_weights | [0, 0] | 1 |
| CausalEstimator::propensity_score_stratification | clipping_threshold | [-2147483648, 2147483647] | 1 |
| CausalEstimator::estimate_propensity_score_stratification | dbar_y_sum | [0, 0] | 2 |
| CausalEstimator::estimate_propensity_score_weighting | ipsc_for_atc_sum | [0, 0] | 1 |
| CausalEstimator::estimate_propensity_score_weighting | ipsc_for_att_sum | [0, 0] | 1 |
| CausalEstimator::estimate_propensity_score_weighting | ipst_for_atc_sum | [0, 0] | 1 |
| CausalEstimator::estimate_propensity_score_weighting | ipst_for_att_sum | [0, 0] | 1 |
| CausalEstimator::estimate_propensity_score_weighting | sum_dbary_weights | [0, 0] | 1 |
| CausalEstimator::estimate_propensity_score_stratification | total_control | [0, 0] | 1 |
| CausalEstimator::estimate_propensity_score_stratification | total_treatment | [0, 0] | 1 |
| DistributionChangeConfig::with_mechanism_change_test_significance_level | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |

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

Specification gaps (escalated, no `//@ requires`/`//@ ensures`): `PC::compute (src/cm/pc.mbt:112)`, `Cpdag::adjacency_matrix (src/cm/pc.mbt:138)`, `Cpdag::directed_edges (src/cm/pc.mbt:156)`, `Cpdag::undirected_edges (src/cm/pc.mbt:171)`, `complete_graph (src/cm/pc.mbt:270)`, `bool_matrix (src/cm/pc.mbt:284)`, `neighbours (src/cm/pc.mbt:298)`, `edge_key (src/cm/pc.mbt:311)`, `combinations (src/cm/pc.mbt:321)`, `collect_combinations (src/cm/pc.mbt:337)`, `pc_skeleton (src/cm/pc.mbt:363)`, `orient (src/cm/pc.mbt:417)`, `apply_meek_rules (src/cm/pc.mbt:469)`, `meek_orient (src/cm/pc.mbt:496)`, `adjacent (src/cm/pc.mbt:554)`, `build_cpdag (src/cm/pc.mbt:565)`, `FisherZ::partial_correlation (src/cm/independence.mbt:94)`, `GraphLearner::learn_graph (src/cm/graph_learner.mbt:63)`, `correlation_matrix (src/cm/graph_learner.mbt:88)`, `pearson (src/cm/graph_learner.mbt:108)`, `OneHotEncoder::get_feature_names_out (src/api/encoding.mbt:64)`, `OneHotEncoder::transform (src/api/encoding.mbt:86)`, `DataFrame::numeric (src/api/data_frame.mbt:203)`, `DataFrame::discrete (src/api/data_frame.mbt:215)`, `PredictionModel::fit (src/gcm/ml.mbt:197)`, `PredictionModel::predict (src/gcm/ml.mbt:310)`, `ClassificationModel::fit (src/gcm/ml.mbt:625)`, `fit_one_versus_rest (src/gcm/ml.mbt:726)`, `polynomial_features (src/gcm/ml.mbt:993)`, `polynomial_combinations (src/gcm/ml.mbt:1026)`, `with_intercept_column (src/gcm/ml.mbt:1051)`, `knn_neighbour_rows (src/gcm/ml.mbt:1228)`, `squared_distance (src/gcm/ml.mbt:1321)`, `KnnClassifier::probabilities_of_row (src/gcm/ml.mbt:1445)`, `noise_samples_of_ancestors (src/gcm/noise.mbt:102)`, `design_matrix_of (src/gcm/noise.mbt:256)`, `mechanism_of (src/gcm/noise.mbt:291)`, `merge_p_values_average (src/gcm/stats.mbt:54)`, `merge_p_values_quantile (src/gcm/stats.mbt:108)`, `merge_p_values_fdr (src/gcm/stats.mbt:191)`, `marginal_expectation (src/gcm/stats.mbt:277)`, `marginal_expectation_matrix (src/gcm/stats.mbt:313)`, `estimate_ftest_pvalue (src/gcm/stats.mbt:403)`, `estimate_ftest_pvalue_of_targets (src/gcm/stats.mbt:435)`, `centered_ols_fit (src/gcm/stats.mbt:515)`, `predictions_of (src/gcm/stats.mbt:550)`, `mean_of_column_range (src/gcm/stats.mbt:594)`, `mean_of_range (src/gcm/stats.mbt:609)`, `kernel_based (src/gcm/kernel.mbt:44)`, `kernel_based_unconditional (src/gcm/kernel.mbt:84)`, `kernel_based_conditional (src/gcm/kernel.mbt:126)`, `kernel_evaluate (src/gcm/kernel.mbt:171)`, `kernel_zscore (src/gcm/kernel.mbt:224)`, `kernel_width_median (src/gcm/kernel.mbt:249)`, `kernel_gaussian_kernel (src/gcm/kernel.mbt:289)`, `kernel_center_kernel_matrix (src/gcm/kernel.mbt:307)`, `kernel_center_kernel_matrix_regression (src/gcm/kernel.mbt:341)`, `kernel_uu_product (src/gcm/kernel.mbt:437)`, `kernel_descending_eigen (src/gcm/kernel.mbt:470)`, `kernel_product_sum (src/gcm/kernel.mbt:509)`, `kernel_sum_of_squares (src/gcm/kernel.mbt:521)`, `kernel_scale_matrix (src/gcm/kernel.mbt:544)`, `kernel_sample_indices (src/gcm/kernel.mbt:603)`, `kernel_randomised_test (src/gcm/kernel.mbt:730)`, `kernel_randomised_conditional_test (src/gcm/kernel.mbt:760)`, `kernel_random_features (src/gcm/kernel.mbt:835)`, `whatif_validate_interventions (src/gcm/whatif.mbt:480)`, `whatif_design_matrix (src/gcm/whatif.mbt:493)`, `whatif_mechanism (src/gcm/whatif.mbt:512)`, `conditional_anomaly_scores (src/gcm/anomaly.mbt:434)`, `anomaly_scores (src/gcm/anomaly.mbt:467)`, `attribute_anomalies (src/gcm/anomaly.mbt:603)`, `noise_dependent_values (src/gcm/anomaly.mbt:811)`, `validate_pd (src/gcm/falsify.mbt:826)`, `select_pair_indices (src/gcm/falsify.mbt:902)`, `permutation_orders (src/gcm/falsify.mbt:1218)`, `random_order (src/gcm/falsify.mbt:1259)`, `relabel_nodes (src/gcm/falsify.mbt:1290)`, `BayesianGaussianMixtureDistribution::draw_samples (src/gcm/mixture.mbt:136)`, `kmeans_labels (src/gcm/mixture.mbt:249)`, `silhouette_score (src/gcm/mixture.mbt:319)`, `sampled_rows (src/gcm/mixture.mbt:390)`, `mixture_squared_distance (src/gcm/mixture.mbt:439)`, `ml_max_error (src/gcm/ml_test.mbt:29)`, `ml_categorical_fixture (src/gcm/ml_test.mbt:51)`, `estimate_shapley_values (src/gcm/shapley.mbt:213)`, `shapley_values_exact (src/gcm/shapley.mbt:290)`, `evaluate_all_subsets (src/gcm/shapley.mbt:328)`, `shapley_values_with_permutations (src/gcm/shapley.mbt:357)`, `shapley_values_with_early_stopping (src/gcm/shapley.mbt:404)`, `shapley_values_with_least_squares (src/gcm/shapley.mbt:498)`, `exact_subsets_and_weights (src/gcm/shapley.mbt:530)`, `weight_of_subset (src/gcm/shapley.mbt:581)`, `sampled_subsets_and_weights (src/gcm/shapley.mbt:603)`, `draw_subset_size (src/gcm/shapley.mbt:664)`, `choose_without_replacement (src/gcm/shapley.mbt:683)`, `weighted_least_squares (src/gcm/shapley.mbt:710)`, `evaluate_prefix_subsets (src/gcm/shapley.mbt:751)`, `shapley_values_of_permutation (src/gcm/shapley.mbt:776)`, `check_convergence (src/gcm/shapley.mbt:806)`, `subset_of_mask (src/gcm/shapley.mbt:829)`, `mask_of (src/gcm/shapley.mbt:855)`, `binomial (src/gcm/shapley.mbt:867)`, `combinations (src/gcm/shapley.mbt:893)`, `auto_missing_frame (src/gcm/auto_test.mbt:66)`, `auto_missing_mixed_frame (src/gcm/auto_test.mbt:121)`, `auto_linear_target (src/gcm/auto_test.mbt:482)`, `auto_non_linear_target (src/gcm/auto_test.mbt:498)`, `auto_linear_labels (src/gcm/auto_test.mbt:521)`, `auto_non_linear_labels (src/gcm/auto_test.mbt:546)`, `auto_selection_frame (src/gcm/auto_test.mbt:560)`, `auto_relationship_normals (src/gcm/auto_test.mbt:1342)`, `auto_statistics_frame (src/gcm/auto_test.mbt:1634)`, `auto_draw_statistics (src/gcm/auto_test.mbt:1668)`, `auto_multiclass_frame (src/gcm/auto_test.mbt:1752)`, `arrow_strength (src/gcm/influence.mbt:114)`, `estimate_kl_divergence_categorical (src/gcm/divergence.mbt:67)`, `estimate_kl_divergence_of_probabilities (src/gcm/divergence.mbt:89)`, `estimate_kl_divergence_continuous_knn (src/gcm/divergence.mbt:143)`, `auto_estimate_kl_divergence (src/gcm/divergence.mbt:339)`, `check_same_dimension (src/gcm/divergence.mbt:359)`, `distinct_values (src/gcm/divergence.mbt:390)`, `count_value (src/gcm/divergence.mbt:414)`, `kth_distance (src/gcm/divergence.mbt:432)`, `kth_distance_in_column (src/gcm/divergence.mbt:475)`, `insert_ordered (src/gcm/divergence.mbt:547)`, `kfold_splits (src/gcm/divergence.mbt:565)`, `noise_columns_near (src/gcm/noise_test.mbt:58)`, `noise_columns (src/gcm/noise_test.mbt:90)`, `noise_data_columns (src/gcm/noise_test.mbt:118)`, `noise_categorical_data (src/gcm/noise_test.mbt:149)`, `noise_fixture (src/gcm/noise_test.mbt:189)`, `noise_two_parent_data (src/gcm/noise_test.mbt:281)`, `stats_scaled_sum (src/gcm/stats_test.mbt:87)`, `ftest_multivariate_independent_fixture (src/gcm/stats_test.mbt:217)`, `stats_with_intercept (src/gcm/stats_test.mbt:360)`, `stats_predict_with (src/gcm/stats_test.mbt:374)`, `fdr_bh_adjust (src/gcm/validation.mbt:312)`, `refute_causal_structure (src/gcm/validation.mbt:496)`, `refute_invertible_model (src/gcm/validation.mbt:619)`, `kernel_first_p_value (src/gcm/kernel_test.mbt:106)`, `kernel_smallest_p_value (src/gcm/kernel_test.mbt:112)`, `estimate_entropy_using_discretization (src/gcm/uncertainty.mbt:92)`, `sample_covariance (src/gcm/uncertainty.mbt:240)`, `upper_bound (src/gcm/uncertainty.mbt:291)`, `knn_distances (src/gcm/uncertainty.mbt:317)`, `knn_distances_of_a_column (src/gcm/uncertainty.mbt:359)`, `unit_change_row (src/gcm/unit_change.mbt:273)`, `check_input_columns (src/gcm/unit_change.mbt:386)`, `whatif_simple_data (src/gcm/whatif_test.mbt:77)`, `whatif_simple_model (src/gcm/whatif_test.mbt:102)`, `whatif_dot (src/gcm/whatif_test.mbt:158)`, `whatif_ace_noise (src/gcm/whatif_test.mbt:173)`, `whatif_ace_data (src/gcm/whatif_test.mbt:202)`, `whatif_ace_binary_data (src/gcm/whatif_test.mbt:230)`, `whatif_categorical_data (src/gcm/whatif_test.mbt:275)`, `whatif_categorical_model (src/gcm/whatif_test.mbt:304)`, `whatif_discrete_data (src/gcm/whatif_test.mbt:330)`, `whatif_discrete_model (src/gcm/whatif_test.mbt:356)`, `whatif_ace_model (src/gcm/whatif_test.mbt:379)`, `anomaly_sum (src/gcm/anomaly_test.mbt:69)`, `anomaly_fixture (src/gcm/anomaly_test.mbt:96)`, `anomaly_assert_scores (src/gcm/anomaly_test.mbt:211)`, `anomaly_scores_of_model (src/gcm/anomaly_test.mbt:224)`, `regression_based_of_matrices (src/gcm/independence.mbt:113)`, `generalised_cov_based (src/gcm/independence.mbt:272)`, `generalised_cov_based_with_categorical (src/gcm/independence.mbt:359)`, `residuals_of (src/gcm/independence.mbt:384)`, `linear_regression (src/gcm/independence.mbt:416)`, `nystroem_fit (src/gcm/independence.mbt:459)`, `nystroem_transform (src/gcm/independence.mbt:494)`, `rbf_kernel (src/gcm/independence.mbt:507)`, `k_folds_split (src/gcm/independence.mbt:533)`, `first_indices (src/gcm/independence.mbt:561)`, `indices_between (src/gcm/independence.mbt:572)`, `select_rows (src/gcm/independence.mbt:589)`, `shapley_fixture_few (src/gcm/shapley_test.mbt:57)`, `shapley_set_function (src/gcm/shapley_test.mbt:81)`, `shapley_values_agree (src/gcm/shapley_test.mbt:145)`, `matrix_to_vector (src/gcm/util_general.mbt:22)`, `setdiff2d (src/gcm/util_general.mbt:35)`, `compare_rows (src/gcm/util_general.mbt:72)`, `variance_of_matching_values (src/gcm/util_general.mbt:120)`, `deviations_of (src/gcm/util_general.mbt:138)`, `geometric_median (src/gcm/util_general.mbt:161)`, `ProbabilisticCausalModel::set_causal_mechanism (src/gcm/causal_models.mbt:72)`, `ProbabilisticCausalModel::set_root_model (src/gcm/causal_models.mbt:89)`, `validate_causal_model_assignment (src/gcm/causal_models.mbt:248)`, `validate_local_structure (src/gcm/causal_models.mbt:291)`, `DecisionTreeClassifier::fit (src/gcm/decision_tree.mbt:81)`, `tree_encode (src/gcm/decision_tree.mbt:173)`, `tree_build (src/gcm/decision_tree.mbt:198)`, `tree_best_split (src/gcm/decision_tree.mbt:253)`, `tree_counts (src/gcm/decision_tree.mbt:313)`, `tree_subtract (src/gcm/decision_tree.mbt:338)`, `tree_fixture (src/gcm/decision_tree.mbt:431)`, `selection_k_folds (src/gcm/auto_selection.mbt:381)`, `selection_stratified_k_folds (src/gcm/auto_selection.mbt:405)`, `log_loss (src/gcm/auto_selection.mbt:447)`, `limited_rows (src/gcm/auto_selection.mbt:553)`, `complement_of (src/gcm/auto_selection.mbt:566)`, `shuffle_indices_of (src/gcm/auto_selection.mbt:600)`, `take_values (src/gcm/auto_selection.mbt:619)`, `take_labels (src/gcm/auto_selection.mbt:631)`, `influence_add (src/gcm/influence_test.mbt:105)`, `gaussian_fixture (src/gcm/divergence_test.mbt:117)`, `gaussian_2d_fixture (src/gcm/divergence_test.mbt:126)`, `exponential_fixture (src/gcm/divergence_test.mbt:141)`, `categorical_fixture (src/gcm/divergence_test.mbt:150)`, `overlapping_fixture (src/gcm/divergence_test.mbt:159)`, `mixed_fixture (src/gcm/divergence_test.mbt:191)`, `equation_components (src/gcm/equation_parser.mbt:212)`, `parse_equation_arguments (src/gcm/equation_parser.mbt:371)`, `parse_equation_number (src/gcm/equation_parser.mbt:395)`, `noise_model_of (src/gcm/equation_parser.mbt:434)`, `sanitize_equation (src/gcm/equation_parser.mbt:483)`, `chars_to_string (src/gcm/equation_parser.mbt:530)`, `parse_equation (src/gcm/equation_parser.mbt:574)`, `tokenize_equation (src/gcm/equation_parser.mbt:625)`, `EqParser::parse_value (src/gcm/equation_parser.mbt:752)`, `EqParser::kind (src/gcm/equation_parser.mbt:797)`, `predict_equation (src/gcm/equation_parser.mbt:807)`, `evaluate_equation (src/gcm/equation_parser.mbt:822)`, `call_equation_function (src/gcm/equation_parser.mbt:912)`, `kernel_categorical_frame (src/gcm/kernel_testdata.mbt:39)`, `kernel_determinism_frame (src/gcm/kernel_testdata.mbt:69)`, `kernel_conditional_determinism_frame (src/gcm/kernel_testdata.mbt:93)`, `CatBoostEncoder::transform_with_target (src/gcm/catboost_encoder.mbt:107)`, `fit (src/gcm/fitting_sampling.mbt:32)`, `fit_causal_model_of_target (src/gcm/fitting_sampling.mbt:58)`, `draw_samples (src/gcm/fitting_sampling.mbt:161)`, `values_of_rows (src/gcm/fitting_sampling.mbt:258)`, `labels_of_rows (src/gcm/fitting_sampling.mbt:270)`, `nmse (src/gcm/model_evaluation.mbt:907)`, `crps (src/gcm/model_evaluation.mbt:951)`, `crps_categorical (src/gcm/model_evaluation.mbt:996)`, `evaluate_invertibility_assumptions (src/gcm/model_evaluation.mbt:1085)`, `evaluate_root_performance (src/gcm/model_evaluation.mbt:1197)`, `evaluate_continuous_performance (src/gcm/model_evaluation.mbt:1273)`, `evaluate_categorical_performance (src/gcm/model_evaluation.mbt:1373)`, `evaluate_causal_model (src/gcm/model_evaluation.mbt:1533)`, `mean_squared_error (src/gcm/model_evaluation.mbt:1729)`, `r2_score (src/gcm/model_evaluation.mbt:1756)`, `f1_score (src/gcm/model_evaluation.mbt:1794)`, `select_values (src/gcm/model_evaluation.mbt:1892)`, `select_labels (src/gcm/model_evaluation.mbt:1905)`, `uncertainty_multivariate_fixture (src/gcm/uncertainty_test.mbt:76)`, `uncertainty_discrete_fixture (src/gcm/uncertainty_test.mbt:102)`, `unit_change_sum (src/gcm/unit_change_test.mbt:66)`, `StochasticModel::fit (src/gcm/causal_mechanisms.mbt:282)`, `find_suitable_continuous_distribution (src/gcm/causal_mechanisms.mbt:511)`, `StochasticModel::draw_category_samples (src/gcm/causal_mechanisms.mbt:581)`, `CausalMechanism::evaluate (src/gcm/causal_mechanisms.mbt:890)`, `CausalMechanism::evaluate_categorical (src/gcm/causal_mechanisms.mbt:925)`, `residual_differences (src/gcm/causal_mechanisms.mbt:1061)`, `parent_relevance (src/gcm/feature_relevance.mbt:191)`, `rows_without_replacement (src/gcm/feature_relevance.mbt:331)`, `independence_fixture (src/gcm/independence_test.mbt:41)`, `independence_categorical_fixture (src/gcm/independence_test.mbt:224)`, `shuffled_labels (src/gcm/independence_test.mbt:255)`, `auto_ml_linear_data (src/gcm/ml_autogluon_test.mbt:29)`, `auto_ml_train_test_split (src/gcm/ml_autogluon_test.mbt:76)`, `auto_ml_values_of (src/gcm/ml_autogluon_test.mbt:95)`, `auto_ml_labels_of (src/gcm/ml_autogluon_test.mbt:108)`, `model_data (src/gcm/causal_models_test.mbt:39)`, `KernelDensityEstimator1D::fit (src/gcm/density_estimators.mbt:61)`, `KernelDensityEstimator1D::density (src/gcm/density_estimators.mbt:102)`, `GaussianMixtureDensityEstimator::fit (src/gcm/density_estimators.mbt:260)`, `GaussianMixtureDensityEstimator::density (src/gcm/density_estimators.mbt:297)`, `m_step (src/gcm/density_estimators.mbt:403)`, `e_step (src/gcm/density_estimators.mbt:486)`, `expected_precision (src/gcm/density_estimators.mbt:571)`, `inverse_scatter (src/gcm/density_estimators.mbt:592)`, `change_of_responsibilities (src/gcm/density_estimators.mbt:686)`, `dot (src/gcm/density_estimators.mbt:704)`, `polynomial_max_error (src/gcm/ml_polynomial_test.mbt:31)`, `polynomial_product_target (src/gcm/ml_polynomial_test.mbt:63)`, `polynomial_categorical_target (src/gcm/ml_polynomial_test.mbt:116)`, `polynomial_class_labels (src/gcm/ml_polynomial_test.mbt:310)`, `polynomial_correct_count (src/gcm/ml_polynomial_test.mbt:327)`, `mechanism_change_test (src/gcm/distribution_change.mbt:250)`, `distribution_change (src/gcm/distribution_change.mbt:349)`, `distribution_change_of_graphs (src/gcm/distribution_change.mbt:400)`, `estimate_distribution_change_scores (src/gcm/distribution_change.mbt:431)`, `difference_of (src/gcm/distribution_change.mbt:487)`, `estimate_marginal_distribution_change (src/gcm/distribution_change.mbt:570)`, `intrinsic_causal_influence (src/gcm/intrinsic_influence.mbt:251)`, `classes_of (src/gcm/intrinsic_influence.mbt:514)`, `predictions_of_subset (src/gcm/intrinsic_influence.mbt:584)`, `rows_between (src/gcm/intrinsic_influence.mbt:650)`, `confidence_intervals (src/gcm/confidence_intervals.mbt:28)`, `estimate_geometric_median (src/gcm/confidence_intervals.mbt:72)`, `eqp_data (src/gcm/equation_parser_test.mbt:25)`, `catboost_same_values (src/gcm/catboost_encoder_test.mbt:52)`, `evaluation_sum (src/gcm/model_evaluation_test.mbt:76)`, `mechanism_arrays_near (src/gcm/causal_mechanisms_test.mbt:15)`, `feature_relevance_parent_data (src/gcm/feature_relevance_test.mbt:187)`, `feature_relevance_categorical_data (src/gcm/feature_relevance_test.mbt:214)`, `anomaly_chain_fixture (src/gcm/anomaly_attribution_test.mbt:51)`, `anomaly_assert_contribution_within (src/gcm/anomaly_attribution_test.mbt:152)`, `anomaly_non_linear_fixture (src/gcm/anomaly_attribution_test.mbt:329)`, `anomaly_gaussian_observations (src/gcm/anomaly_attribution_test.mbt:475)`, `relationship_test_size (src/gcm/auto_linear_relationship.mbt:190)`, `shuffle_split (src/gcm/auto_linear_relationship.mbt:209)`, `stratified_shuffle_split (src/gcm/auto_linear_relationship.mbt:237)`, `distribution_change_add (src/gcm/distribution_change_test.mbt:83)`, `icc_data (src/gcm/intrinsic_influence_test.mbt:73)`, `icc_categorical_data (src/gcm/intrinsic_influence_test.mbt:103)`, `icc_complex_categorical_data (src/gcm/intrinsic_influence_test.mbt:139)`, `icc_only_categorical_data (src/gcm/intrinsic_influence_test.mbt:198)`, `distribution_change_robust (src/gcm/distribution_change_robust.mbt:220)`, `est_scores (src/gcm/distribution_change_robust.mbt:421)`, `train_regressions (src/gcm/distribution_change_robust.mbt:615)`, `compute_alphas (src/gcm/distribution_change_robust.mbt:689)`, `group_columns (src/gcm/distribution_change_robust.mbt:861)`, `select_array_values (src/gcm/distribution_change_robust.mbt:904)`, `stratified_folds (src/gcm/distribution_change_robust.mbt:969)`, `deal_rows (src/gcm/distribution_change_robust.mbt:1040)`, `cms_same_result (src/gcm/confidence_intervals_cms_test.mbt:138)`, `categorical_independence_fixture (src/gcm/independence_categorical_test.mbt:40)`, `independent_categorical_independence_fixture (src/gcm/independence_categorical_test.mbt:76)`, `change_attribution_data (src/gcm/distribution_change_robust_test.mbt:67)`, `change_attribution (src/gcm/distribution_change_robust_test.mbt:140)`, `parse_dot (src/graph/dot.mbt:22)`, `parse_dot_edges (src/graph/dot.mbt:54)`, `dot_statements (src/graph/dot.mbt:102)`, `dot_handle_name (src/graph/dot.mbt:136)`, `dot_read_quoted (src/graph/dot.mbt:169)`, `dot_read_identifier (src/graph/dot.mbt:182)`, `dot_attribute_block (src/graph/dot.mbt:201)`, `dot_starts_with (src/graph/dot.mbt:340)`, `dot_chars_to_string (src/graph/dot.mbt:373)`, `parse_gml (src/graph/gml.mbt:27)`, `read_gml_block (src/graph/gml.mbt:104)`, `gml_chars_to_string (src/graph/gml.mbt:272)`, `is_blocked (src/graph/d_separation.mbt:188)`, `letter_at (src/graph/graph_readers_test.mbt:81)`, `resampled_design (src/tests/gcm.mbt:71)`, `resampled_effect (src/tests/gcm.mbt:89)`, `swap_first_row (src/tests/glm.mbt:47)`, `randomize_discrete_column (src/tests/glm.mbt:85)`, `scm_mechanism (src/tests/gcm_scm.mbt:96)`, `notebook_gcm_data (src/tests/notebooks.mbt:47)`, `sample_text_with_replacement (src/tests/estimators.mbt:160)`, `wfx_dot (src/tests/gcm_whatif.mbt:109)`, `wfx_noise (src/tests/gcm_whatif.mbt:124)`, `wfx_treatment_frame (src/tests/gcm_whatif.mbt:164)`, `wfx_treatment_model (src/tests/gcm_whatif.mbt:203)`, `wfx_categorical_frame (src/tests/gcm_whatif.mbt:233)`, `wfx_categorical_model (src/tests/gcm_whatif.mbt:269)`, `visual_frame (src/tests/interpreters.mbt:14)`, `notebook_do_sampler_frame (src/tests/notebook_cases.mbt:281)`, `notebook_iv_frame (src/tests/notebook_cases.mbt:460)`, `kappa_list_near (src/tests/kappa_inference.mbt:76)`, `ruleset_text (src/tests/assess_overlap_refuter.mbt:79)`, `brute_force_ate (src/tests/propensity_score_matching.mbt:17)`, `psm_case (src/tests/propensity_score_matching.mbt:67)`, `solve_lp (src/utils/lp.mbt:38)`, `partial_corr (src/utils/cit.mbt:66)`, `join_values (src/utils/cit.mbt:179)`, `complete_columns (src/utils/cit.mbt:203)`, `covariance_matrix (src/utils/cit.mbt:259)`, `centred_covariance (src/utils/cit.mbt:281)`, `hermitian_pinv (src/utils/cit.mbt:305)`, `glm_fit (src/utils/glm.mbt:114)`, `gaussian_fit (src/utils/glm.mbt:140)`, `irls_fit (src/utils/glm.mbt:160)`, `weighted_least_squares (src/utils/glm.mbt:243)`, `weighted_covariance (src/utils/glm.mbt:258)`, `scale_rows (src/utils/glm.mbt:266)`, `variance (src/utils/stats.mbt:26)`, `cov (src/utils/stats.mbt:66)`, `percentile (src/utils/stats.mbt:102)`, `average_rank (src/utils/stats.mbt:128)`, `digamma (src/utils/stats.mbt:410)`, `jacobi_eigen (src/utils/linalg.mbt:137)`, `mat_pinv (src/utils/linalg.mbt:220)`, `lstsq (src/utils/linalg.mbt:257)`, `ols_fit (src/utils/linalg.mbt:312)`, `logistic_fit (src/utils/linalg.mbt:401)`, `logistic_predict (src/utils/linalg.mbt:497)`, `Matrix::zeros (src/utils/matrix.mbt:15)`, `Matrix::from_rows (src/utils/matrix.mbt:35)`, `Matrix::from_columns (src/utils/matrix.mbt:60)`, `Matrix::get (src/utils/matrix.mbt:86)`, `Matrix::row (src/utils/matrix.mbt:98)`, `Matrix::col (src/utils/matrix.mbt:108)`, `Matrix::take_rows (src/utils/matrix.mbt:121)`, `Matrix::transpose (src/utils/matrix.mbt:142)`, `Matrix::mul (src/utils/matrix.mbt:154)`, `Matrix::matvec (src/utils/matrix.mbt:172)`, `Matrix::matvec_t (src/utils/matrix.mbt:186)`, `Random::shuffle (src/utils/random.mbt:109)`, `Random::sample_with_replacement (src/utils/random.mbt:125)`, `arrays_close (src/utils/glm_test.mbt:69)`, `OrderedSet::at (src/utils/ordered_set.mbt:75)`, `NumpyRandom::new (src/utils/numpy_random.mbt:82)`, `NumpyRandom::next_uint32 (src/utils/numpy_random.mbt:97)`, `NumpyRandom::permutation (src/utils/numpy_random.mbt:296)`, `mask_of (src/utils/numpy_random.mbt:389)`, `pearson_corr (src/utils/distributions.mbt:194)`, `kendall_tau (src/utils/distributions.mbt:235)`, `DataGeneratingProcess::convert_to_binary (src/datasets/dgp.mbt:268)`, `dgp_add_bias (src/datasets/dgp.mbt:506)`, `sales_dataset (src/datasets/sales.mbt:128)`, `sample_event_days (src/datasets/sales.mbt:303)`, `days_from_civil (src/datasets/sales.mbt:390)`, `civil_from_days (src/datasets/sales.mbt:402)`, `discretise (src/datasets/datasets.mbt:645)`, `numeric_column (src/datasets/datasets.mbt:670)`, `discrete_column (src/datasets/datasets.mbt:684)`, `outcome_at (src/datasets/datasets.mbt:732)`, `linear_dataset (src/datasets/datasets.mbt:793)`, `simple_iv_dataset (src/datasets/datasets.mbt:1206)`, `xy_dataset (src/datasets/datasets.mbt:1275)`, `confounded_dataset (src/datasets/datasets.mbt:1440)`, `confounded_data (src/datasets/datasets.mbt:1446)`, `no_confounding_dataset (src/datasets/datasets.mbt:1456)`, `no_confounding_data (src/datasets/datasets.mbt:1462)`, `effect_modifier_dataset (src/datasets/datasets.mbt:1472)`, `effect_modifier_data (src/datasets/datasets.mbt:1478)`, `frontdoor_dataset (src/datasets/datasets.mbt:1505)`, `frontdoor_data (src/datasets/datasets.mbt:1511)`, `DataGeneratingProcess::generate_cubic (src/datasets/dgp_cubic.mbt:9)`, `simple_ordered_tree (src/datasets/random_graph.mbt:199)`, `node_name (src/datasets/random_graph.mbt:229)`, `linear_values (src/datasets/random_graph.mbt:695)`, `parent_value (src/datasets/random_graph.mbt:721)`, `same_values (src/datasets/datasets_test.mbt:15)`, `masked_mean (src/datasets/datasets_test.mbt:44)`, `DataGeneratingProcess::generate_quadratic (src/datasets/dgp_quadratic.mbt:10)`, `distinct_values (src/overrule/types.mbt:94)`, `RulesetEstimator::fit (src/overrule/ruleset.mbt:75)`, `OverlapAnalyzer::fit (src/overrule/analyzer.mbt:190)`, `OverlapAnalyzer::predict_overlap_support (src/overrule/analyzer.mbt:323)`, `propensity_overlap (src/overrule/analyzer.mbt:362)`, `cross_fitted_propensity_scores (src/overrule/analyzer.mbt:382)`, `take_rows (src/overrule/analyzer.mbt:435)`, `stratified_folds (src/overrule/analyzer.mbt:456)`, `FeatureBinarizer::fit (src/overrule/binarizer.mbt:42)`, `FeatureBinarizer::thresholds_of (src/overrule/binarizer.mbt:66)`, `FeatureBinarizer::transform (src/overrule/binarizer.mbt:90)`, `sample_reference (src/overrule/binarizer.mbt:180)`, `PricingInstance::eval_singletons (src/overrule/beam_search.mbt:40)`, `PricingInstance::compute_LB (src/overrule/beam_search.mbt:72)`, `remaining_literals (src/overrule/beam_search.mbt:267)`, `rows_holding (src/overrule/beam_search.mbt:299)`, `select_rows (src/overrule/beam_search.mbt:316)`, `take_values (src/overrule/beam_search.mbt:326)`, `beam_search (src/overrule/beam_search.mbt:346)`, `conjunction_coverage (src/overrule/boolean_rule.mbt:75)`, `group_rows (src/overrule/boolean_rule.mbt:107)`, `coverage_column (src/overrule/boolean_rule.mbt:141)`, `BooleanRule::solve_program (src/overrule/boolean_rule.mbt:171)`, `BooleanRule::fit (src/overrule/boolean_rule.mbt:253)`, `residuals_of (src/overrule/boolean_rule.mbt:360)`, `BooleanRule::greedy_round (src/overrule/boolean_rule.mbt:456)`, `cost_of (src/overrule/boolean_rule.mbt:533)`, `literals_of (src/overrule/boolean_rule.mbt:582)`, `scores_of (src/overrule/boolean_rule.mbt:592)`, `roc_auc (src/overrule/boolean_rule.mbt:612)`, `BooleanRule::rules (src/overrule/boolean_rule.mbt:653)`, `BooleanRule::covers (src/overrule/boolean_rule.mbt:687)`, `BooleanRule::predict (src/overrule/boolean_rule.mbt:701)`, `ruleset_text (src/overrule/overrule_test.mbt:94)`, `refute_assess_overlap (src/overrule/assess_overlap.mbt:24)`, `graph_of_adjacency_matrix (src/plotting/plotting.mbt:251)`, `evalue_rr (src/refuters/evalue.mbt:377)`, `choose_variables (src/refuters/refuters.mbt:316)`, `placebo_categories (src/refuters/refuters.mbt:671)`, `permute_categories (src/refuters/refuters.mbt:713)`, `permute_values (src/refuters/refuters.mbt:726)`, `take_rows (src/refuters/refuters.mbt:857)`, `perturb_categories (src/refuters/refuters.mbt:966)`, `Transformation::permute (src/refuters/dummy_outcome.mbt:124)`, `simulate_by_bucket (src/refuters/dummy_outcome.mbt:366)`, `treatment_buckets (src/refuters/dummy_outcome.mbt:490)`, `bucket_edges (src/refuters/dummy_outcome.mbt:531)`, `discrete_buckets (src/refuters/dummy_outcome.mbt:615)`, `shift_outcome (src/refuters/dummy_outcome.mbt:663)`, `take_values (src/refuters/dummy_outcome.mbt:737)`, `process_transformations (src/refuters/dummy_outcome.mbt:765)`, `require_training_frame (src/refuters/dummy_outcome.mbt:857)`, `require_training_outcome (src/refuters/dummy_outcome.mbt:874)`, `permute_outcome (src/refuters/dummy_outcome.mbt:919)`, `design_of (src/refuters/dummy_outcome.mbt:947)`, `linear_regression_fit (src/refuters/dummy_outcome.mbt:963)`, `linear_regression_predict (src/refuters/dummy_outcome.mbt:981)`, `knn_predict (src/refuters/dummy_outcome.mbt:994)`, `add_effect (src/refuters/add_unobserved.mbt:134)`, `flip_with_confounder (src/refuters/add_unobserved.mbt:157)`, `infer_default_kappa_t (src/refuters/kappa_inference.mbt:42)`, `infer_default_kappa_y (src/refuters/kappa_inference.mbt:66)`, `kappa_common_causes (src/refuters/kappa_inference.mbt:93)`, `kappa_from_flips (src/refuters/kappa_inference.mbt:126)`, `kappa_range (src/refuters/kappa_inference.mbt:209)`, `kappa_design (src/refuters/kappa_inference.mbt:239)`, `kappa_classes (src/refuters/kappa_inference.mbt:256)`, `svm_kernel (src/refuters/dummy_outcome_svm.mbt:61)`, `svm_rho (src/refuters/dummy_outcome_svm.mbt:121)`, `svm_fit (src/refuters/dummy_outcome_svm.mbt:169)`, `svm_predict (src/refuters/dummy_outcome_svm.mbt:380)`, `linear_sensitivity_analyzer (src/refuters/linear_sensitivity.mbt:246)`, `compute_bias_adjusted_terms (src/refuters/linear_sensitivity.mbt:438)`, `robustness_value (src/refuters/linear_sensitivity.mbt:520)`, `strength_of (src/refuters/linear_sensitivity.mbt:566)`, `index_of_feature (src/refuters/linear_sensitivity.mbt:579)`, `design_of_columns (src/refuters/linear_sensitivity.mbt:595)`, `forest_fit (src/refuters/dummy_outcome_models.mbt:82)`, `forest_max_features (src/refuters/dummy_outcome_models.mbt:143)`, `forest_candidate_features (src/refuters/dummy_outcome_models.mbt:166)`, `forest_best_split (src/refuters/dummy_outcome_models.mbt:268)`, `forest_mean (src/refuters/dummy_outcome_models.mbt:360)`, `forest_predict_row (src/refuters/dummy_outcome_models.mbt:373)`, `network_weight_count (src/refuters/dummy_outcome_network.mbt:89)`, `network_weight_offset (src/refuters/dummy_outcome_network.mbt:99)`, `network_bias_offset (src/refuters/dummy_outcome_network.mbt:112)`, `network_parameter_count (src/refuters/dummy_outcome_network.mbt:122)`, `network_initial (src/refuters/dummy_outcome_network.mbt:143)`, `network_forward (src/refuters/dummy_outcome_network.mbt:192)`, `network_loss_and_gradient (src/refuters/dummy_outcome_network.mbt:248)`, `network_dot (src/refuters/dummy_outcome_network.mbt:346)`, `network_step (src/refuters/dummy_outcome_network.mbt:366)`, `network_direction (src/refuters/dummy_outcome_network.mbt:383)`, `network_fit (src/refuters/dummy_outcome_network.mbt:445)`, `network_predict (src/refuters/dummy_outcome_network.mbt:568)`, `CausalEstimator::generalized_linear_model_standard_error (src/estimators/fit.mbt:488)`, `CausalEstimator::fit_two_stage_regression (src/estimators/two_stage.mbt:89)`, `CausalEstimator::group_by_effect_modifiers (src/estimators/conditional.mbt:66)`, `effect_modifier_key (src/estimators/conditional.mbt:178)`, `CausalEstimator::estimate_propensity_score_weighting (src/estimators/propensity_score.mbt:65)`, `CausalEstimator::estimate_propensity_score_matching (src/estimators/propensity_score.mbt:161)`, `equal_score_groups (src/estimators/propensity_score.mbt:255)`, `nearest_score (src/estimators/propensity_score.mbt:279)`, `CausalEstimator::estimate_propensity_score_stratification (src/estimators/propensity_score.mbt:329)`, `strata_groups (src/estimators/propensity_score.mbt:420)`, `kept_strata (src/estimators/propensity_score.mbt:498)`, `CausalEstimator::strata_labels (src/estimators/propensity_score.mbt:549)`, `CausalEstimator::estimate_doubly_robust (src/estimators/propensity_score.mbt:576)`, `nearest_rows (src/estimators/distance_matching.mbt:116)`, `bubble_match (src/estimators/distance_matching.mbt:173)`, `CausalEstimator::effect_on_the_treated (src/estimators/distance_matching.mbt:300)`, `CausalEstimator::effect_on_the_control (src/estimators/distance_matching.mbt:332)`, `edge_key (src/timeseries/temporal_graph.mbt:29)`, `create_graph_from_networkx_array (src/timeseries/temporal_graph.mbt:343)`, `shift_values (src/timeseries/temporal_shift.mbt:176)`, `shift_discrete (src/timeseries/temporal_shift.mbt:195)`, `create_graph_from_csv_text (src/timeseries/temporal_readers.mbt:23)`, `csv_column (src/timeseries/temporal_readers.mbt:122)`, `text_lines (src/timeseries/temporal_readers.mbt:154)`, `DoSampler::disrupt_causes_weighting (src/do_samplers/samplers.mbt:23)`, `search_cumulative (src/do_samplers/samplers.mbt:110)`, `DoSampler::sample_kernel (src/do_samplers/samplers.mbt:169)`, `do_sample (src/do_samplers/do_sample.mbt:29)`, `VariableType::from_code (src/do_samplers/variable_type.mbt:28)`, `variable_type_of (src/do_samplers/variable_type.mbt:81)`, `upstream_data (src/do_samplers/do_samplers_test.mbt:38)`, `state_propensity_score (src/do_samplers/propensity_score.mbt:68)`, `categorical_treatment_model (src/do_samplers/propensity_score.mbt:158)`, `binary_logistic_fit (src/do_samplers/propensity_score.mbt:205)`, `build_design (src/do_samplers/propensity_score.mbt:330)`, `label_encode (src/do_samplers/propensity_score.mbt:400)`, `level_index (src/do_samplers/propensity_score.mbt:457)`, `string_level_index (src/do_samplers/propensity_score.mbt:473)`, `find_valid_adjustment_sets (src/identifiers/identify.mbt:310)`, `identify_effect_auto (src/identifiers/identify.mbt:744)`, `backdoor_assumptions (src/identifiers/identify.mbt:906)`, `frontdoor_assumptions (src/identifiers/identify.mbt:937)`, `iv_assumptions (src/identifiers/identify.mbt:989)`, `combinations (src/identifiers/identify.mbt:1047)`, `mediation_assumptions (src/identifiers/mediation.mbt:209)`, `complete_graph (src/identifiers/identify_test.mbt:52)`, `neighbours (src/identifiers/efficient_backdoor.mbt:459)`, `FlowNetwork::add_edge (src/identifiers/efficient_backdoor.mbt:629)`, `maximum_flow_residual (src/identifiers/efficient_backdoor.mbt:656)`, `reverse_of (src/identifiers/efficient_backdoor.mbt:738)`, `blocking_flow (src/identifiers/efficient_backdoor.mbt:755)`, `residual_reachable (src/identifiers/efficient_backdoor.mbt:793)`, `PathVar::update (src/identifiers/optimized_backdoor.mbt:80)`, `HittingSetAlgorithm::count_vars (src/identifiers/optimized_backdoor.mbt:377)`, `HittingSetAlgorithm::modify_count (src/identifiers/optimized_backdoor.mbt:396)`, `HittingSetAlgorithm::indices_covered (src/identifiers/optimized_backdoor.mbt:434)`, `unadjusted_difference (src/interpreters/propensity_balance.mbt:77)`, `adjusted_difference (src/interpreters/propensity_balance.mbt:115)`, `CausalModel::build_estimator (src/causal_model.mbt:438)`, `CausalModel::refute_estimate (src/causal_model.mbt:654)`, `combinations (src/causal_model.mbt:933)`, `DimensionalityReducer::components (src/data_transformers/reducer.mbt:174)`, `DimensionalityReducer::reduce_pca (src/data_transformers/reducer.mbt:194)`, `DimensionalityReducer::prepare (src/data_transformers/reducer.mbt:217)`, `covariance_matrix (src/data_transformers/reducer.mbt:243)`, `flip_signs (src/data_transformers/reducer.mbt:276)`, `squared_distance (src/data_transformers/reducer_test.mbt:37)`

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
LunaFlow analyze riantr/moonbit_dowhy@latest --funnel
```

The findings tables above are bounded, so this report may not carry every finding. The ones it does not carry are in the `_findings.jsonl` sidecar beside this file -- one JSON object per finding, with the family, the severity, the function, the file, the line, the scope, the message, the method, the confidence, and the cluster key (`cluster_message`, `cluster_evidence`, `cluster_id`, `cluster_size`). The sidecar holds EVERY finding the report rendered, so nothing is lost to the bound.

### 10.1 Which code the findings are about

A module's tree can hold a copy of somebody else's code: the toolchain writes a module's vendored dependencies into `.mooncakes`, `moon fetch` writes the modules it fetched into `.repos`, and a project may keep its own checked-in copy under `.ref` -- `riantr/moonbit_openssl` keeps `moonbitlang/core` there, and that directory carries its own `moon.mod`. A finding is the **project's** when its file is not under one of those directories and is not a test file, a **test's** when it is the module's own `*_test.mbt` / `*_wbtest.mbt`, and a **dependency's** when it is under one of those directories. The rule is the FIRST segment of the path, so `md/digest.mbt` is the project's and `md/vendor/digest.mbt` is too; tests are a separate scope so their assertions do not inflate the project total.

| Scope | Findings |
| --- | ---: |
| project | 1293 |
| test | 0 |
| dependency | 0 |
| **total** | 1293 |

Test-scope findings excluded from the tables above (the default; pass `--include-tests` to include them): **177**.

| Family | Project findings | Test findings | Dependency findings | Total |
| --- | ---: | ---: | ---: | ---: |
| INDEX-OOB | 454 | 0 | 0 | 454 |
| TAINT-INDEX | 407 | 0 | 0 | 407 |
| BUDGET-EXCEEDED | 184 | 0 | 0 | 184 |
| INTEGER-OVERFLOW | 132 | 0 | 0 | 132 |
| TAINT-ABORT | 111 | 0 | 0 | 111 |
| UNREACHABLE | 2 | 0 | 0 | 2 |
| NONE-DEREF | 1 | 0 | 0 | 1 |
| INFINITE-LOOP | 1 | 0 | 0 | 1 |
| DIVISION-BY-ZERO | 1 | 0 | 0 | 1 |

The counts are the DISTINCT findings -- a finding two layers both reported is one row, exactly as the sidecar has it -- and they are the whole set the tables above rendered, not a sample of it.

Each finding's `_findings.jsonl` row also carries `entry`: where the claim entered -- `public_entry` (a `pub` function run as an entry point), `test_entry` (a function in a test file), or `standalone_synthesized` (a private helper entered on its own with synthesized parameters). A dynamic claim witnessed only through a standalone synthesized entry is reported as undecided, not certain.

Each row also carries the cluster key of section 0: `cluster_message`, `cluster_evidence`, `cluster_id` (the `Cluster` column there) and `cluster_size` (the number of findings in that cluster across every scope).
Full method description, comparison with Frama-C/TIS, Joern, CodeQL, SVF and Soot, and the acceptance tests are in `docs/design.md`.
