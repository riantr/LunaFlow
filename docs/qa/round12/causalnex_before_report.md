# LunaFlow analysis report — riantr/moonbit_causalnex@0.1.1

> Trace-driven (dynamic-first) control-flow, data-flow, value-range and slicing analysis for a mooncakes.io module.

## 0. Finding clusters

Every distinct finding (the same set as section 10.1 and the `_findings.jsonl` sidecar), grouped by the rule, the stable reason code, the message shape and the evidence shape. This is the shape of the finding set in one place; the detail is in the sections below. Project and test findings are in the first table; dependency findings are listed separately.

### 0.1 Project and test findings (422)

| Rule | Reason code | Message shape | Evidence shape | Project | Test | Total |
| --- | --- | --- | --- | ---: | ---: | ---: |
| INDEX-OOB | INDEX-OOB.may-out-of-bounds | index may be out of bounds on some inputs | index [N,N] vs length [N,N] | 86 | 10 | 96 |
| BUDGET-EXCEEDED | BUDGET-EXCEEDED.function-steps | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | function step budget max_steps=N | 74 | 9 | 83 |
| INTEGER-OVERFLOW | INTEGER-OVERFLOW.witnessed | the result may leave the range of its integer type, and MoonBit wraps it silently | result [-N,N] vs type [-N,N] | 51 | 1 | 52 |
| TAINT-INDEX | TAINT-INDEX.unwitnessed | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | synthesized input | 48 | 3 | 51 |
| TAINT-INDEX-RANGE | TAINT-INDEX-RANGE.parameter-assumed-in-bounds | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) | synthesized input; parameter array (length as modelled, index assumed in bounds) | 14 | 3 | 17 |
| INDEX-OOB | INDEX-OOB.may-out-of-bounds | index may be out of bounds on some inputs | index [-N,N] vs length [N,N] | 8 | 2 | 10 |
| INTEGER-OVERFLOW | INTEGER-OVERFLOW.witnessed | the result may leave the range of its integer type, and MoonBit wraps it silently | result [N,N] vs type [-N,N] | 7 | 2 | 9 |
| TAINT-INDEX | TAINT-INDEX.unwitnessed | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | synthesized input; array length as modelled | 7 | 0 | 7 |
| TAINT-INDEX-RANGE | TAINT-INDEX-RANGE.observed-in-range | untrusted input determines an array index; the observed index was inside the modelled array | synthesized input; parameter array (length as modelled, index assumed in bounds) | 4 | 3 | 7 |
| DIVISION-BY-ZERO | DIVISION-BY-ZERO.may-zero | the divisor may be zero, and the runtime turns that into a panic | divisor [-N,N] | 1 | 4 | 5 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | reconstruction[[N,N]] | 4 | 0 | 4 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | y[top] | 3 | 0 | 3 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | b[[N,N]] | 1 | 2 | 3 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | chars[[N,N]] | 3 | 0 | 3 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | values[[N,N]] | 0 | 3 | 3 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | values[[-N,N]] | 2 | 1 | 3 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | lv_states[[N,N]] | 3 | 0 | 3 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | marked[top] | 3 | 0 | 3 |
| INTEGER-OVERFLOW | INTEGER-OVERFLOW.witnessed | the result leaves the range of its integer type, and MoonBit wraps it silently | result [N,N] vs type [-N,N] | 3 | 0 | 3 |
| TAINT-INDEX | TAINT-INDEX.witnessed | tainted value reaches an array index / buffer offset | synthesized input; array length as modelled | 1 | 1 | 2 |
| TAINT-INDEX | TAINT-INDEX.unwitnessed | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | synthesized input; parameter array (length as modelled, index assumed in bounds) | 2 | 0 | 2 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | w[[N,N]] | 2 | 0 | 2 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | y[[N,N]] | 2 | 0 | 2 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | y[[-N,N]] | 2 | 0 | 2 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | state[top] | 2 | 0 | 2 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | factors[top] | 2 | 0 | 2 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | sorted[top] | 2 | 0 | 2 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | assignment[top] | 2 | 0 | 2 |
| DIVISION-BY-ZERO | DIVISION-BY-ZERO.may-zero | the divisor may be zero, and the runtime turns that into a panic | divisor [N,N] | 0 | 2 | 2 |
| TAINT-INDEX-RANGE | TAINT-INDEX-RANGE.observed-in-range | untrusted input determines an array index; the observed index was inside the modelled array | synthesized input; array length as modelled | 2 | 0 | 2 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | b[top] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | wa[top] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | x[[N,N]] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | data[top] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | flat[top] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | wa[[N,N]] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | xs[[N,N]] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | row[[N,N]] | 0 | 1 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | wa[[-N,N]] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | mean[[N,N]] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | seed[[N,N]] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | values[top] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | y_true[top] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | columns[top] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | data[[-N,N]] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | names[[N,N]] | 0 | 1 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | scale[[N,N]] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | seen[[-N,N]] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | y_score[top] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | sorted[[N,N]] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | table[[-N,N]] | 0 | 1 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | w_vec[[-N,N]] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | y_pred[[N,N]] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | b_values[[N,N]] | 0 | 1 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | c_values[[N,N]] | 0 | 1 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | assignment[[N,N]] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | parent_states[top] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | parent_values[[N,N]] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | a[[-N,N]] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | data[[N,N]] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | chars[[N,N]] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | scratch[[N,N]] | 1 | 0 | 1 |
| TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameters `X` and `X` may reach an array index / buffer offset | class_counts[top] | 1 | 0 | 1 |
| INVALID-CAST | INVALID-CAST.certain | the value is outside the target type's range, and the conversion saturates it silently | value [-N.Ne+N,N.Ne+N] | 1 | 0 | 1 |
| INFINITE-LOOP | INFINITE-LOOP.unmodelled-body | loop reached the iteration cap, but part of its body was not modelled so it may terminate | iterations=N; unmodelled loop body skipped | 1 | 0 | 1 |

### 0.2 Dependency findings (0)

_No dependency findings._


## 1. Acquisition and version pinning

| Item | Value |
| --- | --- |
| Requested coordinate | `riantr/moonbit_causalnex` |
| Resolved version | `0.1.1` |
| Pinning strategy | explicit local directory; no registry resolution performed |
| Source root | `D:\src\MiniMax\Projects\MoonBit\moonbit_causalnex` |
| Declared target | `` |
| Direct dependencies | moonbitlang/x@0.5.5 |

## 2. Ingestion statistics

| Metric | Value |
| --- | --- |
| Source files parsed | 114 |
| Functions extracted | 1976 |
| Statements understood | 13966 |
| Statements unsupported | 16 |
| Frontend coverage | 99.8% |
| Parse issues | 0 |
| CFG functions | 600 of 1427 — the first 600 in file order; 827 functions had no CFG and can carry no CFG finding |
| Budget-undecided functions | 82: TabularCPD::rows, TabularCPD::normalize, CpdTable::column_configs, CpdTable::to_dataframe, state_counts, estimate_cpd_mle, cpd_product, cpd_multiplication, DataFrame::to_matrix, DataFrame::apply_rows, MDLP::fit, MDLP::transform and 70 more |
| Trace events | 1471251 |
| Interpreted steps | 212290 |
| Observed functions | 1427 |
| Entry selection | every function was entered, PACKAGE BY PACKAGE: each of the 30 packages had its own step budget for the WHOLE package (400000 steps) and none of them was reached; 1427 functions were entered |

### 2.1 The packages

The scan ran package by package, and each package was a run of its own with its own step budget. The table says what each one cost. The `Finding observations` column counts every finding the package's executions reported, BEFORE de-duplication across trials and layers -- it is a measure of how much the scan observed, not the number of distinct findings. The distinct count is the family table (§5.11 / §10.1) and the `_findings.jsonl` sidecar; the two are different quantities and are not comparable.

| Package | Functions entered | Functions skipped | Steps | Trace events | Finding observations | Its own package step budget |
| --- | --- | --- | --- | --- | --- | --- |
| `qa/memsafety/cmd/main` | 12 | 0 | 161 | 326 | 0 | not reached |
| `cmd/verify` | 19 | 0 | 2255 | 2805 | 0 | not reached |
| `cmd/causalnex` | 1 | 0 | 1 | 5 | 0 | not reached |
| `src/io` | 21 | 0 | 1190 | 6945 | 13 | not reached |
| `src/cli` | 39 | 0 | 897 | 2782 | 4 | not reached |
| `src/cpd` | 46 | 0 | 17797 | 79831 | 2268 | not reached |
| `src/cvm` | 32 | 0 | 100 | 784 | 0 | not reached |
| `src/data` | 70 | 0 | 6320 | 29872 | 391 | not reached |
| `src/mdlp` | 20 | 0 | 7121 | 49523 | 3463 | not reached |
| `src/util` | 9 | 0 | 168 | 354 | 0 | not reached |
| `src/dtree` | 62 | 0 | 20863 | 192027 | 4588 | not reached |
| `src/graph` | 50 | 0 | 545 | 8530 | 0 | not reached |
| `src/optim` | 15 | 0 | 174 | 1761 | 0 | not reached |
| `src/plots` | 29 | 0 | 163 | 913 | 0 | not reached |
| `src/linalg` | 32 | 0 | 15099 | 56215 | 25 | not reached |
| `src/datagen` | 116 | 0 | 12766 | 83215 | 240 | not reached |
| `src/ebaybbn` | 137 | 0 | 26917 | 176655 | 1170 | not reached |
| `src/network` | 69 | 0 | 7471 | 26318 | 19 | not reached |
| `src/notears` | 41 | 0 | 5373 | 43678 | 6777 | not reached |
| `src/autodiff` | 49 | 0 | 579 | 3854 | 92 | not reached |
| `src/disttype` | 56 | 0 | 502 | 3763 | 41 | not reached |
| `src/dynotears` | 64 | 0 | 22943 | 313364 | 145112 | not reached |
| `src/estimator` | 89 | 0 | 20168 | 94167 | 618 | not reached |
| `src/inference` | 32 | 0 | 7244 | 18993 | 1031 | not reached |
| `src/dagsklearn` | 67 | 0 | 211 | 1755 | 0 | not reached |
| `src/evaluation` | 45 | 0 | 10828 | 12813 | 88 | not reached |
| `src/discretiser` | 93 | 0 | 12139 | 46234 | 3829 | not reached |
| `src/transformers` | 35 | 0 | 3289 | 16493 | 9 | not reached |
| `src/nonlinear_notears` | 71 | 0 | 8998 | 197119 | 29 | not reached |
| `` | 6 | 0 | 8 | 157 | 0 | not reached |

| Wall time (analyzer) | 12115 ms |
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
  L1["L1 concrete: 186 findings"]:::l1
  L2["L2 abstract: 250 findings, 242 new"]:::l2
  L3["L3 contracts: 0 proved / 0 failed / 0 unknown"]:::l3
  L1 -->|"dedup, escalate"| L2
  L2 -->|"critical functions"| L3
```

| Level | Checks | New vs previous | Functions / VCs | Note |
| --- | --- | --- | --- | --- |
| L1 concrete | 186 findings | — | 1427 functions | observed facts |
| L2 abstract | 250 findings | 242 | 1427 functions, 127069 steps | exhaustive over the input abstraction |
| L3 contracts | 0 VCs | 0 failed, 0 unknown | 214 critical functions | specs required |

### 3.3 Escalation and specification gaps

Escalated functions (have at least one L1/L2 finding or a contract): `parse_float`, `drop_program_path`, `TabularCPD::get`, `TabularCPD::rows`, `TabularCPD::normalize`, `CpdTable::get`, `CpdTable::column_configs`, `CpdTable::to_dataframe`, `state_counts`, `estimate_cpd_mle`, `cpd_product`, `cpd_multiplication`, `Series::get`, `DataFrame::to_matrix`, `DataFrame::apply_rows`, `DataFrame::group_by_sum`, `slice_entropy`, `get_cut`, `MDLP::fit`, `MDLP::transform`, `reshape`, `numpy_randint_loop`, `numpy_randint`, `normal_sample`, `classifier_impurity`, `regressor_impurity`, `build_classifier_tree`, `DecisionTreeClassifier::predict`, `DecisionTreeRegressor::predict`, `extract_thresholds_from_dtree`, `extract_thresholds_from_classifier`, `extract_thresholds_from_regressor`, `least_squares`, `symmetric_eigen`, `Matrix::from_rows`, `Matrix::get`, `Matrix::to_rows`, `Matrix::transpose`, `Matrix::matmul`, `midpoint_sum_of_squares`, `Matrix::inf_norm`, `quantile`, `sample_poisson`, `Table::row`, `Table::slice_rows`, `multivariate_normal`, `cholesky_with_jitter`, `eigen_factor`, `transpose`, `unconditional_sample`, `conditional_sample`, `select_rows`, `array_split`, `select_columns`, `wrappers_column`, `build_bbn`, `build_bbn_with_domains`, `BBN::parent_names`, `BBN::child_names`, `Potential::get`, `Potential::marginalize`, `JoinTreeForest::incident_sepsets`, `SepSet::insertable`, `SepSet::insert`, `JoinTree::potential`, `introduced_arcs`, `priority_func`, `triangulate`, `build_join_tree`, `initialize_potentials`, `JoinTree::marginal`, `BBN::query`, `build_bbn_from_conditionals`, `get_original_factors_ordered`, `get_original_factors`, `clique_variables`, `ve_multiply`, `ve_sum_out`, `cpd_factor`, `cell`, `lasso_matrix`, `structure_from_weights`, `structure_from_columns`, `link`, `Tensor::element`, `Graph::from_rows`, `Tensor::get`, `visit`, `DistTypeBinary::loss`, `DistTypeOrdinal::loss`, `DistTypePoisson::preprocess_x`, `DistTypePoisson::loss`, `DistTypeContinuous::loss`, `DistTypeCategorical::loss`, `intra_matrix`, `cached_exp`, `residual`, `objective`, `gradient`, `acyclic_start`, `matrices_to_structure_model`, `matrices_to_pandas_structure_model`, `apply_threshold`, `learn_weights`, `slice`, `slice_row`, `ground_truth_w_edges`, `ground_truth_a_edges`, `product_of_cpds`, `missing_cell`, `EMSingleLatentVariable::e_step`, `EMSingleLatentVariable::compute_total_likelihood`, `card_product_from`, `Cpd::get`, `Cpd::normalise`, `Cpd::clip`, `factor_product`, `factor_product_all`, `factor_first_axis`, `decode_column`, `chain_network`, `NodeCpd::get`, `NodeCpd::parent_indices`, `conditionals_of`, `random_test_data`, `train_incorrect`, `test_incorrect`, `train_accurate`, `test_random`, `bin_counts`, `single_column`, `mdlp_reshape`, `cut_on_discontinuity_points`, `slice_rows`, `convert_realisations`, `slice_ints`, `slice_copy`, `gram_matrix`, `cached_eval`, `dist_loss`, `ordinal_loss`, `ordinal_log_cum_odds`, `next_random`, `TabularCPD::column_index`, `CpdTable::column_name`, `assignment_index`, `table_parent_states`, `Series::filter`, `reject_split`, `find_cut`, `discretize_column`, `mt19937_next`, `our_rand_r_value`, `rand_int`, `find_best_split`, `lbfgsb`, `dot`, `axpy`, `midpoint_row_sum_of_squares`, `Rng::standard_t`, `kernel_value`, `lu_solve`, `gp_index`, `generate_inter_structure_with_rng`, `generate_structure_dynamic`, `generate_dataframe_dynamic`, `gen_stationary_dyn_net_and_df`, `wrappers_corr`, `wrappers_calculate_proba`, `Potential::absorb`, `collect_evidence`, `distribute_evidence`, `compare_configs`, `ve_index`, `ve_project`, `argmax`, `same_vector`, `lasso_gradient`, `projected_gradient_norm`, `Tensor::slice`, `concat_cols`, `concat_rows`, `Graph::leaf`, `Graph::zeros`, `Tensor::backward`, `n_cols`, `logsumexp`, `update_tabu_edges`, `update_tabu_nodes`, `make_data`, `make_categorical`, `reshape_wa`, `Cpd::column_index`, `factor_evidence_index`, `chain_data`, `standardize_frame`, `roc_curve`, `auc`, `precision_recall_fscore_support`, `build_table`, `DynamicDataTransformer::fit`, `NotearsMLP::new`, `square_weight_matrix`, `modify_h_tensor`, `identity_flat`, `build_bounds`, `calculate_adj`, `learn`, `LocallyConnected::new`, `classifier_proxy`, `build_node`, `midpoint_dot`, `normal_matrix`, `parent_column`

Functions escalated without any contract (spec gap at L3): `parse_float (src/io/csv.mbt:271)`, `cell (src/io/io_test.mbt:10)`, `drop_program_path (src/cli/run.mbt:102)`, `next_random (src/cli/commands.mbt:351)`, `TabularCPD::get (src/cpd/cpd.mbt:76)`, `TabularCPD::rows (src/cpd/cpd.mbt:96)`, `TabularCPD::normalize (src/cpd/cpd.mbt:109)`, `TabularCPD::column_index (src/cpd/cpd.mbt:143)`, `CpdTable::get (src/cpd/cpd.mbt:227)`, `CpdTable::column_configs (src/cpd/cpd.mbt:236)`, `CpdTable::column_name (src/cpd/cpd.mbt:265)`, `CpdTable::to_dataframe (src/cpd/cpd.mbt:297)`, `state_counts (src/cpd/estimators.mbt:38)`, `estimate_cpd_mle (src/cpd/estimators.mbt:94)`, `assignment_index (src/cpd/pgmpy_utils.mbt:71)`, `table_parent_states (src/cpd/pgmpy_utils.mbt:116)`, `cpd_product (src/cpd/pgmpy_utils.mbt:132)`, `cpd_multiplication (src/cpd/pgmpy_utils.mbt:207)`, `Series::get (src/data/series.mbt:24)`, `Series::filter (src/data/series.mbt:141)`, `DataFrame::to_matrix (src/data/dataframe.mbt:225)`, `DataFrame::apply_rows (src/data/dataframe.mbt:354)`, `DataFrame::group_by_sum (src/data/dataframe.mbt:411)`, `slice_entropy (src/mdlp/mdlp.mbt:87)`, `reject_split (src/mdlp/mdlp.mbt:116)`, `find_cut (src/mdlp/mdlp.mbt:148)`, `get_cut (src/mdlp/mdlp.mbt:179)`, `discretize_column (src/mdlp/mdlp.mbt:211)`, `MDLP::fit (src/mdlp/mdlp.mbt:286)`, `MDLP::transform (src/mdlp/mdlp.mbt:341)`, `reshape (src/mdlp/iris_ground_truth_test.mbt:35)`, `mt19937_next (src/dtree/random.mbt:57)`, `numpy_randint_loop (src/dtree/random.mbt:87)`, `numpy_randint (src/dtree/random.mbt:106)`, `our_rand_r_value (src/dtree/random.mbt:146)`, `rand_int (src/dtree/random.mbt:153)`, `normal_sample (src/dtree/random.mbt:176)`, `classifier_impurity (src/dtree/decision_tree.mbt:217)`, `regressor_impurity (src/dtree/decision_tree.mbt:252)`, `classifier_proxy (src/dtree/decision_tree.mbt:266)`, `find_best_split (src/dtree/decision_tree.mbt:329)`, `build_node (src/dtree/decision_tree.mbt:437)`, `build_classifier_tree (src/dtree/decision_tree.mbt:545)`, `DecisionTreeClassifier::predict (src/dtree/decision_tree.mbt:706)`, `DecisionTreeRegressor::predict (src/dtree/decision_tree.mbt:766)`, `extract_thresholds_from_dtree (src/dtree/decision_tree_tools.mbt:10)`, `extract_thresholds_from_classifier (src/dtree/decision_tree_tools.mbt:27)`, `extract_thresholds_from_regressor (src/dtree/decision_tree_tools.mbt:35)`, `lbfgsb (src/optim/lbfgsb.mbt:79)`, `dot (src/optim/lbfgsb.mbt:227)`, `axpy (src/optim/lbfgsb.mbt:236)`, `least_squares (src/linalg/linalg.mbt:155)`, `symmetric_eigen (src/linalg/linalg.mbt:180)`, `Matrix::from_rows (src/linalg/matrix.mbt:23)`, `Matrix::get (src/linalg/matrix.mbt:51)`, `Matrix::to_rows (src/linalg/matrix.mbt:66)`, `Matrix::transpose (src/linalg/matrix.mbt:79)`, `midpoint_dot (src/linalg/matrix.mbt:102)`, `Matrix::matmul (src/linalg/matrix.mbt:140)`, `midpoint_sum_of_squares (src/linalg/matrix.mbt:201)`, `midpoint_row_sum_of_squares (src/linalg/matrix.mbt:220)`, `Matrix::inf_norm (src/linalg/matrix.mbt:250)`, `Rng::standard_t (src/datagen/rng.mbt:57)`, `quantile (src/datagen/core.mbt:103)`, `sample_poisson (src/datagen/core.mbt:458)`, `Table::row (src/datagen/table.mbt:40)`, `Table::slice_rows (src/datagen/table.mbt:177)`, `kernel_value (src/datagen/kernel.mbt:44)`, `multivariate_normal (src/datagen/kernel.mbt:95)`, `cholesky_with_jitter (src/datagen/kernel.mbt:121)`, `symmetric_eigen (src/datagen/kernel.mbt:148)`, `eigen_factor (src/datagen/kernel.mbt:216)`, `lu_solve (src/datagen/kernel.mbt:276)`, `transpose (src/datagen/kernel.mbt:321)`, `gp_index (src/datagen/kernel.mbt:341)`, `unconditional_sample (src/datagen/kernel.mbt:391)`, `conditional_sample (src/datagen/kernel.mbt:403)`, `select_rows (src/datagen/kernel.mbt:508)`, `array_split (src/datagen/kernel.mbt:520)`, `concat_rows (src/datagen/kernel.mbt:542)`, `select_columns (src/datagen/kernel.mbt:553)`, `generate_inter_structure_with_rng (src/datagen/wrappers.mbt:339)`, `generate_structure_dynamic (src/datagen/wrappers.mbt:434)`, `generate_dataframe_dynamic (src/datagen/wrappers.mbt:528)`, `gen_stationary_dyn_net_and_df (src/datagen/wrappers.mbt:719)`, `wrappers_corr (src/datagen/wrappers_test.mbt:115)`, `wrappers_calculate_proba (src/datagen/wrappers_test.mbt:135)`, `wrappers_column (src/datagen/wrappers_test.mbt:150)`, `build_bbn (src/ebaybbn/bbn.mbt:154)`, `build_bbn_with_domains (src/ebaybbn/bbn.mbt:159)`, `BBN::parent_names (src/ebaybbn/bbn.mbt:230)`, `BBN::child_names (src/ebaybbn/bbn.mbt:239)`, `Potential::get (src/ebaybbn/bbn.mbt:370)`, `Potential::marginalize (src/ebaybbn/bbn.mbt:390)`, `Potential::absorb (src/ebaybbn/bbn.mbt:452)`, `JoinTreeForest::incident_sepsets (src/ebaybbn/bbn.mbt:650)`, `SepSet::insertable (src/ebaybbn/bbn.mbt:658)`, `SepSet::insert (src/ebaybbn/bbn.mbt:663)`, `JoinTree::potential (src/ebaybbn/bbn.mbt:707)`, `introduced_arcs (src/ebaybbn/bbn.mbt:756)`, `priority_func (src/ebaybbn/bbn.mbt:790)`, `triangulate (src/ebaybbn/bbn.mbt:848)`, `build_join_tree (src/ebaybbn/bbn.mbt:1005)`, `initialize_potentials (src/ebaybbn/bbn.mbt:1153)`, `collect_evidence (src/ebaybbn/bbn.mbt:1217)`, `distribute_evidence (src/ebaybbn/bbn.mbt:1236)`, `JoinTree::marginal (src/ebaybbn/bbn.mbt:1267)`, `BBN::query (src/ebaybbn/bbn.mbt:1307)`, `build_bbn_from_conditionals (src/ebaybbn/bbn.mbt:1443)`, `get_original_factors_ordered (src/ebaybbn/utils.mbt:78)`, `get_original_factors (src/ebaybbn/utils.mbt:102)`, `clique_variables (src/ebaybbn/ebaybbn_test.mbt:228)`, `compare_configs (src/network/network.mbt:459)`, `ve_index (src/network/prediction.mbt:38)`, `ve_project (src/network/prediction.mbt:60)`, `ve_multiply (src/network/prediction.mbt:73)`, `ve_sum_out (src/network/prediction.mbt:96)`, `cpd_factor (src/network/prediction.mbt:126)`, `argmax (src/network/prediction.mbt:225)`, `cell (src/network/network_test.mbt:18)`, `build_bounds (src/notears/notears.mbt:87)`, `same_vector (src/notears/notears.mbt:134)`, `cached_exp (src/notears/notears.mbt:147)`, `objective (src/notears/notears.mbt:175)`, `gradient (src/notears/notears.mbt:199)`, `lasso_gradient (src/notears/notears.mbt:250)`, `lasso_matrix (src/notears/notears.mbt:277)`, `projected_gradient_norm (src/notears/notears.mbt:292)`, `learn_weights (src/notears/notears.mbt:358)`, `apply_threshold (src/notears/notears.mbt:463)`, `structure_from_weights (src/notears/notears.mbt:475)`, `structure_from_columns (src/notears/notears.mbt:496)`, `Tensor::slice (src/autodiff/ops.mbt:318)`, `Tensor::element (src/autodiff/ops.mbt:347)`, `concat_cols (src/autodiff/ops.mbt:358)`, `concat_rows (src/autodiff/ops.mbt:398)`, `Graph::leaf (src/autodiff/tensor.mbt:58)`, `Graph::zeros (src/autodiff/tensor.mbt:72)`, `Graph::from_rows (src/autodiff/tensor.mbt:77)`, `Tensor::get (src/autodiff/tensor.mbt:119)`, `link (src/autodiff/tensor.mbt:162)`, `visit (src/autodiff/tensor.mbt:171)`, `Tensor::backward (src/autodiff/tensor.mbt:191)`, `objective (src/autodiff/autodiff_test.mbt:8)`, `select_columns (src/disttype/base.mbt:226)`, `n_cols (src/disttype/base.mbt:251)`, `logsumexp (src/disttype/math.mbt:34)`, `argmax (src/disttype/math.mbt:89)`, `DistTypeBinary::loss (src/disttype/binary.mbt:9)`, `DistTypeOrdinal::loss (src/disttype/ordinal.mbt:92)`, `DistTypePoisson::preprocess_x (src/disttype/poisson.mbt:6)`, `DistTypePoisson::loss (src/disttype/poisson.mbt:22)`, `DistTypeContinuous::loss (src/disttype/continuous.mbt:6)`, `update_tabu_edges (src/disttype/categorical.mbt:77)`, `update_tabu_nodes (src/disttype/categorical.mbt:111)`, `DistTypeCategorical::loss (src/disttype/categorical.mbt:181)`, `make_data (src/disttype/dist_type_test.mbt:10)`, `make_categorical (src/disttype/dist_type_test.mbt:33)`, `same_vector (src/dynotears/dynotears.mbt:91)`, `cached_exp (src/dynotears/dynotears.mbt:105)`, `intra_matrix (src/dynotears/dynotears.mbt:123)`, `reshape_wa (src/dynotears/dynotears.mbt:140)`, `residual (src/dynotears/dynotears.mbt:171)`, `objective (src/dynotears/dynotears.mbt:182)`, `gradient (src/dynotears/dynotears.mbt:215)`, `build_bounds (src/dynotears/dynotears.mbt:302)`, `acyclic_start (src/dynotears/dynotears.mbt:363)`, `matrices_to_structure_model (src/dynotears/dynotears.mbt:440)`, `matrices_to_pandas_structure_model (src/dynotears/dynotears.mbt:484)`, `apply_threshold (src/dynotears/dynotears.mbt:529)`, `learn_weights (src/dynotears/dynotears.mbt:581)`, `slice (src/dynotears/dynotears_test.mbt:39)`, `slice_row (src/dynotears/dynotears_test.mbt:54)`, `ground_truth_w_edges (src/dynotears/dynotears_test.mbt:211)`, `ground_truth_a_edges (src/dynotears/dynotears_test.mbt:227)`, `product_of_cpds (src/estimator/em.mbt:180)`, `missing_cell (src/estimator/em.mbt:500)`, `EMSingleLatentVariable::e_step (src/estimator/em.mbt:538)`, `EMSingleLatentVariable::compute_total_likelihood (src/estimator/em.mbt:646)`, `card_product_from (src/estimator/cpd.mbt:47)`, `Cpd::get (src/estimator/cpd.mbt:91)`, `Cpd::column_index (src/estimator/cpd.mbt:115)`, `Cpd::normalise (src/estimator/cpd.mbt:135)`, `Cpd::clip (src/estimator/cpd.mbt:161)`, `factor_product (src/estimator/cpd.mbt:267)`, `factor_product_all (src/estimator/cpd.mbt:316)`, `factor_evidence_index (src/estimator/cpd.mbt:366)`, `factor_first_axis (src/estimator/cpd.mbt:384)`, `mt19937_next (src/estimator/rng.mbt:51)`, `decode_column (src/estimator/fixtures.mbt:22)`, `chain_data (src/inference/fixtures.mbt:8)`, `chain_network (src/inference/fixtures.mbt:27)`, `NodeCpd::get (src/inference/inference.mbt:138)`, `NodeCpd::parent_indices (src/inference/inference.mbt:147)`, `conditionals_of (src/inference/inference.mbt:167)`, `standardize_frame (src/dagsklearn/dagsklearn.mbt:333)`, `normal_matrix (src/dagsklearn/dagsklearn_test.mbt:17)`, `roc_curve (src/evaluation/metrics.mbt:85)`, `auc (src/evaluation/metrics.mbt:175)`, `precision_recall_fscore_support (src/evaluation/metrics.mbt:187)`, `decode_column (src/evaluation/fixtures.mbt:48)`, `random_test_data (src/evaluation/fixtures.mbt:64)`, `build_table (src/evaluation/evaluation_test.mbt:13)`, `train_incorrect (src/evaluation/evaluation_test.mbt:50)`, `test_incorrect (src/evaluation/evaluation_test.mbt:75)`, `train_accurate (src/evaluation/evaluation_test.mbt:104)`, `test_random (src/evaluation/evaluation_test.mbt:144)`, `parent_column (src/evaluation/network_interface.mbt:97)`, `quantile (src/discretiser/numpy.mbt:12)`, `bin_counts (src/discretiser/discretiser_test.mbt:33)`, `quantile (src/discretiser/discretiser_test.mbt:50)`, `single_column (src/discretiser/discretiser_strategy.mbt:49)`, `mdlp_reshape (src/discretiser/discretiser_mdlp_test.mbt:52)`, `reshape (src/discretiser/discretiser_strategy_test.mbt:46)`, `DynamicDataTransformer::fit (src/transformers/transformers.mbt:248)`, `select_columns (src/transformers/transformers.mbt:373)`, `cut_on_discontinuity_points (src/transformers/transformers.mbt:401)`, `slice_rows (src/transformers/transformers.mbt:425)`, `convert_realisations (src/transformers/transformers.mbt:444)`, `NotearsMLP::new (src/nonlinear_notears/core.mbt:65)`, `slice_ints (src/nonlinear_notears/core.mbt:150)`, `slice_copy (src/nonlinear_notears/core.mbt:159)`, `square_weight_matrix (src/nonlinear_notears/core.mbt:294)`, `modify_h_tensor (src/nonlinear_notears/core.mbt:316)`, `identity_flat (src/nonlinear_notears/core.mbt:401)`, `gram_matrix (src/nonlinear_notears/core.mbt:424)`, `objective (src/nonlinear_notears/core.mbt:476)`, `same_vector (src/nonlinear_notears/notears.mbt:118)`, `cached_eval (src/nonlinear_notears/notears.mbt:132)`, `build_bounds (src/nonlinear_notears/notears.mbt:171)`, `calculate_adj (src/nonlinear_notears/notears.mbt:213)`, `learn (src/nonlinear_notears/notears.mbt:356)`, `dist_loss (src/nonlinear_notears/distloss.mbt:9)`, `ordinal_loss (src/nonlinear_notears/distloss.mbt:83)`, `ordinal_log_cum_odds (src/nonlinear_notears/distloss.mbt:121)`, `LocallyConnected::new (src/nonlinear_notears/nonlinear.mbt:53)`

## 4. Control-flow analysis

CFG nodes are built from the parsed statement tree; execution paths come from the concrete-execution trace engine. Dead/unreachable detection is static; path coverage and budget findings are dynamic. See `docs/design.md` §5 for the mapping rules.

### 4.1 CFG diagrams (top 8 by cyclomatic complexity)

#### `sem_generator` (src/datagen/core.mbt)

_Diagram omitted: 94 nodes exceeds the readability cap (90). Findings for this function are listed below._

#### `create_weight_matrix` (src/datagen/core.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry create_weight_matrix"]):::entryNode
  n1(["exit"]):::exitNode
  n2["let mut n_columns = 0"]:::stmtNode
  n3{{"for _, indices in var_indices"}}:::loopNode
  n4["n_columns = n_columns + indices.length()"]:::stmtNode
  n5("after-loop"):::mergeNode
  n6["let n_rows = if intercept { n_columns + 1} else { n_columns}"]:::stmtNode
  n7["let w_mat = zeros_matrix(n_rows, n_columns)"]:::stmtNode
  n8["let half_range = 12.0. sqrt() / 2.0"]:::stmtNode
  n9{{"for e in edges"}}:::loopNode
  n10["let ix_from = var_indices.get(e.0).unwrap_or([])"]:::stmtNode
  n11["let ix_to = var_indices.get(e.1).unwrap_or([])"]:::stmtNode
  n12["let n_weights = ix_from.length() * ix_to.length()"]:::stmtNode
  n13{"match e.2"}:::branchNode
  n14{"if (weight_distribution == #quot;uniform#quot;)"}:::branchNode
  n15{{"for a in ix_from"}}:::loopNode
  n16{{"for b in ix_to"}}:::loopNode
  n17["w_mat[a][b] = rng.uniform(- half_range, half_range)"]:::stmtNode
  n18("after-loop"):::mergeNode
  n19("after-loop"):::mergeNode
  n20{"if ((weight_distribution == #quot;gaussian#quot;) &#124;&#124; (weight_distribution == ..."}:::branchNode
  n21{{"for a in ix_from"}}:::loopNode
  n22{{"for b in ix_to"}}:::loopNode
  n23["w_mat[a][b] = rng.normal(0.0, 1.0)"]:::stmtNode
  n24("after-loop"):::mergeNode
  n25("after-loop"):::mergeNode
  n26["return Err(unknown_distribution_error(#quot;weight#quot;, intercept_distribution, weigh..."]:::stmtNode
  n27("merge"):::mergeNode
  n28("merge"):::mergeNode
  n29{"if (n_weights == 1)"}:::branchNode
  n30{{"for a in ix_from"}}:::loopNode
  n31{{"for b in ix_to"}}:::loopNode
  n32["w_mat[a][b] = weight"]:::stmtNode
  n33("after-loop"):::mergeNode
  n34("after-loop"):::mergeNode
  n35{"if (n_weights #gt; 1)"}:::branchNode
  n36["let mask = Array(capacity = n_weights)"]:::stmtNode
  n37["let mut min_mask = 1.0"]:::stmtNode
  n38{{"for _ in 0..#lt;n_weights"}}:::loopNode
  n39["let u = rng.uniform(0.0, 1.0)"]:::stmtNode
  n40{"if (u #lt; min_mask)"}:::branchNode
  n41["min_mask = u"]:::stmtNode
  n42("merge"):::mergeNode
  n43["mask.push(u)"]:::stmtNode
  n44("after-loop"):::mergeNode
  n45{{"for ka in 0..#lt;ix_from.length()"}}:::loopNode
  n46["let a = ix_from[ka]"]:::stmtNode
  n47{{"for kb in 0..#lt;ix_to.length()"}}:::loopNode
  n48["let b = ix_to[kb]"]:::stmtNode
  n49["w_mat[a][b] = if mask[ka * ix_to.length() + kb] == min_mask { weight} else { 0.0}"]:::stmtNode
  n50("after-loop"):::mergeNode
  n51("after-loop"):::mergeNode
  n52("merge"):::mergeNode
  n53("merge"):::mergeNode
  n54("merge"):::mergeNode
  n55("after-loop"):::mergeNode
  n56{"if intercept"}:::branchNode
  n57{"if (intercept_distribution == #quot;uniform#quot;)"}:::branchNode
  n58{{"for j in 0..#lt;n_columns"}}:::loopNode
  n59["w_mat[n_columns][j] = rng.uniform(- half_range, half_range)"]:::stmtNode
  n60("after-loop"):::mergeNode
  n61{"if ((intercept_distribution == #quot;gaussian#quot;) &#124;&#124; (intercept_distributi..."}:::branchNode
  n62{{"for j in 0..#lt;n_columns"}}:::loopNode
  n63["w_mat[n_columns][j] = rng.normal(0.0, 1.0)"]:::stmtNode
  n64("after-loop"):::mergeNode
  n65["return Err(unknown_distribution_error(#quot;intercept#quot;, intercept_distribution, we..."]:::stmtNode
  n66("merge"):::mergeNode
  n67("merge"):::mergeNode
  n68("merge"):::mergeNode
  n69["Ok(w_mat)"]:::stmtNode
  n0 --> n2
  n2 --> n3
  n3 -->|true| n4
  n4 -.->|back| n3
  n3 -->|false| n5
  n5 --> n6
  n6 --> n7
  n7 --> n8
  n8 --> n9
  n10 --> n11
  n11 --> n12
  n12 --> n13
  n16 -->|true| n17
  n17 -.->|back| n16
  n16 -->|false| n18
  n15 -->|true| n16
  n15 -.->|back| n15
  n15 -->|false| n19
  n22 -->|true| n23
  n23 -.->|back| n22
  n22 -->|false| n24
  n21 -->|true| n22
  n21 -.->|back| n21
  n21 -->|false| n25
  n26 --> n1
  n20 -->|true| n21
  n20 -->|false| n26
  n25 --> n27
  n14 -->|true| n15
  n14 -->|false| n20
  n19 --> n28
  n27 --> n28
  n13 -->|true| n14
  n31 -->|true| n32
  n32 -.->|back| n31
  n31 -->|false| n33
  n30 -->|true| n31
  n30 -.->|back| n30
  n30 -->|false| n34
  n36 --> n37
  n37 --> n38
  n39 --> n40
  n40 -->|true| n41
  n41 --> n42
  n40 -->|false| n42
  n42 --> n43
  n38 -->|true| n39
  n43 -.->|back| n38
  n38 -->|false| n44
  n44 --> n45
  n46 --> n47
  n48 --> n49
  n47 -->|true| n48
  n49 -.->|back| n47
  n47 -->|false| n50
  n45 -->|true| n46
  n45 -.->|back| n45
  n45 -->|false| n51
  n35 -->|true| n36
  n51 --> n52
  n35 -->|false| n52
  n29 -->|true| n30
  n29 -->|false| n35
  n34 --> n53
  n52 --> n53
  n13 -->|true| n29
  n28 --> n54
  n53 --> n54
  n9 -->|true| n10
  n54 -.->|back| n9
  n9 -->|false| n55
  n55 --> n56
  n58 -->|true| n59
  n59 -.->|back| n58
  n58 -->|false| n60
  n62 -->|true| n63
  n63 -.->|back| n62
  n62 -->|false| n64
  n65 --> n1
  n61 -->|true| n62
  n61 -->|false| n65
  n64 --> n66
  n57 -->|true| n58
  n57 -->|false| n61
  n60 --> n67
  n66 --> n67
  n56 -->|true| n57
  n67 --> n68
  n56 -->|false| n68
  n68 --> n69
  n69 --> n1
```

Observed path (trial 0, first 8 events): `def@352` -> `def@356` -> `call@357` -> `def@357` -> `def@358` -> `cond@425` -> `call@445` -> `def@344`

#### `generate_dataframe_dynamic` (src/datagen/wrappers.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry generate_dataframe_dynamic"]):::entryNode
  n1(["exit"]):::exitNode
  n2["let s_types =[linear-gauss, linear-exp, linear-gumbel]"]:::stmtNode
  n3{"if !s_types.contains(sem_type)"}:::branchNode
  n4["return Err(((#quot;unknown sem type #quot; + sem_type) + #quot;. Available types are: (..."]:::stmtNode
  n5("merge"):::mergeNode
  n6["let rng = Rng::new(seed)"]:::stmtNode
  n7["let(intra_nodes, inter_nodes) = split_lag_nodes(g)"]:::stmtNode
  n8["let d = intra_nodes.length()"]:::stmtNode
  n9["let p = if d == 0 { 0} else { inter_nodes.length() / d}"]:::stmtNode
  n10["let total_length = n_samples + burn_in"]:::stmtNode
  n11["let w_mat = zeros_matrix(d, d)"]:::stmtNode
  n12{{"for j in 0..#lt;d"}}:::loopNode
  n13{{"for i in 0..#lt;d"}}:::loopNode
  n14["w_mat[i][j] = match g.edge_weight(intra_nodes[i], intra_nodes[j]) { Some(w) =#gt; w Non..."]:::stmtNode
  n15("after-loop"):::mergeNode
  n16("after-loop"):::mergeNode
  n17["let a_mat = zeros_matrix(p * d, d)"]:::stmtNode
  n18{{"for i in 0..#lt;(p * d)"}}:::loopNode
  n19{{"for j in 0..#lt;d"}}:::loopNode
  n20["a_mat[i][j] = match g.edge_weight(inter_nodes[i], intra_nodes[j]) { Some(w) =#gt; w Non..."]:::stmtNode
  n21("after-loop"):::mergeNode
  n22("after-loop"):::mergeNode
  n23["let intra_parents = Array(capacity = d)"]:::stmtNode
  n24{{"for j in 0..#lt;d"}}:::loopNode
  n25["let parents = Array(capacity = 0)"]:::stmtNode
  n26{{"for i in 0..#lt;d"}}:::loopNode
  n27{"if (w_mat[i][j] != 0)"}:::branchNode
  n28["parents.push(i)"]:::stmtNode
  n29("merge"):::mergeNode
  n30("after-loop"):::mergeNode
  n31["intra_parents.push(parents)"]:::stmtNode
  n32("after-loop"):::mergeNode
  n33["let inter_parents = Array(capacity = d)"]:::stmtNode
  n34{{"for j in 0..#lt;d"}}:::loopNode
  n35["let parents = Array(capacity = 0)"]:::stmtNode
  n36{{"for i in 0..#lt;(p * d)"}}:::loopNode
  n37{"if (a_mat[i][j] != 0)"}:::branchNode
  n38["parents.push(i)"]:::stmtNode
  n39("merge"):::mergeNode
  n40("after-loop"):::mergeNode
  n41["inter_parents.push(parents)"]:::stmtNode
  n42("after-loop"):::mergeNode
  n43["let order = intra_topological_order(intra_parents)"]:::stmtNode
  n44["let drift_values = match drift { Some(values) =#gt; values None =#gt; @util.zeros(d)}"]:::stmtNode
  n45["let x = zeros_matrix(total_length, d)"]:::stmtNode
  n46["let x_lags = zeros_matrix(total_length, p * d)"]:::stmtNode
  n47{{"for t in 0..#lt;total_length"}}:::loopNode
  n48{{"for j in order"}}:::loopNode
  n49["let mut value = if j #lt; drift_values.length() { drift_values[j]} else { 0.0}"]:::stmtNode
  n50{{"for parent in intra_parents[j]"}}:::loopNode
  n51["value = value + x[t][parent] * w_mat[parent][j]"]:::stmtNode
  n52("after-loop"):::mergeNode
  n53{{"for parent in inter_parents[j]"}}:::loopNode
  n54["value = value + x_lags[t][parent] * a_mat[parent][j]"]:::stmtNode
  n55("after-loop"):::mergeNode
  n56["let noise = match sem_type { linear-gauss =#gt; rng.normal(0.0, noise_scale) linear-exp..."]:::stmtNode
  n57["x[t][j] = value + noise"]:::stmtNode
  n58("after-loop"):::mergeNode
  n59{"if (((t + 1) #lt; total_length) && ((p * d) #gt; 0))"}:::branchNode
  n60{{"for i in 0..#lt;d"}}:::loopNode
  n61["x_lags[t + 1][i] = x[t][i]"]:::stmtNode
  n62("after-loop"):::mergeNode
  n63{{"for i in d..#lt;(p * d)"}}:::loopNode
  n64["x_lags[t + 1][i] = x_lags[t][i - d]"]:::stmtNode
  n65("after-loop"):::mergeNode
  n66("merge"):::mergeNode
  n67("after-loop"):::mergeNode
  n68["let columns = intra_nodes + inter_nodes"]:::stmtNode
  n69["let rows = Array(capacity = n_samples)"]:::stmtNode
  n70{{"for i in 0..#lt;n_samples"}}:::loopNode
  n71["let row = Array(capacity = columns.length())"]:::stmtNode
  n72{{"for j in 0..#lt;d"}}:::loopNode
  n73["row.push(x[burn_in + i][j])"]:::stmtNode
  n74("after-loop"):::mergeNode
  n75{{"for j in 0..#lt;(p * d)"}}:::loopNode
  n76["row.push(x_lags[burn_in + i][j])"]:::stmtNode
  n77("after-loop"):::mergeNode
  n78["rows.push(row)"]:::stmtNode
  n79("after-loop"):::mergeNode
  n80["Ok(Table::new(columns, rows))"]:::stmtNode
  n0 --> n2
  n2 --> n3
  n4 --> n1
  n3 -->|true| n4
  n3 -->|false| n5
  n5 --> n6
  n6 --> n7
  n7 --> n8
  n8 --> n9
  n9 --> n10
  n10 --> n11
  n11 --> n12
  n13 -->|true| n14
  n14 -.->|back| n13
  n13 -->|false| n15
  n12 -->|true| n13
  n12 -.->|back| n12
  n12 -->|false| n16
  n16 --> n17
  n17 --> n18
  n19 -->|true| n20
  n20 -.->|back| n19
  n19 -->|false| n21
  n18 -->|true| n19
  n18 -.->|back| n18
  n18 -->|false| n22
  n22 --> n23
  n23 --> n24
  n25 --> n26
  n27 -->|true| n28
  n28 --> n29
  n27 -->|false| n29
  n26 -->|true| n27
  n29 -.->|back| n26
  n26 -->|false| n30
  n30 --> n31
  n24 -->|true| n25
  n31 -.->|back| n24
  n24 -->|false| n32
  n32 --> n33
  n33 --> n34
  n35 --> n36
  n37 -->|true| n38
  n38 --> n39
  n37 -->|false| n39
  n36 -->|true| n37
  n39 -.->|back| n36
  n36 -->|false| n40
  n40 --> n41
  n34 -->|true| n35
  n41 -.->|back| n34
  n34 -->|false| n42
  n42 --> n43
  n43 --> n44
  n44 --> n45
  n45 --> n46
  n46 --> n47
  n49 --> n50
  n50 -->|true| n51
  n51 -.->|back| n50
  n50 -->|false| n52
  n52 --> n53
  n53 -->|true| n54
  n54 -.->|back| n53
  n53 -->|false| n55
  n55 --> n56
  n56 --> n57
  n48 -->|true| n49
  n57 -.->|back| n48
  n48 -->|false| n58
  n58 --> n59
  n60 -->|true| n61
  n61 -.->|back| n60
  n60 -->|false| n62
  n62 --> n63
  n63 -->|true| n64
  n64 -.->|back| n63
  n63 -->|false| n65
  n59 -->|true| n60
  n65 --> n66
  n59 -->|false| n66
  n47 -->|true| n48
  n66 -.->|back| n47
  n47 -->|false| n67
  n67 --> n68
  n68 --> n69
  n69 --> n70
  n71 --> n72
  n72 -->|true| n73
  n73 -.->|back| n72
  n72 -->|false| n74
  n74 --> n75
  n75 -->|true| n76
  n76 -.->|back| n75
  n75 -->|false| n77
  n77 --> n78
  n70 -->|true| n71
  n78 -.->|back| n70
  n70 -->|false| n79
  n79 --> n80
  n80 --> n1
```

Observed path (trial 0, first 6 events): `def@537` -> `call@538` -> `cond@538` -> `call@539` -> `ret@539` -> `def@528`

#### `lbfgsb` (src/optim/lbfgsb.mbt)

_Diagram omitted: 120 nodes exceeds the readability cap (90). Findings for this function are listed below._

#### `VariableFeatureMapper::new` (src/cvm/cvm.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry VariableFeatureMapper::new"]):::entryNode
  n1(["exit"]):::exitNode
  n2["let variable_type_dict = Map([], capacity = 8)"]:::stmtNode
  n3{{"for t in type_order()"}}:::loopNode
  n4["let vars = Array(capacity = 0)"]:::stmtNode
  n5{{"for kv in schema"}}:::loopNode
  n6{"if contains_substring(kv.1, t)"}:::branchNode
  n7["vars.push(kv.0)"]:::stmtNode
  n8("merge"):::mergeNode
  n9("after-loop"):::mergeNode
  n10["variable_type_dict.set(t, vars)"]:::stmtNode
  n11("after-loop"):::mergeNode
  n12["let cat_fte_var_dict = Array(capacity = 0)"]:::stmtNode
  n13{{"for kv in schema"}}:::loopNode
  n14{"if contains_substring(kv.1, expandable_type())"}:::branchNode
  n15{"match parse_cardinality(kv.1)"}:::branchNode
  n16{{"for i in 0..#lt;card"}}:::loopNode
  n17["cat_fte_var_dict.push((kv.0 + _ + i.to_string(), kv.0))"]:::stmtNode
  n18("after-loop"):::mergeNode
  n19["return Err(e)"]:::stmtNode
  n20("merge"):::mergeNode
  n21("merge"):::mergeNode
  n22("after-loop"):::mergeNode
  n23["let feature_list = Array(capacity = 0)"]:::stmtNode
  n24{{"for t in [#quot;binary#quot;, #quot;continuous#quot;, #quot;count#quot;]"}}:::loopNode
  n25{{"for v in variable_type_dict.get(t).unwrap_or([])"}}:::loopNode
  n26["feature_list.push(v)"]:::stmtNode
  n27("after-loop"):::mergeNode
  n28("after-loop"):::mergeNode
  n29{{"for f in cat_fte_var_dict"}}:::loopNode
  n30["feature_list.push(f.0)"]:::stmtNode
  n31("after-loop"):::mergeNode
  n32["let fte_index_dict = Map([], capacity = feature_list.length())"]:::stmtNode
  n33{{"for i in 0..#lt;feature_list.length()"}}:::loopNode
  n34["fte_index_dict.set(feature_list[i], i)"]:::stmtNode
  n35("after-loop"):::mergeNode
  n36["let var_indices_dict = Map([], capacity = feature_list.length())"]:::stmtNode
  n37{{"for t in [#quot;continuous#quot;, #quot;binary#quot;, #quot;count#quot;]"}}:::loopNode
  n38{{"for v in variable_type_dict.get(t).unwrap_or([])"}}:::loopNode
  n39["var_indices_dict.set(v,[fte_index_dict.get(v).unwrap_or(0)])"]:::stmtNode
  n40("after-loop"):::mergeNode
  n41("after-loop"):::mergeNode
  n42{{"for v in variable_type_dict.get(expandable_type()).unwrap_or([])"}}:::loopNode
  n43["let indices = Array(capacity = 0)"]:::stmtNode
  n44{{"for f in cat_fte_var_dict"}}:::loopNode
  n45{"if (f.1 == v)"}:::branchNode
  n46["indices.push(fte_index_dict.get(f.0).unwrap_or(0))"]:::stmtNode
  n47("merge"):::mergeNode
  n48("after-loop"):::mergeNode
  n49["var_indices_dict.set(v, indices)"]:::stmtNode
  n50("after-loop"):::mergeNode
  n51["Ok({ schema, variable_type_dict, feature_list, fte_index_dict, var_indices_dict, cat_ft..."]:::stmtNode
  n0 --> n2
  n2 --> n3
  n4 --> n5
  n6 -->|true| n7
  n7 --> n8
  n6 -->|false| n8
  n5 -->|true| n6
  n8 -.->|back| n5
  n5 -->|false| n9
  n9 --> n10
  n3 -->|true| n4
  n10 -.->|back| n3
  n3 -->|false| n11
  n11 --> n12
  n12 --> n13
  n16 -->|true| n17
  n17 -.->|back| n16
  n16 -->|false| n18
  n15 -->|true| n16
  n19 --> n1
  n15 -->|true| n19
  n18 --> n20
  n14 -->|true| n15
  n20 --> n21
  n14 -->|false| n21
  n13 -->|true| n14
  n21 -.->|back| n13
  n13 -->|false| n22
  n22 --> n23
  n23 --> n24
  n25 -->|true| n26
  n26 -.->|back| n25
  n25 -->|false| n27
  n24 -->|true| n25
  n24 -.->|back| n24
  n24 -->|false| n28
  n28 --> n29
  n29 -->|true| n30
  n30 -.->|back| n29
  n29 -->|false| n31
  n31 --> n32
  n32 --> n33
  n33 -->|true| n34
  n34 -.->|back| n33
  n33 -->|false| n35
  n35 --> n36
  n36 --> n37
  n38 -->|true| n39
  n39 -.->|back| n38
  n38 -->|false| n40
  n37 -->|true| n38
  n37 -.->|back| n37
  n37 -->|false| n41
  n41 --> n42
  n43 --> n44
  n45 -->|true| n46
  n46 --> n47
  n45 -->|false| n47
  n44 -->|true| n45
  n47 -.->|back| n44
  n44 -->|false| n48
  n48 --> n49
  n42 -->|true| n43
  n49 -.->|back| n42
  n42 -->|false| n50
  n50 --> n51
  n51 --> n1
```

Observed path (trial 0, first 24 events): `call@104` -> `def@104` -> `call@105` -> `gap@105` -> `call@116` -> `def@116` -> `gap@117` -> `call@131` -> `def@131` -> `def@132` -> `call@133` -> `gap@133` -> `def@132` -> `call@133` -> `gap@133` -> `def@132` -> `call@133` -> `gap@133` -> `gap@137` -> `call@141` -> `def@141` -> `gap@142` -> `call@147` -> `def@147`

#### `infer_value` (src/io/csv.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry infer_value"]):::entryNode
  n1(["exit"]):::exitNode
  n2{"if text.is_empty()"}:::branchNode
  n3["return @data.Value.Null"]:::stmtNode
  n4("merge"):::mergeNode
  n5["let lowered = text.to_lower()"]:::stmtNode
  n6{"if (lowered == #quot;true#quot;)"}:::branchNode
  n7["return @data.Value.Bool(true)"]:::stmtNode
  n8("merge"):::mergeNode
  n9{"if (lowered == #quot;false#quot;)"}:::branchNode
  n10["return @data.Value.Bool(false)"]:::stmtNode
  n11("merge"):::mergeNode
  n12["let chars = text.to_array()"]:::stmtNode
  n13["let n = chars.length()"]:::stmtNode
  n14["let mut i = 0"]:::stmtNode
  n15["let mut negative = false"]:::stmtNode
  n16{"if (chars[0] == #quot;-#quot;)"}:::branchNode
  n17["negative = true"]:::stmtNode
  n18["i = 1"]:::stmtNode
  n19("merge"):::mergeNode
  n20["let int_start = i"]:::stmtNode
  n21{{"while ((i #lt; n) && is_digit(chars[i]))"}}:::loopNode
  n22["i = i + 1"]:::stmtNode
  n23("after-loop"):::mergeNode
  n24["let int_len = i - int_start"]:::stmtNode
  n25{"if (int_len == 0)"}:::branchNode
  n26["return @data.Value.Str(text)"]:::stmtNode
  n27("merge"):::mergeNode
  n28["let mut frac_start = i"]:::stmtNode
  n29["let mut frac_len = 0"]:::stmtNode
  n30["let mut has_dot = false"]:::stmtNode
  n31{"if ((i #lt; n) && (chars[i] == #quot;.#quot;))"}:::branchNode
  n32["has_dot = true"]:::stmtNode
  n33["i = i + 1"]:::stmtNode
  n34["frac_start = i"]:::stmtNode
  n35{{"while ((i #lt; n) && is_digit(chars[i]))"}}:::loopNode
  n36["i = i + 1"]:::stmtNode
  n37("after-loop"):::mergeNode
  n38["frac_len = i - frac_start"]:::stmtNode
  n39("merge"):::mergeNode
  n40["let mut exponent_start = i"]:::stmtNode
  n41["let mut has_exponent = false"]:::stmtNode
  n42{"if ((i #lt; n) && ((chars[i] == #quot;e#quot;) &#124;&#124; (chars[i] == #quot;E#quot;)))"}:::branchNode
  n43["exponent_start = i"]:::stmtNode
  n44["i = i + 1"]:::stmtNode
  n45{"if ((i #lt; n) && ((chars[i] == #quot;+#quot;) &#124;&#124; (chars[i] == #quot;-#quot;)))"}:::branchNode
  n46["i = i + 1"]:::stmtNode
  n47("merge"):::mergeNode
  n48["let digits_start = i"]:::stmtNode
  n49{{"while ((i #lt; n) && is_digit(chars[i]))"}}:::loopNode
  n50["i = i + 1"]:::stmtNode
  n51("after-loop"):::mergeNode
  n52{"if (i == digits_start)"}:::branchNode
  n53["return @data.Value.Str(text)"]:::stmtNode
  n54("merge"):::mergeNode
  n55["has_exponent = true"]:::stmtNode
  n56("merge"):::mergeNode
  n57{"if (i != n)"}:::branchNode
  n58["return @data.Value.Str(text)"]:::stmtNode
  n59("merge"):::mergeNode
  n60{"if (!has_dot && !has_exponent)"}:::branchNode
  n61["let mut value = 0"]:::stmtNode
  n62["let mut k = int_start"]:::stmtNode
  n63{{"while (k #lt; (int_start + int_len))"}}:::loopNode
  n64["value = value * 10 +(chars[k].to_int() - 48)"]:::stmtNode
  n65["k = k + 1"]:::stmtNode
  n66("after-loop"):::mergeNode
  n67["return @data.Value.Int(if negative { ... })"]:::stmtNode
  n68("merge"):::mergeNode
  n69["let number = parse_float( chars, negative, int_start, int_len, frac_start, frac_len, ex..."]:::stmtNode
  n70["@data.Value::Float(number)"]:::stmtNode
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
  n10 --> n1
  n9 -->|true| n10
  n9 -->|false| n11
  n11 --> n12
  n12 --> n13
  n13 --> n14
  n14 --> n15
  n15 --> n16
  n17 --> n18
  n16 -->|true| n17
  n18 --> n19
  n16 -->|false| n19
  n19 --> n20
  n20 --> n21
  n21 -->|true| n22
  n22 -.->|back| n21
  n21 -->|false| n23
  n23 --> n24
  n24 --> n25
  n26 --> n1
  n25 -->|true| n26
  n25 -->|false| n27
  n27 --> n28
  n28 --> n29
  n29 --> n30
  n30 --> n31
  n32 --> n33
  n33 --> n34
  n34 --> n35
  n35 -->|true| n36
  n36 -.->|back| n35
  n35 -->|false| n37
  n37 --> n38
  n31 -->|true| n32
  n38 --> n39
  n31 -->|false| n39
  n39 --> n40
  n40 --> n41
  n41 --> n42
  n43 --> n44
  n44 --> n45
  n45 -->|true| n46
  n46 --> n47
  n45 -->|false| n47
  n47 --> n48
  n48 --> n49
  n49 -->|true| n50
  n50 -.->|back| n49
  n49 -->|false| n51
  n51 --> n52
  n53 --> n1
  n52 -->|true| n53
  n52 -->|false| n54
  n54 --> n55
  n42 -->|true| n43
  n55 --> n56
  n42 -->|false| n56
  n56 --> n57
  n58 --> n1
  n57 -->|true| n58
  n57 -->|false| n59
  n59 --> n60
  n61 --> n62
  n62 --> n63
  n64 --> n65
  n63 -->|true| n64
  n65 -.->|back| n63
  n63 -->|false| n66
  n66 --> n67
  n67 --> n1
  n60 -->|true| n61
  n60 -->|false| n68
  n68 --> n69
  n69 --> n70
  n70 --> n1
```

Observed path (trial 0, first 4 events): `call@179` -> `cond@179` -> `ret@180` -> `def@178`

#### `generate_inter_structure_with_rng` (src/datagen/wrappers.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry generate_inter_structure_with_rng"]):::entryNode
  n1(["exit"]):::exitNode
  n2{"if (w_min #gt; w_max)"}:::branchNode
  n3["return Err((((#quot;Absolute minimum weight must be less than or equal to maximum weigh..."]:::stmtNode
  n4("merge"):::mergeNode
  n5{"if ((graph_type != #quot;erdos-renyi#quot;) && (graph_type != #quot;full#quot;))"}:::branchNode
  n6["return Err(((#quot;Unknown inter-slice graph type `#quot; + graph_type) + #quot;`. Vali..."]:::stmtNode
  n7("merge"):::mergeNode
  n8["let n_rows = p * num_nodes"]:::stmtNode
  n9["let flags = Array(capacity = n_rows)"]:::stmtNode
  n10{{"for _ in 0..#lt;n_rows"}}:::loopNode
  n11["let row = Array(capacity = num_nodes)"]:::stmtNode
  n12{{"for _ in 0..#lt;num_nodes"}}:::loopNode
  n13["row.push(if graph_type == full { 1.0} else { let prob = degree / num_nodes.to_double() ..."]:::stmtNode
  n14("after-loop"):::mergeNode
  n15["flags.push(row)"]:::stmtNode
  n16("after-loop"):::mergeNode
  n17["let weights = Array(capacity = n_rows)"]:::stmtNode
  n18{{"for i in 0..#lt;n_rows"}}:::loopNode
  n19["let lag = i / num_nodes"]:::stmtNode
  n20["let scale = @math.pow(w_decay, lag.to_double())"]:::stmtNode
  n21["let row = Array(capacity = num_nodes)"]:::stmtNode
  n22{{"for _ in 0..#lt;num_nodes"}}:::loopNode
  n23["row.push(rng.uniform(w_min, w_max) / scale)"]:::stmtNode
  n24("after-loop"):::mergeNode
  n25["weights.push(row)"]:::stmtNode
  n26("after-loop"):::mergeNode
  n27["let signs = Array(capacity = n_rows)"]:::stmtNode
  n28{{"for _ in 0..#lt;n_rows"}}:::loopNode
  n29["let row = Array(capacity = num_nodes)"]:::stmtNode
  n30{{"for _ in 0..#lt;num_nodes"}}:::loopNode
  n31["row.push(rng.uniform(0.0, 1.0) #lt; neg)"]:::stmtNode
  n32("after-loop"):::mergeNode
  n33["signs.push(row)"]:::stmtNode
  n34("after-loop"):::mergeNode
  n35["let out = @graph.StructureModel::new()"]:::stmtNode
  n36{{"for lag in 1..#lt;(p + 1)"}}:::loopNode
  n37{{"for v in 0..#lt;num_nodes"}}:::loopNode
  n38["out.add_node(v.to_string() + _lag + lag.to_string())"]:::stmtNode
  n39("after-loop"):::mergeNode
  n40("after-loop"):::mergeNode
  n41{{"for v in 0..#lt;num_nodes"}}:::loopNode
  n42["out.add_node(v.to_string() + _lag0)"]:::stmtNode
  n43("after-loop"):::mergeNode
  n44{{"for i in 0..#lt;n_rows"}}:::loopNode
  n45["let lag = i / num_nodes + 1"]:::stmtNode
  n46["let v = i % num_nodes"]:::stmtNode
  n47{{"for j in 0..#lt;num_nodes"}}:::loopNode
  n48{"if (flags[i][j] != 0)"}:::branchNode
  n49["let w = if signs[i][j] { - weights[i][j]} else { weights[i][j]}"]:::stmtNode
  n50{"if (w != 0)"}:::branchNode
  n51["out.add_weighted_edge( v.to_string() + _lag + lag.to_string(), j.to_string() + _lag0, w..."]:::stmtNode
  n52("merge"):::mergeNode
  n53("merge"):::mergeNode
  n54("after-loop"):::mergeNode
  n55("after-loop"):::mergeNode
  n56["Ok(out)"]:::stmtNode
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
  n12 -->|true| n13
  n13 -.->|back| n12
  n12 -->|false| n14
  n14 --> n15
  n10 -->|true| n11
  n15 -.->|back| n10
  n10 -->|false| n16
  n16 --> n17
  n17 --> n18
  n19 --> n20
  n20 --> n21
  n21 --> n22
  n22 -->|true| n23
  n23 -.->|back| n22
  n22 -->|false| n24
  n24 --> n25
  n18 -->|true| n19
  n25 -.->|back| n18
  n18 -->|false| n26
  n26 --> n27
  n27 --> n28
  n29 --> n30
  n30 -->|true| n31
  n31 -.->|back| n30
  n30 -->|false| n32
  n32 --> n33
  n28 -->|true| n29
  n33 -.->|back| n28
  n28 -->|false| n34
  n34 --> n35
  n35 --> n36
  n37 -->|true| n38
  n38 -.->|back| n37
  n37 -->|false| n39
  n36 -->|true| n37
  n36 -.->|back| n36
  n36 -->|false| n40
  n40 --> n41
  n41 -->|true| n42
  n42 -.->|back| n41
  n41 -->|false| n43
  n43 --> n44
  n45 --> n46
  n46 --> n47
  n49 --> n50
  n50 -->|true| n51
  n51 --> n52
  n50 -->|false| n52
  n48 -->|true| n49
  n52 --> n53
  n48 -->|false| n53
  n47 -->|true| n48
  n53 -.->|back| n47
  n47 -->|false| n54
  n44 -->|true| n45
  n44 -.->|back| n44
  n44 -->|false| n55
  n55 --> n56
  n56 --> n1
```

Observed path (trial 0, first 9 events): `cond@350` -> `cond@358` -> `call@359` -> `ret@359` -> `cond@350` -> `cond@358` -> `call@359` -> `ret@359` -> `def@339`

#### `nonlinear_sem_generator` (src/datagen/core.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry nonlinear_sem_generator"]):::entryNode
  n1(["exit"]):::exitNode
  n2["let rng = Rng::new(seed)"]:::stmtNode
  n3{"if !graph.is_directed_acyclic_graph()"}:::branchNode
  n4["return Err(#quot;Provided graph is not a DAG.#quot;)"]:::stmtNode
  n5("merge"):::mergeNode
  n6["let validated = match @cvm.validate_schema(graph.nodes(), default_type, schema) { Ok(v)..."]:::stmtNode
  n7["let mapper = match @cvm.VariableFeatureMapper::new(validated) { Ok(v) =#gt; v Err(e) =#..."]:::stmtNode
  n8["let n_columns = mapper.n_features()"]:::stmtNode
  n9["let data = zeros_matrix(n_samples, n_columns)"]:::stmtNode
  n10["let order = match graph.topological_sort() { Some(nodes) =#gt; nodes None =#gt; return ..."]:::stmtNode
  n11{{"for j_node in order"}}:::loopNode
  n12["let j_idx_list = match mapper.get_indices(j_node) { Ok(v) =#gt; v Err(e) =#gt; return E..."]:::stmtNode
  n13["let parents_idx = match mapper.get_indices_list(graph.predecessors(j_node)) { Ok(v) =#g..."]:::stmtNode
  n14["let root_node = parents_idx.length() #lt;= 0"]:::stmtNode
  n15["let parent_data = select_columns(data, parents_idx)"]:::stmtNode
  n16["let latent = gp_index(rng, kernel, parent_data)"]:::stmtNode
  n17["let is_continuous = match mapper.is_var_of_type(j_node, continuous) { Ok(v) =#gt; v Err..."]:::stmtNode
  n18["let is_binary = match mapper.is_var_of_type(j_node, binary) { Ok(v) =#gt; v Err(e) =#gt..."]:::stmtNode
  n19["let is_count = match mapper.is_var_of_type(j_node, count) { Ok(v) =#gt; v Err(e) =#gt; ..."]:::stmtNode
  n20["let is_categorical = match mapper.is_var_of_type(j_node, categorical) { Ok(v) =#gt; v E..."]:::stmtNode
  n21{"if is_continuous"}:::branchNode
  n22["let scale = if root_node { 1.0} else { noise_std}"]:::stmtNode
  n23{{"for i in 0..#lt;n_samples"}}:::loopNode
  n24["let noise = match sample_noise( distributions.continuous, scale, rng, continuous, conti..."]:::stmtNode
  n25["data[i][j_idx_list[0]] = latent[i] + noise"]:::stmtNode
  n26("after-loop"):::mergeNode
  n27{"if is_binary"}:::branchNode
  n28["let labels = match sample_binary_from_latent( rng, latent, distributions.binary, noise_..."]:::stmtNode
  n29{{"for i in 0..#lt;n_samples"}}:::loopNode
  n30["data[i][j_idx_list[0]] = labels[i].to_double()"]:::stmtNode
  n31("after-loop"):::mergeNode
  n32{"if is_count"}:::branchNode
  n33["let counts = match sample_count_from_latent( rng, latent, root_node, distributions.coun..."]:::stmtNode
  n34{{"for i in 0..#lt;n_samples"}}:::loopNode
  n35["data[i][j_idx_list[0]] = counts[i].to_double()"]:::stmtNode
  n36("after-loop"):::mergeNode
  n37{"if is_categorical"}:::branchNode
  n38["let per_category = Array(capacity = j_idx_list.length())"]:::stmtNode
  n39{{"for _ in j_idx_list"}}:::loopNode
  n40["per_category.push(gp_index(rng, kernel, parent_data))"]:::stmtNode
  n41("after-loop"):::mergeNode
  n42["let latent_cat = Array(capacity = n_samples)"]:::stmtNode
  n43{{"for i in 0..#lt;n_samples"}}:::loopNode
  n44["let row = Array(capacity = per_category.length())"]:::stmtNode
  n45{{"for k in 0..#lt;per_category.length()"}}:::loopNode
  n46["row.push(per_category[k][i])"]:::stmtNode
  n47("after-loop"):::mergeNode
  n48["latent_cat.push(row)"]:::stmtNode
  n49("after-loop"):::mergeNode
  n50["let one_hot = match sample_categories_from_latent( rng, latent_cat, distributions.categ..."]:::stmtNode
  n51{{"for i in 0..#lt;n_samples"}}:::loopNode
  n52{{"for k in 0..#lt;j_idx_list.length()"}}:::loopNode
  n53["data[i][j_idx_list[k]] = one_hot[i][k]"]:::stmtNode
  n54("after-loop"):::mergeNode
  n55("after-loop"):::mergeNode
  n56("merge"):::mergeNode
  n57("merge"):::mergeNode
  n58("merge"):::mergeNode
  n59("merge"):::mergeNode
  n60("after-loop"):::mergeNode
  n61["Ok(to_table(data, mapper.feature_list()))"]:::stmtNode
  n0 --> n2
  n2 --> n3
  n4 --> n1
  n3 -->|true| n4
  n3 -->|false| n5
  n5 --> n6
  n6 --> n7
  n7 --> n8
  n8 --> n9
  n9 --> n10
  n10 --> n11
  n12 --> n13
  n13 --> n14
  n14 --> n15
  n15 --> n16
  n16 --> n17
  n17 --> n18
  n18 --> n19
  n19 --> n20
  n20 --> n21
  n22 --> n23
  n24 --> n25
  n23 -->|true| n24
  n25 -.->|back| n23
  n23 -->|false| n26
  n28 --> n29
  n29 -->|true| n30
  n30 -.->|back| n29
  n29 -->|false| n31
  n33 --> n34
  n34 -->|true| n35
  n35 -.->|back| n34
  n34 -->|false| n36
  n38 --> n39
  n39 -->|true| n40
  n40 -.->|back| n39
  n39 -->|false| n41
  n41 --> n42
  n42 --> n43
  n44 --> n45
  n45 -->|true| n46
  n46 -.->|back| n45
  n45 -->|false| n47
  n47 --> n48
  n43 -->|true| n44
  n48 -.->|back| n43
  n43 -->|false| n49
  n49 --> n50
  n50 --> n51
  n52 -->|true| n53
  n53 -.->|back| n52
  n52 -->|false| n54
  n51 -->|true| n52
  n51 -.->|back| n51
  n51 -->|false| n55
  n37 -->|true| n38
  n55 --> n56
  n37 -->|false| n56
  n32 -->|true| n33
  n32 -->|false| n37
  n36 --> n57
  n56 --> n57
  n27 -->|true| n28
  n27 -->|false| n32
  n31 --> n58
  n57 --> n58
  n21 -->|true| n22
  n21 -->|false| n27
  n26 --> n59
  n58 --> n59
  n11 -->|true| n12
  n59 -.->|back| n11
  n11 -->|false| n60
  n60 --> n61
  n61 --> n1
```

Observed path (trial 0, first 24 events): `call@856` -> `def@856` -> `call@857` -> `cond@857` -> `call@858` -> `ret@858` -> `def@846` -> `call@856` -> `def@856` -> `call@857` -> `cond@857` -> `call@858` -> `ret@858` -> `call@856` -> `def@856` -> `call@857` -> `cond@857` -> `call@858` -> `ret@858` -> `call@856` -> `def@856` -> `call@857` -> `cond@857` -> `call@858`

### 4.2 CFG findings

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| BUDGET-EXCEEDED | warning | unknown | TabularCPD::rows | src/cpd/cpd.mbt:96 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | TabularCPD::normalize | src/cpd/cpd.mbt:109 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | CpdTable::column_configs | src/cpd/cpd.mbt:236 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | CpdTable::to_dataframe | src/cpd/cpd.mbt:297 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | state_counts | src/cpd/estimators.mbt:38 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | estimate_cpd_mle | src/cpd/estimators.mbt:94 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | cpd_product | src/cpd/pgmpy_utils.mbt:132 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | cpd_multiplication | src/cpd/pgmpy_utils.mbt:207 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | DataFrame::to_matrix | src/data/dataframe.mbt:225 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | DataFrame::apply_rows | src/data/dataframe.mbt:354 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | MDLP::fit | src/mdlp/mdlp.mbt:286 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | MDLP::transform | src/mdlp/mdlp.mbt:341 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | reshape | src/mdlp/iris_ground_truth_test.mbt:35 | test | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | numpy_randint_loop | src/dtree/random.mbt:87 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | numpy_randint | src/dtree/random.mbt:106 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | normal_sample | src/dtree/random.mbt:176 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | build_classifier_tree | src/dtree/decision_tree.mbt:545 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | extract_thresholds_from_dtree | src/dtree/decision_tree_tools.mbt:10 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | extract_thresholds_from_classifier | src/dtree/decision_tree_tools.mbt:27 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | extract_thresholds_from_regressor | src/dtree/decision_tree_tools.mbt:35 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | least_squares | src/linalg/linalg.mbt:155 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | symmetric_eigen | src/linalg/linalg.mbt:180 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Matrix::from_rows | src/linalg/matrix.mbt:23 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Matrix::to_rows | src/linalg/matrix.mbt:66 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Matrix::transpose | src/linalg/matrix.mbt:79 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Matrix::matmul | src/linalg/matrix.mbt:140 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Matrix::inf_norm | src/linalg/matrix.mbt:250 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| INFINITE-LOOP | warning | unknown | sample_poisson | src/datagen/core.mbt:477 | project | loop reached the iteration cap, but part of its body was not modelled so it may terminate | dynamic | 0.7 |
| BUDGET-EXCEEDED | warning | unknown | multivariate_normal | src/datagen/kernel.mbt:95 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | cholesky_with_jitter | src/datagen/kernel.mbt:121 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | eigen_factor | src/datagen/kernel.mbt:216 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | unconditional_sample | src/datagen/kernel.mbt:391 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | conditional_sample | src/datagen/kernel.mbt:403 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | build_bbn | src/ebaybbn/bbn.mbt:154 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | build_bbn_with_domains | src/ebaybbn/bbn.mbt:159 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Potential::marginalize | src/ebaybbn/bbn.mbt:390 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | introduced_arcs | src/ebaybbn/bbn.mbt:756 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | priority_func | src/ebaybbn/bbn.mbt:790 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | triangulate | src/ebaybbn/bbn.mbt:848 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | build_join_tree | src/ebaybbn/bbn.mbt:1005 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | initialize_potentials | src/ebaybbn/bbn.mbt:1153 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | BBN::query | src/ebaybbn/bbn.mbt:1307 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | build_bbn_from_conditionals | src/ebaybbn/bbn.mbt:1443 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | get_original_factors_ordered | src/ebaybbn/utils.mbt:78 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | get_original_factors | src/ebaybbn/utils.mbt:102 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | ve_multiply | src/network/prediction.mbt:73 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | ve_sum_out | src/network/prediction.mbt:96 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | cpd_factor | src/network/prediction.mbt:126 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | structure_from_weights | src/notears/notears.mbt:475 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | structure_from_columns | src/notears/notears.mbt:496 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | cached_exp | src/dynotears/dynotears.mbt:105 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | intra_matrix | src/dynotears/dynotears.mbt:123 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | residual | src/dynotears/dynotears.mbt:171 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | objective | src/dynotears/dynotears.mbt:182 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | gradient | src/dynotears/dynotears.mbt:215 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | acyclic_start | src/dynotears/dynotears.mbt:363 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | matrices_to_structure_model | src/dynotears/dynotears.mbt:440 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | matrices_to_pandas_structure_model | src/dynotears/dynotears.mbt:484 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | apply_threshold | src/dynotears/dynotears.mbt:529 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | learn_weights | src/dynotears/dynotears.mbt:581 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | ground_truth_w_edges | src/dynotears/dynotears_test.mbt:211 | test | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | ground_truth_a_edges | src/dynotears/dynotears_test.mbt:227 | test | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | product_of_cpds | src/estimator/em.mbt:180 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | EMSingleLatentVariable::e_step | src/estimator/em.mbt:538 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | EMSingleLatentVariable::compute_total_likelihood | src/estimator/em.mbt:646 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Cpd::normalise | src/estimator/cpd.mbt:135 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | Cpd::clip | src/estimator/cpd.mbt:161 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | factor_product | src/estimator/cpd.mbt:267 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | factor_product_all | src/estimator/cpd.mbt:316 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | chain_network | src/inference/fixtures.mbt:27 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | NodeCpd::parent_indices | src/inference/inference.mbt:147 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | conditionals_of | src/inference/inference.mbt:167 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | random_test_data | src/evaluation/fixtures.mbt:64 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | train_incorrect | src/evaluation/evaluation_test.mbt:50 | test | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | test_incorrect | src/evaluation/evaluation_test.mbt:75 | test | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | train_accurate | src/evaluation/evaluation_test.mbt:104 | test | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | test_random | src/evaluation/evaluation_test.mbt:144 | test | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | mdlp_reshape | src/discretiser/discretiser_mdlp_test.mbt:52 | test | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | reshape | src/discretiser/discretiser_strategy_test.mbt:46 | test | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | cut_on_discontinuity_points | src/transformers/transformers.mbt:401 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | cached_eval | src/nonlinear_notears/notears.mbt:132 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | dist_loss | src/nonlinear_notears/distloss.mbt:9 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | ordinal_loss | src/nonlinear_notears/distloss.mbt:83 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | ordinal_log_cum_odds | src/nonlinear_notears/distloss.mbt:121 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |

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
  t0["source: rt"]:::src
  t1["source: text"]:::src
  t2["bytes = ?"]:::step
  t3["source: rt"]:::src
  t4["source: text"]:::src
  t5["bytes = ?"]:::step
  t6["source: rt"]:::src
  t7["source: text"]:::src
  t8["bytes = ?"]:::step
  t9["source: rt"]:::src
  t10["source: text"]:::src
  t11["bytes = ?"]:::step
  t12["source: rt"]:::src
  t13["source: rt"]:::src
  t14["source: rt"]:::src
  t15["source: rt"]:::src
  t16["source: rt"]:::src
  t17["source: rt"]:::src
  t18["source: rt"]:::src
  t19["#lt;ret#gt; = ?"]:::step
  t20["source: rt"]:::src
  t21["source: name"]:::src
  t22["source: outcome"]:::src
  t23["source: name"]:::src
  t24["source: outcome"]:::src
  t25["source: name"]:::src
  t26["source: outcome"]:::src
  t27["source: name"]:::src
  t28["source: outcome"]:::src
  t29["source: name"]:::src
  t30["source: outcome"]:::src
  t31["source: name"]:::src
  t32["source: outcome"]:::src
  t33["source: name"]:::src
  t34["source: outcome"]:::src
  t35["source: name"]:::src
  t36["source: outcome"]:::src
  t37["source: name"]:::src
  t38["source: detected"]:::src
  t39["source: name"]:::src
  t1 -->|propagates| t2
  t4 -->|propagates| t5
  t7 -->|propagates| t8
  t10 -->|propagates| t11
  t18 -->|propagates| t19
```

### 5.1 Taint sinks

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| TAINT-INDEX-RANGE | warning | unknown | parse_float | src/io/csv.mbt:311 | project | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) | dynamic+symbolic | 0.6 |
| TAINT-INDEX-RANGE | warning | unknown | drop_program_path | src/cli/run.mbt:106 | project | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | TabularCPD::get | src/cpd/cpd.mbt:77 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | CpdTable::get | src/cpd/cpd.mbt:228 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | estimate_cpd_mle | src/cpd/estimators.mbt:118 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | Series::get | src/data/series.mbt:25 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DataFrame::group_by_sum | src/data/dataframe.mbt:421 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | slice_entropy | src/mdlp/mdlp.mbt:97 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX-RANGE | warning | unknown | get_cut | src/mdlp/mdlp.mbt:180 | project | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) | dynamic+symbolic | 0.6 |
| TAINT-INDEX-RANGE | warning | certain | reshape | src/mdlp/iris_ground_truth_test.mbt:41 | test | untrusted input determines an array index; the observed index was inside the modelled array | dynamic+symbolic | 0.5 |
| TAINT-INDEX | error | unknown | classifier_impurity | src/dtree/decision_tree.mbt:225 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX-RANGE | warning | unknown | regressor_impurity | src/dtree/decision_tree.mbt:257 | project | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DecisionTreeClassifier::predict | src/dtree/decision_tree.mbt:716 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DecisionTreeClassifier::predict | src/dtree/decision_tree.mbt:713 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DecisionTreeClassifier::predict | src/dtree/decision_tree.mbt:714 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DecisionTreeClassifier::predict | src/dtree/decision_tree.mbt:715 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DecisionTreeClassifier::predict | src/dtree/decision_tree.mbt:718 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DecisionTreeClassifier::predict | src/dtree/decision_tree.mbt:720 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DecisionTreeClassifier::predict | src/dtree/decision_tree.mbt:723 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DecisionTreeRegressor::predict | src/dtree/decision_tree.mbt:776 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DecisionTreeRegressor::predict | src/dtree/decision_tree.mbt:773 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DecisionTreeRegressor::predict | src/dtree/decision_tree.mbt:774 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DecisionTreeRegressor::predict | src/dtree/decision_tree.mbt:775 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DecisionTreeRegressor::predict | src/dtree/decision_tree.mbt:778 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DecisionTreeRegressor::predict | src/dtree/decision_tree.mbt:780 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DecisionTreeRegressor::predict | src/dtree/decision_tree.mbt:783 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | Matrix::get | src/linalg/matrix.mbt:52 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX-RANGE | warning | unknown | midpoint_sum_of_squares | src/linalg/matrix.mbt:206 | project | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | quantile | src/datagen/core.mbt:122 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | Table::row | src/datagen/table.mbt:44 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | Table::slice_rows | src/datagen/table.mbt:183 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX-RANGE | warning | unknown | select_rows | src/datagen/kernel.mbt:514 | project | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) | dynamic+symbolic | 0.6 |
| TAINT-INDEX-RANGE | warning | certain | array_split | src/datagen/kernel.mbt:533 | project | untrusted input determines an array index; the observed index was inside the modelled array | dynamic+symbolic | 0.5 |
| TAINT-INDEX-RANGE | warning | certain | select_columns | src/datagen/kernel.mbt:561 | project | untrusted input determines an array index; the observed index was inside the modelled array | dynamic+symbolic | 0.5 |
| TAINT-INDEX | error | certain | wrappers_column | src/datagen/wrappers_test.mbt:153 | test | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | unknown | BBN::parent_names | src/ebaybbn/bbn.mbt:232 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | BBN::child_names | src/ebaybbn/bbn.mbt:241 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | Potential::get | src/ebaybbn/bbn.mbt:376 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | Potential::marginalize | src/ebaybbn/bbn.mbt:403 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | JoinTreeForest::incident_sepsets | src/ebaybbn/bbn.mbt:654 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | SepSet::insertable | src/ebaybbn/bbn.mbt:659 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | SepSet::insert | src/ebaybbn/bbn.mbt:674 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | SepSet::insert | src/ebaybbn/bbn.mbt:675 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | SepSet::insert | src/ebaybbn/bbn.mbt:676 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | SepSet::insert | src/ebaybbn/bbn.mbt:677 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | JoinTree::potential | src/ebaybbn/bbn.mbt:708 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | initialize_potentials | src/ebaybbn/bbn.mbt:1171 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | initialize_potentials | src/ebaybbn/bbn.mbt:1187 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | JoinTree::marginal | src/ebaybbn/bbn.mbt:1272 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | clique_variables | src/ebaybbn/ebaybbn_test.mbt:231 | test | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX-RANGE | warning | unknown | cell | src/network/network_test.mbt:19 | test | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | cell | src/network/network_test.mbt:20 | test | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX-RANGE | warning | unknown | lasso_matrix | src/notears/notears.mbt:281 | project | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) | dynamic+symbolic | 0.6 |
| TAINT-INDEX-RANGE | warning | unknown | structure_from_weights | src/notears/notears.mbt:486 | project | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) | dynamic+symbolic | 0.6 |
| TAINT-INDEX-RANGE | warning | unknown | structure_from_columns | src/notears/notears.mbt:505 | project | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | link | src/autodiff/tensor.mbt:167 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | Tensor::element | src/autodiff/ops.mbt:348 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | Tensor::get | src/autodiff/tensor.mbt:120 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | visit | src/autodiff/tensor.mbt:177 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX-RANGE | warning | certain | select_columns | src/disttype/base.mbt:234 | project | untrusted input determines an array index; the observed index was inside the modelled array | dynamic+symbolic | 0.5 |
| TAINT-INDEX | error | unknown | DistTypeBinary::loss | src/disttype/binary.mbt:20 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DistTypeBinary::loss | src/disttype/binary.mbt:21 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DistTypeOrdinal::loss | src/disttype/ordinal.mbt:104 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DistTypeOrdinal::loss | src/disttype/ordinal.mbt:106 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DistTypePoisson::preprocess_x | src/disttype/poisson.mbt:11 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DistTypePoisson::loss | src/disttype/poisson.mbt:33 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DistTypePoisson::loss | src/disttype/poisson.mbt:34 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DistTypeContinuous::loss | src/disttype/continuous.mbt:17 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | DistTypeCategorical::loss | src/disttype/categorical.mbt:203 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | intra_matrix | src/dynotears/dynotears.mbt:128 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) | dynamic+symbolic | 0.6 |
| TAINT-INDEX-RANGE | warning | unknown | slice | src/dynotears/dynotears_test.mbt:47 | test | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) | dynamic+symbolic | 0.6 |
| TAINT-INDEX-RANGE | warning | unknown | slice_row | src/dynotears/dynotears_test.mbt:62 | test | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) | dynamic+symbolic | 0.6 |
| TAINT-INDEX-RANGE | warning | unknown | missing_cell | src/estimator/em.mbt:512 | project | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) | dynamic+symbolic | 0.6 |
| TAINT-INDEX-RANGE | warning | unknown | card_product_from | src/estimator/cpd.mbt:50 | project | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | Cpd::get | src/estimator/cpd.mbt:92 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | factor_first_axis | src/estimator/cpd.mbt:388 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX-RANGE | warning | certain | decode_column | src/estimator/fixtures.mbt:25 | project | untrusted input determines an array index; the observed index was inside the modelled array | dynamic+symbolic | 0.5 |
| TAINT-INDEX | error | unknown | NodeCpd::get | src/inference/inference.mbt:139 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | unknown | conditionals_of | src/inference/inference.mbt:180 | project | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX-RANGE | warning | certain | decode_column | src/evaluation/fixtures.mbt:51 | project | untrusted input determines an array index; the observed index was inside the modelled array | dynamic+symbolic | 0.5 |
| TAINT-INDEX | error | unknown | bin_counts | src/discretiser/discretiser_test.mbt:39 | test | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) | dynamic+symbolic | 0.6 |
| TAINT-INDEX-RANGE | warning | certain | single_column | src/discretiser/discretiser_strategy.mbt:50 | project | untrusted input determines an array index; the observed index was inside the modelled array | dynamic+symbolic | 0.5 |
| TAINT-INDEX-RANGE | warning | certain | mdlp_reshape | src/discretiser/discretiser_mdlp_test.mbt:58 | test | untrusted input determines an array index; the observed index was inside the modelled array | dynamic+symbolic | 0.5 |
| TAINT-INDEX-RANGE | warning | certain | reshape | src/discretiser/discretiser_strategy_test.mbt:52 | test | untrusted input determines an array index; the observed index was inside the modelled array | dynamic+symbolic | 0.5 |
| TAINT-INDEX-RANGE | warning | unknown | slice_rows | src/transformers/transformers.mbt:433 | project | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) | dynamic+symbolic | 0.6 |
| TAINT-INDEX | error | certain | convert_realisations | src/transformers/transformers.mbt:456 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX-RANGE | warning | unknown | slice_ints | src/nonlinear_notears/core.mbt:153 | project | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) | dynamic+symbolic | 0.6 |
| TAINT-INDEX-RANGE | warning | unknown | slice_copy | src/nonlinear_notears/core.mbt:162 | project | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) | dynamic+symbolic | 0.6 |

### 5.2 L2 abstract findings (may-analysis)

Abstract interpretation joins all paths and widens loops, so these alarms are *may* properties: a hit means the abstract state cannot exclude the defect, not that a concrete input was observed. Three rules keep the may-analysis from crying wolf. A branch that is unreachable in ONE iteration of a loop is not reported, because the loop's state changes between the iterations. A tainted index is only claimed when the container is known to be an array: the analyzer cannot see the type of a struct's field, and a Map's key is not an offset that untrusted input chose. And an allocation size that is PROVABLY CONSTANT is not claimed as one that untrusted input chose: no tainted value controls a size that is the same on every input.

**Scope.** The abstract layer analysed 1427 of 1427 — every function the abstract layer can analyse, in 127069 steps.

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| TAINT-INDEX | error | unknown | TabularCPD::column_index | src/cpd/cpd.mbt:151 | project | tainted value from parameter `self` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | assignment_index | src/cpd/pgmpy_utils.mbt:76 | project | tainted value from parameter `cards` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | table_parent_states | src/cpd/pgmpy_utils.mbt:123 | project | tainted value from parameters `vars` and `table` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | slice_entropy | src/mdlp/mdlp.mbt:97 | project | tainted value from parameter `start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | slice_entropy | src/mdlp/mdlp.mbt:97 | project | tainted value from parameters `y` and `start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | find_cut | src/mdlp/mdlp.mbt:158 | project | tainted value from parameter `start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | get_cut | src/mdlp/mdlp.mbt:180 | project | tainted value from parameter `ind` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | discretize_column | src/mdlp/mdlp.mbt:222 | project | tainted value from parameter `values` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | discretize_column | src/mdlp/mdlp.mbt:223 | project | tainted value from parameter `values` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | reshape | src/mdlp/iris_ground_truth_test.mbt:41 | test | tainted value from parameter `width` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | mt19937_next | src/dtree/random.mbt:78 | project | tainted value from parameter `state` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | classifier_impurity | src/dtree/decision_tree.mbt:225 | project | tainted value from parameter `samples` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | regressor_impurity | src/dtree/decision_tree.mbt:257 | project | tainted value from parameter `samples` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | midpoint_sum_of_squares | src/linalg/matrix.mbt:206 | project | tainted value from parameter `lo` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | kernel_value | src/datagen/kernel.mbt:53 | project | tainted value from parameter `x` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | kernel_value | src/datagen/kernel.mbt:61 | project | tainted value from parameter `x` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | lu_solve | src/datagen/kernel.mbt:290 | project | tainted value from parameter `a` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | select_rows | src/datagen/kernel.mbt:514 | project | tainted value from parameter `indices` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | wrappers_corr | src/datagen/wrappers_test.mbt:123 | test | tainted value from parameter `a` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | wrappers_calculate_proba | src/datagen/wrappers_test.mbt:143 | test | tainted value from parameter `a` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | build_bbn_with_domains | src/ebaybbn/bbn.mbt:166 | project | tainted value from parameter `factors` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | collect_evidence | src/ebaybbn/bbn.mbt:1225 | project | tainted value from parameters `jt` and `sender` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | distribute_evidence | src/ebaybbn/bbn.mbt:1239 | project | tainted value from parameters `jt` and `sender` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | distribute_evidence | src/ebaybbn/bbn.mbt:1244 | project | tainted value from parameters `jt` and `sender` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | get_original_factors | src/ebaybbn/utils.mbt:105 | project | tainted value from parameter `factors` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | ve_project | src/network/prediction.mbt:67 | project | tainted value from parameters `subset` and `variables` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | cell | src/network/network_test.mbt:19 | test | tainted value from parameter `row` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | lasso_matrix | src/notears/notears.mbt:281 | project | tainted value from parameter `d` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | structure_from_weights | src/notears/notears.mbt:486 | project | tainted value from parameter `d` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | structure_from_columns | src/notears/notears.mbt:505 | project | tainted value from parameter `d` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | visit | src/autodiff/tensor.mbt:177 | project | tainted value from parameter `id` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | Tensor::backward | src/autodiff/tensor.mbt:197 | project | tainted value from parameter `self` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | argmax | src/disttype/math.mbt:92 | project | tainted value from parameter `xs` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | DistTypeBinary::loss | src/disttype/binary.mbt:20 | project | tainted value from parameter `data` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | DistTypePoisson::loss | src/disttype/poisson.mbt:33 | project | tainted value from parameter `data` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | DistTypeContinuous::loss | src/disttype/continuous.mbt:17 | project | tainted value from parameter `data` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | DistTypeCategorical::loss | src/disttype/categorical.mbt:195 | project | tainted value from parameter `data` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | intra_matrix | src/dynotears/dynotears.mbt:128 | project | tainted value from parameter `d` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | reshape_wa | src/dynotears/dynotears.mbt:156 | project | tainted value from parameter `d` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | objective | src/dynotears/dynotears.mbt:207 | project | tainted value from parameter `data` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | matrices_to_pandas_structure_model | src/dynotears/dynotears.mbt:517 | project | tainted value from parameter `w_est` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | slice | src/dynotears/dynotears_test.mbt:47 | test | tainted value from parameter `start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | ground_truth_a_edges | src/dynotears/dynotears_test.mbt:237 | test | tainted value from parameter `names` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | mt19937_next | src/estimator/rng.mbt:72 | project | tainted value from parameter `state` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | standardize_frame | src/dagsklearn/dagsklearn.mbt:349 | project | tainted value from parameter `continuous_col_idxs` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | standardize_frame | src/dagsklearn/dagsklearn.mbt:350 | project | tainted value from parameter `continuous_col_idxs` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | roc_curve | src/evaluation/metrics.mbt:105 | project | tainted value from parameter `y_true` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | roc_curve | src/evaluation/metrics.mbt:106 | project | tainted value from parameter `y_true` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | auc | src/evaluation/metrics.mbt:178 | project | tainted value from parameter `x` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | precision_recall_fscore_support | src/evaluation/metrics.mbt:206 | project | tainted value from parameter `y_true` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | build_table | src/evaluation/evaluation_test.mbt:23 | test | tainted value from parameter `a_values` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | build_table | src/evaluation/evaluation_test.mbt:24 | test | tainted value from parameter `a_values` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | quantile | src/discretiser/numpy.mbt:23 | project | tainted value from parameter `sorted` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | quantile | src/discretiser/numpy.mbt:28 | project | tainted value from parameters `q` and `sorted` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | quantile | src/discretiser/numpy.mbt:29 | project | tainted value from parameters `q` and `sorted` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | mdlp_reshape | src/discretiser/discretiser_mdlp_test.mbt:58 | test | tainted value from parameter `width` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | reshape | src/discretiser/discretiser_strategy_test.mbt:52 | test | tainted value from parameter `width` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | slice_rows | src/transformers/transformers.mbt:433 | project | tainted value from parameter `start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | slice_copy | src/nonlinear_notears/core.mbt:162 | project | tainted value from parameters `len` and `start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | same_vector | src/nonlinear_notears/notears.mbt:123 | project | tainted value from parameter `a` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | calculate_adj | src/nonlinear_notears/notears.mbt:225 | project | tainted value from parameter `model` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | parse_float | src/io/csv.mbt:287 | project | tainted value from parameter `int_start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | parse_float | src/io/csv.mbt:295 | project | tainted value from parameter `int_start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | parse_float | src/io/csv.mbt:305 | project | tainted value from parameter `frac_start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | parse_float | src/io/csv.mbt:311 | project | tainted value from parameters `exponent_end` and `exponent_start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | midpoint_dot | src/linalg/matrix.mbt:130 | project | tainted value from parameters `hi` and `lo` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | array_split | src/datagen/kernel.mbt:533 | project | tainted value from parameters `data` and `n_splits` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | slice_row | src/dynotears/dynotears_test.mbt:62 | test | tainted value from parameter `start` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | missing_cell | src/estimator/em.mbt:512 | project | tainted value from parameter `lv_index` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | missing_cell | src/estimator/em.mbt:523 | project | tainted value from parameter `lv_index` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | missing_cell | src/estimator/em.mbt:528 | project | tainted value from parameter `lv_index` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-INDEX | error | unknown | parent_column | src/evaluation/network_interface.mbt:105 | project | tainted value from parameter `cpd` may reach an array index / buffer offset | L2-abstract | 0.6 |

### 5.3 EVA findings (evolved value analysis)

The evolved value analysis rides on the same fixpoint and asks the second question about a value: not *what is its range* but *what happens when it is used*. These are the memory-safety and undefined-behaviour classes, mapped onto what MoonBit actually does — MoonBit's integer arithmetic WRAPS instead of trapping, so an overflow here is a silent wrong value and not a crash.

The index class is proved by the interval the abstract domain already computes — the array's length and the index's range are both known, so the comparison covers the whole input abstraction — and it is filed here because an index is a value USED to address storage.

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| INTEGER-OVERFLOW | error | certain | next_random | src/cli/commands.mbt:352 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | CpdTable::column_name | src/cpd/cpd.mbt:279 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | assignment_index | src/cpd/pgmpy_utils.mbt:76 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | Series::filter | src/data/series.mbt:144 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | slice_entropy | src/mdlp/mdlp.mbt:97 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | slice_entropy | src/mdlp/mdlp.mbt:99 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | reject_split | src/mdlp/mdlp.mbt:123 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | reject_split | src/mdlp/mdlp.mbt:129 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | find_cut | src/mdlp/mdlp.mbt:154 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | find_cut | src/mdlp/mdlp.mbt:157 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | find_cut | src/mdlp/mdlp.mbt:158 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | find_cut | src/mdlp/mdlp.mbt:164 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | find_cut | src/mdlp/mdlp.mbt:167 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | get_cut | src/mdlp/mdlp.mbt:180 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | get_cut | src/mdlp/mdlp.mbt:180 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| DIVISION-BY-ZERO | error | certain | reshape | src/mdlp/iris_ground_truth_test.mbt:36 | test | the divisor may be zero, and the runtime turns that into a panic | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | reshape | src/mdlp/iris_ground_truth_test.mbt:41 | test | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | mt19937_next | src/dtree/random.mbt:58 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | mt19937_next | src/dtree/random.mbt:63 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | mt19937_next | src/dtree/random.mbt:65 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | mt19937_next | src/dtree/random.mbt:68 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | mt19937_next | src/dtree/random.mbt:70 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | mt19937_next | src/dtree/random.mbt:72 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | mt19937_next | src/dtree/random.mbt:74 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | our_rand_r_value | src/dtree/random.mbt:147 | project | the result leaves the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.95 |
| INTEGER-OVERFLOW | error | certain | rand_int | src/dtree/random.mbt:155 | project | the result leaves the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.95 |
| INTEGER-OVERFLOW | error | certain | rand_int | src/dtree/random.mbt:155 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| DIVISION-BY-ZERO | error | certain | rand_int | src/dtree/random.mbt:155 | project | the divisor may be zero, and the runtime turns that into a panic | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | find_best_split | src/dtree/decision_tree.mbt:372 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | lbfgsb | src/optim/lbfgsb.mbt:92 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | lbfgsb | src/optim/lbfgsb.mbt:107 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | lbfgsb | src/optim/lbfgsb.mbt:146 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | lbfgsb | src/optim/lbfgsb.mbt:155 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | lbfgsb | src/optim/lbfgsb.mbt:174 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | dot | src/optim/lbfgsb.mbt:230 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | axpy | src/optim/lbfgsb.mbt:239 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | least_squares | src/linalg/linalg.mbt:167 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | midpoint_sum_of_squares | src/linalg/matrix.mbt:202 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | midpoint_sum_of_squares | src/linalg/matrix.mbt:206 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | midpoint_sum_of_squares | src/linalg/matrix.mbt:208 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | midpoint_row_sum_of_squares | src/linalg/matrix.mbt:221 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | midpoint_row_sum_of_squares | src/linalg/matrix.mbt:225 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | midpoint_row_sum_of_squares | src/linalg/matrix.mbt:227 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INVALID-CAST | warning | certain | Rng::standard_t | src/datagen/rng.mbt:60 | project | the value is outside the target type's range, and the conversion saturates it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | Table::slice_rows | src/datagen/table.mbt:184 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | kernel_value | src/datagen/kernel.mbt:53 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | kernel_value | src/datagen/kernel.mbt:61 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | lu_solve | src/datagen/kernel.mbt:284 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | gp_index | src/datagen/kernel.mbt:363 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | conditional_sample | src/datagen/kernel.mbt:450 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | generate_inter_structure_with_rng | src/datagen/wrappers.mbt:365 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | generate_inter_structure_with_rng | src/datagen/wrappers.mbt:405 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | generate_structure_dynamic | src/datagen/wrappers.mbt:468 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | generate_dataframe_dynamic | src/datagen/wrappers.mbt:549 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | generate_dataframe_dynamic | src/datagen/wrappers.mbt:638 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | generate_dataframe_dynamic | src/datagen/wrappers.mbt:641 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | gen_stationary_dyn_net_and_df | src/datagen/wrappers.mbt:756 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | wrappers_corr | src/datagen/wrappers_test.mbt:123 | test | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | wrappers_calculate_proba | src/datagen/wrappers_test.mbt:143 | test | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | Potential::absorb | src/ebaybbn/bbn.mbt:474 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | initialize_potentials | src/ebaybbn/bbn.mbt:1170 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | initialize_potentials | src/ebaybbn/bbn.mbt:1186 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | compare_configs | src/network/network.mbt:465 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | ve_index | src/network/prediction.mbt:42 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | argmax | src/network/prediction.mbt:228 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | cell | src/network/network_test.mbt:19 | test | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | same_vector | src/notears/notears.mbt:139 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | lasso_gradient | src/notears/notears.mbt:260 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | lasso_gradient | src/notears/notears.mbt:267 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | lasso_matrix | src/notears/notears.mbt:278 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | lasso_matrix | src/notears/notears.mbt:281 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | projected_gradient_norm | src/notears/notears.mbt:300 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | projected_gradient_norm | src/notears/notears.mbt:303 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | structure_from_weights | src/notears/notears.mbt:486 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | structure_from_columns | src/notears/notears.mbt:505 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | structure_from_columns | src/notears/notears.mbt:507 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | Tensor::slice | src/autodiff/ops.mbt:325 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | Tensor::slice | src/autodiff/ops.mbt:326 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | Tensor::slice | src/autodiff/ops.mbt:327 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | Tensor::slice | src/autodiff/ops.mbt:330 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | concat_cols | src/autodiff/ops.mbt:362 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | concat_cols | src/autodiff/ops.mbt:363 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | concat_rows | src/autodiff/ops.mbt:402 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | concat_rows | src/autodiff/ops.mbt:403 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | Graph::leaf | src/autodiff/tensor.mbt:65 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | Graph::zeros | src/autodiff/tensor.mbt:73 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | visit | src/autodiff/tensor.mbt:177 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | Tensor::backward | src/autodiff/tensor.mbt:197 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | n_cols | src/disttype/base.mbt:255 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | logsumexp | src/disttype/math.mbt:38 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | argmax | src/disttype/math.mbt:92 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DistTypeBinary::loss | src/disttype/binary.mbt:20 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DistTypePoisson::loss | src/disttype/poisson.mbt:33 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DistTypeContinuous::loss | src/disttype/continuous.mbt:17 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | update_tabu_edges | src/disttype/categorical.mbt:85 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | update_tabu_edges | src/disttype/categorical.mbt:89 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | update_tabu_nodes | src/disttype/categorical.mbt:118 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DistTypeCategorical::loss | src/disttype/categorical.mbt:195 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | make_data | src/disttype/dist_type_test.mbt:20 | test | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | make_categorical | src/disttype/dist_type_test.mbt:42 | test | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| DIVISION-BY-ZERO | error | certain | make_categorical | src/disttype/dist_type_test.mbt:42 | test | the divisor may be zero, and the runtime turns that into a panic | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | same_vector | src/dynotears/dynotears.mbt:96 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | intra_matrix | src/dynotears/dynotears.mbt:124 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | intra_matrix | src/dynotears/dynotears.mbt:128 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | reshape_wa | src/dynotears/dynotears.mbt:145 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | reshape_wa | src/dynotears/dynotears.mbt:147 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | reshape_wa | src/dynotears/dynotears.mbt:149 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | reshape_wa | src/dynotears/dynotears.mbt:150 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | reshape_wa | src/dynotears/dynotears.mbt:156 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | objective | src/dynotears/dynotears.mbt:203 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | acyclic_start | src/dynotears/dynotears.mbt:365 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | matrices_to_pandas_structure_model | src/dynotears/dynotears.mbt:504 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | matrices_to_pandas_structure_model | src/dynotears/dynotears.mbt:505 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | matrices_to_pandas_structure_model | src/dynotears/dynotears.mbt:518 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | slice | src/dynotears/dynotears_test.mbt:47 | test | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | ground_truth_w_edges | src/dynotears/dynotears_test.mbt:219 | test | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| DIVISION-BY-ZERO | error | certain | ground_truth_a_edges | src/dynotears/dynotears_test.mbt:236 | test | the divisor may be zero, and the runtime turns that into a panic | L2-EVA | 0.7 |
| DIVISION-BY-ZERO | error | certain | ground_truth_a_edges | src/dynotears/dynotears_test.mbt:237 | test | the divisor may be zero, and the runtime turns that into a panic | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | ground_truth_a_edges | src/dynotears/dynotears_test.mbt:237 | test | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | Cpd::column_index | src/estimator/cpd.mbt:119 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | factor_product_all | src/estimator/cpd.mbt:317 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | factor_evidence_index | src/estimator/cpd.mbt:370 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | mt19937_next | src/estimator/rng.mbt:52 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | mt19937_next | src/estimator/rng.mbt:57 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | mt19937_next | src/estimator/rng.mbt:59 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | mt19937_next | src/estimator/rng.mbt:62 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | mt19937_next | src/estimator/rng.mbt:64 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | mt19937_next | src/estimator/rng.mbt:66 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | mt19937_next | src/estimator/rng.mbt:68 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | chain_data | src/inference/fixtures.mbt:14 | project | the result leaves the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.95 |
| INTEGER-OVERFLOW | error | certain | chain_data | src/inference/fixtures.mbt:14 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | standardize_frame | src/dagsklearn/dagsklearn.mbt:349 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | standardize_frame | src/dagsklearn/dagsklearn.mbt:350 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | auc | src/evaluation/metrics.mbt:178 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | precision_recall_fscore_support | src/evaluation/metrics.mbt:206 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | build_table | src/evaluation/evaluation_test.mbt:23 | test | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | build_table | src/evaluation/evaluation_test.mbt:24 | test | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| DIVISION-BY-ZERO | error | certain | mdlp_reshape | src/discretiser/discretiser_mdlp_test.mbt:53 | test | the divisor may be zero, and the runtime turns that into a panic | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | mdlp_reshape | src/discretiser/discretiser_mdlp_test.mbt:58 | test | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| DIVISION-BY-ZERO | error | certain | reshape | src/discretiser/discretiser_strategy_test.mbt:47 | test | the divisor may be zero, and the runtime turns that into a panic | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | reshape | src/discretiser/discretiser_strategy_test.mbt:52 | test | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DynamicDataTransformer::fit | src/transformers/transformers.mbt:260 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | slice_rows | src/transformers/transformers.mbt:433 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | convert_realisations | src/transformers/transformers.mbt:457 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | convert_realisations | src/transformers/transformers.mbt:464 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | NotearsMLP::new | src/nonlinear_notears/core.mbt:76 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | slice_copy | src/nonlinear_notears/core.mbt:162 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | slice_copy | src/nonlinear_notears/core.mbt:162 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | square_weight_matrix | src/nonlinear_notears/core.mbt:305 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | square_weight_matrix | src/nonlinear_notears/core.mbt:307 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | modify_h_tensor | src/nonlinear_notears/core.mbt:324 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | modify_h_tensor | src/nonlinear_notears/core.mbt:346 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | identity_flat | src/nonlinear_notears/core.mbt:402 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | same_vector | src/nonlinear_notears/notears.mbt:123 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | build_bounds | src/nonlinear_notears/notears.mbt:201 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | learn | src/nonlinear_notears/notears.mbt:410 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | LocallyConnected::new | src/nonlinear_notears/nonlinear.mbt:62 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | LocallyConnected::new | src/nonlinear_notears/nonlinear.mbt:68 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | parse_float | src/io/csv.mbt:287 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | parse_float | src/io/csv.mbt:295 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | parse_float | src/io/csv.mbt:305 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | parse_float | src/io/csv.mbt:311 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | classifier_proxy | src/dtree/decision_tree.mbt:276 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | build_node | src/dtree/decision_tree.mbt:504 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | build_node | src/dtree/decision_tree.mbt:505 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | midpoint_dot | src/linalg/matrix.mbt:127 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | midpoint_dot | src/linalg/matrix.mbt:130 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | midpoint_dot | src/linalg/matrix.mbt:136 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | array_split | src/datagen/kernel.mbt:530 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | array_split | src/datagen/kernel.mbt:533 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | array_split | src/datagen/kernel.mbt:532 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | array_split | src/datagen/kernel.mbt:536 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | slice_row | src/dynotears/dynotears_test.mbt:62 | test | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | missing_cell | src/estimator/em.mbt:512 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | missing_cell | src/estimator/em.mbt:523 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | missing_cell | src/estimator/em.mbt:528 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | normal_matrix | src/dagsklearn/dagsklearn_test.mbt:23 | test | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | parent_column | src/evaluation/network_interface.mbt:105 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |

### 5.4 The global region

MoonBit resolves top-level bindings by DEPENDENCY, not by file order: a global may read a global declared later in the file. The analyzer evaluates the global region once, in dependency order, outside the trials -- so a global's value does not depend on the input the analyzer happened to sample.

A top-level binding is IMMUTABLE in MoonBit: `let mut` at the top level is a parse error, so a global is a constant of the module. The analyzer still leaves a global unknown when the module assigns to it, because the analyzer does not compile the target and cannot know that the assignment is an error.

| Global | Type | Value | Location | State |
| --- | --- | --- | --- | --- |
| `INF` | Double | 9.999999999999998e+307 | src/notears/notears.mbt:23 | resolved in dependency order |
| `MT_M` | Int | 397 | src/dtree/random.mbt:18 | resolved in dependency order |
| `MT_N` | Int | 624 | src/dtree/random.mbt:15 | resolved in dependency order |
| `PG_TOL` | Double | 1 | src/notears/notears.mbt:42 | resolved in dependency order |
| `EPSILON` | Double | 2.220446049250313 | src/dtree/decision_tree.mbt:42 | resolved in dependency order |
| `EXIT_OK` | Int | 0 | src/cli/run.mbt:5 | resolved in dependency order |
| `VERSION` | String | "0.1.0" | src/cli/run.mbt:2 | resolved in dependency order |
| `MT_LOWER` | Int64 | 2147483647 | src/dtree/random.mbt:30 | resolved in dependency order |
| `MT_UPPER` | Int64 | -2147483648 | src/dtree/random.mbt:27 | resolved in dependency order |
| `OPT_FTOL` | Double | 2.220446049250313 | src/notears/notears.mbt:33 | resolved in dependency order |
| `OPT_GTOL` | Double | 1 | src/notears/notears.mbt:37 | resolved in dependency order |
| `MT_MASK_A` | Int64 | -1658038656 | src/dtree/random.mbt:21 | resolved in dependency order |
| `MT_MASK_B` | Int64 | -272236544 | src/dtree/random.mbt:24 | resolved in dependency order |
| `ZIF_ERROR` | String | "Unsupported zero-inflation factor, di..." | src/datagen/core.mbt:76 | resolved in dependency order |
| `EXIT_USAGE` | Int | 2 | src/cli/run.mbt:11 | resolved in dependency order |
| `RAND_R_MAX` | Int64 | 2147483647 | src/dtree/random.mbt:128 | resolved in dependency order |
| `LASSO_UPPER` | Double | 9.999999999999999e+29 | src/notears/notears.mbt:51 | resolved in dependency order |
| `MT_MATRIX_A` | Int64 | -1727483681 | src/dtree/random.mbt:33 | resolved in dependency order |
| `EXIT_FAILURE` | Int | 1 | src/cli/run.mbt:8 | resolved in dependency order |
| `MAX_RESTARTS` | Int | 8 | src/notears/notears.mbt:46 | resolved in dependency order |
| `OPT_MAX_ITER` | Int | 15000 | src/notears/notears.mbt:27 | resolved in dependency order |
| `DEFAULT_TARGET` | String | "__target" | src/dagsklearn/dagsklearn.mbt:11 | resolved in dependency order |
| `IRIS_TARGET_NAME` | String | "target" | src/dtree/iris_data.mbt:20 | resolved in dependency order |
| `MDLP_MAX_CLASSES` | Int | 1024 | src/mdlp/mdlp.mbt:37 | resolved in dependency order |
| `FEATURE_THRESHOLD` | Float | 1 | src/dtree/decision_tree.mbt:46 | resolved in dependency order |
| `MISSING_CARDINALITY` | String | "Missing cardinality for categorical v..." | src/cvm/cvm.mbt:44 | resolved in dependency order |


### 5.5 Where the allocations live

MoonBit has no addresses: there is no pointer type, no address arithmetic and no address space, so a hardware memory model -- frames at fixed addresses, a heap, MMIO registers -- has nothing to model here. What there IS to model is placement. A **global** binding lives in the module's global region. An allocation that does not **escape** the function that made it could live in that function's frame. An allocation that **escapes** -- returned, stored into another object, handed to a call the analyzer cannot see into -- outlives the frame, so it is heap-allocated. A value from **outside** the analysed module has a region the analyzer cannot name.

The classification is STATIC: it is computed over the AST, so it does not depend on which inputs a run sampled.

Allocation sites: 74 — HEAP 46, FRAME 28.

| Allocation | Kind | Region | Location | Why |
| --- | --- | --- | --- | --- |
| workflow_csv | array literal | **HEAP** — heap (escapes the frame) | qa/memsafety/cmd/main/main.mbt:98 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| case_network_fit_cpds | copy | **HEAP** — heap (escapes the frame) | cmd/verify/main.mbt:216 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| case_dynotears_dump | array literal | **FRAME** — frame (does not escape) | cmd/verify/main.mbt:386 | bound to the local fixtures and never leaves the frame |
| parse_csv | array literal | **HEAP** — heap (escapes the frame) | src/io/csv.mbt:34 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| parse_csv | array literal | **HEAP** — heap (escapes the frame) | src/io/csv.mbt:37 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| split_csv_records | array literal | **HEAP** — heap (escapes the frame) | src/io/csv.mbt:114 | returned as the last expression of the function, so it outlives the frame |
| split_csv_records | array literal | **HEAP** — heap (escapes the frame) | src/io/csv.mbt:117 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| cmd_discretise | copy | **HEAP** — heap (escapes the frame) | src/cli/commands.mbt:235 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| cpd_product | copy | **HEAP** — heap (escapes the frame) | src/cpd/pgmpy_utils.mbt:137 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| cpd_product | copy | **FRAME** — frame (does not escape) | src/cpd/pgmpy_utils.mbt:138 | bound to the local cards and never leaves the frame |
| cpd_product | copy | **HEAP** — heap (escapes the frame) | src/cpd/pgmpy_utils.mbt:171 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| Series::sort_values | copy | **FRAME** — frame (does not escape) | src/data/series.mbt:153 | bound to the local out and never leaves the frame |
| iris_sample_50 | array literal | **FRAME** — frame (does not escape) | src/dtree/iris_data.mbt:432 | bound to the local sepal and never leaves the frame |
| iris_sample_50 | array literal | **FRAME** — frame (does not escape) | src/dtree/iris_data.mbt:444 | bound to the local target and never leaves the frame |
| sort_by_feature | copy | **HEAP** — heap (escapes the frame) | src/dtree/decision_tree.mbt:309 | returned as the last expression of the function, so it outlives the frame |
| sorted_unique | copy | **FRAME** — frame (does not escape) | src/dtree/decision_tree_tools.mbt:44 | bound to the local out and never leaves the frame |
| StructureModel::weakly_connected_components | copy | **FRAME** — frame (does not escape) | src/graph/structure_model.mbt:388 | bound to the local neighbours and never leaves the frame |
| lbfgsb | copy | **HEAP** — heap (escapes the frame) | src/optim/lbfgsb.mbt:89 | stored into another object, so it outlives the frame |
| lbfgsb | copy | **HEAP** — heap (escapes the frame) | src/optim/lbfgsb.mbt:120 | stored into another object, so it outlives the frame |
| lbfgsb | copy | **FRAME** — frame (does not escape) | src/optim/lbfgsb.mbt:166 | bound to the local x_new and never leaves the frame |
| scale_vec | copy | **HEAP** — heap (escapes the frame) | src/optim/lbfgsb.mbt:219 | stored into another object, so it outlives the frame |
| axpy | copy | **HEAP** — heap (escapes the frame) | src/optim/lbfgsb.mbt:237 | stored into another object, so it outlives the frame |
| _merge | copy | **HEAP** — heap (escapes the frame) | src/plots/plots.mbt:281 | returned as the last expression of the function, so it outlives the frame |
| plot_structure | copy | **FRAME** — frame (does not escape) | src/plots/plots.mbt:307 | bound to the local attrs and never leaves the frame |
| plot_structure | copy | **FRAME** — frame (does not escape) | src/plots/plots.mbt:322 | bound to the local attrs and never leaves the frame |
| matrix_inverse | copy | **HEAP** — heap (escapes the frame) | src/linalg/linalg.mbt:47 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| matrix_solve | copy | **HEAP** — heap (escapes the frame) | src/linalg/linalg.mbt:102 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| matrix_solve | copy | **HEAP** — heap (escapes the frame) | src/linalg/linalg.mbt:103 | stored into another object, so it outlives the frame |
| symmetric_eigen | copy | **HEAP** — heap (escapes the frame) | src/linalg/linalg.mbt:182 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| quantile | copy | **HEAP** — heap (escapes the frame) | src/datagen/core.mbt:108 | returned, so it outlives the frame |
| cholesky_with_jitter | copy | **HEAP** — heap (escapes the frame) | src/datagen/kernel.mbt:131 | stored into another object, so it outlives the frame |
| conditional_sample | copy | **HEAP** — heap (escapes the frame) | src/datagen/kernel.mbt:417 | stored into another object, so it outlives the frame |
| generate_dataframe_dynamic | array literal | **FRAME** — frame (does not escape) | src/datagen/wrappers.mbt:537 | bound to the local s_types and never leaves the frame |
| make_node_func_with_domain | copy | **FRAME** — frame (does not escape) | src/ebaybbn/bbn.mbt:1394 | bound to the local sorted_givens and never leaves the frame |
| monty_hall_conditionals | array literal | **FRAME** — frame (does not escape) | src/ebaybbn/ebaybbn_test.mbt:480 | bound to the local prize and never leaves the frame |
| monty_hall_conditionals | array literal | **FRAME** — frame (does not escape) | src/ebaybbn/ebaybbn_test.mbt:486 | bound to the local guest and never leaves the frame |
| monty_hall_conditionals | array literal | **FRAME** — frame (does not escape) | src/ebaybbn/ebaybbn_test.mbt:492 | bound to the local monty and never leaves the frame |
| BayesianNetwork::fit_node_states | copy | **HEAP** — heap (escapes the frame) | src/network/network.mbt:250 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| BayesianNetwork::add_node | copy | **FRAME** — frame (does not escape) | src/network/network.mbt:496 | bound to the local structure and never leaves the frame |
| train_data_discrete | copy | **HEAP** — heap (escapes the frame) | src/network/fixtures.mbt:743 | passed to a call the analyzer cannot see into, so it may outlive the frame |

_Showing the first 40 of 74 allocation sites._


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
| `<fn@src/cvm/cvm.mbt:418>` | `any` | no | 1 | 0 | `src/cvm/cvm.mbt:418` |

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

233 claim(s) could not be decided. They are listed here rather than being absent: an absent claim and a claim that was decided and found clean are NOT the same thing, and only the second is good news.

| Family | Severity | Function | Location | What could not be decided |
| --- | --- | --- | --- | --- |
| BUDGET-EXCEEDED | warning | TabularCPD::rows | src/cpd/cpd.mbt:96 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | TabularCPD::normalize | src/cpd/cpd.mbt:109 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | CpdTable::column_configs | src/cpd/cpd.mbt:236 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | CpdTable::to_dataframe | src/cpd/cpd.mbt:297 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | state_counts | src/cpd/estimators.mbt:38 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | estimate_cpd_mle | src/cpd/estimators.mbt:94 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | cpd_product | src/cpd/pgmpy_utils.mbt:132 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | cpd_multiplication | src/cpd/pgmpy_utils.mbt:207 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | DataFrame::to_matrix | src/data/dataframe.mbt:225 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | DataFrame::apply_rows | src/data/dataframe.mbt:354 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | MDLP::fit | src/mdlp/mdlp.mbt:286 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | MDLP::transform | src/mdlp/mdlp.mbt:341 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | reshape | src/mdlp/iris_ground_truth_test.mbt:35 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | numpy_randint_loop | src/dtree/random.mbt:87 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | numpy_randint | src/dtree/random.mbt:106 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | normal_sample | src/dtree/random.mbt:176 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | build_classifier_tree | src/dtree/decision_tree.mbt:545 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | extract_thresholds_from_dtree | src/dtree/decision_tree_tools.mbt:10 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | extract_thresholds_from_classifier | src/dtree/decision_tree_tools.mbt:27 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | extract_thresholds_from_regressor | src/dtree/decision_tree_tools.mbt:35 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | least_squares | src/linalg/linalg.mbt:155 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | symmetric_eigen | src/linalg/linalg.mbt:180 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Matrix::from_rows | src/linalg/matrix.mbt:23 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Matrix::to_rows | src/linalg/matrix.mbt:66 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Matrix::transpose | src/linalg/matrix.mbt:79 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Matrix::matmul | src/linalg/matrix.mbt:140 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Matrix::inf_norm | src/linalg/matrix.mbt:250 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| INFINITE-LOOP | warning | sample_poisson | src/datagen/core.mbt:477 | loop reached the iteration cap, but part of its body was not modelled so it may terminate |
| BUDGET-EXCEEDED | warning | multivariate_normal | src/datagen/kernel.mbt:95 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | cholesky_with_jitter | src/datagen/kernel.mbt:121 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | eigen_factor | src/datagen/kernel.mbt:216 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | unconditional_sample | src/datagen/kernel.mbt:391 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | conditional_sample | src/datagen/kernel.mbt:403 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | build_bbn | src/ebaybbn/bbn.mbt:154 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | build_bbn_with_domains | src/ebaybbn/bbn.mbt:159 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Potential::marginalize | src/ebaybbn/bbn.mbt:390 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | introduced_arcs | src/ebaybbn/bbn.mbt:756 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | priority_func | src/ebaybbn/bbn.mbt:790 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | triangulate | src/ebaybbn/bbn.mbt:848 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | build_join_tree | src/ebaybbn/bbn.mbt:1005 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | initialize_potentials | src/ebaybbn/bbn.mbt:1153 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | BBN::query | src/ebaybbn/bbn.mbt:1307 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | build_bbn_from_conditionals | src/ebaybbn/bbn.mbt:1443 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | get_original_factors_ordered | src/ebaybbn/utils.mbt:78 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | get_original_factors | src/ebaybbn/utils.mbt:102 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | ve_multiply | src/network/prediction.mbt:73 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | ve_sum_out | src/network/prediction.mbt:96 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | cpd_factor | src/network/prediction.mbt:126 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | structure_from_weights | src/notears/notears.mbt:475 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | structure_from_columns | src/notears/notears.mbt:496 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | cached_exp | src/dynotears/dynotears.mbt:105 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | intra_matrix | src/dynotears/dynotears.mbt:123 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | residual | src/dynotears/dynotears.mbt:171 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | objective | src/dynotears/dynotears.mbt:182 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | gradient | src/dynotears/dynotears.mbt:215 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | acyclic_start | src/dynotears/dynotears.mbt:363 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | matrices_to_structure_model | src/dynotears/dynotears.mbt:440 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | matrices_to_pandas_structure_model | src/dynotears/dynotears.mbt:484 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | apply_threshold | src/dynotears/dynotears.mbt:529 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | learn_weights | src/dynotears/dynotears.mbt:581 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | ground_truth_w_edges | src/dynotears/dynotears_test.mbt:211 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | ground_truth_a_edges | src/dynotears/dynotears_test.mbt:227 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | product_of_cpds | src/estimator/em.mbt:180 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | EMSingleLatentVariable::e_step | src/estimator/em.mbt:538 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | EMSingleLatentVariable::compute_total_likelihood | src/estimator/em.mbt:646 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Cpd::normalise | src/estimator/cpd.mbt:135 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | Cpd::clip | src/estimator/cpd.mbt:161 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | factor_product | src/estimator/cpd.mbt:267 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | factor_product_all | src/estimator/cpd.mbt:316 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | chain_network | src/inference/fixtures.mbt:27 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | NodeCpd::parent_indices | src/inference/inference.mbt:147 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | conditionals_of | src/inference/inference.mbt:167 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | random_test_data | src/evaluation/fixtures.mbt:64 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | train_incorrect | src/evaluation/evaluation_test.mbt:50 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | test_incorrect | src/evaluation/evaluation_test.mbt:75 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | train_accurate | src/evaluation/evaluation_test.mbt:104 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | test_random | src/evaluation/evaluation_test.mbt:144 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | mdlp_reshape | src/discretiser/discretiser_mdlp_test.mbt:52 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | reshape | src/discretiser/discretiser_strategy_test.mbt:46 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | cut_on_discontinuity_points | src/transformers/transformers.mbt:401 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | cached_eval | src/nonlinear_notears/notears.mbt:132 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | dist_loss | src/nonlinear_notears/distloss.mbt:9 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | ordinal_loss | src/nonlinear_notears/distloss.mbt:83 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | ordinal_log_cum_odds | src/nonlinear_notears/distloss.mbt:121 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| TAINT-INDEX-RANGE | warning | parse_float | src/io/csv.mbt:311 | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) |
| TAINT-INDEX-RANGE | warning | drop_program_path | src/cli/run.mbt:106 | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) |
| TAINT-INDEX | error | TabularCPD::get | src/cpd/cpd.mbt:77 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | CpdTable::get | src/cpd/cpd.mbt:228 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | estimate_cpd_mle | src/cpd/estimators.mbt:118 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | Series::get | src/data/series.mbt:25 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | DataFrame::group_by_sum | src/data/dataframe.mbt:421 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | slice_entropy | src/mdlp/mdlp.mbt:97 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX-RANGE | warning | get_cut | src/mdlp/mdlp.mbt:180 | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) |
| TAINT-INDEX | error | classifier_impurity | src/dtree/decision_tree.mbt:225 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX-RANGE | warning | regressor_impurity | src/dtree/decision_tree.mbt:257 | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) |
| TAINT-INDEX | error | DecisionTreeClassifier::predict | src/dtree/decision_tree.mbt:716 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | DecisionTreeClassifier::predict | src/dtree/decision_tree.mbt:713 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | DecisionTreeClassifier::predict | src/dtree/decision_tree.mbt:714 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | DecisionTreeClassifier::predict | src/dtree/decision_tree.mbt:715 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | DecisionTreeClassifier::predict | src/dtree/decision_tree.mbt:718 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | DecisionTreeClassifier::predict | src/dtree/decision_tree.mbt:720 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | DecisionTreeClassifier::predict | src/dtree/decision_tree.mbt:723 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | DecisionTreeRegressor::predict | src/dtree/decision_tree.mbt:776 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | DecisionTreeRegressor::predict | src/dtree/decision_tree.mbt:773 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | DecisionTreeRegressor::predict | src/dtree/decision_tree.mbt:774 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | DecisionTreeRegressor::predict | src/dtree/decision_tree.mbt:775 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | DecisionTreeRegressor::predict | src/dtree/decision_tree.mbt:778 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | DecisionTreeRegressor::predict | src/dtree/decision_tree.mbt:780 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | DecisionTreeRegressor::predict | src/dtree/decision_tree.mbt:783 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | Matrix::get | src/linalg/matrix.mbt:52 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX-RANGE | warning | midpoint_sum_of_squares | src/linalg/matrix.mbt:206 | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) |
| TAINT-INDEX | error | quantile | src/datagen/core.mbt:122 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | Table::row | src/datagen/table.mbt:44 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | Table::slice_rows | src/datagen/table.mbt:183 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX-RANGE | warning | select_rows | src/datagen/kernel.mbt:514 | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) |
| TAINT-INDEX | error | BBN::parent_names | src/ebaybbn/bbn.mbt:232 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | BBN::child_names | src/ebaybbn/bbn.mbt:241 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | Potential::get | src/ebaybbn/bbn.mbt:376 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | Potential::marginalize | src/ebaybbn/bbn.mbt:403 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | JoinTreeForest::incident_sepsets | src/ebaybbn/bbn.mbt:654 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | SepSet::insertable | src/ebaybbn/bbn.mbt:659 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | SepSet::insert | src/ebaybbn/bbn.mbt:674 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | SepSet::insert | src/ebaybbn/bbn.mbt:675 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | SepSet::insert | src/ebaybbn/bbn.mbt:676 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | SepSet::insert | src/ebaybbn/bbn.mbt:677 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | JoinTree::potential | src/ebaybbn/bbn.mbt:708 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | initialize_potentials | src/ebaybbn/bbn.mbt:1171 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | initialize_potentials | src/ebaybbn/bbn.mbt:1187 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | JoinTree::marginal | src/ebaybbn/bbn.mbt:1272 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | clique_variables | src/ebaybbn/ebaybbn_test.mbt:231 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX-RANGE | warning | cell | src/network/network_test.mbt:19 | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) |
| TAINT-INDEX | error | cell | src/network/network_test.mbt:20 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX-RANGE | warning | lasso_matrix | src/notears/notears.mbt:281 | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) |
| TAINT-INDEX-RANGE | warning | structure_from_weights | src/notears/notears.mbt:486 | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) |
| TAINT-INDEX-RANGE | warning | structure_from_columns | src/notears/notears.mbt:505 | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) |
| TAINT-INDEX | error | link | src/autodiff/tensor.mbt:167 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | Tensor::element | src/autodiff/ops.mbt:348 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | Tensor::get | src/autodiff/tensor.mbt:120 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | visit | src/autodiff/tensor.mbt:177 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | DistTypeBinary::loss | src/disttype/binary.mbt:20 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | DistTypeBinary::loss | src/disttype/binary.mbt:21 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | DistTypeOrdinal::loss | src/disttype/ordinal.mbt:104 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | DistTypeOrdinal::loss | src/disttype/ordinal.mbt:106 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | DistTypePoisson::preprocess_x | src/disttype/poisson.mbt:11 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | DistTypePoisson::loss | src/disttype/poisson.mbt:33 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | DistTypePoisson::loss | src/disttype/poisson.mbt:34 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX | error | DistTypeContinuous::loss | src/disttype/continuous.mbt:17 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | DistTypeCategorical::loss | src/disttype/categorical.mbt:203 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | intra_matrix | src/dynotears/dynotears.mbt:128 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the index is not a number the analyser computed) |
| TAINT-INDEX-RANGE | warning | slice | src/dynotears/dynotears_test.mbt:47 | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) |
| TAINT-INDEX-RANGE | warning | slice_row | src/dynotears/dynotears_test.mbt:62 | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) |
| TAINT-INDEX-RANGE | warning | missing_cell | src/estimator/em.mbt:512 | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) |
| TAINT-INDEX-RANGE | warning | card_product_from | src/estimator/cpd.mbt:50 | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) |
| TAINT-INDEX | error | Cpd::get | src/estimator/cpd.mbt:92 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | factor_first_axis | src/estimator/cpd.mbt:388 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | NodeCpd::get | src/inference/inference.mbt:139 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | conditionals_of | src/inference/inference.mbt:180 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX | error | bin_counts | src/discretiser/discretiser_test.mbt:39 | tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known) |
| TAINT-INDEX-RANGE | warning | slice_rows | src/transformers/transformers.mbt:433 | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) |
| TAINT-INDEX-RANGE | warning | slice_ints | src/nonlinear_notears/core.mbt:153 | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) |
| TAINT-INDEX-RANGE | warning | slice_copy | src/nonlinear_notears/core.mbt:162 | untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input) |
| TAINT-INDEX | error | TabularCPD::column_index | src/cpd/cpd.mbt:151 | tainted value from parameter `self` may reach an array index / buffer offset |
| TAINT-INDEX | error | assignment_index | src/cpd/pgmpy_utils.mbt:76 | tainted value from parameter `cards` may reach an array index / buffer offset |
| TAINT-INDEX | error | table_parent_states | src/cpd/pgmpy_utils.mbt:123 | tainted value from parameters `vars` and `table` may reach an array index / buffer offset |
| TAINT-INDEX | error | slice_entropy | src/mdlp/mdlp.mbt:97 | tainted value from parameter `start` may reach an array index / buffer offset |
| TAINT-INDEX | error | slice_entropy | src/mdlp/mdlp.mbt:97 | tainted value from parameters `y` and `start` may reach an array index / buffer offset |
| TAINT-INDEX | error | find_cut | src/mdlp/mdlp.mbt:158 | tainted value from parameter `start` may reach an array index / buffer offset |
| TAINT-INDEX | error | get_cut | src/mdlp/mdlp.mbt:180 | tainted value from parameter `ind` may reach an array index / buffer offset |
| TAINT-INDEX | error | discretize_column | src/mdlp/mdlp.mbt:222 | tainted value from parameter `values` may reach an array index / buffer offset |
| TAINT-INDEX | error | discretize_column | src/mdlp/mdlp.mbt:223 | tainted value from parameter `values` may reach an array index / buffer offset |
| TAINT-INDEX | error | reshape | src/mdlp/iris_ground_truth_test.mbt:41 | tainted value from parameter `width` may reach an array index / buffer offset |
| TAINT-INDEX | error | mt19937_next | src/dtree/random.mbt:78 | tainted value from parameter `state` may reach an array index / buffer offset |
| TAINT-INDEX | error | classifier_impurity | src/dtree/decision_tree.mbt:225 | tainted value from parameter `samples` may reach an array index / buffer offset |
| TAINT-INDEX | error | regressor_impurity | src/dtree/decision_tree.mbt:257 | tainted value from parameter `samples` may reach an array index / buffer offset |
| TAINT-INDEX | error | midpoint_sum_of_squares | src/linalg/matrix.mbt:206 | tainted value from parameter `lo` may reach an array index / buffer offset |
| TAINT-INDEX | error | kernel_value | src/datagen/kernel.mbt:53 | tainted value from parameter `x` may reach an array index / buffer offset |
| TAINT-INDEX | error | kernel_value | src/datagen/kernel.mbt:61 | tainted value from parameter `x` may reach an array index / buffer offset |
| TAINT-INDEX | error | lu_solve | src/datagen/kernel.mbt:290 | tainted value from parameter `a` may reach an array index / buffer offset |
| TAINT-INDEX | error | select_rows | src/datagen/kernel.mbt:514 | tainted value from parameter `indices` may reach an array index / buffer offset |
| TAINT-INDEX | error | wrappers_corr | src/datagen/wrappers_test.mbt:123 | tainted value from parameter `a` may reach an array index / buffer offset |
| TAINT-INDEX | error | wrappers_calculate_proba | src/datagen/wrappers_test.mbt:143 | tainted value from parameter `a` may reach an array index / buffer offset |
| TAINT-INDEX | error | build_bbn_with_domains | src/ebaybbn/bbn.mbt:166 | tainted value from parameter `factors` may reach an array index / buffer offset |
| TAINT-INDEX | error | collect_evidence | src/ebaybbn/bbn.mbt:1225 | tainted value from parameters `jt` and `sender` may reach an array index / buffer offset |
| TAINT-INDEX | error | distribute_evidence | src/ebaybbn/bbn.mbt:1239 | tainted value from parameters `jt` and `sender` may reach an array index / buffer offset |
| TAINT-INDEX | error | distribute_evidence | src/ebaybbn/bbn.mbt:1244 | tainted value from parameters `jt` and `sender` may reach an array index / buffer offset |
| TAINT-INDEX | error | get_original_factors | src/ebaybbn/utils.mbt:105 | tainted value from parameter `factors` may reach an array index / buffer offset |
| TAINT-INDEX | error | ve_project | src/network/prediction.mbt:67 | tainted value from parameters `subset` and `variables` may reach an array index / buffer offset |
| TAINT-INDEX | error | cell | src/network/network_test.mbt:19 | tainted value from parameter `row` may reach an array index / buffer offset |
| TAINT-INDEX | error | lasso_matrix | src/notears/notears.mbt:281 | tainted value from parameter `d` may reach an array index / buffer offset |
| TAINT-INDEX | error | structure_from_weights | src/notears/notears.mbt:486 | tainted value from parameter `d` may reach an array index / buffer offset |
| TAINT-INDEX | error | structure_from_columns | src/notears/notears.mbt:505 | tainted value from parameter `d` may reach an array index / buffer offset |
| TAINT-INDEX | error | visit | src/autodiff/tensor.mbt:177 | tainted value from parameter `id` may reach an array index / buffer offset |
| TAINT-INDEX | error | Tensor::backward | src/autodiff/tensor.mbt:197 | tainted value from parameter `self` may reach an array index / buffer offset |
| TAINT-INDEX | error | argmax | src/disttype/math.mbt:92 | tainted value from parameter `xs` may reach an array index / buffer offset |
| TAINT-INDEX | error | DistTypeBinary::loss | src/disttype/binary.mbt:20 | tainted value from parameter `data` may reach an array index / buffer offset |
| TAINT-INDEX | error | DistTypePoisson::loss | src/disttype/poisson.mbt:33 | tainted value from parameter `data` may reach an array index / buffer offset |
| TAINT-INDEX | error | DistTypeContinuous::loss | src/disttype/continuous.mbt:17 | tainted value from parameter `data` may reach an array index / buffer offset |
| TAINT-INDEX | error | DistTypeCategorical::loss | src/disttype/categorical.mbt:195 | tainted value from parameter `data` may reach an array index / buffer offset |
| TAINT-INDEX | error | intra_matrix | src/dynotears/dynotears.mbt:128 | tainted value from parameter `d` may reach an array index / buffer offset |
| TAINT-INDEX | error | reshape_wa | src/dynotears/dynotears.mbt:156 | tainted value from parameter `d` may reach an array index / buffer offset |
| TAINT-INDEX | error | objective | src/dynotears/dynotears.mbt:207 | tainted value from parameter `data` may reach an array index / buffer offset |
| TAINT-INDEX | error | matrices_to_pandas_structure_model | src/dynotears/dynotears.mbt:517 | tainted value from parameter `w_est` may reach an array index / buffer offset |
| TAINT-INDEX | error | slice | src/dynotears/dynotears_test.mbt:47 | tainted value from parameter `start` may reach an array index / buffer offset |
| TAINT-INDEX | error | ground_truth_a_edges | src/dynotears/dynotears_test.mbt:237 | tainted value from parameter `names` may reach an array index / buffer offset |
| TAINT-INDEX | error | mt19937_next | src/estimator/rng.mbt:72 | tainted value from parameter `state` may reach an array index / buffer offset |
| TAINT-INDEX | error | standardize_frame | src/dagsklearn/dagsklearn.mbt:349 | tainted value from parameter `continuous_col_idxs` may reach an array index / buffer offset |
| TAINT-INDEX | error | standardize_frame | src/dagsklearn/dagsklearn.mbt:350 | tainted value from parameter `continuous_col_idxs` may reach an array index / buffer offset |
| TAINT-INDEX | error | roc_curve | src/evaluation/metrics.mbt:105 | tainted value from parameter `y_true` may reach an array index / buffer offset |
| TAINT-INDEX | error | roc_curve | src/evaluation/metrics.mbt:106 | tainted value from parameter `y_true` may reach an array index / buffer offset |
| TAINT-INDEX | error | auc | src/evaluation/metrics.mbt:178 | tainted value from parameter `x` may reach an array index / buffer offset |
| TAINT-INDEX | error | precision_recall_fscore_support | src/evaluation/metrics.mbt:206 | tainted value from parameter `y_true` may reach an array index / buffer offset |
| TAINT-INDEX | error | build_table | src/evaluation/evaluation_test.mbt:23 | tainted value from parameter `a_values` may reach an array index / buffer offset |
| TAINT-INDEX | error | build_table | src/evaluation/evaluation_test.mbt:24 | tainted value from parameter `a_values` may reach an array index / buffer offset |
| TAINT-INDEX | error | quantile | src/discretiser/numpy.mbt:23 | tainted value from parameter `sorted` may reach an array index / buffer offset |
| TAINT-INDEX | error | quantile | src/discretiser/numpy.mbt:28 | tainted value from parameters `q` and `sorted` may reach an array index / buffer offset |
| TAINT-INDEX | error | quantile | src/discretiser/numpy.mbt:29 | tainted value from parameters `q` and `sorted` may reach an array index / buffer offset |
| TAINT-INDEX | error | mdlp_reshape | src/discretiser/discretiser_mdlp_test.mbt:58 | tainted value from parameter `width` may reach an array index / buffer offset |
| TAINT-INDEX | error | reshape | src/discretiser/discretiser_strategy_test.mbt:52 | tainted value from parameter `width` may reach an array index / buffer offset |
| TAINT-INDEX | error | slice_rows | src/transformers/transformers.mbt:433 | tainted value from parameter `start` may reach an array index / buffer offset |
| TAINT-INDEX | error | slice_copy | src/nonlinear_notears/core.mbt:162 | tainted value from parameters `len` and `start` may reach an array index / buffer offset |
| TAINT-INDEX | error | same_vector | src/nonlinear_notears/notears.mbt:123 | tainted value from parameter `a` may reach an array index / buffer offset |
| TAINT-INDEX | error | calculate_adj | src/nonlinear_notears/notears.mbt:225 | tainted value from parameter `model` may reach an array index / buffer offset |
| TAINT-INDEX | error | parse_float | src/io/csv.mbt:287 | tainted value from parameter `int_start` may reach an array index / buffer offset |
| TAINT-INDEX | error | parse_float | src/io/csv.mbt:295 | tainted value from parameter `int_start` may reach an array index / buffer offset |
| TAINT-INDEX | error | parse_float | src/io/csv.mbt:305 | tainted value from parameter `frac_start` may reach an array index / buffer offset |
| TAINT-INDEX | error | parse_float | src/io/csv.mbt:311 | tainted value from parameters `exponent_end` and `exponent_start` may reach an array index / buffer offset |
| TAINT-INDEX | error | midpoint_dot | src/linalg/matrix.mbt:130 | tainted value from parameters `hi` and `lo` may reach an array index / buffer offset |
| TAINT-INDEX | error | array_split | src/datagen/kernel.mbt:533 | tainted value from parameters `data` and `n_splits` may reach an array index / buffer offset |
| TAINT-INDEX | error | slice_row | src/dynotears/dynotears_test.mbt:62 | tainted value from parameter `start` may reach an array index / buffer offset |
| TAINT-INDEX | error | missing_cell | src/estimator/em.mbt:512 | tainted value from parameter `lv_index` may reach an array index / buffer offset |
| TAINT-INDEX | error | missing_cell | src/estimator/em.mbt:523 | tainted value from parameter `lv_index` may reach an array index / buffer offset |
| TAINT-INDEX | error | missing_cell | src/estimator/em.mbt:528 | tainted value from parameter `lv_index` may reach an array index / buffer offset |
| TAINT-INDEX | error | parent_column | src/evaluation/network_interface.mbt:105 | tainted value from parameter `cpd` may reach an array index / buffer offset |


### 5.11 Which dimension found which rule

| Family | L2-EVA | dynamic+symbolic | dynamic | L2-abstract | Total |
| --- | ---: | ---: | ---: | ---: | ---: |
| TAINT-INDEX | · | 62 | · | 72 | 134 |
| INDEX-OOB | 106 | · | · | · | 106 |
| BUDGET-EXCEEDED | · | · | 83 | · | 83 |
| INTEGER-OVERFLOW | 64 | · | · | · | 64 |
| TAINT-INDEX-RANGE | · | 26 | · | · | 26 |
| DIVISION-BY-ZERO | 7 | · | · | · | 7 |
| INVALID-CAST | 1 | · | · | · | 1 |
| INFINITE-LOOP | · | · | 1 | · | 1 |
| **Total** | **178** | **88** | **84** | **72** | **422** |

8 families over 4 method(s); 1 of them were found by MORE THAN ONE method and so rest on more than one kind of evidence: TAINT-INDEX.


### 5.12 Counterexamples: the smallest input that reproduces each finding

Each row is a finding an execution produced, and the smallest input that reproduces it ON ITS OWN -- the smallest over the analyser's own candidate set, in the order the analyser lists those candidates in. This is not a globally minimal program and not a minimal source: it is the smallest input in the analyser's own order that still reproduces the finding. The entry is the function that was entered to reproduce it, and the reproduction is checked against the finding's family, its place and its function -- not against its evidence, because the evidence carries the observed value and the observed value is what the smaller input changes.

| Finding | Location | Entry | Minimal input | Tried |
| --- | --- | --- | --- | ---: |
| `TAINT-INDEX-RANGE` | src/mdlp/iris_ground_truth_test.mbt:41 | `reshape` | `values = [-1]`, `width = 1` | 8 |
| `TAINT-INDEX-RANGE` | src/datagen/kernel.mbt:533 | `array_split` | `data = [[0]]`, `n_splits = 1` | 8 |
| `TAINT-INDEX-RANGE` | src/datagen/kernel.mbt:561 | `select_columns` | `data = [[0]]`, `indices = [-1, 0, 1]` | 7 |
| `TAINT-INDEX` | src/datagen/wrappers_test.mbt:153 | `wrappers_column` | `data = [[0]]`, `ix = -1` | 6 |
| `TAINT-INDEX-RANGE` | src/estimator/fixtures.mbt:25 | `decode_column` | `encoded = "abc"` | 2 |
| `TAINT-INDEX-RANGE` | src/discretiser/discretiser_strategy.mbt:50 | `single_column` | `data = [[0]]`, `f = 0` | 7 |
| `TAINT-INDEX-RANGE` | src/discretiser/discretiser_mdlp_test.mbt:58 | `mdlp_reshape` | `values = [-1]`, `width = 1` | 8 |
| `TAINT-INDEX` | src/transformers/transformers.mbt:456 | `convert_realisations` | `realisations = [[[0]]]`, `p = -1` | 6 |

The findings below are claims an execution produced and that **no** input in the analyser's candidate set reproduced. A count is not a list: a reader who wants to know what was left out needs to see what it was.

| Finding | Location | Function | Message |
| --- | --- | --- | --- |
| `TAINT-INDEX-RANGE` | src/disttype/base.mbt:234 | `select_columns` | untrusted input determines an array index; the observed index was inside the modelled array |
| `TAINT-INDEX-RANGE` | src/evaluation/fixtures.mbt:51 | `decode_column` | untrusted input determines an array index; the observed index was inside the modelled array |
| `TAINT-INDEX-RANGE` | src/discretiser/discretiser_strategy_test.mbt:52 | `reshape` | untrusted input determines an array index; the observed index was inside the modelled array |

The minimisation covered **8** of the **172** findings an execution produced. **3** had no single input in the analyser's candidate set that reproduced them. **161** findings were not minimised: the claim was undecided, or it is the budget report itself, so no input is expected to reproduce it. **250** findings in this report are not claims about an input -- the CFG families are claims about the program's shape and the L2 families are may-claims over the whole input set -- and they have no counterexample to minimise. **0** findings were left out by the limit. The minimisation tried **92** inputs in total.

An argument rendered `?` is a value the analyser did not model: an input that contains `?` is not a concrete input, and the counterexample is a witness over the modelled part only.

| Reconciliation | Count |
| --- | ---: |
| Findings in this report (final, de-duplicated) | 422 |
| Execution findings (requested) | 172 |
| Not claims about an input | 250 |
| Minimised (reproduced) | 8 |
| Unreproduced | 3 |
| Not minimised | 161 |
| Skipped by the limit | 0 |
| Check: execution findings + not claims about an input = findings | OK |
| Check: minimised + unreproduced + not minimised + skipped = execution findings | OK |


## 6. Value ranges

Ranges are the union of concrete samples across synthesized input trials. They are *observed* intervals, not abstract-interpretation fixpoints: a missing input can hide a wider interval.

### 6.1 Per-program-point observations

Every definition event is keyed by function, source line and variable, so a value can be inspected at the exact program point that produced it (the full stream is in the JSONL trace).

| Function | Line | Variable | Observed values |
| --- | --- | --- | --- |
| sum | 49 | x | 0, 1.5, -2 |
| fit | 292 | h | 9.999999999999998e+307 |
| iota | 25 | a | ? |
| filled | 8 | a | ? |
| join | 878 | i | 0 |
| log1p | 7 | x2 | 0, 1, 2.25, 1048576 |
| pow2 | 566 | _ | 0, 1, 2, 3, 4 |
| range | 34 | a | ? |
| slice | 45 | i | -1, 0 |
| slice | 48 | i | 0, 1, 2, 3, 4, 5 |
| sum | 48 | acc | 0 |
| sum | 50 | acc | 0, 1.5, -0.5 |
| argmax | 91 | i | 1, 2 |
| dot | 228 | acc | 0 |
| dot | 230 | acc | ?, 0 |
| fit | 290 | rho | 1 |
| lbfgsb | 88 | n | 0 |
| lbfgsb | 89 | x | [] |
| lbfgsb | 95 | g | ? |
| learn | 370 | n | 0 |
| lgamma | 62 | i | 2 |
| main | 220 | rt | ? |
| pow10 | 707 | _ | 0, 1, 2, 3, 4 |
| solve | 279 | n | 0 |
| solve | 280 | g | ? |
| solve | 330 | x | [] |
| auc | 176 | area | 0 |
| axpy | 237 | out | [] |
| bins_of | 39 | v | 0, 1.5, -2 |
| fit | 294 | flat | ? |
| h_func | 361 | d | ? |
| h_func | 363 | s | ? |
| h_func | 378 | s | ? |
| h_func | 384 | c | ? |
| h_func | 385 | p | ? |
| idx_bn | 22 | bn | ? |
| idx_bn | 23 | bn | ? |
| join | 177 | out | "" |
| join | 182 | out | """""", """""""""", """""""""""""", """""""""""""""""", "... |
| join | 835 | out | "" |
| join | 840 | out | """?", """"?"?", """""?"?"?", """"""?"?"?"?", """""""?"?"... |
| join | 877 | out | "" |
| join | 882 | out | """""" |
| lbfgsb | 94 | fx | ? |
| log1p | 440 | x2 | 0, 1, 2.25, 1048576, ? |
| pow2 | 565 | out | 1 |
| pow2 | 567 | out | 2, 4, 8, 16, 32 |
| sigmoid | 19 | e | ? |
| slice | 44 | out | ? |
| solve | 336 | xs | ? |
| solve | 337 | fs | ? |
| to_rows | 63 | i | 0, 1, 2 |
| to_rows | 65 | j | 0, 1, 2 |
| uniform | 11 | x | ? |
| uniform | 12 | s | ? |
| ve_size | 31 | c | -1, 0, 1 |
| cholesky | 70 | n | 0, 1, 3, 2, ? |
| cholesky | 71 | l | ? |
| cholesky | 72 | _ | 0, 1, 2 |
| cholesky | 75 | i | 0 |
| cholesky | 76 | j | 0 |
| connect | 147 | p | ? |
| connect | 148 | c | ? |
| digitize | 54 | v | 0, 1.5, -2 |
| digitize | 56 | s | 0, 1.5 |
| f1_score | 41 | e | "" |
| fit | 291 | alpha | 0 |
| fit | 293 | h_new | 9.999999999999998e+307 |
| forward | 261 | n | ? |
| forward | 262 | d | ? |
| forward | 263 | h | ? |
| forward | 265 | h | ? |
| frame_of | 50 | j | 0 |
| h_func | 362 | m1 | ? |
| h_value | 273 | d | ? |
| lbfgsb | 99 | rho | ? |
| lgamma | 61 | acc | 0 |
| main | 219 | mode | ? |
| main | 246 | live | ? |
| main | 275 | note | " (\{skipped} control(s) skipped)" |
| main | 416 | args | ? |
| make_key | 32 | a | -1, 0, 1 |
| mean_of | 285 | v | 0, 1.5, -2 |
| objective | 9 | a | ? |
| pow10 | 706 | out | 1 |
| pow10 | 708 | out | 10, 100, 1000, 10000, 100000 |
| quantile | 13 | n | 0, 1 |
| row_key | 106 | v | 0 |
| scale_y | 460 | n | 0, 1, 3, 2 |
| scale_y | 465 | v | 0, 1.5, -2 |
| scale_y | 470 | v | 0, 1.5, -2 |
| scale_y | 475 | v | 0, 1.5, -2 |
| softmax | 103 | x | 0, 1.5, -2 |
| solve | 162 | sol | ? |
| solve | 292 | sol | ? |
| solve | 335 | sol | ? |
| strides | 253 | _ | 0, 1, 2 |
| strides | 257 | i | ?, -1, 0, 2, 1 |
| strides | 261 | i | ?, -1, 1, 0 |
| zeros | 209 | out | ? |
| _merge | 281 | out | ? |
| argmax | 90 | best | 0 |
| argmax | 93 | best | 1 |
| bins_of | 38 | out | ? |
| cell | 19 | values | ? |
| dist_loss | 19 | z | ? |
| dist_loss | 20 | t | ? |
| dist_loss | 24 | z | ? |
| dist_loss | 25 | t | ? |
| find_cut | 156 | k | -1 |
| fit | 296 | n_iter | 0 |
| flatten | 35 | out | ? |
| flatten | 36 | row | [0], [0, 1.5, -2], [1.5, 0] |
| frame_of | 49 | df | ? |
| gp_index | 347 | n | 0, 1 |
| gradient | 210 | e | () |
| gradient | 224 | d | ? |
| h_func | 379 | eye | ? |
| h_value | 274 | m1 | ? |
| index_of | 274 | i | 0 |
| lbfgsb | 100 | nit | 0 |
| lu_solve | 280 | n | 0, 1, ? |
| matrix_exp | 8 | n | ? |
| objective | 10 | b | ? |
| objective | 11 | c | ? |
| objective | 12 | d | ? |
| quantile | 104 | n | 0, 1, ?, 3, 2 |
| repr_list | 38 | i | "", "x" |
| reshape | 39 | row | ? |
| reshape | 50 | row | ? |
| roc_curve | 89 | n | 0, 1, ? |
| series_of | 77 | v | 0, 1.5, -2 |
| slice_row | 60 | i | -1, 0, 5 |
| slice_row | 63 | i | 0, 1, 2, 3, 4, 5 |
| table_cpd | 73 | r | 0 |
| table_cpd | 74 | c | 0 |
| to_rows | 62 | out | ? |
| to_rows | 64 | row | ? |
| to_table | 650 | c | 0, 1, 2 |
| <global> | 23 | INF | 9.999999999999998e+307 |
| Cpd::clip | 165 | v | ? |
| Cpd::clip | 170 | v | ? |
| Cpd::clip | 179 | v | ? |
| MDLP::fit | 296 | v | 0 |
| Rng::new | 1464 | x | -1, 0, 1, 2, 5 |
| Rng::new | 1465 | i | 0, 1, 2, 3, 4, 5 |
| Rng::new | 1467 | x | -1, 0 |
| Tensor::add | 9 | n | ? |
| argmax | 226 | best | 0 |
| argmax | 229 | best | 1 |
| bin_counts | 35 | b | -1, 0, 1 |
| chain_data | 11 | _ | 0, 1, 2, 3, 4, 5 |
| chain_data | 13 | _ | 0, 1, 2, 3, 4 |
| cholesky | 77 | sum | 0 |
| chunk_data | 17 | k | ? |
| decompose | 231 | _ | 0, 1, 2 |
| decompose | 235 | i | ?, -1, 0, 2, 1 |
| decompose | 242 | i | ?, -1, 1, 0 |
| digitize | 53 | out | ? |
| digitize | 55 | bin | 0 |
| digitize | 58 | bin | 1 |
| edge_key | 20 | out | "" |
| factor_key | 37 | v | -1, 0, 1 |
| factor_key | 38 | k | ? |
| fitted_bn | 66 | bn | ? |
| frame_of | 52 | row | [0], [0, 1.5, -2], [1.5, 0] |
| gradient | 208 | wm | ? |
| gradient | 225 | d2 | ? |
| int_labels | 37 | v | 0, 1.5, -2 |
| integers | 16 | out | ? |
| main | 218 | native | ? |
| make_key | 31 | buf | ? |
| max_abs | 697 | acc | 0 |
| node_key | 33 | out | "" |
| objective | 185 | m | ? |
| objective | 186 | s | ? |
| objective | 191 | m | () |
| objective | 194 | h | ? |
| objective | 484 | n | 0 |
| objective | 485 | d | ? |
| objective | 493 | w | ? |
| objective | 503 | h | () |
| pack_grad | 225 | g | ? |
| quantile | 119 | lo | ? |
| quantile | 120 | hi | ? |
| repeated | 25 | out | ? |
| reshape | 37 | rows | ? |
| reshape | 48 | rows | ? |
| roc_auc | 188 | roc | ? |
| roc_curve | 104 | i | 0 |
| roc_curve | 119 | i | 0 |
| roc_frame | 335 | a | 0, 1, 2 |
| roc_frame | 336 | b | 0, 1, 2 |
| roc_frame | 340 | _ | 0, 1, 2, 3, 4 |
| sample_csv | 31 | x | ? |
| sample_csv | 32 | y | ? |
| sample_csv | 33 | z | ? |
| scale_y | 473 | std | ? |
| scale_y | 474 | out | ? |
| seed_bytes | 15 | x | -1, 0, 1, 2, 5 |
| seed_bytes | 16 | i | 0, 1, 2, 3, 4, 5 |
| seed_bytes | 18 | x | -1, 0 |
| seed_bytes | 28 | x | -1, 0, 1, 2, 5 |
| seed_bytes | 29 | i | 0, 1, 2, 3, 4, 5 |
| seed_bytes | 31 | x | -1, 0 |
| softmax | 101 | lse | ? |
| softmax | 102 | out | ? |
| strides | 252 | out | ? |
| strides | 256 | acc | 1 |
| strides | 260 | acc | ?, -1, 1, 0 |
| transpose | 322 | n | 0, 1, 3, 2, ? |
| transpose | 323 | m | 0, 1, 3, ? |
| transpose | 325 | j | 0, 1, 2 |
| transpose | 327 | i | 0, 1, 2 |
| ve_project | 66 | v | "", "x" |
| <global> | 15 | MT_N | 624 |
| <global> | 18 | MT_M | 397 |
| MDLP::fit | 293 | lo | 0 |
| MDLP::fit | 294 | hi | 0 |
| MDLP::fit | 299 | lo | 0 |
| MDLP::fit | 300 | hi | 0 |
| Rng::gumbel | 70 | u | ? |
| Tensor::sub | 22 | n | ? |
| assert_close | 3 | d | 0, 1 |
| assert_close | 5 | d | 0, 1, ? |
| assert_close | 8 | d | 0, 1 |
| assert_close | 9 | d | 0, 1 |
| build_node | 444 | n | 0, ? |
| cached_exp | 114 | e | ? |
| cached_exp | 153 | e | ? |
| dist_loss | 16 | idx | ? |
| edge_key | 151 | out | "" |
| edge_key | 186 | out | "" |
| emit | 219 | outcome | ? |
| f_score | 51 | denom | 0, 1, -1.5, 1024, 2, -0.5 |
| flatten | 37 | value | 0, 1.5, -2 |
| full_flags | 226 | i | 0, 1, 2, 3, 4 |
| full_flags | 228 | j | 0, 1, 2, 3, 4 |
| int_range | 70 | out | ? |
| iris_column | 11 | x | ? |
| lbfgsb | 96 | memory | 10 |
| lbfgsb | 97 | s_hist | ? |
| lbfgsb | 98 | y_hist | ? |
| main | 226 | checked | 0 |
| main | 229 | checked | ? |
| main | 232 | checked | ? |
| main | 235 | checked | ? |
| main | 238 | checked | ? |
| main | 259 | skipped | 0 |
| main | 266 | skipped | 1 |
| make_data | 16 | out | ? |
| node_index | 607 | i | 0 |
| objective | 184 | wm | ? |
| objective | 506 | l1 | ? |
| objective | 513 | l2 | ? |
| our_rand_r | 135 | s | () |
| our_rand_r | 137 | s | 1 |
| our_rand_r | 139 | s | ? |
| our_rand_r | 140 | s | ? |
| our_rand_r | 141 | s | ? |
| pack_grad | 231 | gb | ? |
| parse_int | 25 | acc | 0 |
| quantile | 118 | pos | ? |
| quantile | 17 | last | ? |
| read_csv | 75 | text | ? |
| reshape_wa | 146 | w | () |
| reshape_wa | 147 | a | ? |
| scale_y | 468 | mean | ? |
| series_of | 76 | out | ? |
| slice_copy | 161 | i | 0, 1, 2, 3, 4 |
| slice_ints | 152 | i | -1, 0 |
| slice_rows | 431 | i | ?, -1, 0 |
| slice_rows | 434 | i | ?, 0 |
| slice_row | 59 | out | ? |
| solve | 331 | best_x | [] |
| solve | 332 | best_f | ? |
| solve | 339 | best_f | ? |
| solve | 340 | best_x | ? |
| to_doubles | 128 | v | -1, 0, 1 |
| to_float32 | 518 | r | ? |
| to_float32 | 519 | v | 0, 1.5, -2 |
| to_table | 648 | row | [0] |
| ve_size | 30 | total | 1 |
| ve_size | 32 | total | -1, 0 |
| verify_text | 21 | n | ? |
| Cpd::clip | 162 | out | ? |
| Graph::leaf | 64 | id | ? |
| Rng::normal | 49 | u1 | ? |
| Rng::normal | 50 | u2 | ? |
| Table::rows | 134 | n | ? |
| Tensor::abs | 205 | n | ? |
| Tensor::abs | 211 | a | ? |
| Tensor::exp | 449 | n | ? |
| Tensor::exp | 455 | e | ? |
| Tensor::log | 468 | n | ? |
| Tensor::log | 474 | a | ? |
| array_split | 524 | n | 0, 1 |
| array_split | 529 | i | 0, 1, 2, 3, 4 |
| array_split | 532 | j | 0 |
| assert_close | 10 | d | 0, 1 |
| ... | ... | ... | (truncated at 300 rows) |

### 6.2 Function-level range union (L1)

| Function | Variable | Min | Max | Samples | Observed values | First site |
| --- | --- | --- | --- | --- | --- | --- |
| fit | h | 9.999999999999998e+307 | 9.999999999999998e+307 | 8 | 9.999999999999998e+307 | src/nonlinear_notears/notears.mbt:292:3 |
| sum | x | -2 | 1.5 | 12 | 0, 1.5, -2 | src/util/util.mbt:49:3-51:4 |
| join | i | 0 | 0 | 4 | 0 | src/nonlinear_notears/notears.mbt:878:3-883:4 |
| pow2 | _ | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/ebaybbn/bbn.mbt:566:3-568:4 |
| dot | acc | 0 | 0 | 200 | 0 | src/optim/lbfgsb.mbt:228:3 |
| fit | rho | 1 | 1 | 8 | 1 | src/nonlinear_notears/notears.mbt:290:3 |
| learn | n | 0 | 0 | 24 | 0 | src/nonlinear_notears/notears.mbt:370:3 |
| pow10 | _ | 0 | 4 | 17 | 0, 1, 2, 3, 4 | src/ebaybbn/ebaybbn_test.mbt:707:3-709:4 |
| slice | i | -1 | 5 | 21 | -1, 0, 1, 2, 3, 4, 5 | src/dynotears/dynotears_test.mbt:45:3 |
| solve | n | 0 | 0 | 8 | 0 | src/dynotears/dynotears.mbt:279:3 |
| sum | acc | -0.5 | 1.5 | 19 | 0, 1.5, -0.5 | src/util/util.mbt:48:3 |
| argmax | i | 1 | 2 | 3 | 1, 2 | src/disttype/math.mbt:91:3-95:4 |
| auc | area | 0 | 0 | 12 | 0 | src/evaluation/metrics.mbt:176:3 |
| lbfgsb | n | 0 | 0 | 8 | 0 | src/optim/lbfgsb.mbt:88:3 |
| lgamma | i | 2 | 2 | 1 | 2 | src/disttype/math.mbt:62:5 |
| log1p | x2 | 0 | 1048576 | 8 | 0, 1, 2.25, 1048576 | src/autodiff/ops.mbt:440:5 |
| pow2 | out | 1 | 32 | 15 | 1, 2, 4, 8, 16, 32 | src/ebaybbn/bbn.mbt:565:3 |
| auc | <ret> | 0 | 0 | 8 | 0 | src/evaluation/metrics.mbt:175:5-181:2 |
| bins_of | v | -2 | 1.5 | 6 | 0, 1.5, -2 | src/discretiser/discretiser_strategy_test.mbt:39:3-41:4 |
| dot | <ret> | 0 | 0 | 7 | 0 | src/optim/lbfgsb.mbt:227:5-233:2 |
| fit | alpha | 0 | 0 | 8 | 0 | src/nonlinear_notears/notears.mbt:291:3 |
| fit | h_new | 9.999999999999998e+307 | 9.999999999999998e+307 | 8 | 9.999999999999998e+307 | src/nonlinear_notears/notears.mbt:293:3 |
| inf | <ret> | Infinity | Infinity | 1 | Infinity | src/notears/notears_test.mbt:186:1-188:2 |
| mean_of | v | -2 | 1.5 | 6 | 0, 1.5, -2 | src/evaluation/metrics.mbt:285:3-287:4 |
| pow10 | out | 1 | 100000 | 30 | 1, 10, 100, 1000, 10000, 100000 | src/ebaybbn/ebaybbn_test.mbt:706:3 |
| row_key | v | 0 | 0 | 8 | 0 | src/discretiser/data_utils.mbt:106:3-109:4 |
| run | <ret> | 0 | 2 | 4 | 2, 0 | src/cli/run.mbt:17:5-46:2 |
| scale_y | n | 0 | 3 | 4 | 0, 1, 3, 2 | src/datagen/kernel.mbt:460:3 |
| scale_y | v | -2 | 1.5 | 18 | 0, 1.5, -2 | src/datagen/kernel.mbt:465:3-467:4 |
| softmax | x | -2 | 1.5 | 6 | 0, 1.5, -2 | src/disttype/math.mbt:103:3-105:4 |
| strides | _ | 0 | 2 | 6 | 0, 1, 2 | src/estimator/cpd.mbt:253:3-255:4 |
| strides | i | -1 | 2 | 10 | -1, 0, 2, 1 | src/estimator/cpd.mbt:257:3 |
| sum | <ret> | -0.5 | 1.5 | 4 | 0, -0.5, 1.5 | src/util/util.mbt:47:5-53:2 |
| to_rows | i | 0 | 2 | 5 | 0, 1, 2 | src/discretiser/discretiser_strategy.mbt:63:3-69:4 |
| to_rows | j | 0 | 2 | 10 | 0, 1, 2 | src/discretiser/discretiser_strategy.mbt:65:5-67:6 |
| u32 | <ret> | -1 | 5 | 10 | -1, 0, 1, 2, 5 | src/dtree/random.mbt:36:1-38:2 |
| ve_size | c | -1 | 1 | 6 | -1, 0, 1 | src/network/prediction.mbt:31:3-33:4 |
| Rng::new | i | 0 | 7 | 40 | 0, 1, 2, 3, 4, 5, 6, 7 | src/ebaybbn/bbn.mbt:1465:3-1468:4 |
| Rng::new | x | -1 | 5 | 45 | -1, 0, 1, 2, 5 | src/ebaybbn/bbn.mbt:1464:3 |
| cholesky | _ | 0 | 2 | 24 | 0, 1, 2 | src/datagen/kernel.mbt:72:3-74:4 |
| cholesky | i | 0 | 0 | 12 | 0 | src/datagen/kernel.mbt:75:3-90:4 |
| cholesky | j | 0 | 0 | 12 | 0 | src/datagen/kernel.mbt:76:5-89:6 |
| cholesky | n | 0 | 3 | 16 | 0, 1, 3, 2 | src/datagen/kernel.mbt:70:3 |
| digitize | s | 0 | 1.5 | 8 | 0, 1.5 | src/discretiser/numpy.mbt:56:5-62:6 |
| digitize | v | -2 | 1.5 | 2574 | 0, 1.5, -2 | src/discretiser/numpy.mbt:54:3-64:4 |
| find_cut | k | -1 | -1 | 8 | -1 | src/mdlp/mdlp.mbt:156:3 |
| fit | n_iter | 0 | 0 | 8 | 0 | src/nonlinear_notears/notears.mbt:296:3 |
| frame_of | j | 0 | 0 | 4 | 0 | src/dagsklearn/dagsklearn_test.mbt:50:3-56:4 |
| gp_index | n | 0 | 1 | 8 | 0, 1 | src/datagen/kernel.mbt:347:3 |
| index_of | i | 0 | 0 | 3 | 0 | src/dagsklearn/dagsklearn.mbt:274:3-278:4 |
| lbfgsb | nit | 0 | 0 | 8 | 0 | src/optim/lbfgsb.mbt:100:3 |
| lgamma | acc | 0 | 0 | 1 | 0 | src/disttype/math.mbt:61:5 |
| lu_solve | n | 0 | 1 | 8 | 0, 1 | src/datagen/kernel.mbt:280:3 |
| make_key | a | -1 | 1 | 6 | -1, 0, 1 | src/ebaybbn/utils.mbt:32:3-34:4 |
| mean | <ret> | 0 | 0 | 1 | 0 | src/util/util.mbt:56:5-61:2 |
| pow2 | <ret> | 1 | 32 | 5 | 1, 2, 4, 32 | src/ebaybbn/bbn.mbt:564:1-570:2 |
| quantile | n | 0 | 3 | 222 | 0, 1, 3, 2 | src/datagen/core.mbt:104:3 |
| to_table | c | 0 | 2 | 6 | 0, 1, 2 | src/datagen/core.mbt:650:5-652:6 |
| MDLP::fit | v | 0 | 0 | 912 | 0 | src/mdlp/mdlp.mbt:296:7 |
| argmax | best | 0 | 1 | 18 | 0, 1 | src/network/prediction.mbt:226:3 |
| decompose | _ | 0 | 2 | 12 | 0, 1, 2 | src/estimator/cpd.mbt:231:3-233:4 |
| decompose | i | -1 | 2 | 20 | -1, 0, 2, 1 | src/estimator/cpd.mbt:235:3 |
| max_abs | acc | 0 | 0 | 1 | 0 | src/datagen/wrappers.mbt:697:3 |
| objective | n | 0 | 0 | 8 | 0 | src/nonlinear_notears/core.mbt:484:3 |
| pow10 | <ret> | 1 | 100000 | 5 | 1, 10, 100, 100000 | src/ebaybbn/ebaybbn_test.mbt:705:1-711:2 |
| roc_curve | i | 0 | 0 | 8 | 0 | src/evaluation/metrics.mbt:104:3-107:4 |
| roc_curve | n | 0 | 1 | 8 | 0, 1 | src/evaluation/metrics.mbt:89:3 |
| roc_frame | _ | 0 | 4 | 54 | 0, 1, 2, 3, 4 | cmd/verify/main.mbt:340:7-344:8 |
| roc_frame | a | 0 | 2 | 6 | 0, 1, 2 | cmd/verify/main.mbt:335:3-346:4 |
| roc_frame | b | 0 | 2 | 18 | 0, 1, 2 | cmd/verify/main.mbt:336:5-345:6 |
| series_of | v | -2 | 1.5 | 12 | 0, 1.5, -2 | src/dagsklearn/dagsklearn_test.mbt:77:3-79:4 |
| slice_row | i | -1 | 10 | 45 | -1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 | src/dynotears/dynotears_test.mbt:60:3 |
| strides | acc | -1 | 1 | 36 | 1, -1, 0 | src/estimator/cpd.mbt:256:3 |
| table_cpd | c | 0 | 0 | 4 | 0 | src/estimator/em_test.mbt:74:5-76:6 |
| table_cpd | r | 0 | 0 | 4 | 0 | src/estimator/em_test.mbt:73:3-77:4 |
| transpose | i | 0 | 2 | 10 | 0, 1, 2 | src/datagen/kernel.mbt:327:5-329:6 |
| transpose | j | 0 | 2 | 5 | 0, 1, 2 | src/datagen/kernel.mbt:325:3-331:4 |
| transpose | m | 0 | 3 | 4 | 0, 1, 3 | src/datagen/kernel.mbt:323:3 |
| transpose | n | 0 | 3 | 4 | 0, 1, 3, 2 | src/datagen/kernel.mbt:322:3 |
| MDLP::fit | hi | 0 | 0 | 924 | 0 | src/mdlp/mdlp.mbt:294:5 |
| MDLP::fit | lo | 0 | 0 | 924 | 0 | src/mdlp/mdlp.mbt:293:5 |
| argmax | <ret> | 0 | 1 | 8 | 0, 1 | src/network/prediction.mbt:225:1-233:2 |
| bin_counts | b | -1 | 1 | 6 | -1, 0, 1 | src/discretiser/discretiser_test.mbt:35:3-40:4 |
| build_node | n | 0 | 0 | 8 | 0 | src/dtree/decision_tree.mbt:444:3 |
| chain_data | _ | 0 | 49 | 819 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/inference/fixtures.mbt:11:3-19:4 |
| cholesky | sum | 0 | 0 | 12 | 0 | src/datagen/kernel.mbt:77:7 |
| digitize | bin | 0 | 1 | 2578 | 0, 1 | src/discretiser/numpy.mbt:55:5 |
| factor_key | v | -1 | 1 | 12 | -1, 0, 1 | src/ebaybbn/bbn.mbt:37:3-42:4 |
| full_flags | i | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/datagen/core.mbt:226:3-232:4 |
| full_flags | j | 0 | 4 | 30 | 0, 1, 2, 3, 4 | src/datagen/core.mbt:228:5-230:6 |
| int_labels | v | -2 | 1.5 | 24 | 0, 1.5, -2 | src/discretiser/discretiser_strategy.mbt:37:3-39:4 |
| lgamma | <ret> | 0 | 0 | 3 | 0 | src/disttype/math.mbt:55:5-70:2 |
| main | checked | 0 | 0 | 1 | 0 | qa/memsafety/cmd/main/main.mbt:226:3 |
| main | skipped | 0 | 1 | 2 | 0, 1 | qa/memsafety/cmd/main/main.mbt:259:3 |
| n_cols | <ret> | 0 | 0 | 4 | 0 | src/disttype/base.mbt:251:5-256:2 |
| n_rows | <ret> | 0 | 3 | 4 | 0, 1, 3, 2 | src/disttype/base.mbt:259:5-261:2 |
| node_index | i | 0 | 0 | 4 | 0 | src/nonlinear_notears/notears.mbt:607:3-611:4 |
| our_rand_r | s | 1 | 1 | 530 | 1 | src/dtree/random.mbt:137:5 |
| seed_bytes | i | 0 | 7 | 120 | 0, 1, 2, 3, 4, 5, 6, 7 | src/datagen/rng.mbt:29:3-32:4 |
| seed_bytes | x | -1 | 5 | 135 | -1, 0, 1, 2, 5 | src/datagen/rng.mbt:28:3 |
| slice_copy | i | 0 | 4 | 9 | 0, 1, 2, 3, 4 | src/nonlinear_notears/core.mbt:161:3-163:4 |
| slice_ints | i | -1 | 0 | 4 | -1, 0 | src/nonlinear_notears/core.mbt:152:3-154:4 |
| slice_rows | i | -1 | 0 | 12 | -1, 0 | src/transformers/transformers.mbt:431:3 |
| to_doubles | v | -1 | 1 | 6 | -1, 0, 1 | src/evaluation/evaluation.mbt:128:3-130:4 |
| to_float32 | v | -2 | 1.5 | 11 | 0, 1.5, -2 | src/dtree/decision_tree.mbt:519:5-521:6 |
| array_split | i | 0 | 4 | 9 | 0, 1, 2, 3, 4 | src/datagen/kernel.mbt:529:3-537:4 |
| array_split | j | 0 | 0 | 1 | 0 | src/datagen/kernel.mbt:532:5-534:6 |
| array_split | n | 0 | 1 | 8 | 0, 1 | src/datagen/kernel.mbt:524:3 |
| check_input | t | -1 | -1 | 4 | -1 | src/transformers/transformers.mbt:329:3-358:4 |
| concat_rows | v | -2 | 1.5 | 11 | 0, 1.5, -2 | src/datagen/kernel.mbt:545:5-547:6 |
| f_score | denom | -1.5 | 1025 | 8 | 0, 1, -1.5, 1024, 2, -0.5, 1025 | src/evaluation/metrics.mbt:51:3 |
| fit | converged | 0 | 0 | 8 | false | src/nonlinear_notears/notears.mbt:295:3 |
| flatten | value | -2 | 1.5 | 33 | 0, 1.5, -2 | src/network/network_test.mbt:37:5-39:6 |
| gram_matrix | d | 0 | 3 | 12 | 0, 1, 3 | src/nonlinear_notears/core.mbt:426:3 |
| gram_matrix | i | 0 | 2 | 5 | 0, 1, 2 | src/nonlinear_notears/core.mbt:428:3-436:4 |
| gram_matrix | j | 0 | 2 | 11 | 0, 1, 2 | src/nonlinear_notears/core.mbt:429:5-435:6 |
| gram_matrix | k | 0 | 2 | 22 | 0, 1, 2 | src/nonlinear_notears/core.mbt:431:7-433:8 |
| gram_matrix | n | 0 | 3 | 12 | 0, 1, 3, 2 | src/nonlinear_notears/core.mbt:425:3 |
| lbfgsb | memory | 10 | 10 | 8 | 10 | src/optim/lbfgsb.mbt:96:3 |
| main | failures | 0 | 0 | 1 | 0 | qa/memsafety/cmd/main/main.mbt:225:3 |
| max_abs | <ret> | 0 | 0 | 1 | 0 | src/datagen/wrappers.mbt:696:1-707:2 |
| mean_of | <ret> | 0 | 0 | 1 | 0 | src/evaluation/metrics.mbt:280:1-289:2 |
| mean_of | total | -0.5 | 1.5 | 9 | 0, 1.5, -0.5 | src/evaluation/metrics.mbt:284:3 |
| parse_float | k | -1 | 4 | 29 | -1, 0, 1, 2, 3, 4 | src/io/csv.mbt:293:5 |
| parse_int | acc | 0 | 0 | 8 | 0 | src/cvm/cvm_test.mbt:25:3 |
| reshape_wa | d2 | 0 | 1 | 8 | 1, 0 | src/dynotears/dynotears.mbt:145:3 |
| roc_curve | acc | 0 | 0 | 12 | 0 | src/evaluation/metrics.mbt:118:3 |
| row_key | value | 0 | 0 | 8 | 0 | src/discretiser/data_utils.mbt:107:5 |
| same_vector | i | 0 | 0 | 1 | 0 | src/nonlinear_notears/notears.mbt:122:3-126:4 |
| scale_y | total | -0.5 | 1.5 | 9 | 0, 1.5, -0.5 | src/datagen/kernel.mbt:464:3 |
| select_rows | i | -1 | 1 | 12 | -1, 0, 1 | src/datagen/kernel.mbt:513:3-515:4 |
| test_random | _ | 0 | 332 | 333 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/evaluation/evaluation_test.mbt:151:7-156:8 |
| test_random | a | 0 | 0 | 1 | 0 | src/evaluation/evaluation_test.mbt:149:3-158:4 |
| test_random | b | 0 | 0 | 1 | 0 | src/evaluation/evaluation_test.mbt:150:5-157:6 |
| ve_size | <ret> | -1 | 1 | 4 | 1, -1, 0 | src/network/prediction.mbt:29:1-35:2 |
| ve_size | total | -1 | 1 | 16 | 1, -1, 0 | src/network/prediction.mbt:30:3 |
| MDLP::bin_of | c | 0 | 0 | 4 | 0 | src/mdlp/mdlp.mbt:330:3-336:4 |
| Rng::int | <ret> | 0 | 0 | 2 | 0 | src/ebaybbn/bbn.mbt:1482:5-1487:2 |
| assert_close | d | 0 | 1 | 128 | 0, 1 | src/io/io_test.mbt:5:3 |
| build_bounds | _ | 0 | 1 | 16 | 0, 1 | src/dynotears/dynotears.mbt:313:3-323:4 |
| build_node | sum | 0 | 0 | 18 | 0 | src/dtree/decision_tree.mbt:462:5 |
| card_product | c | -1 | 1 | 6 | -1, 0, 1 | src/estimator/cpd.mbt:40:3-42:4 |
| column_index | i | 0 | 0 | 4 | 0 | src/nonlinear_notears/notears.mbt:551:3-555:4 |
| column_stats | n | 0 | 3 | 4 | 0, 1, 3, 2 | src/dagsklearn/dagsklearn.mbt:297:3 |
| column_stats | v | -2 | 1.5 | 12 | 0, 1.5, -2 | src/dagsklearn/dagsklearn.mbt:302:3-304:4 |
| decompose | card | -1 | 1 | 12 | -1, 1, 0 | src/estimator/cpd.mbt:237:5 |
| decompose | rest | -1 | 0 | 45 | 0, -1 | src/estimator/cpd.mbt:234:3 |
| dispatch | <ret> | 0 | 0 | 1 | 0 | src/cli/run.mbt:113:1-143:2 |
| eigen_factor | n | 0 | 3 | 16 | 0, 1, 3, 2 | src/datagen/kernel.mbt:217:3 |
| find_cut | <ret> | -1 | -1 | 8 | -1 | src/mdlp/mdlp.mbt:148:1-176:2 |
| index_of | <ret> | -1 | 0 | 28 | -1, 0 | src/cpd/pgmpy_utils.mbt:195:1-202:2 |
| iris_columns | j | -1 | 1 | 6 | -1, 0, 1 | src/discretiser/discretiser_strategy_test.mbt:16:3-18:4 |
| kernel_value | d | -1.5 | 1.5 | 30 | 0, -1.5, 1.5 | src/datagen/kernel.mbt:53:9 |
| kernel_value | i | 0 | 2 | 74 | 0, 1, 2 | src/datagen/kernel.mbt:52:7-55:8 |
| lbfgsb | success | 0 | 0 | 8 | false | src/optim/lbfgsb.mbt:101:3 |
| lu_decompose | i | 1 | 2 | 4 | 1, 2 | src/datagen/kernel.mbt:247:5-252:6 |
| lu_decompose | k | 0 | 2 | 6 | 0, 1, 2 | src/datagen/kernel.mbt:244:3-271:4 |
| lu_decompose | n | 0 | 3 | 4 | 0, 1, 3, 2 | src/datagen/kernel.mbt:238:3 |
| lu_decompose | p | 0 | 2 | 10 | 0, 1, 2 | src/datagen/kernel.mbt:245:5 |
| mdlp_bins_of | v | -2 | 1.5 | 6 | 0, 1.5, -2 | src/discretiser/discretiser_mdlp_test.mbt:45:3-47:4 |
| midpoint_dot | k | -1 | -1 | 256 | -1 | src/linalg/matrix.mbt:116:5 |
| midpoint_dot | n | 0 | 1 | 8 | 0, 1 | src/linalg/matrix.mbt:111:3 |
| potential_at | v | -1 | 1 | 6 | -1, 0, 1 | src/ebaybbn/ebaybbn_test.mbt:240:3-242:4 |
| prepare_data | d | 1 | 1 | 2 | 1 | src/dynotears/dynotears.mbt:556:3 |
| prepare_data | p | 1 | 1 | 2 | 1 | src/dynotears/dynotears.mbt:563:3 |
| quantile | <ret> | 0 | 0 | 12 | 0 | src/datagen/core.mbt:103:1-126:2 |
| reshape | n_rows | -1 | 1 | 12 | 0, -1, 1 | src/mdlp/iris_ground_truth_test.mbt:36:3 |
| solve | restarts | 0 | 0 | 8 | 0 | src/notears/notears.mbt:333:3 |
| state_counts | k | -1 | 0 | 32 | -1, 0 | src/cpd/estimators.mbt:63:3 |
| to_rows | n_rows | 0 | 3 | 12 | 0, 1, 3 | src/discretiser/discretiser_strategy.mbt:61:3 |
| unique_edges | e | -1 | 1 | 6 | -1, 0, 1 | src/disttype/dist_type_test.mbt:328:3-332:4 |
| ve_index | <ret> | 0 | 0 | 7 | 0 | src/network/prediction.mbt:38:1-46:2 |
| ve_index | index | -1 | 0 | 253 | 0, -1 | src/network/prediction.mbt:39:3 |
| ve_sum_out | pos | 0 | 0 | 4 | 0 | src/network/prediction.mbt:97:3 |
| zeros_matrix | _ | 0 | 0 | 4 | 0 | src/datagen/core.mbt:96:3-98:4 |
| Table::assign | n | 0 | 3 | 8 | 0, 1, 3, 2 | src/estimator/table.mbt:86:3 |
| Tensor::sum | acc | 0 | 0 | 1 | 0 | src/autodiff/ops.mbt:249:3 |
| chain_data | seed | -1073729480 | 12345 | 685 | 12345, -1073729480, -1073729479 | src/inference/fixtures.mbt:10:3 |
| cmd_infer | <ret> | 1 | 1 | 1 | 1 | src/cli/commands.mbt:51:1-167:2 |
| cmd_learn | <ret> | 2 | 2 | 1 | 2 | src/cli/commands.mbt:2:1-48:2 |
| core_mean | <ret> | 0 | 0 | 4 | 0 | src/datagen/core_test.mbt:41:1-50:2 |
| count_entries | n | 0 | 0 | 1 | 0 | src/ebaybbn/bbn.mbt:77:3 |
| decode_column | i | 0 | 498 | 665 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/estimator/fixtures.mbt:24:3-33:4 |
| feature_index | i | 0 | 0 | 4 | 0 | src/dagsklearn/dagsklearn_test.mbt:100:3-104:4 |
| find_cut | length | 0 | 1 | 8 | 0, 1 | src/mdlp/mdlp.mbt:154:3 |
| gram_matrix | acc | -3 | 4 | 25 | 0, 2.25, -3, 4 | src/nonlinear_notears/core.mbt:430:7 |
| has_child | <ret> | 0 | 0 | 8 | false | src/inference/inference.mbt:409:1-421:2 |
| identity_flat | i | 0 | 4 | 17 | 0, 1, 2, 3, 4 | src/nonlinear_notears/core.mbt:403:3-405:4 |
| index_of_name | i | 0 | 0 | 4 | 0 | src/dagsklearn/dagsklearn.mbt:284:3-288:4 |
| int_series_of | v | -1 | 1 | 12 | -1, 0, 1 | src/dagsklearn/dagsklearn_test.mbt:86:3-88:4 |
| intra_matrix | d2 | 0 | 25 | 24 | 1, 0, 4, 25 | src/dynotears/dynotears.mbt:124:3 |
| is_finite | <ret> | 1 | 1 | 4 | true | src/optim/lbfgsb.mbt:213:5-215:2 |
| is_sorted | <ret> | 0 | 1 | 4 | true, false | src/discretiser/discretiser.mbt:84:1-91:2 |
| lasso_matrix | d2 | 0 | 25 | 32 | 1, 0, 4, 25 | src/notears/notears.mbt:278:3 |
| learn_weights | d | 0 | 0 | 8 | 0 | src/notears/notears.mbt:366:3 |
| learn_weights | h | 9.999999999999998e+307 | 9.999999999999998e+307 | 8 | 9.999999999999998e+307 | src/notears/notears.mbt:374:3 |
| learn_weights | n | 0 | 0 | 8 | 0 | src/notears/notears.mbt:365:3 |
| least_squares | s | 0 | 0 | 120 | 0 | src/linalg/linalg.mbt:163:5 |
| node_parts | seen | 0 | 0 | 4 | false | src/dynotears/dynotears_test.mbt:73:3 |
| numeric_frame | n | 60 | 60 | 3 | 60 | cmd/verify/main.mbt:45:3 |
| objective | trace | 0 | 0 | 16 | 0 | src/notears/notears.mbt:187:3 |
| parse_int | <ret> | 0 | 0 | 4 | 0 | src/cvm/cvm_test.mbt:24:1-32:2 |
| reshape_wa | plus | 0 | 2 | 256 | 2, 0 | src/dynotears/dynotears.mbt:149:5 |
| single_column | v | 0 | 0 | 1 | 0 | src/discretiser/discretiser_strategy.mbt:52:3-54:4 |
| sorted_unique | v | -2 | 1.5 | 6 | 0, 1.5, -2 | src/dtree/decision_tree_tools.mbt:47:3-51:4 |
| unique_labels | v | -1 | 1 | 16 | -1, 0, 1 | src/evaluation/metrics.mbt:68:3-70:4 |
| unique_sorted | x | -2 | 1.5 | 6 | 0, 1.5, -2 | src/disttype/math.mbt:122:3-126:4 |
| ve_assignment | c | -1 | -1 | 3 | -1 | src/network/prediction.mbt:52:3-55:4 |
| ve_index | stride | -1 | 1 | 317 | 1, -1 | src/network/prediction.mbt:40:3 |
| wrappers_corr | i | 0 | 0 | 4 | 0 | src/datagen/wrappers_test.mbt:121:3-127:4 |
| Bound::clamp | out | -1.5 | 1024 | 4 | 0, 1, -1.5, 1024 | src/optim/lbfgsb.mbt:32:3 |
| MDLP::bin_of | bin | 0 | 1 | 10 | 0, 1 | src/mdlp/mdlp.mbt:329:3 |
| Table::max | <ret> | 0 | 0 | 4 | 0 | src/datagen/table.mbt:144:5-160:2 |
| Table::min | <ret> | 0 | 0 | 4 | 0 | src/datagen/table.mbt:125:5-141:2 |
| Tensor::mean | acc | 0 | 0 | 1 | 0 | src/autodiff/ops.mbt:263:3 |
| acyclic_start | d2 | 0 | 25 | 8 | 1, 0, 4, 25 | src/dynotears/dynotears.mbt:365:3 |
| array_split | base | -1 | 1 | 6 | 0, -1, 1 | src/datagen/kernel.mbt:525:3 |
| array_split | size | 0 | 1 | 9 | 0, 1 | src/datagen/kernel.mbt:530:5 |
| chain_data | value | 0 | 0 | 682 | 0 | src/inference/fixtures.mbt:15:7 |
| column_stats | acc | 0 | 0 | 3 | 0 | src/dagsklearn/dagsklearn.mbt:306:3 |
| column_stats | sum | -0.5 | 1.5 | 9 | 0, 1.5, -0.5 | src/dagsklearn/dagsklearn.mbt:301:3 |
| contains_value | v | -1 | 0 | 3 | -1, 0 | src/network/network_test.mbt:25:3-29:4 |
| f1_score | correct | 0 | 1 | 12 | 0, 1 | src/nonlinear_notears/notears_test.mbt:40:3 |
| is_command | <ret> | 0 | 0 | 4 | false | src/cli/run.mbt:76:1-83:2 |
| join_names | first | 1 | 1 | 5 | true | src/inference/inference.mbt:64:3 |
| kernel_value | dot | 0 | 6.25 | 58 | 0, 2.25, 6.25 | src/datagen/kernel.mbt:59:7 |
| lanczos_lgamma | i | 1 | 8 | 40 | 1, 2, 3, 4, 5, 6, 7, 8 | src/disttype/math.mbt:81:3-83:4 |
| lanczos_lgamma | t | 5 | 1030.5 | 5 | 1030.5, 6.5, 7.5, 5 | src/disttype/math.mbt:84:3 |
| lanczos_lgamma | x | 0.9999999999998099 | 0.9999999999998099 | 5 | 0.9999999999998099 | src/disttype/math.mbt:80:3 |
| learn_weights | d2 | 0 | 0 | 8 | 0 | src/notears/notears.mbt:367:3 |
| matrix_solve | piv | 0 | 1 | 260 | 0, 1 | src/linalg/linalg.mbt:106:5 |
| name_index | <ret> | -1 | 0 | 8 | -1, 0 | src/estimator/cpd.mbt:56:1-63:2 |
| node_index | <ret> | -1 | 0 | 12 | 0, -1 | src/ebaybbn/ebaybbn_test.mbt:208:1-215:2 |
| pack_grad | offset | 0 | 0 | 9 | 0 | src/nonlinear_notears/core.mbt:224:3 |
| percentile | <ret> | 0 | 0 | 4 | 0 | src/discretiser/numpy.mbt:42:5-44:2 |
| push_cut_point | c | 0 | 1.5 | 3 | 0, 1.5 | src/mdlp/mdlp.mbt:277:3-281:4 |
| reshape_wa | minus | 0 | 3 | 256 | 3, 0 | src/dynotears/dynotears.mbt:150:5 |
| sample_csv | index | 0 | 60 | 61 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/cli/cli_test.mbt:29:3 |
| sample_poisson | _ | 0 | 0 | 3 | 0 | src/datagen/core.mbt:473:3-476:4 |
| sample_poisson | i | 0 | 0 | 133 | 0 | src/datagen/core.mbt:466:3-470:4 |
| sample_poisson | n | 0 | 1 | 8 | 0, 1 | src/datagen/core.mbt:463:3 |
| sample_poisson | v | 0 | 0 | 3 | 0 | src/datagen/core.mbt:467:5 |
| scale_y | variance | 0 | 0 | 3 | 0 | src/datagen/kernel.mbt:469:3 |
| test_incorrect | _ | 0 | 664 | 665 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/evaluation/evaluation_test.mbt:81:7-85:8 |
| test_incorrect | a | 0 | 0 | 1 | 0 | src/evaluation/evaluation_test.mbt:79:3-87:4 |
| test_incorrect | b | 0 | 0 | 1 | 0 | src/evaluation/evaluation_test.mbt:80:5-86:6 |
| train_accurate | _ | 0 | 664 | 3325 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/evaluation/evaluation_test.mbt:115:7-119:8 |
| train_accurate | a | 0 | 0 | 5 | 0 | src/evaluation/evaluation_test.mbt:108:3-121:4 |
| train_accurate | b | 0 | 0 | 5 | 0 | src/evaluation/evaluation_test.mbt:109:5-120:6 |
| triangulate | best | -1 | -1 | 6 | -1 | src/ebaybbn/bbn.mbt:887:5 |
| unique_classes | v | -1 | 1 | 18 | -1, 0, 1 | src/dtree/decision_tree.mbt:530:3-534:4 |
| value_contains | v | -1 | 0 | 3 | -1, 0 | src/ebaybbn/bbn.mbt:1434:3-1438:4 |
| wrappers_corr | da | 0 | 0 | 4 | 0 | src/datagen/wrappers_test.mbt:122:5 |
| wrappers_corr | db | 0 | 1.5 | 3 | 0, 1.5 | src/datagen/wrappers_test.mbt:123:5 |
| Matrix::trace | acc | 0 | 0 | 1 | 0 | src/linalg/matrix.mbt:189:3 |
| Table::mean | <ret> | 0 | 0 | 4 | 0 | src/datagen/table.mbt:108:5-122:2 |
| array_split | extra | 0 | 0 | 6 | 0 | src/datagen/kernel.mbt:526:3 |
| array_split | start | 0 | 1 | 17 | 0, 1 | src/datagen/kernel.mbt:528:3 |
| assert_close | diff | 0 | 1 | 32 | 0, 1 | src/notears/notears_test.mbt:165:3 |
| check_input | first | -1 | -1 | 4 | -1 | src/transformers/transformers.mbt:328:3 |
| contains_origin | o | -1 | 0 | 3 | -1, 0 | src/graph/structure_model.mbt:44:3-48:4 |
| core_test_graph | n | 0 | 4 | 5 | 0, 1, 2, 3, 4 | src/datagen/core_test.mbt:12:3-19:4 |
| cpd_product | total | 1 | 1 | 5 | 1 | src/cpd/pgmpy_utils.mbt:145:3 |
| domain_contains | v | -1 | 0 | 3 | -1, 0 | src/ebaybbn/bbn.mbt:1359:3-1363:4 |
| factor_product | ai | 0 | 0 | 26 | 0 | src/estimator/cpd.mbt:302:5 |
| factor_product | bi | 0 | 0 | 24 | 0 | src/estimator/cpd.mbt:306:5 |
| find_best_split | n | 0 | 1 | 8 | 0, 1 | src/dtree/decision_tree.mbt:334:3 |
| find_sepset | <ret> | -1 | -1 | 8 | -1 | src/ebaybbn/bbn.mbt:736:5-743:2 |
| frame_of_column | v | -2 | 1.5 | 12 | 0, 1.5, -2 | src/dagsklearn/dagsklearn_test.mbt:67:3-69:4 |
| lanczos_lgamma | zz | -2.5 | 1023 | 5 | 1023, -1, 0, -2.5 | src/disttype/math.mbt:79:3 |
| lasso_gradient | d2 | 1 | 1 | 8 | 1 | src/notears/notears.mbt:260:3 |
| learn_weights | rho | 1 | 1 | 8 | 1 | src/notears/notears.mbt:372:3 |
| mt19937_next | mag0 | 0 | 0 | 74 | 0 | src/dtree/random.mbt:60:5 |
| mt19937_next | mag1 | -1727483681 | -1727483681 | 74 | -1727483681 | src/dtree/random.mbt:61:5 |
| next_random | <ret> | -1 | 449 | 5 | -1, 74, 149, 224, 449 | src/cli/commands.mbt:351:1-353:2 |
| parse_float | first | -1 | -1 | 8 | -1 | src/io/csv.mbt:286:3 |
| same_labels | <ret> | 0 | 1 | 8 | true, false | src/network/network.mbt:414:1-424:2 |
| same_vector | <ret> | 0 | 1 | 24 | true, false | src/notears/notears.mbt:134:1-144:2 |
| select_columns | ix | -1 | 1 | 12 | -1, 0, 1 | src/datagen/kernel.mbt:560:5-562:6 |
| state_index | <ret> | -1 | 0 | 4 | -1, 0 | src/network/network.mbt:259:1-269:2 |
| symmetric_eigen | _ | 0 | 0 | 29 | 0 | src/linalg/linalg.mbt:184:3-231:4 |
| symmetric_eigen | i | 0 | 2 | 12 | 0, 1, 2 | src/datagen/kernel.mbt:157:3-161:4 |
| symmetric_eigen | n | 0 | 3 | 4 | 0, 1, 3, 2 | src/datagen/kernel.mbt:151:3 |
| symmetric_eigen | p | 0 | 2 | 11283 | 0, 1, 2 | src/linalg/linalg.mbt:186:5 |
| symmetric_eigen | q | 1 | 2 | 11279 | 1, 2 | src/linalg/linalg.mbt:187:5 |
| to_rows | n_columns | 0 | 3 | 12 | 0, 1, 3, 2 | src/discretiser/discretiser_strategy.mbt:60:3 |
| train_incorrect | _ | 0 | 654 | 655 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/evaluation/evaluation_test.mbt:63:7-67:8 |
| train_incorrect | a | 0 | 2 | 4 | 0, 1, 2 | src/evaluation/evaluation_test.mbt:54:3-60:4 |
| train_incorrect | b | 0 | 2 | 10 | 0, 1, 2 | src/evaluation/evaluation_test.mbt:55:5-59:6 |
| value_index | <ret> | -1 | 0 | 4 | -1, 0 | src/estimator/cpd.mbt:28:5-35:2 |
| wrappers_corr | cov | 0 | 0 | 11 | 0 | src/datagen/wrappers_test.mbt:118:3 |
| Cpd::row_index | pos | 0 | 0 | 1 | 0 | src/estimator/cpd.mbt:127:3 |
| Graph::from_rows | c | 0 | 3 | 4 | 0, 1, 3 | src/autodiff/tensor.mbt:79:3 |
| Graph::from_rows | i | 0 | 2 | 6 | 0, 1, 2 | src/autodiff/tensor.mbt:81:3-85:4 |
| Graph::from_rows | j | 0 | 2 | 10 | 0, 1, 2 | src/autodiff/tensor.mbt:82:5-84:6 |
| Graph::from_rows | r | 0 | 3 | 4 | 0, 1, 3, 2 | src/autodiff/tensor.mbt:78:3 |
| MDLP::bin_of | <ret> | 0 | 1 | 8 | 0, 1 | src/mdlp/mdlp.mbt:328:5-338:2 |
| Matrix::inf_norm | s | 0 | 0 | 30 | 0 | src/linalg/matrix.mbt:253:5 |
| Rng::uniform | <ret> | 0 | 1 | 2 | 0, 1 | src/datagen/rng.mbt:37:5-45:2 |
| Tensor::slice | cols | -1 | 6 | 8 | 0, 1, 2, 3, 6, -1 | src/autodiff/ops.mbt:326:3 |
| Tensor::slice | rows | 0 | 0 | 8 | 0 | src/autodiff/ops.mbt:325:3 |
| assignment_index | k | -1 | 0 | 12 | -1, 0 | src/cpd/pgmpy_utils.mbt:74:3 |
| build_dist_types | i | 0 | 4 | 9 | 0, 1, 2, 3, 4 | src/nonlinear_notears/notears.mbt:337:3-351:4 |
| build_node | is_leaf | 1 | 1 | 18 | true | src/dtree/decision_tree.mbt:475:3-478:24 |
| card_product | <ret> | -1 | 1 | 4 | 1, -1, 0 | src/estimator/cpd.mbt:38:5-44:2 |
| card_product | total | -1 | 1 | 24 | 1, -1, 0 | src/estimator/cpd.mbt:39:3 |
| categorical_loss | i | 0 | 4 | 16 | 0, 1, 2, 3, 4 | src/nonlinear_notears/distloss.mbt:65:3-76:4 |
| clique_index | <ret> | 0 | 0 | 4 | 0 | src/ebaybbn/ebaybbn_test.mbt:218:1-225:2 |
| clique_variables | i | -1 | 1 | 6 | -1, 0, 1 | src/ebaybbn/ebaybbn_test.mbt:230:3-232:4 |
| cmd_generate | <ret> | 2 | 2 | 1 | 2 | src/cli/commands.mbt:255:1-309:2 |
| control_leak | <ret> | 0 | 0 | 1 | false | qa/memsafety/cmd/main/main.mbt:180:1-184:2 |
| expanded_idx_col | i | 0 | 0 | 4 | 0 | src/nonlinear_notears/notears.mbt:621:3-623:4 |
| index_assignment | _ | -1 | -1 | 3 | -1 | src/cpd/pgmpy_utils.mbt:86:3-88:4 |
| index_assignment | k | -1 | 0 | 11 | -1, 0 | src/cpd/pgmpy_utils.mbt:90:3 |
| lstrip_chars | start | 0 | 3 | 20 | 0, 1, 2, 3 | src/evaluation/evaluation.mbt:114:3 |
| make_key_checked | a | -1 | 0 | 3 | -1, 0 | src/ebaybbn/utils.mbt:46:3-50:4 |
| midpoint_dot | <ret> | 0 | 0 | 4 | 0 | src/linalg/matrix.mbt:102:1-137:2 |
| midpoint_dot | count | 1 | 1 | 4 | 1 | src/linalg/matrix.mbt:124:3 |
| midpoint_dot | width | 1 | 1 | 4 | 1 | src/linalg/matrix.mbt:125:3 |
| modify_h_tensor | ix | -1 | 1 | 12 | -1, 0, 1 | src/nonlinear_notears/core.mbt:325:3-327:4 |
| mt19937_next | index | 0 | 0 | 53 | 0 | src/dtree/random.mbt:75:5 |
| node_parts | skipped | 0 | 0 | 4 | 0 | src/dynotears/dynotears_test.mbt:74:3 |
| state_counts | state | 0 | 0 | 1048 | 0 | src/cpd/estimators.mbt:70:5 |
| ve_assignment | rest | -1 | 5 | 86 | -1, 0, 1, 2, 5 | src/network/prediction.mbt:51:3 |
| wrappers_std | <ret> | 0 | 0 | 4 | 0 | src/datagen/wrappers_test.mbt:102:1-112:2 |
| Discretiser::fit | hi | -2 | 0 | 3 | 0, -2 | src/discretiser/discretiser.mbt:197:3 |
| Discretiser::fit | lo | 0 | 1.5 | 3 | 0, 1.5 | src/discretiser/discretiser.mbt:196:3 |
| Matrix::from_rows | c | 0 | 3 | 4 | 0, 1, 3 | src/linalg/matrix.mbt:25:3 |
| Matrix::from_rows | r | 0 | 3 | 4 | 0, 1, 3, 2 | src/linalg/matrix.mbt:24:3 |
| Rng::rand_int | <ret> | 0 | 0 | 2 | 0 | src/datagen/rng.mbt:90:5-95:2 |
| Table::equals | <ret> | 0 | 0 | 1 | false | src/datagen/table.mbt:190:5-215:2 |
| Table::n_rows | <ret> | 0 | 0 | 1 | 0 | src/estimator/table.mbt:58:5-63:2 |
| Table::slice_rows | i | 0 | 64 | 520 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/datagen/table.mbt:181:3 |
| assert_all_finite | v | 0 | 0 | 6 | 0 | src/notears/notears.mbt:69:5-75:6 |
| build_node | too_deep | 1 | 1 | 18 | true | src/dtree/decision_tree.mbt:474:3 |
| build_params | offset | 0 | 0 | 24 | 0 | src/nonlinear_notears/core.mbt:187:3 |
| core_assert_close | d | 0 | 1 | 8 | 0, 1 | src/datagen/core_test.mbt:36:3 |
| core_variance | <ret> | 0 | 0 | 4 | 0 | src/datagen/core_test.mbt:53:1-63:2 |
| count_entries | <ret> | 0 | 0 | 1 | 0 | src/ebaybbn/bbn.mbt:76:5-82:2 |
| discretize_column | n | 0 | 0 | 8 | 0 | src/mdlp/mdlp.mbt:217:3 |
| feature_index | <ret> | -1 | 0 | 8 | -1, 0 | src/dagsklearn/dagsklearn_test.mbt:99:1-106:2 |
| find_position | <ret> | 0 | 0 | 4 | 0 | src/ebaybbn/bbn.mbt:1000:5-1002:2 |
| index_of_name | <ret> | -1 | 0 | 8 | -1, 0 | src/dagsklearn/dagsklearn.mbt:283:1-290:2 |
| index_of_node | <ret> | -1 | 0 | 8 | -1, 0 | src/ebaybbn/bbn.mbt:196:1-205:2 |
| index_of_node | index | 0 | 0 | 8 | 0 | src/ebaybbn/bbn.mbt:197:3 |
| learn_weights | alpha | 0 | 0 | 8 | 0 | src/notears/notears.mbt:373:3 |
| learn_weights | h_new | 9.999999999999998e+307 | 9.999999999999998e+307 | 8 | 9.999999999999998e+307 | src/notears/notears.mbt:375:3 |
| least_squares | ridge | 1 | 1 | 4 | 1 | src/linalg/linalg.mbt:159:3 |
| mdlp_reshape | n_rows | -1 | 1 | 6 | 0, -1, 1 | src/discretiser/discretiser_mdlp_test.mbt:53:3 |
| needs_quoting | <ret> | 0 | 0 | 4 | false | src/io/csv.mbt:366:1-380:2 |
| numpy_randint | <ret> | -1 | 0 | 3 | -1, 0 | src/dtree/random.mbt:106:5-122:2 |
| numpy_randint | range | -2 | 5 | 8 | -1, 0, 1, 2, 5, -2 | src/dtree/random.mbt:108:3 |
| parent_column | <ret> | 0 | 0 | 8 | 0 | src/evaluation/network_interface.mbt:97:1-109:2 |
| parent_column | index | 0 | 0 | 8 | 0 | src/evaluation/network_interface.mbt:102:3 |
| sample_poisson | rate | 0 | 0 | 64 | 0 | src/datagen/core.mbt:500:9 |
| slice_entropy | count | 0 | 0 | 1536 | 0 | src/mdlp/mdlp.mbt:103:5 |
| split_csv_records | i | 0 | 193 | 1101 | 0, 1, 3, 4, 6, 7, 9, 10, 12, 13, 15, 16 | src/io/csv.mbt:115:3 |
| split_csv_records | n | 0 | 64 | 4 | 0, 3, 16, 64 | src/io/csv.mbt:113:3 |
| state_counts | column | 0 | 0 | 1048 | 0 | src/cpd/estimators.mbt:74:5 |
| state_counts | n_cols | 1 | 1 | 24 | 1 | src/cpd/estimators.mbt:50:3 |
| state_counts | stride | 1 | 1 | 24 | 1 | src/cpd/estimators.mbt:62:3 |
| symmetric_eigen | off | 0 | 0 | 4 | 0 | src/datagen/kernel.mbt:164:5 |
| update_tabu_edges | e | -1 | 1 | 18 | -1, 0, 1 | src/disttype/categorical.mbt:83:3-94:4 |
| update_tabu_nodes | i | -1 | 1 | 18 | -1, 0, 1 | src/disttype/categorical.mbt:116:3-123:4 |
| wrappers_corr | <ret> | 0 | 0 | 8 | 0 | src/datagen/wrappers_test.mbt:115:1-132:2 |
| wrappers_corr | var_a | 0 | 0 | 12 | 0 | src/datagen/wrappers_test.mbt:119:3 |
| wrappers_corr | var_b | 0 | 2.25 | 11 | 0, 2.25 | src/datagen/wrappers_test.mbt:120:3 |
| wrappers_index_of | i | 0 | 0 | 4 | 0 | src/datagen/wrappers_test.mbt:161:3-165:4 |
| wrappers_mean | <ret> | 0 | 0 | 4 | 0 | src/datagen/wrappers_test.mbt:90:1-99:2 |
| Factor::equals | <ret> | 0 | 0 | 1 | false | src/ebaybbn/bbn.mbt:55:5-73:2 |
| MDLP::fit | n_features | 0 | 1 | 8 | 0, 1 | src/mdlp/mdlp.mbt:287:3 |
| Potential::get | index | 0 | 0 | 4 | 0 | src/ebaybbn/bbn.mbt:372:3 |
| Potential::set | index | 0 | 0 | 8 | 0 | src/ebaybbn/bbn.mbt:382:3 |
| Series::equals | <ret> | 0 | 0 | 1 | false | src/data/series.mbt:159:5-169:2 |
| all_continuous | <ret> | 1 | 1 | 1 | true | src/nonlinear_notears/core.mbt:414:1-421:2 |
| build_ground_truth | j | 0 | 0 | 6 | 0 | src/evaluation/evaluation.mbt:94:5-98:6 |
| build_ground_truth | v | -1 | 1 | 12 | -1, 0, 1 | src/evaluation/evaluation.mbt:92:3-100:4 |
| cmd_discretise | <ret> | 2 | 2 | 1 | 2 | src/cli/commands.mbt:170:1-252:2 |
| conditional_sample | i | 0 | 0 | 4 | 0 | src/datagen/kernel.mbt:416:3-420:4 |
| contains_value | <ret> | 0 | 1 | 4 | false, true | src/network/network_test.mbt:24:1-31:2 |
| h_func | original_size | 0 | 0 | 13 | 0 | src/nonlinear_notears/core.mbt:371:3 |
| has_non_finite | <ret> | 0 | 0 | 1 | false | src/datagen/wrappers.mbt:684:1-693:2 |
| index_of_label | <ret> | -1 | 0 | 4 | -1, 0 | src/cpd/estimators.mbt:12:5-25:2 |
| is_recorded_clique | n | -1 | 1 | 6 | -1, 0, 1 | src/ebaybbn/bbn.mbt:961:5-965:6 |
| kernel_value | squared | 0 | 4.5 | 58 | 0, 2.25, 4.5 | src/datagen/kernel.mbt:51:7 |
| learn_weights | n_iter | 0 | 0 | 8 | 0 | src/notears/notears.mbt:377:3 |
| marginals_json | first | 0 | 1 | 10 | true, false | src/cli/commands.mbt:362:3 |
| potential_size | <ret> | 1 | 6 | 4 | 1, 6, 3 | src/ebaybbn/bbn.mbt:292:5-298:2 |
| potential_size | total | 1 | 6 | 10 | 1, 3, 6 | src/ebaybbn/bbn.mbt:293:3 |
| regressor_impurity | s | -1 | 1 | 12 | -1, 0, 1 | src/dtree/decision_tree.mbt:256:3-260:4 |
| regressor_impurity | v | 0 | 0 | 2 | 0 | src/dtree/decision_tree.mbt:257:5 |
| state_index_of | <ret> | -1 | 0 | 4 | -1, 0 | src/network/prediction.mbt:236:1-246:2 |
| value_contains | <ret> | 0 | 1 | 4 | false, true | src/ebaybbn/bbn.mbt:1433:1-1440:2 |
| value_index_of | <ret> | -1 | 0 | 4 | -1, 0 | src/evaluation/evaluation.mbt:273:1-280:2 |
| wrappers_corr | mean_a | 0 | 0 | 8 | 0 | src/datagen/wrappers_test.mbt:116:3 |
| wrappers_corr | mean_b | 0 | 0 | 8 | 0 | src/datagen/wrappers_test.mbt:117:3 |
| wrappers_index_of | ix | -1 | 0 | 12 | -1, 0 | src/datagen/wrappers_test.mbt:160:3 |
| Cpd::column_index | pos | 0 | 0 | 256 | 0 | src/estimator/cpd.mbt:119:5 |
| JoinTreeForest::new | i | 0 | 4 | 8 | 0, 1, 2, 3, 4 | src/ebaybbn/bbn.mbt:620:3-623:4 |
| Matrix::inf_norm | best | 0 | 0 | 1 | 0 | src/linalg/matrix.mbt:251:3 |
| NodeCpd::n_cols | <ret> | 1 | 1 | 1 | 1 | src/inference/inference.mbt:129:5-135:2 |
| NodeCpd::n_cols | total | 1 | 1 | 1 | 1 | src/inference/inference.mbt:130:3 |
| Series::is_bool | <ret> | 1 | 1 | 1 | true | src/data/series.mbt:54:5-61:2 |
| Table::from_records | i | 0 | 0 | 6 | 0 | src/estimator/table.mbt:38:5-42:6 |
| Table::group_by_sum | j | 0 | 2 | 6 | 0, 1, 2 | src/estimator/table.mbt:210:3-212:4 |
| categorical_loss | best | 0 | 0 | 16 | 0 | src/nonlinear_notears/distloss.mbt:66:5 |
| classifier_impurity | h | 0 | 0 | 26 | 0 | src/dtree/decision_tree.mbt:239:7 |
| classifier_impurity | s | -1 | -1 | 3 | -1 | src/dtree/decision_tree.mbt:224:3-226:4 |
| compare_configs | <ret> | 0 | 0 | 8 | 0 | src/network/network.mbt:459:1-471:2 |
| contains_origin | <ret> | 0 | 1 | 4 | false, true | src/graph/structure_model.mbt:40:5-50:2 |
| domain_contains | <ret> | 0 | 1 | 4 | false, true | src/ebaybbn/bbn.mbt:1358:5-1365:2 |
| expanded_idx_col | spec | -1 | 1 | 12 | -1, 0, 1 | src/nonlinear_notears/notears.mbt:624:3-626:4 |
| ground_truth_states | v | -1 | 1 | 16 | -1, 0, 1 | src/evaluation/evaluation.mbt:66:3-71:4 |
| index_assignment | rest | -1 | 5 | 56 | -1, 0, 1, 2, 5 | src/cpd/pgmpy_utils.mbt:89:3 |
| index_is_sorted | <ret> | 0 | 0 | 1 | false | src/transformers/transformers.mbt:109:1-117:2 |
| introduced_arcs | count | 0 | 397 | 6368 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/ebaybbn/bbn.mbt:766:3 |
| inverse_permutation | i | 0 | 2 | 6 | 0, 1, 2 | src/datagen/kernel.mbt:501:3-503:4 |
| lasso_objective | total | 0 | 0 | 8 | 0 | src/notears/notears.mbt:242:3 |
| lasso_objective | trace | 0 | 0 | 8 | 0 | src/notears/notears.mbt:234:3 |
| learn_weights_lasso | d | 0 | 0 | 8 | 0 | src/notears/notears.mbt:421:3 |
| learn_weights_lasso | h | 9.999999999999998e+307 | 9.999999999999998e+307 | 8 | 9.999999999999998e+307 | src/notears/notears.mbt:429:3 |
| learn_weights_lasso | n | 0 | 0 | 8 | 0 | src/notears/notears.mbt:420:3 |
| multivariate_normal | n | 0 | 1 | 8 | 0, 1 | src/datagen/kernel.mbt:100:3 |
| prepare_data | lag_cols | 1 | 1 | 2 | 1 | src/dynotears/dynotears.mbt:557:3 |
| regressor_impurity | sq | 0 | 0 | 27 | 0 | src/dtree/decision_tree.mbt:255:3 |
| sample_poisson | masked | 0 | 1 | 137 | false, true | src/datagen/core.mbt:478:5 |
| slice_entropy | classes | 0 | 0 | 32 | 0 | src/mdlp/mdlp.mbt:101:3 |
| slice_entropy | entropy | 0 | 0 | 32 | 0 | src/mdlp/mdlp.mbt:100:3 |
| states_to_df | max_card | 0 | 0 | 4 | 0 | src/discretiser/data_utils.mbt:36:3 |
| symmetric_eigen | sweep | 0 | 1 | 8 | 0, 1 | src/datagen/kernel.mbt:162:3 |
| version_request | <ret> | 0 | 0 | 4 | false | src/cli/run.mbt:66:1-73:2 |
| wrappers_test_graph | n | 0 | 4 | 5 | 0, 1, 2, 3, 4 | src/datagen/wrappers_test.mbt:13:3-20:4 |
| CpdTable::n_cols | <ret> | 1 | 1 | 1 | 1 | src/cpd/cpd.mbt:218:5-224:2 |
| CpdTable::n_cols | total | 1 | 1 | 1 | 1 | src/cpd/cpd.mbt:219:3 |
| DistTypeBinary::loss | i | 0 | 0 | 4 | 0 | src/disttype/binary.mbt:19:3-26:4 |
| DistTypeBinary::loss | n | 0 | 1 | 8 | 0, 1 | src/disttype/binary.mbt:14:3 |
| assignment_index | <ret> | -1 | 0 | 7 | 0, -1 | src/cpd/pgmpy_utils.mbt:71:1-81:2 |
| assignment_index | index | -1 | 0 | 19 | 0, -1 | src/cpd/pgmpy_utils.mbt:72:3 |
| build_regressor_tree | n | 0 | 3 | 8 | 0, 1, 3, 2 | src/dtree/decision_tree.mbt:612:3 |
| categorical_loss | shift | -1.0000000000000002e+300 | -1.0000000000000002e+300 | 10 | -1.0000000000000002e+300 | src/nonlinear_notears/distloss.mbt:56:3 |
| cholesky_with_jitter | i | 0 | 2 | 18 | 0, 1, 2 | src/datagen/kernel.mbt:130:9-134:10 |
| cholesky_with_jitter | n | 0 | 3 | 12 | 0, 1, 3, 2 | src/datagen/kernel.mbt:122:3 |
| classifier_impurity | sq | 0 | 0 | 26 | 0 | src/dtree/decision_tree.mbt:231:7 |
| convert_realisations | i | -1 | 1 | 6 | -1, 0, 1 | src/transformers/transformers.mbt:454:5 |
| convert_realisations | r | 0 | 2 | 6 | 0, 1, 2 | src/transformers/transformers.mbt:460:5 |
| estimate_cpd_mle | empty | 0 | 1 | 2280 | true, false | src/cpd/estimators.mbt:116:5 |
| factor_product_all | out | -1 | 0 | 3 | -1, 0 | src/estimator/cpd.mbt:317:3 |
| ground_truth_a_edges | d | 0 | 3 | 8 | 0, 1, 3, 2 | src/dynotears/dynotears_test.mbt:231:3 |
| learn_weights_lasso | d2 | 0 | 0 | 8 | 0 | src/notears/notears.mbt:422:3 |
| marginal_of_node | total | 0 | 0 | 8 | 0 | src/network/prediction.mbt:213:3 |
| ordinal_log_cum_odds | i | 0 | 1856 | 560 | 0, 64, 128, 192, 256, 320, 384, 448, 512, 576... | src/nonlinear_notears/distloss.mbt:140:3 |
| ordinal_log_cum_odds | j | 0 | 1876 | 34116 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/nonlinear_notears/distloss.mbt:142:5 |
| random_structure | index | 0 | 0 | 8 | 0 | src/cli/commands.mbt:317:3 |
| random_structure | state | -1 | 5 | 12 | -1, 1, 0, 2, 5 | src/cli/commands.mbt:322:3 |
| regressor_impurity | sum | 0 | 0 | 27 | 0 | src/dtree/decision_tree.mbt:254:3 |
| split_csv_records | done | 0 | 0 | 11 | false | src/io/csv.mbt:118:5 |
| Cpd::column_index | index | 0 | 0 | 4 | 0 | src/estimator/cpd.mbt:116:3 |
| DataFrame::equals | <ret> | 0 | 0 | 1 | false | src/data/dataframe.mbt:269:5-289:2 |
| DataFrame::n_rows | <ret> | 0 | 0 | 1 | 0 | src/data/dataframe.mbt:44:5-49:2 |
| DistTypeOrdinal::loss | i | 0 | 0 | 4 | 0 | src/disttype/ordinal.mbt:103:3-111:4 |
| DistTypeOrdinal::loss | n | 0 | 1 | 8 | 0, 1 | src/disttype/ordinal.mbt:97:3 |
| DistTypePoisson::loss | i | 0 | 0 | 4 | 0 | src/disttype/poisson.mbt:32:3-36:4 |
| DistTypePoisson::loss | n | 0 | 1 | 8 | 0, 1 | src/disttype/poisson.mbt:27:3 |
| Table::slice_rows | start | 0 | 0 | 8 | 0 | src/datagen/table.mbt:178:3 |
| Tensor::sum_squares | acc | 0 | 0 | 1 | 0 | src/autodiff/ops.mbt:277:3 |
| assert_weighted_edges | e | -2 | 1.5 | 6 | 0, 1.5, -2 | src/graph/graph_test.mbt:48:3-53:4 |
| assignment_index | stride | -1 | 1 | 20 | 1, -1 | src/cpd/pgmpy_utils.mbt:73:3 |
| build_classifier_tree | n | 0 | 3 | 8 | 0, 1, 3, 2 | src/dtree/decision_tree.mbt:550:3 |
| card_product_from | <ret> | 1 | 1 | 6 | 1 | src/estimator/cpd.mbt:47:1-53:2 |
| card_product_from | total | -1 | 1 | 80 | 1, -1 | src/estimator/cpd.mbt:48:3 |
| drop_program_path | index | -1 | 66 | 142 | 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13 | src/cli/run.mbt:104:3 |
| learn_weights | converged | 0 | 0 | 8 | false | src/notears/notears.mbt:376:3 |
| learn_weights_lasso | rho | 1 | 1 | 8 | 1 | src/notears/notears.mbt:427:3 |
| random_structure | target | 1 | 1 | 8 | 1 | src/cli/commands.mbt:326:3 |
| sample_poisson | max_seen | 0 | 0 | 66 | 0 | src/datagen/core.mbt:488:5 |
| symmetric_eigen | max_off | 0 | 0 | 29 | 0 | src/linalg/linalg.mbt:188:5 |
| wrappers_assert_close | d | 0 | 1 | 8 | 0, 1 | src/datagen/wrappers_test.mbt:85:3 |
| wrappers_index_of | <ret> | -1 | 0 | 8 | -1, 0 | src/datagen/wrappers_test.mbt:159:1-167:2 |
| DistTypeBinary::loss | acc | 0 | 0 | 4 | 0 | src/disttype/binary.mbt:18:3 |
| Series::is_numeric | <ret> | 1 | 1 | 1 | true | src/data/series.mbt:44:5-51:2 |
| TabularCPD::n_cols | <ret> | 1 | 1 | 1 | 1 | src/cpd/cpd.mbt:67:5-73:2 |
| TabularCPD::n_cols | total | 1 | 1 | 1 | 1 | src/cpd/cpd.mbt:68:3 |
| classifier_proxy | sq_left | 0 | 0 | 8 | 0 | src/dtree/decision_tree.mbt:272:3 |
| cpd_multiplication | <ret> | -1 | -1 | 6 | -1 | src/cpd/pgmpy_utils.mbt:207:5-233:2 |
| cpd_multiplication | total | 0 | 0 | 16 | 0 | src/cpd/pgmpy_utils.mbt:221:7 |
| expand_categorical | n_cat | 0 | 3 | 8 | 0, 1, 3, 2 | src/nonlinear_notears/notears.mbt:782:3 |
| factor_product_all | <ret> | -1 | -1 | 3 | -1 | src/estimator/cpd.mbt:316:5-322:2 |
| from_numpy_with_status | d | 0 | 0 | 16 | 0 | src/notears/notears.mbt:553:3 |
| from_numpy_with_status | n | 0 | 0 | 16 | 0 | src/notears/notears.mbt:552:3 |
| is_recorded_clique | <ret> | 0 | 1 | 8 | false, true | src/ebaybbn/bbn.mbt:958:1-971:2 |
| max_cpd_difference | <ret> | 0 | 0 | 8 | 0 | src/estimator/em_test.mbt:82:1-99:2 |
| max_cpd_difference | delta | 0 | 0 | 8 | 0 | src/estimator/em_test.mbt:86:3 |
| potential_strides | stride | 1 | 6 | 98 | 1, 3, 6 | src/ebaybbn/bbn.mbt:303:3 |
| split_csv_records | closed | 0 | 0 | 11 | false | src/io/csv.mbt:123:9 |
| structure_from_columns | v | 0 | 0 | 991 | 0 | src/notears/notears.mbt:505:7 |
| structure_from_weights | v | 0 | 0 | 959 | 0 | src/notears/notears.mbt:486:7 |
| wrappers_is_digits | <ret> | 0 | 0 | 4 | false | src/datagen/wrappers_test.mbt:71:1-81:2 |
| DistTypeOrdinal::loss | acc | 0 | 0 | 4 | 0 | src/disttype/ordinal.mbt:102:3 |
| DistTypePoisson::loss | acc | 0 | 0 | 4 | 0 | src/disttype/poisson.mbt:31:3 |
| JoinTree::marginal | clique | -1 | 0 | 10 | -1, 0 | src/ebaybbn/bbn.mbt:1273:3 |
| Potential::position | <ret> | 0 | 0 | 4 | 0 | src/ebaybbn/bbn.mbt:360:5-367:2 |
| Table::column_index | <ret> | -1 | -1 | 4 | -1 | src/datagen/table.mbt:57:5-64:2 |
| classifier_proxy | sq_right | 0 | 0 | 8 | 0 | src/dtree/decision_tree.mbt:273:3 |
| clique_contains_all | <ret> | 0 | 1 | 8 | true, false | src/ebaybbn/bbn.mbt:1140:1-1147:2 |
| convert_realisations | cols | 1 | 1 | 3 | 1 | src/transformers/transformers.mbt:452:5 |
| convert_realisations | rows | 1 | 1 | 3 | 1 | src/transformers/transformers.mbt:451:5 |
| factor_evidence_index | pos | 0 | 0 | 256 | 0 | src/estimator/cpd.mbt:370:5 |
| find_best_split | have_best | 0 | 0 | 8 | false | src/dtree/decision_tree.mbt:344:3 |
| find_best_split | n_visited | 0 | 64 | 520 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/dtree/decision_tree.mbt:340:3 |
| intra_topological_order | d | 0 | 3 | 4 | 0, 1, 3, 2 | src/datagen/wrappers.mbt:650:3 |
| intra_topological_order | j | 0 | 2 | 396 | 0, 1, 2 | src/datagen/wrappers.mbt:652:3-656:4 |
| is_recorded_clique | subset | 0 | 1 | 10 | true, false | src/ebaybbn/bbn.mbt:960:5 |
| learn_weights_lasso | alpha | 0 | 0 | 8 | 0 | src/notears/notears.mbt:428:3 |
| learn_weights_lasso | h_new | 9.999999999999998e+307 | 9.999999999999998e+307 | 8 | 9.999999999999998e+307 | src/notears/notears.mbt:430:3 |
| regressor_proxy | sum_right | 0 | 0 | 8 | 0 | src/dtree/decision_tree.mbt:296:3 |
| state_counts | parent_state | 0 | 0 | 1288 | 0 | src/cpd/estimators.mbt:76:7-79:8 |
| DistTypeBinary::loss | <ret> | 0 | 0 | 4 | 0 | src/disttype/binary.mbt:9:5-28:2 |
| DistTypeContinuous::loss | i | 0 | 0 | 4 | 0 | src/disttype/continuous.mbt:16:3-19:4 |
| DistTypeContinuous::loss | n | 0 | 1 | 8 | 0, 1 | src/disttype/continuous.mbt:11:3 |
| EdgeOrigin::is_valid | <ret> | 0 | 0 | 4 | false | src/graph/structure_model.mbt:26:5-28:2 |
| Rng::standard_t | chi_square | 0 | 0 | 4 | 0 | src/datagen/rng.mbt:59:3 |
| all_parents_observed | <ret> | 1 | 1 | 4 | true | src/network/prediction.mbt:159:1-169:2 |
| cpd_multiplication | product | -1 | 0 | 6 | -1, 0 | src/cpd/pgmpy_utils.mbt:214:3 |
| find_best_split | best_proxy | 0 | 0 | 8 | 0 | src/dtree/decision_tree.mbt:343:3 |
| initialise_node_cpd | n_cols | 1 | 1 | 8 | 1 | src/estimator/em.mbt:76:3 |
| learn_weights_lasso | n_iter | 0 | 0 | 8 | 0 | src/notears/notears.mbt:432:3 |
| marginals_json | inner_first | 1 | 1 | 6 | true | src/cli/commands.mbt:377:9 |
| wrappers_calculate_proba | i | 0 | 0 | 4 | 0 | src/datagen/wrappers_test.mbt:142:3-144:4 |
| DistTypeCategorical::loss | i | 0 | 0 | 4 | 0 | src/disttype/categorical.mbt:192:3-204:4 |
| DistTypeCategorical::loss | n | 0 | 1 | 8 | 0, 1 | src/disttype/categorical.mbt:186:3 |
| DistTypeOrdinal::loss | <ret> | 0 | 0 | 4 | 0 | src/disttype/ordinal.mbt:92:5-113:2 |
| DistTypePoisson::loss | <ret> | 0 | 0 | 4 | 0 | src/disttype/poisson.mbt:22:5-38:2 |
| TabularCPD::normalize | total | 0 | 0 | 16 | 0 | src/cpd/cpd.mbt:112:5 |
| build_classifier_tree | index | 0 | 64 | 11574 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/dtree/decision_tree.mbt:554:5 |
| categorical_loss | best_value | -1.0000000000000002e+300 | -1.0000000000000002e+300 | 16 | -1.0000000000000002e+300 | src/nonlinear_notears/distloss.mbt:67:5 |
| cholesky_with_jitter | jitter | 1 | 100 | 48 | 1, 100 | src/datagen/kernel.mbt:126:7 |
| control_out_of_bounds | <ret> | 0 | 0 | 1 | false | qa/memsafety/cmd/main/main.mbt:152:1-158:2 |
| create_weight_matrix | n_rows | 0 | 1 | 8 | 0, 1 | src/datagen/core.mbt:356:3 |
| factor_evidence_index | index | 0 | 0 | 4 | 0 | src/estimator/cpd.mbt:367:3 |
| has_valid_cardinality | <ret> | 0 | 0 | 4 | false | src/cvm/cvm.mbt:78:1-87:2 |
| initialize_potentials | value | 1 | 1 | 3596 | 1 | src/ebaybbn/bbn.mbt:1169:7 |
| learn_dynamic_structure | rho | 1 | 1 | 16 | 1 | src/dynotears/dynotears.mbt:392:3 |
| midpoint_sum_of_squares | mid | 0 | 4 | 8 | 0, 1, 2, 4, 3 | src/linalg/matrix.mbt:208:3 |
| sample_binary_from_latent | n | 0 | 0 | 8 | 0 | src/datagen/core.mbt:525:3 |
| DistTypeContinuous::loss | acc | 0 | 0 | 4 | 0 | src/disttype/continuous.mbt:15:3 |
| DistTypeOrdinal::get_probs | i | 0 | 2 | 6 | 0, 1, 2 | src/disttype/ordinal.mbt:71:3-87:4 |
| DistTypeOrdinal::get_probs | n | 0 | 3 | 4 | 0, 1, 3, 2 | src/disttype/ordinal.mbt:68:3 |
| Matrix::sum_of_squares | <ret> | 0 | 0 | 1 | 0 | src/linalg/matrix.mbt:240:5-242:2 |
| NodeCpd::parent_indices | rest | 0 | 0 | 11 | 0 | src/inference/inference.mbt:153:5 |
| StructureModel::equals | <ret> | 0 | 0 | 1 | false | src/graph/structure_model.mbt:630:5-653:2 |
| control_use_after_free | <ret> | 0 | 0 | 1 | false | qa/memsafety/cmd/main/main.mbt:163:1-169:2 |
| estimate_cpd_bayesian | pseudo | 1 | 1 | 8 | 1 | src/cpd/estimators.mbt:159:3 |
| find_best_split | best_feature | -1 | -1 | 8 | -1 | src/dtree/decision_tree.mbt:341:3 |
| is_valid_variable_name | <ret> | 0 | 1 | 4 | false, true | src/inference/inference.mbt:196:5-210:2 |
| projected_gradient_norm | best | 0 | 0 | 16 | 0 | src/notears/notears.mbt:298:3 |
| same_columns_and_types | <ret> | 0 | 0 | 1 | false | src/transformers/transformers.mbt:140:1-153:2 |
| CpdTable::column_configs | rest | 0 | 0 | 8 | 0 | src/cpd/cpd.mbt:245:5 |
| DataFrame::column_index | <ret> | 0 | 0 | 4 | 0 | src/data/dataframe.mbt:62:5-69:2 |
| DistTypeCategorical::loss | acc | 0 | 0 | 4 | 0 | src/disttype/categorical.mbt:191:3 |
| JoinTreeForest::n_trees | <ret> | 0 | 0 | 1 | 0 | src/ebaybbn/bbn.mbt:628:5-642:2 |
| JoinTreeForest::n_trees | count | 0 | 0 | 1 | 0 | src/ebaybbn/bbn.mbt:629:3 |
| StructureModel::remove_edge | i | 0 | 64 | 520 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/graph/structure_model.mbt:271:5 |
| StructureModel::remove_edge | j | 0 | 64 | 520 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/graph/structure_model.mbt:281:5 |
| cut_on_discontinuity_points | t | -1 | 0 | 3 | -1, 0 | src/transformers/transformers.mbt:405:3-420:4 |
| learn_dynamic_structure | alpha | 0 | 0 | 16 | 0 | src/dynotears/dynotears.mbt:393:3 |
| learn_dynamic_structure | h_new | 9.999999999999998e+307 | 9.999999999999998e+307 | 16 | 9.999999999999998e+307 | src/dynotears/dynotears.mbt:395:3 |
| learn_weights_lasso | converged | 0 | 0 | 8 | false | src/notears/notears.mbt:431:3 |
| midpoint_sum_of_squares | <ret> | 0 | 0 | 3 | 0 | src/linalg/matrix.mbt:201:1-210:2 |
| projected_gradient_norm | <ret> | 0 | 0 | 8 | 0 | src/notears/notears.mbt:292:1-313:2 |
| BoxConstraints::is_empty | <ret> | 1 | 1 | 1 | true | src/estimator/em.mbt:36:5-38:2 |
| DistTypeContinuous::loss | <ret> | 0 | 0 | 4 | 0 | src/disttype/continuous.mbt:6:5-21:2 |
| TabularCPD::column_index | index | 0 | 0 | 4 | 0 | src/cpd/cpd.mbt:147:3 |
| create_weight_matrix | n_columns | 0 | 0 | 8 | 0 | src/datagen/core.mbt:352:3 |
| find_best_split | best_threshold | 0 | 0 | 8 | 0 | src/dtree/decision_tree.mbt:342:3 |
| from_numpy_lasso_with_status | d | 0 | 0 | 16 | 0 | src/notears/notears.mbt:616:3 |
| from_numpy_lasso_with_status | n | 0 | 0 | 16 | 0 | src/notears/notears.mbt:615:3 |
| learn_dynamic_structure | n_iter | 0 | 0 | 16 | 0 | src/dynotears/dynotears.mbt:397:3 |
| mean_absolute_difference | count | 0 | 64 | 264 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/network/network_test.mbt:54:3 |
| mean_absolute_difference | total | 0 | 0 | 8 | 0 | src/network/network_test.mbt:53:3 |
| wrappers_calculate_proba | joint | 0 | 0 | 11 | 0 | src/datagen/wrappers_test.mbt:141:3 |
| DistTypeCategorical::loss | <ret> | 0 | 0 | 4 | 0 | src/disttype/categorical.mbt:181:5-206:2 |
| StructureModel::find_cycle | grey | 1 | 1 | 1 | 1 | src/graph/structure_model.mbt:419:3 |
| TabularCPD::column_index | stride | 1 | 1 | 4 | 1 | src/cpd/cpd.mbt:148:3 |
| TabularCPD::is_normalized | <ret> | 0 | 0 | 1 | false | src/cpd/cpd.mbt:125:5-137:2 |
| TabularCPD::is_normalized | total | 0 | 0 | 1 | 0 | src/cpd/cpd.mbt:128:5 |
| compare_result_with_ideal | count | 0 | 0 | 8 | 0 | src/estimator/em_test.mbt:19:3 |
| intra_topological_order | _parent | -1 | 1 | 11 | -1, 0, 1 | src/datagen/wrappers.mbt:653:5-655:6 |
| learn_dynamic_structure | h_value | 9.999999999999998e+307 | 9.999999999999998e+307 | 16 | 9.999999999999998e+307 | src/dynotears/dynotears.mbt:394:3 |
| midpoint_row_sum_of_squares | mid | 0 | 4 | 8 | 0, 1, 2, 4, 3 | src/linalg/matrix.mbt:227:3 |
| sample_binary_from_latent | scale | 0 | 1 | 8 | 0, 1 | src/datagen/core.mbt:526:3 |
| Potential::marginalize | new_index | 0 | 0 | 44 | 0 | src/ebaybbn/bbn.mbt:409:5 |
| StructureModel::find_cycle | black | 2 | 2 | 1 | 2 | src/graph/structure_model.mbt:420:3 |
| StructureModel::find_cycle | white | 0 | 0 | 1 | 0 | src/graph/structure_model.mbt:418:3 |
| initialize_potentials | node_index | -1 | -1 | 1112 | -1 | src/ebaybbn/bbn.mbt:1170:7-1182:8 |
| find_best_split | n_drawn_constants | 0 | 64 | 520 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | src/dtree/decision_tree.mbt:338:3 |
| find_best_split | n_found_constants | 0 | 0 | 8 | 0 | src/dtree/decision_tree.mbt:337:3 |
| find_best_split | n_total_constants | -1 | 5 | 8 | -1, 0, 1, 2, 5 | src/dtree/decision_tree.mbt:339:3 |
| learn_dynamic_structure | converged | 0 | 0 | 16 | false | src/dynotears/dynotears.mbt:396:3 |
| midpoint_row_sum_of_squares | <ret> | 0 | 0 | 6 | 0 | src/linalg/matrix.mbt:220:1-230:2 |
| precision_recall_fscore_support | f | 0 | 0 | 24 | 0 | src/evaluation/metrics.mbt:262:7 |
| precision_recall_fscore_support | tp | 0 | 0 | 12 | 0 | src/evaluation/metrics.mbt:201:5 |
| DecisionTreeRegressor::predict | node | 0 | 0 | 6 | 0 | src/dtree/decision_tree.mbt:772:5 |
| compare_result_with_ideal | avg_delta | 0 | 0 | 8 | 0 | src/estimator/em_test.mbt:18:3 |
| compare_result_with_ideal | max_delta | -1 | -1 | 8 | -1 | src/estimator/em_test.mbt:17:3 |
| sample_categories_from_latent | scale | -1.5 | 1024 | 8 | 0, 1, -1.5, 1024 | src/datagen/core.mbt:610:3 |
| wrappers_calculate_proba | marginal_0 | 0 | 0 | 8 | 0 | src/datagen/wrappers_test.mbt:139:3 |
| wrappers_calculate_proba | marginal_1 | 0 | 0 | 8 | 0 | src/datagen/wrappers_test.mbt:140:3 |
| DecisionTreeClassifier::predict | best | 0 | 1 | 390 | 0, 1 | src/dtree/decision_tree.mbt:724:5 |
| DecisionTreeClassifier::predict | node | 0 | 0 | 6 | 0 | src/dtree/decision_tree.mbt:712:5 |
| estimate_cpd_bayesian | parent_product | 1 | 1 | 8 | 1 | src/cpd/estimators.mbt:161:5 |
| gen_stationary_dyn_net_and_df | trials | -2 | 0 | 16 | -1, -2, 0 | src/datagen/wrappers.mbt:749:3 |
| sample_binary_from_latent | n_positive | 0 | 0 | 8 | 0 | src/datagen/core.mbt:541:3 |
| DistTypeOrdinal::preprocess_x | running | 0 | 0 | 4 | 0 | src/disttype/ordinal.mbt:45:3 |
| StructureModel::from_weighted_edges | e | -2 | 1.5 | 6 | 0, 1.5, -2 | src/graph/structure_model.mbt:110:3-112:4 |
| gen_stationary_dyn_net_and_df | burn_in | 50 | 50 | 8 | 50 | src/datagen/wrappers.mbt:748:3 |
| get_original_factors_ordered | progress | 0 | 1 | 6866 | true, false | src/ebaybbn/utils.mbt:82:3 |
| precision_recall_fscore_support | label | -1 | 1 | 12 | -1, 0, 1 | src/evaluation/metrics.mbt:200:3-226:4 |
| gen_stationary_dyn_net_and_df | attempts | 0 | 1 | 16 | 0, 1 | src/datagen/wrappers.mbt:764:5 |
| gen_stationary_dyn_net_and_df | simulate | 0 | 1 | 16 | true, false | src/datagen/wrappers.mbt:754:3 |
| precision_recall_fscore_support | recall | 0 | 0 | 24 | 0 | src/evaluation/metrics.mbt:261:7 |
| sample_categories_from_latent | n_samples | 0 | 0 | 8 | 0 | src/datagen/core.mbt:608:3 |
| StructureModel::threshold_till_dag | first | 1 | 1 | 1 | true | src/graph/structure_model.mbt:581:5 |
| precision_recall_fscore_support | pred_sum | 0 | 0 | 12 | 0 | src/evaluation/metrics.mbt:202:5 |
| precision_recall_fscore_support | total_tp | 0 | 0 | 36 | 0 | src/evaluation/metrics.mbt:197:3 |
| precision_recall_fscore_support | true_sum | 0 | 0 | 12 | 0 | src/evaluation/metrics.mbt:203:5 |
| StructureModel::add_weighted_edges_from | e | -2 | 1.5 | 6 | 0, 1.5, -2 | src/graph/structure_model.mbt:206:3-208:4 |
| StructureModel::threshold_till_dag | best_w | 0 | 0 | 1 | 0 | src/graph/structure_model.mbt:580:5 |
| precision_recall_fscore_support | precision | 0 | 0 | 24 | 0 | src/evaluation/metrics.mbt:260:7 |
| precision_recall_fscore_support | total_pred | 0 | 0 | 36 | 0 | src/evaluation/metrics.mbt:198:3 |
| precision_recall_fscore_support | total_true | 0 | 0 | 36 | 0 | src/evaluation/metrics.mbt:199:3 |
| sample_categories_from_latent | n_cardinality | 0 | 0 | 8 | 0 | src/datagen/core.mbt:609:3 |
| gen_stationary_dyn_net_and_df | candidate_found | 0 | 0 | 8 | false | src/datagen/wrappers.mbt:763:5 |
| precision_recall_fscore_support | total_support | 0 | 0 | 72 | 0 | src/evaluation/metrics.mbt:232:7 |
| EMSingleLatentVariable::stopping_criteria | <ret> | -1 | -1 | 1 | -1 | src/estimator/em.mbt:629:5-643:2 |
| EMSingleLatentVariable::stopping_criteria | delta | -1 | -1 | 1 | -1 | src/estimator/em.mbt:630:3 |
| StructureModel::get_largest_subgraph | best_edges | 0 | 0 | 1 | 0 | src/graph/structure_model.mbt:548:3 |

### 6.3 Abstract may-ranges (L2)

These intervals are the abstract interpreter's fixpoint approximation at widening, not observed samples; they cover the whole input abstraction and therefore over-approximate.

| Function | Variable | May-range | Observations |
| --- | --- | --- | --- |
| fit | h | [9.999999999999998e+307, 9.999999999999998e+307] | 1 |
| iota | n | [-2147483648, 2147483647] | 1 |
| pow2 | n | [-2147483648, 2147483647] | 1 |
| dot | acc | [0, 0] | 1 |
| fit | rho | [-10000000000, 10000000000] | 26 |
| learn | n | [0, 2147483647] | 1 |
| log1p | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| pow10 | n | [-2147483648, 2147483647] | 1 |
| range | n | [-2147483648, 2147483647] | 1 |
| slice | i | [-2147483648, 2147483647] | 2 |
| solve | n | [0, 2147483647] | 1 |
| sum | acc | [0, 0] | 1 |
| zeros | n | [-2147483648, 2147483647] | 2 |
| auc | area | [0, 0] | 1 |
| cell | row | [-2147483648, 2147483647] | 2 |
| filled | n | [-2147483648, 2147483647] | 1 |
| lbfgsb | k | [0, 1000001] | 30 |
| lbfgsb | n | [0, 2147483647] | 1 |
| lgamma | i | [-999999, 1000001] | 6 |
| lgamma | z | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| log1p | x2 | [-Infinity, Infinity] | 2 |
| pow2 | out | [1, 2000000] | 6 |
| visit | id | [-2147483648, 2147483647] | 1 |
| dagness | d | [-2147483648, 2147483647] | 1 |
| fit | alpha | [0, 0] | 1 |
| fit | h_new | [9.999999999999998e+307, 9.999999999999998e+307] | 1 |
| fit | h_tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| fit | rho_c | [-1000000000, 1000000000] | 25 |
| pow10 | out | [-10000000, 10000000] | 6 |
| scale_y | n | [0, 2147483647] | 1 |
| sigmoid | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| slice | end | [-2147483648, 2147483647] | 1 |
| strides | i | [-1, 2147483646] | 3 |
| uniform | i | [-2147483648, 2147483647] | 1 |
| Rng::int | n | [-2147483648, 2147483647] | 1 |
| Rng::new | x | [-2147483648, 2147483647] | 1 |
| axpy | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| cholesky | n | [0, 2147483647] | 1 |
| find_cut | k | [-2147483647, 2147483646] | 3 |
| fit | n_iter | [0, 1000001] | 6 |
| gp_index | n | [0, 2147483647] | 1 |
| gradient | d | [-2147483648, 2147483647] | 1 |
| gradient | n | [-2147483648, 2147483647] | 1 |
| integers | n | [-2147483648, 2147483647] | 1 |
| lbfgsb | nit | [0, 1000001] | 6 |
| learn | seed | [-2147483648, 2147483647] | 1 |
| lgamma | acc | [0, 0] | 1 |
| lu_solve | i | [-1, 2147483646] | 3 |
| lu_solve | n | [0, 2147483647] | 1 |
| quantile | n | [0, 2147483647] | 2 |
| quantile | q | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| repeated | n | [-2147483648, 2147483647] | 1 |
| round_to | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| argmax | best | [0, 2147483646] | 6 |
| cell | column | [-2147483648, 2147483647] | 1 |
| decompose | i | [-1, 2147483646] | 6 |
| dist_loss | n | [-2147483648, 2147483647] | 2 |
| fit | alpha_c | [0, 0] | 5 |
| fit | rho_max | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| get_cut | ind | [-2147483648, 2147483647] | 1 |
| int_range | n | [-2147483648, 2147483647] | 2 |
| is_finite | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| lbfgsb | ftol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| lbfgsb | gmax | [0, 0] | 5 |
| lbfgsb | gtol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| lbfgsb | step | [-500000, 500000] | 30 |
| logaddexp | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| logaddexp | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| make_data | v | [0, 10] | 3 |
| max_abs | acc | [0, 0] | 1 |
| objective | d | [-2147483648, 2147483647] | 1 |
| objective | n | [-2147483648, 2147483647] | 2 |
| range | start | [-2147483648, 2147483647] | 1 |
| roc_curve | n | [0, 2147483647] | 1 |
| scale_vec | k | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| slice | start | [-2147483648, 2147483647] | 1 |
| slice_row | i | [-2147483648, 2147483647] | 8 |
| strides | acc | [1, 1] | 1 |
| transpose | n | [0, 2147483647] | 1 |
| zeros_int | n | [-2147483648, 2147483647] | 1 |
| Cpd::get | col | [-2147483648, 2147483647] | 1 |
| Cpd::get | row | [-2147483648, 2147483647] | 1 |
| Cpd::set | col | [-2147483648, 2147483647] | 1 |
| Cpd::set | row | [-2147483648, 2147483647] | 1 |
| MDLP::fit | hi | [0, 0] | 2 |
| MDLP::fit | lo | [0, 0] | 2 |
| Table::row | i | [-2147483648, 2147483647] | 1 |
| Tree::node | i | [-2147483648, 2147483647] | 1 |
| build_node | n | [0, 2147483647] | 2 |
| cached_exp | d | [-2147483648, 2147483647] | 2 |
| digitize | bin | [0, 1000001] | 12 |
| find_cut | end | [-2147483648, 2147483647] | 1 |
| fit | max_iter | [-2147483648, 2147483647] | 1 |
| gradient | rho | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| lbfgsb | tries | [0, 40] | 30 |
| main | checked | [0, 0] | 1 |
| main | skipped | [0, 1] | 2 |
| matrix_exp | k | [1, 200] | 6 |
| matrix_exp | s | [0, 1024] | 6 |
| our_rand_r | s | [1, 1] | 1 |
| percentile | p | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rand_int | low | [-2147483648, 2147483647] | 1 |
| reshape_wa | d | [-2147483648, 2147483647] | 1 |
| reshape_wa | p | [-2147483648, 2147483647] | 1 |
| seed_bytes | x | [-2147483648, 2147483647] | 2 |
| slice_rows | i | [-2147483648, 2147483647] | 2 |
| uniform | seed | [-2147483648, 2147483647] | 1 |
| Matrix::get | i | [-2147483648, 2147483647] | 1 |
| Matrix::get | j | [-2147483648, 2147483647] | 1 |
| Matrix::set | i | [-2147483648, 2147483647] | 1 |
| Matrix::set | j | [-2147483648, 2147483647] | 1 |
| Matrix::set | v | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Rng::new | seed | [-2147483648, 2147483647] | 3 |
| Series::get | i | [-2147483648, 2147483647] | 1 |
| Series::set | i | [-2147483648, 2147483647] | 1 |
| Tensor::get | i | [-2147483648, 2147483647] | 1 |
| Tensor::get | j | [-2147483648, 2147483647] | 1 |
| Tensor::set | i | [-2147483648, 2147483647] | 1 |
| Tensor::set | j | [-2147483648, 2147483647] | 1 |
| Tensor::set | v | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| array_split | n | [0, 2147483647] | 2 |
| assert_same | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| assert_same | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| concat_lags | p | [-2147483648, 2147483647] | 1 |
| f_score | denom | [-Infinity, Infinity] | 1 |
| find_sepset | a | [-2147483648, 2147483647] | 1 |
| find_sepset | b | [-2147483648, 2147483647] | 1 |
| gram_matrix | n | [0, 2147483647] | 1 |
| index_range | n | [-2147483648, 2147483647] | 1 |
| infer_value | i | [0, 1000006] | 20 |
| infer_value | k | [0, 1000001] | 6 |
| iris_column | j | [-2147483648, 2147483647] | 1 |
| iris_values | j | [-2147483648, 2147483647] | 1 |
| lbfgsb | memory | [10, 10] | 1 |
| linear_loss | d | [-2147483648, 2147483647] | 2 |
| linear_loss | n | [-2147483648, 2147483647] | 2 |
| logsumexp | acc | [0, 0] | 1 |
| main | failures | [0, 0] | 1 |
| mean_of | total | [0, 0] | 1 |
| objective | rho | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 3 |
| parse_float | k | [-2147483648, 2147483647] | 16 |
| parse_int | acc | [0, 0] | 1 |
| rand_int | high | [-2147483648, 2147483647] | 1 |
| reshape | width | [-2147483648, 2147483647] | 2 |
| reshape_wa | d2 | [-2147483648, 2147483647] | 1 |
| roc_curve | acc | [0, 0] | 1 |
| scale_y | total | [0, 0] | 1 |
| slice_row | end | [-2147483648, 2147483647] | 2 |
| triangulate | k | [0, 1000001] | 18 |
| ve_size | total | [1, 1] | 1 |
| verify_text | i | [0, 1000001] | 6 |
| verify_text | j | [0, 1000001] | 6 |
| Bound::clamp | v | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Cpd::set | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| assert_close | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 20 |
| assert_close | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 20 |
| assert_close | d | [-Infinity, Infinity] | 16 |
| build_bounds | d | [-2147483648, 2147483647] | 3 |
| build_bounds | p | [-2147483648, 2147483647] | 1 |
| build_node | sum | [0, 0] | 2 |
| column_stats | n | [0, 2147483647] | 1 |
| dagness_flat | d | [-2147483648, 2147483647] | 1 |
| decompose | rest | [-2147483648, 2147483647] | 2 |
| eigen_factor | n | [0, 2147483647] | 1 |
| f_score | recall | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| find_cut | start | [-2147483648, 2147483647] | 1 |
| gradient | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| intra_matrix | d | [-2147483648, 2147483647] | 1 |
| lasso_matrix | d | [-2147483648, 2147483647] | 1 |
| learn | max_iter | [-2147483648, 2147483647] | 1 |
| lu_decompose | n | [0, 2147483647] | 1 |
| lu_decompose | p | [0, 2147483646] | 6 |
| midpoint_dot | i | [0, 1000001] | 24 |
| midpoint_dot | k | [-2147483648, 2147483647] | 4 |
| midpoint_dot | n | [-2147483648, 2147483647] | 2 |
| objective | l1_a | [0, 0] | 1 |
| objective | l1_w | [0, 0] | 1 |
| ordinal_loss | n | [-2147483648, 2147483647] | 1 |
| python_round | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rand_int | value | [-2147483648, 2147483647] | 1 |
| reject_split | k | [-2147483648, 2147483647] | 1 |
| repeat_value | n | [-2147483648, 2147483647] | 1 |
| repeated | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| slice_copy | len | [-2147483648, 2147483647] | 1 |
| slice_rows | end | [-2147483648, 2147483647] | 1 |
| solve | restarts | [0, 1000001] | 6 |
| state_counts | k | [-1, 2147483646] | 3 |
| ve_index | index | [0, 0] | 1 |
| Matrix::scale | k | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Matrix::zeros | c | [-2147483648, 2147483647] | 1 |
| Matrix::zeros | r | [-2147483648, 2147483647] | 1 |
| Rng::gumbel | loc | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Rng::normal | loc | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Rng::rand_int | n | [-2147483648, 2147483647] | 1 |
| Rng::uniform | hi | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Rng::uniform | lo | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Table::assign | n | [0, 2147483647] | 1 |
| Tensor::scale | k | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Tensor::sum | acc | [0, 0] | 1 |
| acyclic_start | d | [-2147483648, 2147483647] | 1 |
| cached_eval | rho | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| calculate_adj | n | [0, 2147483647] | 1 |
| chain_data | seed | [0, 1073741823] | 4 |
| concat_cols | off | [0, 0] | 1 |
| concat_rows | off | [0, 0] | 1 |
| core_mean | total | [0, 0] | 1 |
| count_entries | n | [0, 1000001] | 6 |
| decompose | index | [-2147483648, 2147483647] | 2 |
| find_cut | length | [-2147483648, 2147483647] | 1 |
| from_numpy | seed | [-2147483648, 2147483647] | 1 |
| gram_matrix | acc | [0, 0] | 4 |
| identity_flat | n | [-2147483648, 2147483647] | 1 |
| int_range | start | [-2147483648, 2147483647] | 2 |
| intra_matrix | d2 | [-2147483648, 2147483647] | 1 |
| lasso_matrix | d2 | [-2147483648, 2147483647] | 1 |
| lbfgsb | max_iter | [-2147483648, 2147483647] | 1 |
| learn_weights | h | [9.999999999999998e+307, 9.999999999999998e+307] | 1 |
| learn_weights | n | [0, 2147483647] | 1 |
| least_squares | s | [0, 0] | 2 |
| make_data | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| midpoint_dot | ai | [-2147483648, 2147483647] | 2 |
| midpoint_dot | bi | [-2147483648, 2147483647] | 2 |
| midpoint_dot | hi | [-2147483648, 2147483647] | 2 |
| midpoint_dot | lo | [-2147483648, 2147483647] | 2 |
| normal_column | n | [-2147483648, 2147483647] | 1 |
| normal_matrix | k | [-2147483648, 2147483647] | 2 |
| normal_matrix | n | [-2147483648, 2147483647] | 2 |
| normal_sample | n | [-2147483648, 2147483647] | 1 |
| numeric_frame | n | [60, 60] | 1 |
| objective | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 3 |
| objective | trace | [0, 0] | 1 |
| reshape_wa | plus | [-2147483648, 2147483647] | 2 |
| seed_bytes | seed | [-2147483648, 2147483647] | 2 |
| single_column | f | [-2147483648, 2147483647] | 2 |
| slice_row | start | [-2147483648, 2147483647] | 2 |
| uniform | buckets | [-2147483648, 2147483647] | 1 |
| ve_index | stride | [1, 1] | 1 |
| BBN::query | total | [0, 0] | 2 |
| Bound::clamp | out | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DataFrame::row | i | [-2147483648, 2147483647] | 1 |
| Graph::leaf | cols | [-2147483648, 2147483647] | 1 |
| Graph::leaf | rows | [-2147483648, 2147483647] | 1 |
| MDLP::bin_of | bin | [0, 1000001] | 6 |
| Potential::set | v | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Tensor::mean | acc | [0, 0] | 1 |
| Tensor::slice | c0 | [-2147483648, 2147483647] | 1 |
| Tensor::slice | c1 | [-2147483648, 2147483647] | 1 |
| Tensor::slice | r0 | [-2147483648, 2147483647] | 1 |
| Tensor::slice | r1 | [-2147483648, 2147483647] | 1 |
| acyclic_start | d2 | [-2147483648, 2147483647] | 1 |
| array_split | base | [0, 2147483647] | 1 |
| array_split | size | [0, 2147483647] | 2 |
| assert_close | tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 20 |
| build_node | depth | [-2147483648, 2147483647] | 2 |
| chain_data | value | [0, 1] | 3 |
| column_stats | acc | [0, 0] | 1 |
| column_stats | sum | [0, 0] | 1 |
| concat_cols | cols | [0, 0] | 1 |
| concat_rows | rows | [0, 0] | 1 |
| f1_score | correct | [0, 1000001] | 6 |
| fit_model | y_mean | [0, 0] | 1 |
| from_numpy | h_tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_pandas | seed | [-2147483648, 2147483647] | 1 |
| kernel_value | dot | [0, 0] | 1 |
| label_encode | idx | [-2147483648, 2147483647] | 1 |
| lanczos_lgamma | t | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| lanczos_lgamma | z | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| lasso_gradient | d | [-2147483648, 2147483647] | 1 |
| lasso_gradient | n | [-2147483648, 2147483647] | 1 |
| learn | lasso_beta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| learn | ridge_beta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_data | n_cols | [-2147483648, 2147483647] | 1 |
| make_data | n_rows | [-2147483648, 2147483647] | 1 |
| matrix_solve | piv | [0, 1] | 6 |
| mt19937_next | mag | [-1727483681, 0] | 8 |
| pack_grad | offset | [0, 0] | 1 |
| quantile | buckets | [-2147483648, 2147483647] | 1 |
| reject_split | end | [-2147483648, 2147483647] | 1 |
| reshape_wa | minus | [-2147483648, 2147483647] | 2 |
| sample_csv | index | [0, 60] | 6 |
| sample_poisson | n | [0, 2147483647] | 1 |
| scale_y | variance | [0, 0] | 1 |
| slice_copy | start | [-2147483648, 2147483647] | 1 |
| slice_ints | start | [-2147483648, 2147483647] | 2 |
| slice_rows | start | [-2147483648, 2147483647] | 1 |
| table_cpd | factor | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| triangulate | best | [-1, 0] | 6 |
| wrappers_std | acc | [0, 0] | 1 |
| DataFrame::head | n | [-2147483648, 2147483647] | 1 |
| DataFrame::tail | n | [-2147483648, 2147483647] | 1 |
| DistSpec::new | idx | [-2147483648, 2147483647] | 1 |
| Graph::zeros | cols | [-2147483648, 2147483647] | 1 |
| Graph::zeros | rows | [-2147483648, 2147483647] | 1 |
| Matrix::trace | acc | [0, 0] | 1 |
| Rng::gumbel | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Rng::logistic | loc | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Rng::normal | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Table::mean | total | [0, 0] | 1 |
| Tensor::element | i | [-2147483648, 2147483647] | 1 |
| Tensor::element | j | [-2147483648, 2147483647] | 1 |
| array_split | extra | [0, 2147483647] | 2 |
| array_split | start | [0, 2147483647] | 4 |
| assert_close | diff | [-Infinity, Infinity] | 4 |
| assert_weight | tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| cached_eval | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| calculate_adj | acc | [0, 0] | 4 |
| chunk_data | n_rows | [-2147483648, 2147483647] | 1 |
| core_variance | acc | [0, 0] | 1 |
| cpd_product | total | [1, 1] | 1 |
| f_score | precision | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| factor_product | ai | [0, 0] | 2 |
| factor_product | bi | [0, 0] | 2 |
| find_best_split | n | [0, 2147483647] | 1 |
| find_best_split | p | [1, 1000001] | 30 |
| fit_model | y_scale | [1, 1] | 1 |
| from_pandas | h_tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| gp_index | n_splits | [1, 2147483647] | 1 |
| gradient | lambda_a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| gradient | lambda_w | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| identity_matrix | n | [-2147483648, 2147483647] | 1 |
| index_range | start | [-2147483648, 2147483647] | 1 |
| infer_value | value | [0, 0] | 1 |
| lanczos_lgamma | zz | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| lasso_gradient | d2 | [-2147483648, 2147483647] | 1 |
| lasso_objective | d | [-2147483648, 2147483647] | 1 |
| lasso_objective | n | [-2147483648, 2147483647] | 1 |
| learn | w_threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| learn_weights | rho | [-10000000000, 10000000000] | 26 |
| midpoint_dot | half | [1, 1073741823] | 4 |
| mini_predict | best | [0, 1000000] | 6 |
| minimize | max_iter | [-2147483648, 2147483647] | 1 |
| mt19937_next | mag0 | [0, 0] | 2 |
| mt19937_next | mag1 | [-1727483681, -1727483681] | 2 |
| next_random | state | [-2147483648, 2147483647] | 1 |
| parent_column | row | [-2147483648, 2147483647] | 2 |
| parse_float | first | [-2147483648, 2147483647] | 8 |
| round_to | decimals | [-2147483648, 2147483647] | 1 |
| scaled_cpd | factor | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| shifted_cpd | delta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| slice_entropy | end | [-2147483648, 2147483647] | 1 |
| symmetric_eigen | n | [0, 2147483647] | 1 |
| symmetric_eigen | p | [0, 0] | 10 |
| symmetric_eigen | q | [1, 1] | 10 |
| to_rows | n_columns | [0, 2147483647] | 1 |
| wrappers_corr | cov | [0, 0] | 1 |
| zeros_matrix | cols | [-2147483648, 2147483647] | 1 |
| zeros_matrix | rows | [-2147483648, 2147483647] | 1 |
| Bound::fixed | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Bound::range | lower | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Bound::range | upper | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Factor::new | values | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Graph::from_rows | r | [0, 2147483647] | 1 |
| MDLP::bin_of | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Matrix::identity | n | [-2147483648, 2147483647] | 1 |
| Matrix::inf_norm | s | [0, 0] | 2 |
| NodeCpd::get | state | [-2147483648, 2147483647] | 1 |
| Rng::permutation | n | [-2147483648, 2147483647] | 1 |
| Rng::standard_t | df | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Scores::new | recall | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Tensor::slice | cols | [-2147483648, 2147483647] | 1 |
| Tensor::slice | rows | [-2147483648, 2147483647] | 1 |
| assignment_index | k | [-1, 2147483646] | 3 |
| build_dist_types | d | [-2147483648, 2147483647] | 1 |
| card_product | total | [1, 1] | 1 |
| categorical_loss | n | [-2147483648, 2147483647] | 1 |
| concat_cols | offset | [0, 0] | 2 |
| concat_rows | offset | [0, 0] | 2 |
| index_assignment | k | [-1, 2147483646] | 6 |
| lasso_gradient | rho | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| lstrip_chars | start | [0, 1000001] | 6 |
| matrix_inverse | piv | [0, 1] | 6 |
| mdlp_reshape | width | [-2147483648, 2147483647] | 1 |
| midpoint_dot | count | [1, 2147483647] | 6 |
| midpoint_dot | width | [1, 2147483647] | 6 |
| mt19937_next | index | [0, 0] | 2 |
| node_parts | skipped | [0, 3] | 6 |
| normal_column | seed | [-2147483648, 2147483647] | 1 |
| normal_matrix | seed | [-2147483648, 2147483647] | 2 |
| objective | lambda_a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| objective | lambda_w | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| outlier | percentile | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| reject_split | start | [-2147483648, 2147483647] | 1 |
| sample_noise | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| sem_generator | mean | [0, 0] | 13 |
| sem_generator | seed | [-2147483648, 2147483647] | 1 |
| ve_assignment | rest | [-2147483648, 2147483647] | 2 |
| wrappers_column | ix | [-2147483648, 2147483647] | 1 |
| BBN::draw_samples | n | [-2147483648, 2147483647] | 1 |
| CpdTable::get | state | [-2147483648, 2147483647] | 1 |
| DAGParams::new | beta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| MDLP::new | min_depth | [-2147483648, 2147483647] | 1 |
| MDLP::new | min_split | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Matrix::from_flat | c | [-2147483648, 2147483647] | 1 |
| Matrix::from_flat | r | [-2147483648, 2147483647] | 1 |
| Matrix::from_rows | r | [0, 2147483647] | 1 |
| NodeCpd::get | config | [-2147483648, 2147483647] | 1 |
| Potential::absorb | m | [0, 0] | 2 |
| Rng::logistic | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Scores::new | support | [-2147483648, 2147483647] | 1 |
| Table::slice_rows | i | [0, 2147483647] | 2 |
| build_params | offset | [0, 0] | 1 |
| chunk_data | n_chunks | [-2147483648, 2147483647] | 1 |
| core_assert_close | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| core_assert_close | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| core_assert_close | d | [-Infinity, Infinity] | 1 |
| discretize_column | n | [0, 2147483647] | 1 |
| from_numpy | max_iter | [-2147483648, 2147483647] | 2 |
| index_of_node | index | [0, 1000001] | 6 |
| infer_value | int_len | [-1, 1000000] | 1 |
| lasso_gradient | beta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| lasso_objective | rho | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| learn_weights | alpha | [0, 0] | 1 |
| learn_weights | h_new | [9.999999999999998e+307, 9.999999999999998e+307] | 1 |
| learn_weights | h_tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| learn_weights | rho_c | [-1000000000, 1000000000] | 25 |
| least_squares | ridge | [1, 1] | 1 |
| parent_column | index | [0, 0] | 2 |
| parse_float | int_len | [-2147483648, 2147483647] | 2 |
| pass_message | source | [-2147483648, 2147483647] | 1 |
| pass_message | target | [-2147483648, 2147483647] | 1 |
| render_float | number | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| row_key | placeholder | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| sem_generator | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| slice_entropy | start | [-2147483648, 2147483647] | 1 |
| split_csv_records | i | [0, 1000010] | 829 |
| state_counts | column | [0, 0] | 2 |
| state_counts | n_cols | [1, 1] | 1 |
| state_counts | stride | [1, 1] | 1 |
| symmetric_eigen | off | [0, 0] | 5 |
| ve_assignment | index | [-2147483648, 2147483647] | 2 |
| wrappers_corr | var_a | [0, 0] | 1 |
| wrappers_corr | var_b | [0, 0] | 1 |
| wrappers_mean | total | [0, 0] | 1 |
| CpdTable::get | column | [-2147483648, 2147483647] | 1 |
| DAGParams::new | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DistType::binary | idx | [-2147483648, 2147483647] | 1 |
| Factor::equals | count | [0, 1000001] | 6 |
| NotearsMLP::new | seed | [-2147483648, 2147483647] | 1 |
| Potential::get | index | [0, 0] | 1 |
| Potential::set | index | [0, 0] | 1 |
| Scores::new | f1_score | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| SepSet::new | clique_a | [-2147483648, 2147483647] | 1 |
| SepSet::new | clique_b | [-2147483648, 2147483647] | 1 |
| Table::slice_rows | to | [-2147483648, 2147483647] | 1 |
| Tensor::add_scalar | k | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Tensor::reshape | cols | [-2147483648, 2147483647] | 1 |
| Tensor::reshape | rows | [-2147483648, 2147483647] | 1 |
| Tensor::sum_last | acc | [0, 0] | 2 |
| array_split | n_splits | [-2147483648, 2147483647] | 2 |
| evidence_factor | card | [-2147483648, 2147483647] | 1 |
| from_pandas | max_iter | [-2147483648, 2147483647] | 2 |
| full_flags | num_nodes | [-2147483648, 2147483647] | 2 |
| h_func | original_size | [0, 0] | 1 |
| index_of_node | factor | [-2147483648, 2147483647] | 1 |
| infer_value | frac_len | [-1000000, 999999] | 2 |
| kernel_value | squared | [0, 0] | 1 |
| label_encode | encoded | [-999999, 1000001] | 12 |
| lasso_gradient | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| lasso_objective | beta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| learn_weights | n_iter | [0, 1000001] | 6 |
| modify_h_tensor | orig | [-2147483648, 2147483647] | 1 |
| parse_float | frac_len | [-2147483648, 2147483647] | 2 |
| potential_size | total | [1, 1] | 1 |
| prf_divide | numerator | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| wrappers_index_of | ix | [-1, 2147483646] | 3 |
| BBN::child_names | node | [-2147483648, 2147483647] | 1 |
| DistType::ordinal | idx | [-2147483648, 2147483647] | 1 |
| DistType::poisson | idx | [-2147483648, 2147483647] | 1 |
| Edge::weighted | weight | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Graph::from_flat | cols | [-2147483648, 2147483647] | 1 |
| Graph::from_flat | rows | [-2147483648, 2147483647] | 1 |
| Matrix::inf_norm | best | [0, 0] | 1 |
| NodeCpd::n_cols | total | [1, 1] | 1 |
| Scores::new | precision | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| TabularCPD::get | state | [-2147483648, 2147483647] | 1 |
| TabularCPD::set | state | [-2147483648, 2147483647] | 1 |
| TabularCPD::set | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| categorical_loss | best | [0, 1000000] | 6 |
| classifier_impurity | h | [0, 0] | 1 |
| clique_sepsets | clique | [-2147483648, 2147483647] | 1 |
| constant_table | n_rows | [-2147483648, 2147483647] | 1 |
| core_assert_close | tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| evidence_factor | state | [-2147483648, 2147483647] | 1 |
| from_numpy | lasso_beta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_numpy | ridge_beta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_numpy_lasso | beta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_pandas_dynamic | p | [-2147483648, 2147483647] | 1 |
| index_assignment | rest | [-2147483648, 2147483647] | 2 |
| infer_value | int_start | [0, 1] | 1 |
| introduced_arcs | count | [0, 1000004] | 11 |
| lasso_objective | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| lasso_objective | total | [0, 0] | 1 |
| lasso_objective | trace | [0, 0] | 1 |
| learn_weights | alpha_c | [0, 0] | 5 |
| learn_weights_lasso | h | [9.999999999999998e+307, 9.999999999999998e+307] | 1 |
| learn_weights_lasso | n | [0, 2147483647] | 1 |
| missing_cell | lv_index | [-2147483648, 2147483647] | 2 |
| multivariate_normal | n | [0, 2147483647] | 1 |
| parse_cardinality | acc | [0, 0] | 1 |
| parse_float | int_start | [-2147483648, 2147483647] | 2 |
| random_structure | seed | [-2147483648, 2147483647] | 1 |
| regressor_impurity | sq | [0, 0] | 1 |
| slice_entropy | classes | [0, 1000001] | 6 |
| slice_entropy | entropy | [0, 0] | 1 |
| states_to_df | max_card | [0, 0] | 1 |
| symmetric_eigen | sweep | [0, 30] | 6 |
| BBN::parent_names | node | [-2147483648, 2147483647] | 1 |
| CpdTable::n_cols | total | [1, 1] | 1 |
| DAGParams::update | beta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DistTypeBinary::loss | n | [0, 2147483647] | 1 |
| Rng::exponential | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Table::slice_rows | from | [-2147483648, 2147483647] | 1 |
| TabularCPD::get | column | [-2147483648, 2147483647] | 1 |
| TabularCPD::set | column | [-2147483648, 2147483647] | 1 |
| assert_weight | expected | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| assignment_index | index | [0, 0] | 1 |
| build_join_tree | chosen | [-1, 0] | 15 |
| build_regressor_tree | n | [0, 2147483647] | 1 |
| categorical_loss | shift | [-1.0000000000000002e+300, -1.0000000000000002e+300] | 1 |
| cholesky_with_jitter | n | [0, 2147483647] | 1 |
| classifier_impurity | sq | [0, 0] | 1 |
| conditional_sample | acc | [0, 0] | 5 |
| convert_realisations | i | [-2147483648, 2147483647] | 4 |
| convert_realisations | p | [-2147483648, 2147483647] | 1 |
| convert_realisations | r | [0, 1000001] | 12 |
| erdos_renyi_flags | edge | [0, 1] | 8 |
| expand_categorical | idx | [-2147483648, 2147483647] | 1 |
| find_best_split | n_left | [1, 1000000] | 25 |
| from_numpy | w_threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| from_numpy_lasso | h_tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_pandas | lasso_beta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_pandas | ridge_beta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_pandas_lasso | beta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| ground_truth_a_edges | d | [0, 2147483647] | 1 |
| index_assignment | index | [-2147483648, 2147483647] | 2 |
| infer_value | frac_start | [0, 1000001] | 2 |
| learn_weights | lambda_a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| learn_weights | lambda_w | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| learn_weights | max_iter | [-2147483648, 2147483647] | 2 |
| marginal_of_node | total | [0, 0] | 1 |
| missing_cell | row_index | [-2147483648, 2147483647] | 2 |
| ordinal_log_cum_odds | i | [0, 1000000] | 3 |
| ordinal_log_cum_odds | j | [0, 1000004] | 12 |
| ordinal_log_cum_odds | n | [-2147483648, 2147483647] | 1 |
| parse_float | frac_start | [-2147483648, 2147483647] | 2 |
| prf_divide | denominator | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| random_structure | index | [0, 1000001] | 6 |
| random_structure | state | [-65536, 65536] | 2 |
| regressor_impurity | sum | [0, 0] | 1 |
| regressor_proxy | n_left | [-2147483648, 2147483647] | 2 |
| square_weight_matrix | d | [-2147483648, 2147483647] | 1 |
| Cpd::column_index | index | [0, 0] | 1 |
| DAGParams::update | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DAGRegressor::score | sum | [0, 0] | 1 |
| DistTypeOrdinal::loss | n | [0, 2147483647] | 1 |
| DistTypePoisson::loss | n | [0, 2147483647] | 1 |
| Distributions::of | count | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| MDLPArgs::new | min_depth | [-2147483648, 2147483647] | 1 |
| MDLPArgs::new | min_split | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Table::group_by_sum | acc | [0, 0] | 3 |
| Table::slice_rows | start | [0, 2147483647] | 1 |
| Tensor::sum_squares | acc | [0, 0] | 1 |
| assignment_index | stride | [1, 1] | 1 |
| build_classifier_tree | n | [0, 2147483647] | 1 |
| card_product_from | start | [-2147483648, 2147483647] | 2 |
| card_product_from | total | [1, 1] | 2 |
| classifier_proxy | n_left | [-2147483648, 2147483647] | 2 |
| collect_evidence | sender | [-2147483648, 2147483647] | 1 |
| drop_program_path | count | [-2147483648, 2147483647] | 2 |
| drop_program_path | index | [-2147483648, 2147483647] | 8 |
| find_best_split | n_right | [-1000000, 2147483646] | 25 |
| from_pandas | w_threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| from_pandas_lasso | h_tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_structure | seed | [-2147483648, 2147483647] | 1 |
| gp_index | max_chunk_size | [-2147483648, 2147483647] | 1 |
| learn_weights_lasso | rho | [-10000000000, 10000000000] | 26 |
| make_categorical | n_cols | [-2147483648, 2147483647] | 1 |
| make_categorical | n_rows | [-2147483648, 2147483647] | 1 |
| mini_predict | best_value | [-1, -1] | 2 |
| observed_cell | row_index | [-2147483648, 2147483647] | 2 |
| random_structure | source | [0, 1000000] | 24 |
| random_structure | target | [1, 1000001] | 6 |
| regressor_proxy | n_right | [-2147483648, 2147483647] | 2 |
| sample_poisson | max_seen | [0, 0] | 2 |
| sem_generator | n_samples | [-2147483648, 2147483647] | 1 |
| sem_generator | noise_std | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| sort_by_feature | feature | [-2147483648, 2147483647] | 1 |
| square_weight_matrix | m1 | [-2147483648, 2147483647] | 1 |
| symmetric_eigen | max_off | [0, 0] | 2 |
| wrappers_assert_close | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| wrappers_assert_close | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| wrappers_assert_close | d | [-Infinity, Infinity] | 1 |
| DAGParams::new | threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DistType::continuous | idx | [-2147483648, 2147483647] | 1 |
| DistTypeBinary::loss | acc | [0, 0] | 1 |
| Kernel::rbf | length_scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| TabularCPD::n_cols | total | [1, 1] | 1 |
| build_join_tree | inserted | [0, 1000001] | 6 |
| classifier_proxy | n_right | [-2147483648, 2147483647] | 2 |
| classifier_proxy | sq_left | [0, 0] | 2 |
| cpd_multiplication | total | [0, 0] | 2 |
| erdos_renyi_flags | degree | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| expand_categorical | n_cat | [0, 2147483647] | 1 |
| find_best_split | sum_left | [0, 0] | 5 |
| from_numpy_detailed | seed | [-2147483648, 2147483647] | 1 |
| from_numpy_dynamic | h_tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_numpy_with_status | n | [0, 2147483647] | 1 |
| generate_structure | w_max | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_structure | w_min | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| infer_value | digits_start | [1, 1000002] | 1 |
| learn_weights_lasso | beta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| max_cpd_difference | delta | [0, 0] | 1 |
| ordinal_log_cum_odds | idx | [-2147483648, 2147483647] | 1 |
| parse_float | exponent_end | [-2147483648, 2147483647] | 2 |
| potential_strides | stride | [1, 1] | 1 |
| random_structure | n_nodes | [-2147483648, 2147483647] | 1 |
| regressor_proxy | sum_left | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| sample_poisson | max_count | [-2147483648, 2147483647] | 1 |
| standardized_values | mean | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| structure_from_columns | d | [-2147483648, 2147483647] | 1 |
| structure_from_weights | d | [-2147483648, 2147483647] | 1 |
| DistType::categorical | idx | [-2147483648, 2147483647] | 1 |
| DistTypeOrdinal::loss | acc | [0, 0] | 1 |
| DistTypePoisson::loss | acc | [0, 0] | 1 |
| JoinTree::marginal | clique | [-1, 0] | 3 |
| SepSet::new | clique_a_size | [-2147483648, 2147483647] | 1 |
| SepSet::new | clique_b_size | [-2147483648, 2147483647] | 1 |
| classifier_proxy | sq_right | [0, 0] | 2 |
| find_best_split | n_visited | [0, 1000001] | 6 |
| find_best_split | sum_total | [0, 0] | 5 |
| from_numpy_lasso | max_iter | [-2147483648, 2147483647] | 1 |
| from_pandas_detailed | seed | [-2147483648, 2147483647] | 1 |
| from_pandas_dynamic | h_tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_binary_data | seed | [-2147483648, 2147483647] | 1 |
| generate_structure | degree | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| intra_topological_order | d | [0, 2147483647] | 1 |
| learn_weights | w_threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| learn_weights_lasso | alpha | [0, 0] | 1 |
| learn_weights_lasso | h_new | [9.999999999999998e+307, 9.999999999999998e+307] | 1 |
| learn_weights_lasso | h_tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| learn_weights_lasso | rho_c | [-1000000000, 1000000000] | 25 |
| regressor_proxy | sum_right | [-Infinity, Infinity] | 2 |
| regressor_proxy | sum_total | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| standardized_values | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| wrappers_assert_close | tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DAGRegressor::score | ss_res | [0, 0] | 1 |
| DAGRegressor::score | ss_tot | [0, 0] | 1 |
| DistTypeContinuous::loss | n | [0, 2147483647] | 1 |
| JoinTree::potential | clique | [-2147483648, 2147483647] | 1 |
| NotearsMLP::new | lasso_beta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| NotearsMLP::new | n_features | [-2147483648, 2147483647] | 1 |
| NotearsMLP::new | ridge_beta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Rng::standard_t | chi_square | [0, 0] | 1 |
| Rng::uniform_bounded | bound | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Tensor::layernorm_last | eps | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| conditional_sample | epsilon | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| distribute_evidence | sender | [-2147483648, 2147483647] | 1 |
| find_best_split | best_proxy | [0, 0] | 1 |
| from_pandas_lasso | max_iter | [-2147483648, 2147483647] | 1 |
| generate_inter_structure | p | [-2147483648, 2147483647] | 1 |
| infer_value | exponent_start | [0, 1000000] | 2 |
| initialise_node_cpd | n_cols | [1, 1] | 1 |
| learn_weights_lasso | n_iter | [0, 1000001] | 6 |
| make_categorical | n_classes | [-2147483648, 2147483647] | 1 |
| midpoint_sum_of_squares | hi | [-2147483648, 2147483647] | 1 |
| midpoint_sum_of_squares | lo | [-2147483648, 2147483647] | 1 |
| parse_float | exponent_start | [-2147483648, 2147483647] | 2 |
| projected_gradient_norm | gi | [0, 0] | 2 |
| regressor_params | max_depth | [-2147483648, 2147483647] | 1 |
| sample_count_from_latent | n | [0, 2147483647] | 1 |
| train_accurate | zero_repeat | [-2147483648, 2147483647] | 1 |
| train_data_discrete | bucket | [0, 4] | 2 |
| DAGClassifier::predict | best | [0, 1000000] | 6 |
| DAGParams::update | threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DataFrame::group_by_sum | acc | [0, 0] | 3 |
| DistTypeCategorical::loss | n | [0, 2147483647] | 1 |
| TabularCPD::normalize | total | [0, 0] | 2 |
| Tensor::layernorm_last | mean | [0, 0] | 2 |
| apply_threshold | w_threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| build_classifier_tree | index | [0, 1000001] | 12 |
| categorical_loss | best_value | [-1.0000000000000002e+300, -1.0000000000000002e+300] | 2 |
| cholesky_with_jitter | jitter | [-100000000, 100000000] | 6 |
| classifier_params | max_depth | [-2147483648, 2147483647] | 1 |
| convert_realisations | source | [-2147483648, 2147483647] | 12 |
| discretize_column | min_depth | [-2147483648, 2147483647] | 1 |
| discretize_column | min_split | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| erdos_renyi_flags | num_nodes | [-2147483648, 2147483647] | 2 |
| factor_evidence_index | index | [0, 0] | 1 |
| from_numpy_dynamic | lambda_a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_numpy_dynamic | lambda_w | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_numpy_dynamic | max_iter | [-2147483648, 2147483647] | 1 |
| initialize_potentials | value | [1, 1] | 3 |
| learn_dynamic_structure | rho | [-10000000000, 10000000000] | 26 |
| learn_weights_lasso | alpha_c | [0, 0] | 5 |
| maximum_likelihood_cpds | col | [0, 0] | 4 |
| midpoint_sum_of_squares | mid | [-2147483648, 2147483647] | 1 |
| neighbouring_cliques | clique | [-2147483648, 2147483647] | 1 |
| sample_binary_from_latent | n | [0, 2147483647] | 1 |
| sem_generator | root_node_len | [0, 1] | 1 |
| DAGClassifier::score | correct | [0, 1000001] | 6 |
| DistTypeContinuous::loss | acc | [0, 0] | 1 |
| DistTypeOrdinal::get_probs | n | [0, 2147483647] | 1 |
| NodeCpd::parent_indices | rest | [0, 0] | 2 |
| barabasi_albert_flags | degree | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| build_node | n_known_constants | [-2147483648, 2147483647] | 2 |
| estimate_cpd_bayesian | pseudo | [1, 1] | 1 |
| find_best_split | best_feature | [-1, -1] | 1 |
| from_numpy_detailed | max_iter | [-2147483648, 2147483647] | 1 |
| from_numpy_lasso | w_threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_numpy_with_status | h_tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_pandas_dynamic | lambda_a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_pandas_dynamic | lambda_w | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_pandas_dynamic | max_iter | [-2147483648, 2147483647] | 1 |
| generate_inter_structure | neg | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_structure | num_nodes | [-2147483648, 2147483647] | 1 |
| generate_structure_dynamic | p | [-2147483648, 2147483647] | 1 |
| initialise_network_cpds | seed | [-2147483648, 2147483647] | 1 |
| learn_weights_lasso | max_iter | [-2147483648, 2147483647] | 1 |
| nonlinear_sem_generator | seed | [-2147483648, 2147483647] | 1 |
| ordinal_log_cum_odds | running | [0, 0] | 1 |
| projected_gradient_norm | best | [0, 0] | 1 |
| wrappers_test_graph_gen | seed | [-2147483648, 2147483647] | 1 |
| BBN::draw_samples_with_seed | i | [0, 1000001] | 18 |
| BBN::draw_samples_with_seed | n | [-2147483648, 2147483647] | 1 |
| CpdTable::column_configs | rest | [0, 0] | 2 |
| DistTypeCategorical::loss | acc | [0, 0] | 1 |
| DynamicDataTransformer::new | p | [-2147483648, 2147483647] | 1 |
| JoinTree::marginal | node_index | [-2147483648, 2147483647] | 1 |
| JoinTreeForest::n_trees | count | [0, 1000001] | 6 |
| JoinTreeForest::new | n_cliques | [-2147483648, 2147483647] | 1 |
| StructureModel::remove_edge | i | [0, 1000001] | 6 |
| StructureModel::remove_edge | j | [0, 1000001] | 6 |
| TabularCPD::new | variable_card | [-2147483648, 2147483647] | 1 |
| classifier_impurity | n_classes | [-2147483648, 2147483647] | 1 |
| compare_result_with_ideal | sum | [0, 0] | 5 |
| count_unique_rows | placeholder | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| create_weight_matrix | min_mask | [1, 1] | 2 |
| from_pandas_detailed | max_iter | [-2147483648, 2147483647] | 1 |
| from_pandas_lasso | w_threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_continuous_data | seed | [-2147483648, 2147483647] | 1 |
| generate_count_dataframe | seed | [-2147483648, 2147483647] | 1 |
| generate_inter_structure | seed | [-2147483648, 2147483647] | 1 |
| learn_dynamic_structure | alpha | [0, 0] | 1 |
| learn_dynamic_structure | h_new | [9.999999999999998e+307, 9.999999999999998e+307] | 1 |
| learn_dynamic_structure | h_tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| learn_dynamic_structure | rho_c | [-1000000000, 1000000000] | 25 |
| maximum_likelihood_cpds | total | [0, 0] | 3 |
| nonlinear_sem_generator | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| validate_zero_inflation | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| JoinTreeCliqueNode::new | clique | [-2147483648, 2147483647] | 1 |
| TabularCPD::column_index | index | [0, 0] | 1 |
| build_bounds | hidden_layer_bnds | [-2147483648, 2147483647] | 1 |
| create_weight_matrix | n_columns | [0, 0] | 1 |
| find_best_split | best_threshold | [0, 0] | 1 |
| from_numpy_detailed | lasso_beta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_numpy_detailed | ridge_beta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_numpy_dynamic | w_threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_numpy_lasso_with_status | n | [0, 2147483647] | 1 |
| generate_binary_data | n_samples | [-2147483648, 2147483647] | 1 |
| generate_binary_dataframe | seed | [-2147483648, 2147483647] | 1 |
| generate_inter_structure | w_max | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_inter_structure | w_min | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| learn_dynamic_structure | n_iter | [0, 1000001] | 6 |
| maximum_likelihood_cpds | n_cols | [1, 1] | 2 |
| mean_absolute_difference | count | [0, 1000001] | 6 |
| mean_absolute_difference | total | [0, 0] | 1 |
| midpoint_row_sum_of_squares | hi | [-2147483648, 2147483647] | 1 |
| midpoint_row_sum_of_squares | lo | [-2147483648, 2147483647] | 1 |
| wrappers_calculate_proba | joint | [0, 0] | 1 |
| wrappers_test_graph_gen | weight | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| BBN::draw_samples_with_seed | acc | [0, 0] | 3 |
| NotearsMLP::new | nonlinear_clamp | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| StructureModel::find_cycle | grey | [1, 1] | 1 |
| TabularCPD::column_index | stride | [1, 1] | 1 |
| TabularCPD::is_normalized | total | [0, 0] | 2 |
| Tensor::layernorm_last | variance | [0, 0] | 2 |
| barabasi_albert_flags | num_nodes | [-2147483648, 2147483647] | 2 |
| compare_result_with_ideal | count | [0, 1000001] | 6 |
| from_numpy_detailed | w_threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_numpy_with_status | max_iter | [-2147483648, 2147483647] | 1 |
| from_pandas_detailed | lasso_beta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_pandas_detailed | ridge_beta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_pandas_dynamic | w_threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| gen_stationary_dyn_net_and_df | p | [-2147483648, 2147483647] | 1 |
| generate_dataframe_dynamic | seed | [-2147483648, 2147483647] | 1 |
| generate_inter_structure | degree | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_structure_dynamic | seed | [-2147483648, 2147483647] | 1 |
| learn_dynamic_structure | alpha_c | [0, 0] | 5 |
| learn_dynamic_structure | h_value | [9.999999999999998e+307, 9.999999999999998e+307] | 1 |
| midpoint_row_sum_of_squares | mid | [-2147483648, 2147483647] | 1 |
| sample_binary_from_latent | label | [0, 1] | 2 |
| sample_binary_from_latent | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| BBN::draw_samples_with_seed | seed | [-2147483648, 2147483647] | 1 |
| EMSingleLatentVariable::new | seed | [-2147483648, 2147483647] | 1 |
| LocallyConnected::new | num_linear | [-2147483648, 2147483647] | 1 |
| Potential::marginalize | new_index | [0, 0] | 2 |
| StructureModel::find_cycle | black | [2, 2] | 1 |
| StructureModel::find_cycle | white | [0, 0] | 1 |
| TreeParams::new | min_samples_leaf | [-2147483648, 2147483647] | 1 |
| factor_first_axis | evidence_index | [-2147483648, 2147483647] | 1 |
| from_pandas_detailed | w_threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_binary_data | noise_scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_inter_structure | w_decay | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| learn_dynamic_structure | lambda_a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| learn_dynamic_structure | lambda_w | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| learn_dynamic_structure | max_iter | [-2147483648, 2147483647] | 1 |
| table_value_index | variable_state | [-2147483648, 2147483647] | 1 |
| TreeParams::new | min_samples_split | [-2147483648, 2147483647] | 1 |
| find_best_split | n_drawn_constants | [0, 1000001] | 6 |
| find_best_split | n_found_constants | [0, 1000001] | 6 |
| find_best_split | n_known_constants | [-2147483648, 2147483647] | 1 |
| find_best_split | n_total_constants | [-2147483648, 2147483647] | 6 |
| from_numpy_lasso_with_status | beta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_pandas_dynamic_with_status | p | [-2147483648, 2147483647] | 1 |
| nonlinear_sem_generator | n_samples | [-2147483648, 2147483647] | 1 |
| nonlinear_sem_generator | noise_std | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| precision_recall_fscore_support | f | [0, 0] | 1 |
| wrappers_test_graph_gen | num_nodes | [-2147483648, 2147483647] | 1 |
| EMSingleLatentVariable::new | n_jobs | [-2147483648, 2147483647] | 1 |
| EMSingleLatentVariable::run | n_runs | [-2147483648, 2147483647] | 1 |
| Potential::zero_unless | value_index | [-1, 0] | 3 |
| from_numpy_lasso_with_status | h_tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_numpy_with_status | w_threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| gen_stationary_dyn_net_and_df | seed | [-2147483648, 2147483647] | 1 |
| generate_continuous_data | n_samples | [-2147483648, 2147483647] | 1 |
| generate_continuous_dataframe | seed | [-2147483648, 2147483647] | 1 |
| generate_count_dataframe | n_samples | [-2147483648, 2147483647] | 1 |
| generate_dataframe_dynamic | burn_in | [-2147483648, 2147483647] | 1 |
| generate_inter_structure | num_nodes | [-2147483648, 2147483647] | 1 |
| generate_structure_dynamic | w_decay | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| precision_recall_fscore_support | tp | [0, 1000001] | 30 |
| sample_categories_from_latent | best | [0, 1000000] | 6 |
| DecisionTreeRegressor::predict | node | [0, 0] | 2 |
| Discretiser::new | outlier_percentile | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DistTypeOrdinal::preprocess_x | count | [0, 1000001] | 12 |
| EMSingleLatentVariable::run | verbose | [-2147483648, 2147483647] | 1 |
| JoinTree::propagate | starting_clique | [-2147483648, 2147483647] | 1 |
| compare_result_with_ideal | avg_delta | [0, 0] | 1 |
| compare_result_with_ideal | max_delta | [-1, -1] | 1 |
| generate_binary_dataframe | n_samples | [-2147483648, 2147483647] | 1 |
| generate_categorical_dataframe | seed | [-2147483648, 2147483647] | 1 |
| generate_inter_structure_with_rng | p | [-2147483648, 2147483647] | 1 |
| generate_inter_structure_with_rng | v | [0, 2147483646] | 2 |
| sample_binary_from_latent | noise_std | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| sample_categories_from_latent | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DecisionTreeClassifier::predict | best | [0, 1] | 6 |
| DecisionTreeClassifier::predict | node | [0, 0] | 2 |
| LocallyConnected::new | input_features | [-2147483648, 2147483647] | 1 |
| estimate_cpd_bayesian | parent_product | [1, 1] | 1 |
| from_numpy_dynamic_with_status | h_tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| gen_stationary_dyn_net_and_df | trials | [-2147483648, 2147483647] | 3 |
| generate_continuous_data | noise_scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_dataframe_dynamic | n_samples | [-2147483648, 2147483647] | 1 |
| generate_structure_dynamic | num_nodes | [-2147483648, 2147483647] | 1 |
| sample_binary_from_latent | n_positive | [0, 1000001] | 6 |
| DistTypeOrdinal::preprocess_x | encoded | [-999999, 1000001] | 12 |
| DistTypeOrdinal::preprocess_x | running | [0, 0] | 1 |
| LocallyConnected::new | output_features | [-2147483648, 2147483647] | 1 |
| from_numpy_lasso_with_status | max_iter | [-2147483648, 2147483647] | 1 |
| from_pandas_dynamic_with_status | h_tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| gen_stationary_dyn_net_and_df | burn_in | [-214748364, 214748364] | 1 |
| gen_stationary_dyn_net_and_df | w_decay | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_binary_dataframe | noise_scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_inter_structure_with_rng | neg | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| gen_stationary_dyn_net_and_df | attempts | [0, 100] | 12 |
| generate_dataframe_dynamic | noise_scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_structure_dynamic | w_max_inter | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_structure_dynamic | w_max_intra | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_structure_dynamic | w_min_inter | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_structure_dynamic | w_min_intra | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| precision_recall_fscore_support | recall | [0, 0] | 1 |
| JoinTreeForest::incident_sepsets | clique | [-2147483648, 2147483647] | 1 |
| extract_thresholds_from_dtree | length_df | [-2147483648, 2147483647] | 1 |
| from_numpy_dynamic_with_status | lambda_a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_numpy_dynamic_with_status | lambda_w | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_numpy_dynamic_with_status | max_iter | [-2147483648, 2147483647] | 1 |
| gen_stationary_dyn_net_and_df | n_samples | [-2147483648, 2147483647] | 1 |
| gen_stationary_dyn_net_and_df | num_nodes | [-2147483648, 2147483647] | 1 |
| generate_continuous_dataframe | n_samples | [-2147483648, 2147483647] | 1 |
| generate_dataframe_dynamic | total_length | [-2147483648, 2147483647] | 1 |
| generate_inter_structure_with_rng | w_max | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_inter_structure_with_rng | w_min | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_structure_dynamic | degree_inter | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_structure_dynamic | degree_intra | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| sample_binary_from_latent | max_imbalance | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| sample_categories_from_latent | n_samples | [0, 2147483647] | 1 |
| sample_categories_from_latent | noise_std | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| StructureModel::add_weighted_edge | weight | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_numpy_lasso_with_status | w_threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_pandas_dynamic_with_status | lambda_a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_pandas_dynamic_with_status | lambda_w | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_pandas_dynamic_with_status | max_iter | [-2147483648, 2147483647] | 1 |
| generate_categorical_dataframe | n_samples | [-2147483648, 2147483647] | 1 |
| generate_inter_structure_with_rng | degree | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_inter_structure_with_rng | n_rows | [-2147483648, 2147483647] | 1 |
| precision_recall_fscore_support | pred_sum | [0, 1000001] | 30 |
| precision_recall_fscore_support | total_tp | [0, 4000000] | 6 |
| precision_recall_fscore_support | true_sum | [0, 1000001] | 30 |
| StructureModel::threshold_till_dag | best_w | [0, 0] | 2 |
| gen_stationary_dyn_net_and_df | noise_scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| gen_stationary_dyn_net_and_df | w_max_inter | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| gen_stationary_dyn_net_and_df | w_max_intra | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| gen_stationary_dyn_net_and_df | w_min_inter | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| gen_stationary_dyn_net_and_df | w_min_intra | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_continuous_dataframe | noise_scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_inter_structure_with_rng | w_decay | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| precision_recall_fscore_support | precision | [0, 0] | 1 |
| DistTypeCategorical::make_node_name | catidx | [-2147483648, 2147483647] | 1 |
| EMSingleLatentVariable::run | stopping_delta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| from_numpy_dynamic_with_status | w_threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| gen_stationary_dyn_net_and_df | degree_inter | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| gen_stationary_dyn_net_and_df | degree_intra | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_categorical_dataframe | noise_scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| precision_recall_fscore_support | total_pred | [0, 4000000] | 6 |
| precision_recall_fscore_support | total_true | [0, 4000000] | 6 |
| InferenceEngine::do_intervention_with | total | [0, 0] | 1 |
| extract_thresholds_from_regressor | length_df | [-2147483648, 2147483647] | 1 |
| from_pandas_dynamic_with_status | w_threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generate_categorical_dataframe | n_categories | [-2147483648, 2147483647] | 1 |
| generate_inter_structure_with_rng | num_nodes | [-2147483648, 2147483647] | 1 |
| sample_count_from_latent | zero_inflation_pct | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| estimate_cpd_bayesian | equivalent_sample_size | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| extract_thresholds_from_classifier | length_df | [-2147483648, 2147483647] | 1 |
| precision_recall_fscore_support | total_support | [0, 0] | 3 |
| generate_count_dataframe | zero_inflation_factor | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| EMSingleLatentVariable::stopping_criteria | delta | [-1, -1] | 1 |
| StructureModel::get_largest_subgraph | best_edges | [0, 0] | 1 |
| get_markov_blanket_data | non_missing_data_factor | [-2147483648, 2147483647] | 1 |
| BayesianNetwork::fit_cpds | equivalent_sample_size | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| gen_stationary_dyn_net_and_df | max_data_gen_trials | [-2147483648, 2147483647] | 1 |
| InferenceEngine::do_intervention_with | distribution | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| EMSingleLatentVariable::new | non_missing_data_factor | [-2147483648, 2147483647] | 1 |
| EMSingleLatentVariable::compute_total_likelihood | total | [0, 0] | 1 |
| StructureModel::remove_edges_below_threshold | threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| BayesianNetwork::fit_node_states_and_cpds | equivalent_sample_size | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |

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

Specification gaps (escalated, no `//@ requires`/`//@ ensures`): `parse_float (src/io/csv.mbt:271)`, `cell (src/io/io_test.mbt:10)`, `drop_program_path (src/cli/run.mbt:102)`, `next_random (src/cli/commands.mbt:351)`, `TabularCPD::get (src/cpd/cpd.mbt:76)`, `TabularCPD::rows (src/cpd/cpd.mbt:96)`, `TabularCPD::normalize (src/cpd/cpd.mbt:109)`, `TabularCPD::column_index (src/cpd/cpd.mbt:143)`, `CpdTable::get (src/cpd/cpd.mbt:227)`, `CpdTable::column_configs (src/cpd/cpd.mbt:236)`, `CpdTable::column_name (src/cpd/cpd.mbt:265)`, `CpdTable::to_dataframe (src/cpd/cpd.mbt:297)`, `state_counts (src/cpd/estimators.mbt:38)`, `estimate_cpd_mle (src/cpd/estimators.mbt:94)`, `assignment_index (src/cpd/pgmpy_utils.mbt:71)`, `table_parent_states (src/cpd/pgmpy_utils.mbt:116)`, `cpd_product (src/cpd/pgmpy_utils.mbt:132)`, `cpd_multiplication (src/cpd/pgmpy_utils.mbt:207)`, `Series::get (src/data/series.mbt:24)`, `Series::filter (src/data/series.mbt:141)`, `DataFrame::to_matrix (src/data/dataframe.mbt:225)`, `DataFrame::apply_rows (src/data/dataframe.mbt:354)`, `DataFrame::group_by_sum (src/data/dataframe.mbt:411)`, `slice_entropy (src/mdlp/mdlp.mbt:87)`, `reject_split (src/mdlp/mdlp.mbt:116)`, `find_cut (src/mdlp/mdlp.mbt:148)`, `get_cut (src/mdlp/mdlp.mbt:179)`, `discretize_column (src/mdlp/mdlp.mbt:211)`, `MDLP::fit (src/mdlp/mdlp.mbt:286)`, `MDLP::transform (src/mdlp/mdlp.mbt:341)`, `reshape (src/mdlp/iris_ground_truth_test.mbt:35)`, `mt19937_next (src/dtree/random.mbt:57)`, `numpy_randint_loop (src/dtree/random.mbt:87)`, `numpy_randint (src/dtree/random.mbt:106)`, `our_rand_r_value (src/dtree/random.mbt:146)`, `rand_int (src/dtree/random.mbt:153)`, `normal_sample (src/dtree/random.mbt:176)`, `classifier_impurity (src/dtree/decision_tree.mbt:217)`, `regressor_impurity (src/dtree/decision_tree.mbt:252)`, `classifier_proxy (src/dtree/decision_tree.mbt:266)`, `find_best_split (src/dtree/decision_tree.mbt:329)`, `build_node (src/dtree/decision_tree.mbt:437)`, `build_classifier_tree (src/dtree/decision_tree.mbt:545)`, `DecisionTreeClassifier::predict (src/dtree/decision_tree.mbt:706)`, `DecisionTreeRegressor::predict (src/dtree/decision_tree.mbt:766)`, `extract_thresholds_from_dtree (src/dtree/decision_tree_tools.mbt:10)`, `extract_thresholds_from_classifier (src/dtree/decision_tree_tools.mbt:27)`, `extract_thresholds_from_regressor (src/dtree/decision_tree_tools.mbt:35)`, `lbfgsb (src/optim/lbfgsb.mbt:79)`, `dot (src/optim/lbfgsb.mbt:227)`, `axpy (src/optim/lbfgsb.mbt:236)`, `least_squares (src/linalg/linalg.mbt:155)`, `symmetric_eigen (src/linalg/linalg.mbt:180)`, `Matrix::from_rows (src/linalg/matrix.mbt:23)`, `Matrix::get (src/linalg/matrix.mbt:51)`, `Matrix::to_rows (src/linalg/matrix.mbt:66)`, `Matrix::transpose (src/linalg/matrix.mbt:79)`, `midpoint_dot (src/linalg/matrix.mbt:102)`, `Matrix::matmul (src/linalg/matrix.mbt:140)`, `midpoint_sum_of_squares (src/linalg/matrix.mbt:201)`, `midpoint_row_sum_of_squares (src/linalg/matrix.mbt:220)`, `Matrix::inf_norm (src/linalg/matrix.mbt:250)`, `Rng::standard_t (src/datagen/rng.mbt:57)`, `quantile (src/datagen/core.mbt:103)`, `sample_poisson (src/datagen/core.mbt:458)`, `Table::row (src/datagen/table.mbt:40)`, `Table::slice_rows (src/datagen/table.mbt:177)`, `kernel_value (src/datagen/kernel.mbt:44)`, `multivariate_normal (src/datagen/kernel.mbt:95)`, `cholesky_with_jitter (src/datagen/kernel.mbt:121)`, `symmetric_eigen (src/datagen/kernel.mbt:148)`, `eigen_factor (src/datagen/kernel.mbt:216)`, `lu_solve (src/datagen/kernel.mbt:276)`, `transpose (src/datagen/kernel.mbt:321)`, `gp_index (src/datagen/kernel.mbt:341)`, `unconditional_sample (src/datagen/kernel.mbt:391)`, `conditional_sample (src/datagen/kernel.mbt:403)`, `select_rows (src/datagen/kernel.mbt:508)`, `array_split (src/datagen/kernel.mbt:520)`, `concat_rows (src/datagen/kernel.mbt:542)`, `select_columns (src/datagen/kernel.mbt:553)`, `generate_inter_structure_with_rng (src/datagen/wrappers.mbt:339)`, `generate_structure_dynamic (src/datagen/wrappers.mbt:434)`, `generate_dataframe_dynamic (src/datagen/wrappers.mbt:528)`, `gen_stationary_dyn_net_and_df (src/datagen/wrappers.mbt:719)`, `wrappers_corr (src/datagen/wrappers_test.mbt:115)`, `wrappers_calculate_proba (src/datagen/wrappers_test.mbt:135)`, `wrappers_column (src/datagen/wrappers_test.mbt:150)`, `build_bbn (src/ebaybbn/bbn.mbt:154)`, `build_bbn_with_domains (src/ebaybbn/bbn.mbt:159)`, `BBN::parent_names (src/ebaybbn/bbn.mbt:230)`, `BBN::child_names (src/ebaybbn/bbn.mbt:239)`, `Potential::get (src/ebaybbn/bbn.mbt:370)`, `Potential::marginalize (src/ebaybbn/bbn.mbt:390)`, `Potential::absorb (src/ebaybbn/bbn.mbt:452)`, `JoinTreeForest::incident_sepsets (src/ebaybbn/bbn.mbt:650)`, `SepSet::insertable (src/ebaybbn/bbn.mbt:658)`, `SepSet::insert (src/ebaybbn/bbn.mbt:663)`, `JoinTree::potential (src/ebaybbn/bbn.mbt:707)`, `introduced_arcs (src/ebaybbn/bbn.mbt:756)`, `priority_func (src/ebaybbn/bbn.mbt:790)`, `triangulate (src/ebaybbn/bbn.mbt:848)`, `build_join_tree (src/ebaybbn/bbn.mbt:1005)`, `initialize_potentials (src/ebaybbn/bbn.mbt:1153)`, `collect_evidence (src/ebaybbn/bbn.mbt:1217)`, `distribute_evidence (src/ebaybbn/bbn.mbt:1236)`, `JoinTree::marginal (src/ebaybbn/bbn.mbt:1267)`, `BBN::query (src/ebaybbn/bbn.mbt:1307)`, `build_bbn_from_conditionals (src/ebaybbn/bbn.mbt:1443)`, `get_original_factors_ordered (src/ebaybbn/utils.mbt:78)`, `get_original_factors (src/ebaybbn/utils.mbt:102)`, `clique_variables (src/ebaybbn/ebaybbn_test.mbt:228)`, `compare_configs (src/network/network.mbt:459)`, `ve_index (src/network/prediction.mbt:38)`, `ve_project (src/network/prediction.mbt:60)`, `ve_multiply (src/network/prediction.mbt:73)`, `ve_sum_out (src/network/prediction.mbt:96)`, `cpd_factor (src/network/prediction.mbt:126)`, `argmax (src/network/prediction.mbt:225)`, `cell (src/network/network_test.mbt:18)`, `build_bounds (src/notears/notears.mbt:87)`, `same_vector (src/notears/notears.mbt:134)`, `cached_exp (src/notears/notears.mbt:147)`, `objective (src/notears/notears.mbt:175)`, `gradient (src/notears/notears.mbt:199)`, `lasso_gradient (src/notears/notears.mbt:250)`, `lasso_matrix (src/notears/notears.mbt:277)`, `projected_gradient_norm (src/notears/notears.mbt:292)`, `learn_weights (src/notears/notears.mbt:358)`, `apply_threshold (src/notears/notears.mbt:463)`, `structure_from_weights (src/notears/notears.mbt:475)`, `structure_from_columns (src/notears/notears.mbt:496)`, `Tensor::slice (src/autodiff/ops.mbt:318)`, `Tensor::element (src/autodiff/ops.mbt:347)`, `concat_cols (src/autodiff/ops.mbt:358)`, `concat_rows (src/autodiff/ops.mbt:398)`, `Graph::leaf (src/autodiff/tensor.mbt:58)`, `Graph::zeros (src/autodiff/tensor.mbt:72)`, `Graph::from_rows (src/autodiff/tensor.mbt:77)`, `Tensor::get (src/autodiff/tensor.mbt:119)`, `link (src/autodiff/tensor.mbt:162)`, `visit (src/autodiff/tensor.mbt:171)`, `Tensor::backward (src/autodiff/tensor.mbt:191)`, `objective (src/autodiff/autodiff_test.mbt:8)`, `select_columns (src/disttype/base.mbt:226)`, `n_cols (src/disttype/base.mbt:251)`, `logsumexp (src/disttype/math.mbt:34)`, `argmax (src/disttype/math.mbt:89)`, `DistTypeBinary::loss (src/disttype/binary.mbt:9)`, `DistTypeOrdinal::loss (src/disttype/ordinal.mbt:92)`, `DistTypePoisson::preprocess_x (src/disttype/poisson.mbt:6)`, `DistTypePoisson::loss (src/disttype/poisson.mbt:22)`, `DistTypeContinuous::loss (src/disttype/continuous.mbt:6)`, `update_tabu_edges (src/disttype/categorical.mbt:77)`, `update_tabu_nodes (src/disttype/categorical.mbt:111)`, `DistTypeCategorical::loss (src/disttype/categorical.mbt:181)`, `make_data (src/disttype/dist_type_test.mbt:10)`, `make_categorical (src/disttype/dist_type_test.mbt:33)`, `same_vector (src/dynotears/dynotears.mbt:91)`, `cached_exp (src/dynotears/dynotears.mbt:105)`, `intra_matrix (src/dynotears/dynotears.mbt:123)`, `reshape_wa (src/dynotears/dynotears.mbt:140)`, `residual (src/dynotears/dynotears.mbt:171)`, `objective (src/dynotears/dynotears.mbt:182)`, `gradient (src/dynotears/dynotears.mbt:215)`, `build_bounds (src/dynotears/dynotears.mbt:302)`, `acyclic_start (src/dynotears/dynotears.mbt:363)`, `matrices_to_structure_model (src/dynotears/dynotears.mbt:440)`, `matrices_to_pandas_structure_model (src/dynotears/dynotears.mbt:484)`, `apply_threshold (src/dynotears/dynotears.mbt:529)`, `learn_weights (src/dynotears/dynotears.mbt:581)`, `slice (src/dynotears/dynotears_test.mbt:39)`, `slice_row (src/dynotears/dynotears_test.mbt:54)`, `ground_truth_w_edges (src/dynotears/dynotears_test.mbt:211)`, `ground_truth_a_edges (src/dynotears/dynotears_test.mbt:227)`, `product_of_cpds (src/estimator/em.mbt:180)`, `missing_cell (src/estimator/em.mbt:500)`, `EMSingleLatentVariable::e_step (src/estimator/em.mbt:538)`, `EMSingleLatentVariable::compute_total_likelihood (src/estimator/em.mbt:646)`, `card_product_from (src/estimator/cpd.mbt:47)`, `Cpd::get (src/estimator/cpd.mbt:91)`, `Cpd::column_index (src/estimator/cpd.mbt:115)`, `Cpd::normalise (src/estimator/cpd.mbt:135)`, `Cpd::clip (src/estimator/cpd.mbt:161)`, `factor_product (src/estimator/cpd.mbt:267)`, `factor_product_all (src/estimator/cpd.mbt:316)`, `factor_evidence_index (src/estimator/cpd.mbt:366)`, `factor_first_axis (src/estimator/cpd.mbt:384)`, `mt19937_next (src/estimator/rng.mbt:51)`, `decode_column (src/estimator/fixtures.mbt:22)`, `chain_data (src/inference/fixtures.mbt:8)`, `chain_network (src/inference/fixtures.mbt:27)`, `NodeCpd::get (src/inference/inference.mbt:138)`, `NodeCpd::parent_indices (src/inference/inference.mbt:147)`, `conditionals_of (src/inference/inference.mbt:167)`, `standardize_frame (src/dagsklearn/dagsklearn.mbt:333)`, `normal_matrix (src/dagsklearn/dagsklearn_test.mbt:17)`, `roc_curve (src/evaluation/metrics.mbt:85)`, `auc (src/evaluation/metrics.mbt:175)`, `precision_recall_fscore_support (src/evaluation/metrics.mbt:187)`, `decode_column (src/evaluation/fixtures.mbt:48)`, `random_test_data (src/evaluation/fixtures.mbt:64)`, `build_table (src/evaluation/evaluation_test.mbt:13)`, `train_incorrect (src/evaluation/evaluation_test.mbt:50)`, `test_incorrect (src/evaluation/evaluation_test.mbt:75)`, `train_accurate (src/evaluation/evaluation_test.mbt:104)`, `test_random (src/evaluation/evaluation_test.mbt:144)`, `parent_column (src/evaluation/network_interface.mbt:97)`, `quantile (src/discretiser/numpy.mbt:12)`, `bin_counts (src/discretiser/discretiser_test.mbt:33)`, `quantile (src/discretiser/discretiser_test.mbt:50)`, `single_column (src/discretiser/discretiser_strategy.mbt:49)`, `mdlp_reshape (src/discretiser/discretiser_mdlp_test.mbt:52)`, `reshape (src/discretiser/discretiser_strategy_test.mbt:46)`, `DynamicDataTransformer::fit (src/transformers/transformers.mbt:248)`, `select_columns (src/transformers/transformers.mbt:373)`, `cut_on_discontinuity_points (src/transformers/transformers.mbt:401)`, `slice_rows (src/transformers/transformers.mbt:425)`, `convert_realisations (src/transformers/transformers.mbt:444)`, `NotearsMLP::new (src/nonlinear_notears/core.mbt:65)`, `slice_ints (src/nonlinear_notears/core.mbt:150)`, `slice_copy (src/nonlinear_notears/core.mbt:159)`, `square_weight_matrix (src/nonlinear_notears/core.mbt:294)`, `modify_h_tensor (src/nonlinear_notears/core.mbt:316)`, `identity_flat (src/nonlinear_notears/core.mbt:401)`, `gram_matrix (src/nonlinear_notears/core.mbt:424)`, `objective (src/nonlinear_notears/core.mbt:476)`, `same_vector (src/nonlinear_notears/notears.mbt:118)`, `cached_eval (src/nonlinear_notears/notears.mbt:132)`, `build_bounds (src/nonlinear_notears/notears.mbt:171)`, `calculate_adj (src/nonlinear_notears/notears.mbt:213)`, `learn (src/nonlinear_notears/notears.mbt:356)`, `dist_loss (src/nonlinear_notears/distloss.mbt:9)`, `ordinal_loss (src/nonlinear_notears/distloss.mbt:83)`, `ordinal_log_cum_odds (src/nonlinear_notears/distloss.mbt:121)`, `LocallyConnected::new (src/nonlinear_notears/nonlinear.mbt:53)`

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
LunaFlow analyze riantr/moonbit_causalnex@latest --funnel
```

The findings tables above are bounded, so this report may not carry every finding. The ones it does not carry are in the `_findings.jsonl` sidecar beside this file -- one JSON object per finding, with the family, the severity, the function, the file, the line, the scope, the message, the method and the confidence. The sidecar holds EVERY finding the report rendered, so nothing is lost to the bound.

### 10.1 Which code the findings are about

A module's tree can hold a copy of somebody else's code: the toolchain writes a module's vendored dependencies into `.mooncakes`, `moon fetch` writes the modules it fetched into `.repos`, and a project may keep its own checked-in copy under `.ref` -- `riantr/moonbit_openssl` keeps `moonbitlang/core` there, and that directory carries its own `moon.mod`. A finding is the **project's** when its file is not under one of those directories and is not a test file, a **test's** when it is the module's own `*_test.mbt` / `*_wbtest.mbt`, and a **dependency's** when it is under one of those directories. The rule is the FIRST segment of the path, so `md/digest.mbt` is the project's and `md/vendor/digest.mbt` is too; tests are a separate scope so their assertions do not inflate the project total.

| Scope | Findings |
| --- | ---: |
| project | 371 |
| test | 51 |
| dependency | 0 |
| **total** | 422 |

| Family | Project findings | Test findings | Dependency findings | Total |
| --- | ---: | ---: | ---: | ---: |
| TAINT-INDEX | 119 | 15 | 0 | 134 |
| INDEX-OOB | 94 | 12 | 0 | 106 |
| BUDGET-EXCEEDED | 74 | 9 | 0 | 83 |
| INTEGER-OVERFLOW | 61 | 3 | 0 | 64 |
| TAINT-INDEX-RANGE | 20 | 6 | 0 | 26 |
| DIVISION-BY-ZERO | 1 | 6 | 0 | 7 |
| INVALID-CAST | 1 | 0 | 0 | 1 |
| INFINITE-LOOP | 1 | 0 | 0 | 1 |

The counts are the DISTINCT findings -- a finding two layers both reported is one row, exactly as the sidecar has it -- and they are the whole set the tables above rendered, not a sample of it.
Full method description, comparison with Frama-C/TIS, Joern, CodeQL, SVF and Soot, and the acceptance tests are in `docs/design.md`.
