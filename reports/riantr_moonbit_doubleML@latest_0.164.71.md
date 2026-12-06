# LunaFlow analysis report — riantr/moonbit_doubleML@0.164.71

> Trace-driven (dynamic-first) control-flow, data-flow, value-range and slicing analysis for a mooncakes.io module.

## 1. Acquisition and version pinning

| Item | Value |
| --- | --- |
| Requested coordinate | `riantr/moonbit_doubleML@latest` |
| Resolved version | `0.164.71` |
| Pinning strategy | `@latest` resolved through `moon fetch` (local registry index, newest non-yanked version) and pinned to `0.164.71` for ingestion, execution and reporting |
| Source root | `./.repos/riantr/moonbit_doubleML/0.164.71` |
| Declared target | `wasm-gc` |
| Direct dependencies | moonbit-community/sqlite3@0.2.5, moonbitlang/async@0.22.11 |

## 2. Ingestion statistics

| Metric | Value |
| --- | --- |
| Source files parsed | 220 |
| Functions extracted | 2531 |
| Statements understood | 30160 |
| Statements unsupported | 205 |
| Frontend coverage | 99.3% |
| Parse issues | 0 |
| CFG functions | 600 of 1411 — the first 600 in file order; 811 functions had no CFG and can carry no CFG finding |
| Trace events | 516391 |
| Interpreted steps | 101696 |
| Observed functions | 275 |
| Entry selection | every function, PACKAGE BY PACKAGE, each package with its own step budget for the whole package (100000 steps): 1 of the 1 packages spent their budget, and 275 functions were entered |

### 2.1 The packages

The scan ran package by package, and each package was a run of its own with its own step budget. The table says what each one cost.

| Package | Functions entered | Functions skipped | Steps | Trace events | Findings | Its own package step budget |
| --- | --- | --- | --- | --- | --- | --- |
| `` | 275 | 1136 | 101696 | 516339 | 58004 | spent |

| Wall time (analyzer) | 13251 ms |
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
  L1["L1 concrete: 137 findings"]:::l1
  L2["L2 abstract: 3430 findings, 3364 new"]:::l2
  L3["L3 contracts: 0 proved / 0 failed / 0 unknown"]:::l3
  L1 -->|"dedup, escalate"| L2
  L2 -->|"critical functions"| L3
```

| Level | Checks | New vs previous | Functions / VCs | Note |
| --- | --- | --- | --- | --- |
| L1 concrete | 137 findings | — | 275 functions | observed facts |
| L2 abstract | 3430 findings | 3364 | 1411 functions, 273011 steps | exhaustive over the input abstraction |
| L3 contracts | 0 VCs | 0 failed, 0 unknown | 687 critical functions | specs required |

### 3.3 Escalation and specification gaps

Escalated functions (have at least one L1/L2 finding or a contract): `cross_fit_apo`, `normalize_ipw`, `slice_matrix_rows`, `DoubleMLAPO::fit_cluster`, `kfold`, `cluster_sandwich_variance`, `draw_bootstrap_weights`, `DoubleMLAPOS::psi_b_row_at`, `DoubleMLAPOS::psi_a_row_at`, `DoubleMLAPOS::sandwich_se_at`, `DoubleMLAPOS::cluster_sandwich_se_at`, `DoubleMLAPOS::bias_corrected_coef_at`, `DoubleMLAPOS::confint`, `DoubleMLAPOS::causal_contrast`, `check_sample_splitting`, `cross_fit_did`, `DoubleMLDID::fit`, `irm_style_sensitivity_cluster_from_elements`, `GBLearner::fit_weighted`, `predict`, `cross_fit_irm`, `DoubleMLIRM::fit_cluster`, `lpq_score`, `lpq_score_ipw`, `irm_style_sensitivity_cluster`, `plr_score_elements`, `DoubleMLPLR::fit_cluster`, `weighted_xtx_transpose`, `rdd_side`, `DoubleMLRDD::hac_se`, `DoubleMLRDD::cluster_hac_se`, `rdd_rb_side`, `cholesky`, `rdd_design`, `bootstrap_indices`, `sort_indices_by_feature`, `augment_one_col`, `aggregate_coef_se`, `DoubleMLAPO::new`, `DoubleMLAPO::coef`, `DoubleMLAPO::se`, `DoubleMLAPO::confint`, `DoubleMLAPO::predictions_g`, `DoubleMLAPO::predictions_m`, `indicator_level`, `DoubleMLAPO::fit`, `DoubleMLAPO::sandwich_se`, `DoubleMLAPO::cluster_sandwich_se`, `DoubleMLAPO::bias_corrected_coef`, `DoubleMLAPO::bootstrap`, `DoubleMLAPO::tune`, `DoubleMLAPOS::tune`, `DoubleMLAPO::sensitivity_nu2_elements`, `DoubleMLAPO::sensitivity_analysis`, `DoubleMLAPO::sensitivity_analysis_cluster`, `DoubleMLAPOS::new`, `DoubleMLAPOS::fit`, `DoubleMLAPOS::coefs`, `DoubleMLAPOS::ses`, `DoubleMLAPOS::m_inv_1x1_at`, `DoubleMLAPOS::bootstrap`, `DoubleMLAPOS::boot_t_stats`, `DoubleMLAPOS::sensitivity_analysis`, `DoubleMLAPOS::sensitivity_analysis_cluster`, `DoubleMLDIDData::new`, `DoubleMLDID::new`, `DoubleMLDID::coef`, `DoubleMLDID::se`, `DoubleMLDID::confint`, `DoubleMLDID::bootstrap`, `DoubleMLDID::sensitivity_nu2_elements`, `DoubleMLDID::sensitivity_analysis`, `DoubleMLDID::sensitivity_analysis_cluster`, `DoubleMLDID::sandwich_se`, `DoubleMLDID::cluster_sandwich_se`, `DoubleMLDID::bias_corrected_coef`, `DoubleMLDID::tune`, `DoubleMLIRM::new`, `DoubleMLIRM::coef`, `DoubleMLIRM::se`, `DoubleMLIRM::confint`, `filter_indices`, `clip_vec`, `DoubleMLIRM::fit`, `DoubleMLIRM::bootstrap`, `DoubleMLIRM::tune`, `DoubleMLIRM::sensitivity_nu2_elements`, `DoubleMLIRM::sensitivity_analysis`, `DoubleMLIRM::sensitivity_analysis_cluster`, `DoubleMLIRM::sandwich_se`, `DoubleMLIRM::cluster_sandwich_se`, `DoubleMLIRM::bias_corrected_coef`, `silverman_bandwidth`, `sample_sd`, `percentile_sorted`, `gaussian_kde`, `gaussian_kde_weighted`, `DoubleMLLPQData::new`, `DoubleMLLPQ::new`, `DoubleMLLPQ::fit`, `DoubleMLLPQ::bootstrap`, `DoubleMLLPQ::sensitivity_analysis`, `DoubleMLLPQ::sensitivity_analysis_cluster`, `DoubleMLLPQ::confint`, `DoubleMLLPQ::coef`, `DoubleMLLPQ::se`, `DoubleMLLPQ::predictions_g0`, `DoubleMLLPQ::predictions_g1`, `DoubleMLLPQ::predictions_m`, `DoubleMLLPQ::m_inv_1x1`, `DoubleMLLPQ::sandwich_se`, `DoubleMLLPQ::cluster_sandwich_se`, `DoubleMLLPQ::bias_corrected_coef`, `DoubleMLPLR::new`, `DoubleMLPLR::coef`, `DoubleMLPLR::se`, `DoubleMLPLR::confint`, `DoubleMLPLR::fit`, `DoubleMLPLR::bootstrap`, `DoubleMLPLR::sensitivity_analysis`, `DoubleMLPLR::sensitivity_analysis_cluster`, `DoubleMLPLR::sandwich_se`, `DoubleMLPLR::cluster_sandwich_se`, `DoubleMLPLR::bias_corrected_coef`, `DoubleMLRDDData::new`, `DoubleMLRDD::new`, `DoubleMLRDD::fit`, `DoubleMLRDD::coef`, `DoubleMLRDD::se`, `DoubleMLRDD::confint`, `DoubleMLRDD::leverage`, `rdd_hac_require_df`, `DoubleMLRDD::sensitivity_analysis`, `DoubleMLRDD::sensitivity_analysis_cluster`, `DoubleMLRDD::bootstrap`, `DoubleMLRDD::tune`, `DoubleMLRDD::bias`, `DoubleMLRDD::tau_bc`, `DoubleMLRDD::tau_bc_collapsed`, `DoubleMLRDD::tau_bc_se`, `DoubleMLRDD::bandwidth_mse`, `DoubleMLRDD::bandwidth_variance_term`, `rdd_pilot_stage`, `rdd_nn_matched_sigma4`, `nn_residual`, `DoubleMLRDD::tau_bc_se_rb`, `cart_fit`, `cart_leaf_value`, `RFLearner::fit_weighted`, `DoubleMLSSMData::new`, `DoubleMLSSM::new`, `DoubleMLSSM::coef`, `DoubleMLSSM::se`, `DoubleMLSSM::confint`, `DoubleMLSSM::bootstrap`, `DoubleMLSSM::tune`, `DoubleMLSSM::psi_a`, `DoubleMLSSM::psi_b`, `DoubleMLSSM::sensitivity_analysis`, `DoubleMLSSM::sensitivity_analysis_cluster`, `filter_two_values`, `cross_fit_ssm`, `DoubleMLSSM::fit`, `DoubleMLSSM::sandwich_se`, `DoubleMLSSM::cluster_sandwich_se`, `DoubleMLSSM::bias_corrected_coef`, `DoubleMLCVAR::new`, `DoubleMLCVAR::coef`, `DoubleMLCVAR::se`, `DoubleMLCVAR::confint`, `DoubleMLCVAR::predictions_g`, `DoubleMLCVAR::predictions_m`, `DoubleMLCVAR::sensitivity_analysis`, `DoubleMLCVAR::sensitivity_analysis_cluster`, `stratified_half_split`, `cvar_ipw_score`, `solve_ipw_root`, `cvar_inner_crossfit`, `DoubleMLCVAR::fit`, `DoubleMLCVAR::tune`, `DoubleMLCVAR::bootstrap`, `DoubleMLCVAR::sandwich_se`, `DoubleMLCVAR::cluster_sandwich_se`, `DoubleMLCVAR::bias_corrected_coef`, `DoubleMLData::new`, `DoubleMLIIVMData::new`, `DoubleMLIIVM::new`, `DoubleMLIIVM::coef`, `DoubleMLIIVM::se`, `DoubleMLIIVM::confint`, `filter_by_value`, `cross_fit_iivm`, `DoubleMLIIVM::fit`, `DoubleMLIIVM::fit_cluster`, `DoubleMLIIVM::bootstrap`, `DoubleMLIIVM::tune`, `DoubleMLIIVM::sensitivity_analysis`, `DoubleMLIIVM::sensitivity_analysis_cluster`, `DoubleMLIIVM::sandwich_se`, `DoubleMLIIVM::cluster_sandwich_se`, `DoubleMLIIVM::bias_corrected_coef`, `DoubleMLBinaryData::new`, `prelim_beta_per_fold`, `lplr_score_at`, `newton_solve_score`, `DoubleMLLPLR::new`, `DoubleMLLPLR::coef`, `DoubleMLLPLR::se`, `DoubleMLLPLR::confint`, `DoubleMLLPLR::predictions_t`, `DoubleMLLPLR::predictions_m`, `DoubleMLLPLR::predictions_a`, `concat_d_x`, `DoubleMLLPLR::fit`, `DoubleMLLPLR::bootstrap`, `DoubleMLLPLR::tune`, `cross_fit_predict_inner`, `DoubleMLLPLR::sensitivity_analysis`, `DoubleMLLPLR::sensitivity_analysis_cluster`, `DoubleMLLPLR::sandwich_se`, `DoubleMLLPLR::cluster_sandwich_se`, `DoubleMLLPLR::bias_corrected_coef`, `DoubleMLPLIVData::new`, `DoubleMLPLIV::new`, `DoubleMLPLIV::coef`, `DoubleMLPLIV::se`, `DoubleMLPLIV::confint`, `DoubleMLPLIV::fit`, `DoubleMLPLIV::fit_cluster`, `DoubleMLPLIV::bootstrap`, `DoubleMLPLIV::tune`, `DoubleMLPLIV::sensitivity_analysis`, `DoubleMLPLIV::sensitivity_analysis_cluster`, `DoubleMLPLIV::sandwich_se`, `DoubleMLPLIV::cluster_sandwich_se`, `DoubleMLPLIV::bias_corrected_coef`, `DoubleMLPanelData::new`, `sort_rows_by_id_time`, `unit_means`, `est_coef_cluster`, `var_est_cluster`, `transform_panel`, `DoubleMLPLPR::new`, `DoubleMLPLPR::coef`, `DoubleMLPLPR::se`, `DoubleMLPLPR::confint`, `DoubleMLPLPR::predictions_l`, `DoubleMLPLPR::predictions_m`, `DoubleMLPLPR::sensitivity_analysis`, `DoubleMLPLPR::fit`, `DoubleMLPLPR::bootstrap`, `DoubleMLPLPR::tune`, `DoubleMLPLPR::sensitivity_analysis_cluster`, `DoubleMLPLPR::sandwich_se`, `DoubleMLPLPR::cluster_sandwich_se`, `DoubleMLPLPR::bias_corrected_coef`, `tune_score_outcome`, `tune_argmin`, `tune_score_grid`, `DoubleMLPLR::tune`, `GBClassifier::fit_weighted`, `kahan_sum`, `Fold::new`, `kfold_stratified`, `slice_vector`, `expand_unit_folds_to_rows`, `build_row_unit_map`, `cluster_causal_param_and_se`, `cross_fit_predict`, `double_cross_fit_predict`, `RFClassifier::fit_weighted`, `DoubleMLDIDCSData::new`, `discover_groups_times`, `DoubleMLDIDCS::new`, `DoubleMLDIDCS::coef_at`, `DoubleMLDIDCS::se_at`, `DoubleMLDIDCS::group_at`, `DoubleMLDIDCS::period_at`, `DoubleMLDIDCS::cell_flat_at`, `DoubleMLDIDCS::cell_psi_a_row_at`, `DoubleMLDIDCS::cell_psi_b_row_at`, `DoubleMLDIDCS::m_inv_1x1_at`, `DoubleMLDIDCS::sandwich_se_at`, `DoubleMLDIDCS::cluster_sandwich_se_at`, `DoubleMLDIDCS::fit`, `DoubleMLDIDCS::bootstrap`, `DoubleMLDIDCS::sensitivity_analysis`, `DoubleMLDIDCS::confint`, `DoubleMLDIDCS::sensitivity_analysis_cluster`, `DoubleMLDIDCS::tune`, `solve_spd`, `add_ridge`, `inv_spd`, `LinearRegression::coefficients`, `LinearRegression::fit`, `LinearRegression::xtwx_inv_diag`, `LinearRegression::covariance_diagonal`, `LinearRegression::fit_weighted`, `LinearRegression::predict`, `LinearRegression::sandwich_se_weighted`, `LinearRegression::sandwich_se`, `Matrix::zeros`, `Matrix::ones`, `Matrix::from_array`, `Matrix::copy`, `Matrix::from_rows`, `matmul`, `matvec`, `matvec_t`, `dot`, `make_irm_data`, `make_ssm_data`, `gather_rows`, `cross_fit_predict_conditional_dispatch`, `var_est`, `var_est_with_jacobian`, `count_eq`, `make_iivm_data`, `make_lplr_LZZ2020`, `make_pliv_CHS2015`, `make_pliv_data`, `make_plpr_CP2025`, `LogisticRegression::coefficients`, `LogisticRegression::fit`, `LogisticRegression::predict`, `LogisticRegression::predict_class`, `argsort_asc`, `romano_wolf_p_adjust`, `holm_bonferroni_p_adjust`, `bonferroni_p_adjust`, `bh_fdr_p_adjust`, `by_fdr_p_adjust`, `bh_step_up_sorted`, `tsbh_p_adjust`, `storey_m0_hat`, `tsby_p_adjust`, `array_min`, `array_max`, `outcome_indicator`, `cross_fit_conditional`, `pq_score_ipw`, `pq_score_orthogonal`, `fit_propensity`, `solve_pq`, `DoubleMLPQ::new`, `DoubleMLPQ::fit`, `DoubleMLPQ::fit_cluster`, `DoubleMLPQ::coef`, `DoubleMLPQ::se`, `DoubleMLPQ::confint`, `DoubleMLPQ::bootstrap`, `DoubleMLPQ::sensitivity_analysis`, `DoubleMLPQ::sensitivity_analysis_cluster`, `DoubleMLPQ::m_inv_1x1`, `DoubleMLPQ::sandwich_se`, `DoubleMLPQ::cluster_sandwich_se`, `DoubleMLPQ::bias_corrected_coef`, `DoubleMLPQ::tune`, `DoubleMLQTE::fit`, `DoubleMLQTE::fit_cluster`, `DoubleMLQTE::confint`, `DoubleMLQTE::bootstrap`, `DoubleMLQTE::sensitivity_analysis`, `DoubleMLQTE::sensitivity_analysis_cluster`, `DoubleMLQTE::m_inv_1x1_at`, `DoubleMLQTE::psi_row`, `DoubleMLQTE::sandwich_se_at`, `DoubleMLQTE::cluster_sandwich_se_at`, `DoubleMLQTE::bias_corrected_coef_at`, `DoubleMLQTE::joint_covariance`, `DoubleMLQTE::cluster_joint_covariance`, `DoubleMLQTE::tune`, `psi_at`, `sandwich_variance_hc0`, `sandwich_variance_hc1`, `sandwich_variance_hc2`, `sandwich_variance_hc3`, `bias_corrected_theta`, `did_bootstrap_t_stat`, `DoubleMLDIDMulti::new`, `expand_gt_keyword`, `DoubleMLDIDMulti::coef_at_idx`, `DoubleMLDIDMulti::se_at_idx`, `did_multi_inner_cell_at_idx`, `DoubleMLDIDMulti::sandwich_se_at_idx`, `DoubleMLDIDMulti::cluster_sandwich_se_at_idx`, `DoubleMLDIDMulti::bias_corrected_coef_at_idx`, `DoubleMLDIDMulti::tune`, `DoubleMLDIDMulti::bootstrap`, `DoubleMLDIDMulti::t_stats`, `DoubleMLDIDMulti::p_values`, `DoubleMLDIDMulti::p_adjust`, `DoubleMLDIDMulti::confint`, `DoubleMLDIDMulti::aggregate_group`, `DoubleMLDIDMulti::aggregate_time`, `DoubleMLDIDMulti::aggregate_event`, `DoubleMLDIDMulti::sensitivity_analysis`, `DoubleMLDIDMulti::sensitivity_analysis_cluster`, `build_lzz2020_dgp`, `build_panel_dgp`, `DoubleMLBLP::new`, `DoubleMLBLP::fit`, `DoubleMLBLP::coef`, `DoubleMLBLP::se`, `DoubleMLBLP::n_obs`, `DoubleMLBLP::bootstrap`, `DoubleMLBLP::rss`, `DoubleMLBLP::sensitivity_analysis`, `DoubleMLBLP::sensitivity_analysis_cluster`, `DoubleMLBLP::var_y`, `DoubleMLBLP::orth_signal`, `DoubleMLBLP::basis`, `DoubleMLBLP::predictions`, `DoubleMLBLP::confint_joint`, `DoubleMLBLP::blp_hat_diagonal`, `DoubleMLBLP::leverage`, `blp_hac_require_df`, `DoubleMLBLP::hac_se`, `DoubleMLBLP::cluster_hac_se`, `policy_tree_build`, `DoubleMLPolicyTree::new`, `policy_tree_ints_to_doubles`, `policy_tree_ints_from_doubles`, `policy_tree_cache_decode`, `policy_tree_honest_leaf_se`, `DoubleMLPolicyTree::fit`, `DoubleMLPolicyTree::set_min_leaf_n`, `DoubleMLPolicyTree::predict`, `DoubleMLPolicyTree::split_feature`, `DoubleMLPolicyTree::split_value`, `DoubleMLPolicyTree::leaf_se`, `DoubleMLPolicyTree::leaf_se_reliable`, `DoubleMLPolicyTree::unreliable_leaves`, `DoubleMLPolicyTree::smallest_leaf_count`, `DoubleMLPolicyTree::policy_value`, `DoubleMLPolicyTree::policy_value_se`, `DoubleMLPolicyTree::leaf_influence`, `DoubleMLPolicyTree::leaf_psi_a`, `DoubleMLPolicyTree::sensitivity_analysis`, `DoubleMLDIDBinaryData::new`, `preprocess_did_binary`, `DoubleMLDIDBinary::new`, `DoubleMLDIDBinary::coef`, `DoubleMLDIDBinary::se`, `DoubleMLDIDBinary::confint`, `DoubleMLDIDBinary::predictions_m`, `DoubleMLDIDBinary::predictions_g0`, `DoubleMLDIDBinary::predictions_g1`, `DoubleMLDIDBinary::sandwich_se`, `DoubleMLDIDBinary::cluster_sandwich_se`, `DoubleMLDIDBinary::bias_corrected_coef`, `DoubleMLDIDBinary::psi_a_long`, `DoubleMLDIDBinary::psi_b_long`, `DoubleMLDIDBinary::inner_psi_a`, `DoubleMLDIDBinary::inner_psi_b`, `DoubleMLDIDBinary::fit`, `DoubleMLDIDBinary::bootstrap`, `DoubleMLDIDBinary::sensitivity_analysis`, `DoubleMLDIDBinary::sensitivity_analysis_cluster`, `DoubleMLDIDBinary::tune`, `stratified_kfold`, `repeated_kfold`, `matrix_predict`, `vector_subtract`, `vector_add`, `vector_scale`, `vector_multiply`, `vector_divide`, `reg_fit_means`, `reg_mean_one_weights`, `enet_coordinate_descent`, `Ridge::coefficients`, `Ridge::intercept`, `Ridge::fit_weighted`, `Ridge::predict`, `Lasso::coefficients`, `Lasso::intercept`, `Lasso::fit_weighted`, `Lasso::predict`, `ElasticNet::coefficients`, `ElasticNet::intercept`, `ElasticNet::fit_weighted`, `ElasticNet::predict`, `enet_objective`, `irm_style_sensitivity`, `irm_style_sensitivity_from_elements`, `sensitivity_from_variance_baselines`, `empirical_quantile`, `irm_style_sensitivity_cluster_multi`, `single_psi_sensitivity`, `compute_sensitivity_bias`, `gain_statistics`, `GainStatsSource::new`, `GainStatsSource::from_blp`, `GainStatsSource::from_blp_cv`, `GainStatsSource::from_blp_cv_repeated`, `GainStatsSource::from_blp_hc0`, `median_sorted`, `joint_sensitivity`, `make_apo_data`, `build_irm_tune_data`, `build_dgp_data`, `PSProcessorConfig::new`, `PSProcessor::adjust_ps`, `folds_to_cv_partition`, `pava`, `pool_tied_x`, `fit_isotonic`, `predict_isotonic`, `isotonic_calibrate_cv`, `cs_bin_panel_subset`, `cs_bin_crossfit_nuisance`, `fit_cs_bin_g`, `cs_bin_score_obs`, `DoubleMLDIDCSBinary::new`, `DoubleMLDIDCSBinary::coef`, `DoubleMLDIDCSBinary::se`, `DoubleMLDIDCSBinary::confint`, `DoubleMLDIDCSBinary::predictions_g_d0_t0`, `DoubleMLDIDCSBinary::predictions_g_d0_t1`, `DoubleMLDIDCSBinary::predictions_g_d1_t0`, `DoubleMLDIDCSBinary::predictions_g_d1_t1`, `DoubleMLDIDCSBinary::predictions_m`, `DoubleMLDIDCSBinary::psi_a`, `DoubleMLDIDCSBinary::psi_b`, `DoubleMLDIDCSBinary::bootstrap`, `DoubleMLDIDCSBinary::cs_bin_sensitivity_nu2_elements`, `DoubleMLDIDCSBinary::cs_bin_sensitivity_residuals`, `DoubleMLDIDCSBinary::sensitivity_analysis_cluster`, `DoubleMLDIDCSBinary::sandwich_se`, `DoubleMLDIDCSBinary::cluster_sandwich_se`, `DoubleMLDIDCSBinary::bias_corrected_coef`, `DoubleMLDIDCSBinary::tune`, `mean_at`, `permute`, `make_did_CS2021`, `make_did_SZ2020`, `make_simple_rdd_dgp`, `make_plr_CCDDHNR2018`, `make_plr_turrell2018`, `aggregate_group`, `aggregate_time`, `aggregate_event`, `generic_bootstrap_t_stat`, `generic_bootstrap_single_psi`, `generic_bootstrap_ols_per_coef`, `make_irm_discrete_treatments`, `make_pliv_multiway_cluster`, `v085_int_array_eq`, `v085_dbl_array_close`, `expand_v086_psi`, `expand_v086_ref_hc0`, `expand_v087_psi`, `expand_v087_ref_hc0`, `expand_v087_ref_leverage`, `expand_v087_ssm_data`, `expand_v087_cs_binary_data`, `expand_v088_input_a`, `expand_v089_psi`, `expand_v089_ref_hc0`, `expand_v089_ref_leverage`, `expand_v089_ref_cluster`, `expand_v089_did_binary_data`, `expand_v089_apo_data`, `expand_v090_data`, `expand_v091_data`, `expand_v091_iivm_data`, `expand_v091_cluster_ids`, `expand_v091_old_accumulator`, `expand_v092_lplr_data`, `expand_v092_cluster_ids`, `expand_v093_lpq_data`, `expand_v093_cluster_ids`, `expand_v093_lpq_data_scaled`, `expand_v094_pq_data_scaled`, `expand_v094_cluster_ids`, `expand_v095_qte_data`, `expand_v095_row`, `expand_v095_cluster_ids`, `expand_v095_qte_data_wide`, `v096_dgp`, `v096_dgp_lopsided`, `v096_side_wls`, `v096_meat`, `v096_meat_leverage`, `v097_dgp`, `v097_dgp_constant_leverage`, `v097_reference`, `v097_xa`, `v097_hc_se`, `v098_dbl_array_eq_nan_aware`, `v098_dgp`, `v098_int_array_eq`, `v098_leaf_means_match_raw`, `v099_dgp`, `v099_identical`, `expand_v101_qte_data`, `expand_v101_cluster_ids`, `expand_v101_row`, `v106_build_panel`, `v106_singletons`, `v107_ssm_dgp`, `v108_dgp`, `v109_plr_data`, `v110_rdd_data`, `v115_rdd_data`, `v115_exact_quadratic`, `v116_lcg`, `v116_assert_exact`, `v117_threshold_data`, `v117_xor_data`, `v117_prob_dev`, `v118_data`, `v118_weights`, `v118_mean`, `v118_clf_data`, `v120_max_abs_diff`, `v120_means`, `v120_expect`, `v120_kfold_folds`, `v120_check_ridge`, `v120_check_enet`, `v121_max_abs_diff`, `v121_expect`, `v122_expect_bool`, `v127_panel`, `v127_raw`, `v128_cs_data`, `v128_xs_data`, `v130_cs_data`, `zz_gate_y_variant`, `v1316_did_data`, `v1317_data`, `v1320_dgp`, `v1330_data`, `v1340_data`, `v1350_data`, `v1380_data`, `v1390_data`, `v1440_plr_fixture`, `v1480_corr`, `v1480_cell_fit`, `v1510_dot`, `v1510_center`, `v1510_resid_after`, `v1510_corr`, `v1550_score_gate_dgp`, `v1590_data`, `build_clustered_dgp`, `build_row_dgp`, `rng_double2`, `make_did_cs_CS2021`, `DoubleMLDIDCrossSectionData::new`, `DoubleMLDIDCrossSection::new`, `DoubleMLDIDCrossSection::psi_a`, `DoubleMLDIDCrossSection::psi_b`, `DoubleMLDIDCrossSection::predictions_g_d0_t0`, `DoubleMLDIDCrossSection::predictions_g_d0_t1`, `DoubleMLDIDCrossSection::predictions_g_d1_t0`, `DoubleMLDIDCrossSection::predictions_g_d1_t1`, `DoubleMLDIDCrossSection::predictions_m`, `DoubleMLDIDCrossSection::coef`, `DoubleMLDIDCrossSection::se`, `DoubleMLDIDCrossSection::confint`, `crossfit_nuisance`, `fit_g_subset_predict`, `norm_ppf`, `compute_score`, `DoubleMLDIDCrossSection::tune`, `DoubleMLDIDCrossSection::bootstrap`, `DoubleMLDIDCrossSection::sensitivity_analysis`, `DoubleMLDIDCrossSection::sensitivity_analysis_cluster`, `DoubleMLDIDCrossSection::sandwich_se`, `DoubleMLDIDCrossSection::cluster_sandwich_se`, `DoubleMLDIDCrossSection::bias_corrected_coef`, `build_iv_clustered_dgp`, `make_irm_confounded_data`, `make_confounded_plr_data`, `plr_iv_test_dgp`, `make_simple_plr_data`, `assert_bootstrap_t_stat_basic`, `make_irm_heterogeneous_data`, `expand_v100_psi_b_row`, `expand_v100_cluster_ids`, `expand_v100_square`, `expand_v100_didcs_cluster_ids`, `expand_v100_didmulti_cluster_ids`

Functions escalated without any contract (spec gap at L3): `DoubleMLAPO::new (apo.mbt:101)`, `DoubleMLAPO::coef (apo.mbt:196)`, `DoubleMLAPO::se (apo.mbt:207)`, `DoubleMLAPO::confint (apo.mbt:218)`, `DoubleMLAPO::predictions_g (apo.mbt:229)`, `DoubleMLAPO::predictions_m (apo.mbt:240)`, `indicator_level (apo.mbt:251)`, `cross_fit_apo (apo.mbt:275)`, `DoubleMLAPO::fit (apo.mbt:337)`, `DoubleMLAPO::fit_cluster (apo.mbt:549)`, `DoubleMLAPO::sandwich_se (apo.mbt:766)`, `DoubleMLAPO::cluster_sandwich_se (apo.mbt:799)`, `DoubleMLAPO::bias_corrected_coef (apo.mbt:858)`, `DoubleMLAPO::bootstrap (apo.mbt:895)`, `DoubleMLAPO::tune (apo.mbt:968)`, `DoubleMLAPOS::tune (apo.mbt:1024)`, `DoubleMLAPO::sensitivity_nu2_elements (apo.mbt:1094)`, `DoubleMLAPO::sensitivity_analysis (apo.mbt:1127)`, `DoubleMLAPO::sensitivity_analysis_cluster (apo.mbt:1157)`, `DoubleMLAPOS::new (apo.mbt:1282)`, `DoubleMLAPOS::fit (apo.mbt:1379)`, `DoubleMLAPOS::coefs (apo.mbt:1693)`, `DoubleMLAPOS::ses (apo.mbt:1704)`, `DoubleMLAPOS::psi_b_row_at (apo.mbt:1808)`, `DoubleMLAPOS::psi_a_row_at (apo.mbt:1838)`, `DoubleMLAPOS::m_inv_1x1_at (apo.mbt:1868)`, `DoubleMLAPOS::sandwich_se_at (apo.mbt:1919)`, `DoubleMLAPOS::cluster_sandwich_se_at (apo.mbt:1965)`, `DoubleMLAPOS::bias_corrected_coef_at (apo.mbt:2019)`, `DoubleMLAPOS::bootstrap (apo.mbt:2045)`, `DoubleMLAPOS::confint (apo.mbt:2094)`, `DoubleMLAPOS::boot_t_stats (apo.mbt:2148)`, `DoubleMLAPOS::causal_contrast (apo.mbt:2200)`, `DoubleMLAPOS::sensitivity_analysis (apo.mbt:2266)`, `DoubleMLAPOS::sensitivity_analysis_cluster (apo.mbt:2314)`, `DoubleMLDIDData::new (did.mbt:31)`, `DoubleMLDID::new (did.mbt:252)`, `DoubleMLDID::coef (did.mbt:345)`, `DoubleMLDID::se (did.mbt:356)`, `DoubleMLDID::confint (did.mbt:369)`, `cross_fit_did (did.mbt:433)`, `DoubleMLDID::fit (did.mbt:483)`, `DoubleMLDID::bootstrap (did.mbt:793)`, `DoubleMLDID::sensitivity_nu2_elements (did.mbt:873)`, `DoubleMLDID::sensitivity_analysis (did.mbt:940)`, `DoubleMLDID::sensitivity_analysis_cluster (did.mbt:975)`, `DoubleMLDID::sandwich_se (did.mbt:1027)`, `DoubleMLDID::cluster_sandwich_se (did.mbt:1057)`, `DoubleMLDID::bias_corrected_coef (did.mbt:1114)`, `DoubleMLDID::tune (did.mbt:1196)`, `GBLearner::fit_weighted (gbl.mbt:125)`, `predict (gbl.mbt:249)`, `DoubleMLIRM::new (irm.mbt:109)`, `DoubleMLIRM::coef (irm.mbt:184)`, `DoubleMLIRM::se (irm.mbt:195)`, `DoubleMLIRM::confint (irm.mbt:209)`, `filter_indices (irm.mbt:314)`, `clip_vec (irm.mbt:327)`, `cross_fit_irm (irm.mbt:352)`, `DoubleMLIRM::fit (irm.mbt:462)`, `DoubleMLIRM::fit_cluster (irm.mbt:730)`, `DoubleMLIRM::bootstrap (irm.mbt:935)`, `DoubleMLIRM::tune (irm.mbt:1014)`, `DoubleMLIRM::sensitivity_nu2_elements (irm.mbt:1089)`, `DoubleMLIRM::sensitivity_analysis (irm.mbt:1116)`, `DoubleMLIRM::sensitivity_analysis_cluster (irm.mbt:1154)`, `DoubleMLIRM::sandwich_se (irm.mbt:1197)`, `DoubleMLIRM::cluster_sandwich_se (irm.mbt:1238)`, `DoubleMLIRM::bias_corrected_coef (irm.mbt:1296)`, `silverman_bandwidth (kde.mbt:14)`, `sample_sd (kde.mbt:32)`, `percentile_sorted (kde.mbt:65)`, `gaussian_kde (kde.mbt:88)`, `gaussian_kde_weighted (kde.mbt:125)`, `DoubleMLLPQData::new (lpq.mbt:14)`, `lpq_score (lpq.mbt:37)`, `lpq_score_ipw (lpq.mbt:68)`, `DoubleMLLPQ::new (lpq.mbt:178)`, `DoubleMLLPQ::fit (lpq.mbt:236)`, `DoubleMLLPQ::bootstrap (lpq.mbt:536)`, `DoubleMLLPQ::sensitivity_analysis (lpq.mbt:580)`, `DoubleMLLPQ::sensitivity_analysis_cluster (lpq.mbt:608)`, `DoubleMLLPQ::confint (lpq.mbt:655)`, `DoubleMLLPQ::coef (lpq.mbt:677)`, `DoubleMLLPQ::se (lpq.mbt:688)`, `DoubleMLLPQ::predictions_g0 (lpq.mbt:701)`, `DoubleMLLPQ::predictions_g1 (lpq.mbt:714)`, `DoubleMLLPQ::predictions_m (lpq.mbt:727)`, `DoubleMLLPQ::m_inv_1x1 (lpq.mbt:838)`, `DoubleMLLPQ::sandwich_se (lpq.mbt:872)`, `DoubleMLLPQ::cluster_sandwich_se (lpq.mbt:911)`, `DoubleMLLPQ::bias_corrected_coef (lpq.mbt:956)`, `DoubleMLPLR::new (plr.mbt:98)`, `DoubleMLPLR::coef (plr.mbt:158)`, `DoubleMLPLR::se (plr.mbt:171)`, `DoubleMLPLR::confint (plr.mbt:187)`, `plr_score_elements (plr.mbt:348)`, `DoubleMLPLR::fit (plr.mbt:414)`, `DoubleMLPLR::fit_cluster (plr.mbt:673)`, `DoubleMLPLR::bootstrap (plr.mbt:976)`, `DoubleMLPLR::sensitivity_analysis (plr.mbt:1086)`, `DoubleMLPLR::sensitivity_analysis_cluster (plr.mbt:1129)`, `DoubleMLPLR::sandwich_se (plr.mbt:1180)`, `DoubleMLPLR::cluster_sandwich_se (plr.mbt:1215)`, `DoubleMLPLR::bias_corrected_coef (plr.mbt:1272)`, `DoubleMLRDDData::new (rdd.mbt:15)`, `DoubleMLRDD::new (rdd.mbt:160)`, `rdd_design (rdd.mbt:354)`, `weighted_xtx_transpose (rdd.mbt:405)`, `rdd_side (rdd.mbt:460)`, `DoubleMLRDD::fit (rdd.mbt:663)`, `DoubleMLRDD::coef (rdd.mbt:1001)`, `DoubleMLRDD::se (rdd.mbt:1012)`, `DoubleMLRDD::confint (rdd.mbt:1023)`, `DoubleMLRDD::leverage (rdd.mbt:1194)`, `rdd_hac_require_df (rdd.mbt:1261)`, `DoubleMLRDD::hac_se (rdd.mbt:1321)`, `DoubleMLRDD::cluster_hac_se (rdd.mbt:1462)`, `DoubleMLRDD::sensitivity_analysis (rdd.mbt:1556)`, `DoubleMLRDD::sensitivity_analysis_cluster (rdd.mbt:1593)`, `DoubleMLRDD::bootstrap (rdd.mbt:1720)`, `DoubleMLRDD::tune (rdd.mbt:1831)`, `DoubleMLRDD::bias (rdd.mbt:2089)`, `DoubleMLRDD::tau_bc (rdd.mbt:2228)`, `DoubleMLRDD::tau_bc_collapsed (rdd.mbt:2290)`, `DoubleMLRDD::tau_bc_se (rdd.mbt:2343)`, `DoubleMLRDD::bandwidth_mse (rdd.mbt:2414)`, `DoubleMLRDD::bandwidth_variance_term (rdd.mbt:2487)`, `rdd_pilot_stage (rdd.mbt:2580)`, `rdd_nn_matched_sigma4 (rdd.mbt:2658)`, `nn_residual (rdd.mbt:2806)`, `rdd_rb_side (rdd.mbt:2982)`, `DoubleMLRDD::tau_bc_se_rb (rdd.mbt:3199)`, `bootstrap_indices (rfl.mbt:150)`, `cart_fit (rfl.mbt:202)`, `cart_leaf_value (rfl.mbt:495)`, `sort_indices_by_feature (rfl.mbt:555)`, `RFLearner::fit_weighted (rfl.mbt:610)`, `predict (rfl.mbt:677)`, `DoubleMLSSMData::new (ssm.mbt:18)`, `DoubleMLSSM::new (ssm.mbt:152)`, `DoubleMLSSM::coef (ssm.mbt:286)`, `DoubleMLSSM::se (ssm.mbt:297)`, `DoubleMLSSM::confint (ssm.mbt:308)`, `DoubleMLSSM::bootstrap (ssm.mbt:356)`, `DoubleMLSSM::tune (ssm.mbt:438)`, `DoubleMLSSM::psi_a (ssm.mbt:469)`, `DoubleMLSSM::psi_b (ssm.mbt:480)`, `DoubleMLSSM::sensitivity_analysis (ssm.mbt:498)`, `DoubleMLSSM::sensitivity_analysis_cluster (ssm.mbt:526)`, `augment_one_col (ssm.mbt:553)`, `filter_two_values (ssm.mbt:570)`, `cross_fit_ssm (ssm.mbt:600)`, `DoubleMLSSM::fit (ssm.mbt:692)`, `DoubleMLSSM::sandwich_se (ssm.mbt:957)`, `DoubleMLSSM::cluster_sandwich_se (ssm.mbt:988)`, `DoubleMLSSM::bias_corrected_coef (ssm.mbt:1047)`, `DoubleMLCVAR::new (cvar.mbt:128)`, `DoubleMLCVAR::coef (cvar.mbt:280)`, `DoubleMLCVAR::se (cvar.mbt:292)`, `DoubleMLCVAR::confint (cvar.mbt:304)`, `DoubleMLCVAR::predictions_g (cvar.mbt:317)`, `DoubleMLCVAR::predictions_m (cvar.mbt:333)`, `DoubleMLCVAR::sensitivity_analysis (cvar.mbt:376)`, `DoubleMLCVAR::sensitivity_analysis_cluster (cvar.mbt:431)`, `stratified_half_split (cvar.mbt:465)`, `cvar_ipw_score (cvar.mbt:535)`, `solve_ipw_root (cvar.mbt:573)`, `cvar_inner_crossfit (cvar.mbt:668)`, `DoubleMLCVAR::fit (cvar.mbt:841)`, `DoubleMLCVAR::tune (cvar.mbt:1213)`, `DoubleMLCVAR::bootstrap (cvar.mbt:1265)`, `DoubleMLCVAR::sandwich_se (cvar.mbt:1328)`, `DoubleMLCVAR::cluster_sandwich_se (cvar.mbt:1356)`, `DoubleMLCVAR::bias_corrected_coef (cvar.mbt:1414)`, `DoubleMLData::new (data.mbt:42)`, `DoubleMLIIVMData::new (iivm.mbt:18)`, `DoubleMLIIVM::new (iivm.mbt:178)`, `DoubleMLIIVM::coef (iivm.mbt:292)`, `DoubleMLIIVM::se (iivm.mbt:303)`, `DoubleMLIIVM::confint (iivm.mbt:316)`, `filter_by_value (iivm.mbt:400)`, `cross_fit_iivm (iivm.mbt:434)`, `DoubleMLIIVM::fit (iivm.mbt:550)`, `DoubleMLIIVM::fit_cluster (iivm.mbt:817)`, `DoubleMLIIVM::bootstrap (iivm.mbt:1035)`, `DoubleMLIIVM::tune (iivm.mbt:1111)`, `DoubleMLIIVM::sensitivity_analysis (iivm.mbt:1156)`, `DoubleMLIIVM::sensitivity_analysis_cluster (iivm.mbt:1181)`, `DoubleMLIIVM::sandwich_se (iivm.mbt:1230)`, `DoubleMLIIVM::cluster_sandwich_se (iivm.mbt:1258)`, `DoubleMLIIVM::bias_corrected_coef (iivm.mbt:1315)`, `DoubleMLBinaryData::new (lplr.mbt:46)`, `prelim_beta_per_fold (lplr.mbt:76)`, `lplr_score_at (lplr.mbt:184)`, `newton_solve_score (lplr.mbt:236)`, `DoubleMLLPLR::new (lplr.mbt:354)`, `DoubleMLLPLR::coef (lplr.mbt:530)`, `DoubleMLLPLR::se (lplr.mbt:541)`, `DoubleMLLPLR::confint (lplr.mbt:552)`, `DoubleMLLPLR::predictions_t (lplr.mbt:565)`, `DoubleMLLPLR::predictions_m (lplr.mbt:578)`, `DoubleMLLPLR::predictions_a (lplr.mbt:593)`, `concat_d_x (lplr.mbt:608)`, `DoubleMLLPLR::fit (lplr.mbt:661)`, `DoubleMLLPLR::bootstrap (lplr.mbt:1452)`, `DoubleMLLPLR::tune (lplr.mbt:1535)`, `cross_fit_predict_inner (lplr.mbt:1618)`, `predict (lplr.mbt:1687)`, `DoubleMLLPLR::sensitivity_analysis (lplr.mbt:1750)`, `DoubleMLLPLR::sensitivity_analysis_cluster (lplr.mbt:1782)`, `DoubleMLLPLR::sandwich_se (lplr.mbt:1886)`, `DoubleMLLPLR::cluster_sandwich_se (lplr.mbt:1922)`, `DoubleMLLPLR::bias_corrected_coef (lplr.mbt:1968)`, `DoubleMLPLIVData::new (pliv.mbt:23)`, `DoubleMLPLIV::new (pliv.mbt:155)`, `DoubleMLPLIV::coef (pliv.mbt:206)`, `DoubleMLPLIV::se (pliv.mbt:217)`, `DoubleMLPLIV::confint (pliv.mbt:230)`, `DoubleMLPLIV::fit (pliv.mbt:310)`, `DoubleMLPLIV::fit_cluster (pliv.mbt:539)`, `DoubleMLPLIV::bootstrap (pliv.mbt:733)`, `DoubleMLPLIV::tune (pliv.mbt:811)`, `DoubleMLPLIV::sensitivity_analysis (pliv.mbt:875)`, `DoubleMLPLIV::sensitivity_analysis_cluster (pliv.mbt:897)`, `DoubleMLPLIV::sandwich_se (pliv.mbt:943)`, `DoubleMLPLIV::cluster_sandwich_se (pliv.mbt:971)`, `DoubleMLPLIV::bias_corrected_coef (pliv.mbt:1028)`, `DoubleMLPanelData::new (plpr.mbt:51)`, `sort_rows_by_id_time (plpr.mbt:95)`, `unit_means (plpr.mbt:116)`, `est_coef_cluster (plpr.mbt:198)`, `var_est_cluster (plpr.mbt:252)`, `transform_panel (plpr.mbt:319)`, `DoubleMLPLPR::new (plpr.mbt:554)`, `DoubleMLPLPR::coef (plpr.mbt:655)`, `DoubleMLPLPR::se (plpr.mbt:666)`, `DoubleMLPLPR::confint (plpr.mbt:677)`, `DoubleMLPLPR::predictions_l (plpr.mbt:690)`, `DoubleMLPLPR::predictions_m (plpr.mbt:703)`, `DoubleMLPLPR::sensitivity_analysis (plpr.mbt:763)`, `DoubleMLPLPR::fit (plpr.mbt:801)`, `DoubleMLPLPR::bootstrap (plpr.mbt:1181)`, `DoubleMLPLPR::tune (plpr.mbt:1277)`, `DoubleMLPLPR::sensitivity_analysis_cluster (plpr.mbt:1330)`, `DoubleMLPLPR::sandwich_se (plpr.mbt:1401)`, `DoubleMLPLPR::cluster_sandwich_se (plpr.mbt:1437)`, `DoubleMLPLPR::bias_corrected_coef (plpr.mbt:1495)`, `tune_score_outcome (tune.mbt:175)`, `tune_argmin (tune.mbt:215)`, `tune_score_grid (tune.mbt:278)`, `DoubleMLPLR::tune (tune.mbt:352)`, `GBClassifier::fit_weighted (gbclf.mbt:163)`, `predict (gbclf.mbt:302)`, `kahan_sum (kahan.mbt:58)`, `Fold::new (kfold.mbt:225)`, `check_sample_splitting (kfold.mbt:288)`, `kfold_stratified (kfold.mbt:346)`, `kfold (kfold.mbt:439)`, `slice_matrix_rows (kfold.mbt:487)`, `slice_vector (kfold.mbt:501)`, `expand_unit_folds_to_rows (kfold.mbt:536)`, `build_row_unit_map (kfold.mbt:584)`, `cluster_causal_param_and_se (kfold.mbt:640)`, `cross_fit_predict (kfold.mbt:675)`, `double_cross_fit_predict (kfold.mbt:731)`, `RFClassifier::fit_weighted (rfclf.mbt:148)`, `predict (rfclf.mbt:212)`, `DoubleMLDIDCSData::new (did_cs.mbt:37)`, `discover_groups_times (did_cs.mbt:85)`, `DoubleMLDIDCS::new (did_cs.mbt:322)`, `DoubleMLDIDCS::coef_at (did_cs.mbt:446)`, `DoubleMLDIDCS::se_at (did_cs.mbt:491)`, `DoubleMLDIDCS::group_at (did_cs.mbt:774)`, `DoubleMLDIDCS::period_at (did_cs.mbt:789)`, `DoubleMLDIDCS::cell_flat_at (did_cs.mbt:941)`, `DoubleMLDIDCS::cell_psi_a_row_at (did_cs.mbt:969)`, `DoubleMLDIDCS::cell_psi_b_row_at (did_cs.mbt:995)`, `DoubleMLDIDCS::m_inv_1x1_at (did_cs.mbt:1030)`, `DoubleMLDIDCS::sandwich_se_at (did_cs.mbt:1092)`, `DoubleMLDIDCS::cluster_sandwich_se_at (did_cs.mbt:1161)`, `DoubleMLDIDCS::fit (did_cs.mbt:1244)`, `DoubleMLDIDCS::bootstrap (did_cs.mbt:1871)`, `DoubleMLDIDCS::sensitivity_analysis (did_cs.mbt:1953)`, `DoubleMLDIDCS::confint (did_cs.mbt:1999)`, `DoubleMLDIDCS::sensitivity_analysis_cluster (did_cs.mbt:2071)`, `DoubleMLDIDCS::tune (did_cs.mbt:2201)`, `cholesky (linalg.mbt:12)`, `solve_spd (linalg.mbt:74)`, `add_ridge (linalg.mbt:120)`, `inv_spd (linalg.mbt:141)`, `LinearRegression::coefficients (linear.mbt:46)`, `LinearRegression::fit (linear.mbt:96)`, `LinearRegression::xtwx_inv_diag (linear.mbt:134)`, `LinearRegression::covariance_diagonal (linear.mbt:163)`, `LinearRegression::fit_weighted (linear.mbt:197)`, `LinearRegression::predict (linear.mbt:257)`, `LinearRegression::sandwich_se_weighted (linear.mbt:287)`, `LinearRegression::sandwich_se (linear.mbt:350)`, `predict (linear.mbt:438)`, `Matrix::zeros (matrix.mbt:27)`, `Matrix::ones (matrix.mbt:43)`, `Matrix::from_array (matrix.mbt:61)`, `Matrix::copy (matrix.mbt:112)`, `Matrix::from_rows (matrix.mbt:136)`, `matmul (matrix.mbt:162)`, `matvec (matrix.mbt:194)`, `matvec_t (matrix.mbt:219)`, `dot (matrix.mbt:247)`, `make_irm_data (dgp_irm.mbt:45)`, `make_ssm_data (dgp_ssm.mbt:42)`, `predict (learner.mbt:83)`, `predict (learner.mbt:132)`, `gather_rows (learner.mbt:350)`, `cross_fit_predict_conditional_dispatch (learner.mbt:383)`, `var_est (var_est.mbt:24)`, `var_est_with_jacobian (var_est.mbt:76)`, `count_eq (apo_test.mbt:22)`, `make_iivm_data (dgp_iivm.mbt:44)`, `make_lplr_LZZ2020 (dgp_lplr.mbt:41)`, `make_pliv_CHS2015 (dgp_pliv.mbt:32)`, `make_pliv_data (dgp_pliv.mbt:146)`, `make_plpr_CP2025 (dgp_plpr.mbt:46)`, `LogisticRegression::coefficients (logistic.mbt:31)`, `LogisticRegression::fit (logistic.mbt:105)`, `LogisticRegression::predict (logistic.mbt:218)`, `LogisticRegression::predict_class (logistic.mbt:251)`, `argsort_asc (p_adjust.mbt:91)`, `romano_wolf_p_adjust (p_adjust.mbt:128)`, `holm_bonferroni_p_adjust (p_adjust.mbt:231)`, `bonferroni_p_adjust (p_adjust.mbt:270)`, `bh_fdr_p_adjust (p_adjust.mbt:303)`, `by_fdr_p_adjust (p_adjust.mbt:347)`, `bh_step_up_sorted (p_adjust.mbt:404)`, `tsbh_p_adjust (p_adjust.mbt:500)`, `storey_m0_hat (p_adjust.mbt:559)`, `tsby_p_adjust (p_adjust.mbt:625)`, `array_min (quantile.mbt:7)`, `array_max (quantile.mbt:26)`, `outcome_indicator (quantile.mbt:40)`, `cross_fit_conditional (quantile.mbt:77)`, `pq_score_ipw (quantile.mbt:116)`, `pq_score_orthogonal (quantile.mbt:156)`, `fit_propensity (quantile.mbt:191)`, `solve_pq (quantile.mbt:236)`, `DoubleMLPQ::new (quantile.mbt:479)`, `DoubleMLPQ::fit (quantile.mbt:536)`, `DoubleMLPQ::fit_cluster (quantile.mbt:759)`, `DoubleMLPQ::coef (quantile.mbt:913)`, `DoubleMLPQ::se (quantile.mbt:924)`, `DoubleMLPQ::confint (quantile.mbt:976)`, `DoubleMLPQ::bootstrap (quantile.mbt:1006)`, `DoubleMLPQ::sensitivity_analysis (quantile.mbt:1050)`, `DoubleMLPQ::sensitivity_analysis_cluster (quantile.mbt:1072)`, `DoubleMLPQ::m_inv_1x1 (quantile.mbt:1176)`, `DoubleMLPQ::sandwich_se (quantile.mbt:1217)`, `DoubleMLPQ::cluster_sandwich_se (quantile.mbt:1258)`, `DoubleMLPQ::bias_corrected_coef (quantile.mbt:1303)`, `DoubleMLPQ::tune (quantile.mbt:1342)`, `DoubleMLQTE::fit (quantile.mbt:1575)`, `DoubleMLQTE::fit_cluster (quantile.mbt:1848)`, `DoubleMLQTE::confint (quantile.mbt:2075)`, `DoubleMLQTE::bootstrap (quantile.mbt:2137)`, `DoubleMLQTE::sensitivity_analysis (quantile.mbt:2215)`, `DoubleMLQTE::sensitivity_analysis_cluster (quantile.mbt:2271)`, `DoubleMLQTE::m_inv_1x1_at (quantile.mbt:2442)`, `DoubleMLQTE::psi_row (quantile.mbt:2470)`, `DoubleMLQTE::sandwich_se_at (quantile.mbt:2536)`, `DoubleMLQTE::cluster_sandwich_se_at (quantile.mbt:2574)`, `DoubleMLQTE::bias_corrected_coef_at (quantile.mbt:2628)`, `DoubleMLQTE::joint_covariance (quantile.mbt:2740)`, `DoubleMLQTE::cluster_joint_covariance (quantile.mbt:2814)`, `DoubleMLQTE::tune (quantile.mbt:2901)`, `psi_at (sandwich.mbt:215)`, `sandwich_variance_hc0 (sandwich.mbt:273)`, `sandwich_variance_hc1 (sandwich.mbt:317)`, `sandwich_variance_hc2 (sandwich.mbt:366)`, `sandwich_variance_hc3 (sandwich.mbt:416)`, `cluster_sandwich_variance (sandwich.mbt:534)`, `bias_corrected_theta (sandwich.mbt:646)`, `did_bootstrap_t_stat (bootstrap.mbt:70)`, `DoubleMLDIDMulti::new (did_multi.mbt:83)`, `expand_gt_keyword (did_multi.mbt:211)`, `DoubleMLDIDMulti::coef_at_idx (did_multi.mbt:305)`, `DoubleMLDIDMulti::se_at_idx (did_multi.mbt:337)`, `did_multi_inner_cell_at_idx (did_multi.mbt:381)`, `DoubleMLDIDMulti::sandwich_se_at_idx (did_multi.mbt:459)`, `DoubleMLDIDMulti::cluster_sandwich_se_at_idx (did_multi.mbt:515)`, `DoubleMLDIDMulti::bias_corrected_coef_at_idx (did_multi.mbt:560)`, `DoubleMLDIDMulti::tune (did_multi.mbt:682)`, `DoubleMLDIDMulti::bootstrap (did_multi.mbt:732)`, `DoubleMLDIDMulti::t_stats (did_multi.mbt:826)`, `DoubleMLDIDMulti::p_values (did_multi.mbt:856)`, `DoubleMLDIDMulti::p_adjust (did_multi.mbt:942)`, `DoubleMLDIDMulti::confint (did_multi.mbt:1029)`, `draw_bootstrap_weights (did_multi.mbt:1126)`, `DoubleMLDIDMulti::aggregate_group (did_multi.mbt:1175)`, `DoubleMLDIDMulti::aggregate_time (did_multi.mbt:1196)`, `DoubleMLDIDMulti::aggregate_event (did_multi.mbt:1217)`, `DoubleMLDIDMulti::sensitivity_analysis (did_multi.mbt:1263)`, `DoubleMLDIDMulti::sensitivity_analysis_cluster (did_multi.mbt:1333)`, `build_lzz2020_dgp (lplr_test.mbt:21)`, `build_panel_dgp (plpr_test.mbt:12)`, `aggregate_coef_se (aggregator.mbt:33)`, `DoubleMLBLP::new (blp_policy.mbt:68)`, `DoubleMLBLP::fit (blp_policy.mbt:106)`, `DoubleMLBLP::coef (blp_policy.mbt:356)`, `DoubleMLBLP::se (blp_policy.mbt:367)`, `DoubleMLBLP::n_obs (blp_policy.mbt:379)`, `DoubleMLBLP::bootstrap (blp_policy.mbt:409)`, `DoubleMLBLP::rss (blp_policy.mbt:462)`, `DoubleMLBLP::sensitivity_analysis (blp_policy.mbt:498)`, `DoubleMLBLP::sensitivity_analysis_cluster (blp_policy.mbt:564)`, `DoubleMLBLP::var_y (blp_policy.mbt:620)`, `DoubleMLBLP::orth_signal (blp_policy.mbt:635)`, `DoubleMLBLP::basis (blp_policy.mbt:650)`, `DoubleMLBLP::predictions (blp_policy.mbt:670)`, `DoubleMLBLP::confint_joint (blp_policy.mbt:721)`, `DoubleMLBLP::blp_hat_diagonal (blp_policy.mbt:922)`, `DoubleMLBLP::leverage (blp_policy.mbt:958)`, `blp_hac_require_df (blp_policy.mbt:986)`, `DoubleMLBLP::hac_se (blp_policy.mbt:1032)`, `DoubleMLBLP::cluster_hac_se (blp_policy.mbt:1175)`, `policy_tree_build (blp_policy.mbt:1276)`, `DoubleMLPolicyTree::new (blp_policy.mbt:1585)`, `policy_tree_ints_to_doubles (blp_policy.mbt:1707)`, `policy_tree_ints_from_doubles (blp_policy.mbt:1721)`, `policy_tree_cache_decode (blp_policy.mbt:1782)`, `policy_tree_honest_leaf_se (blp_policy.mbt:1840)`, `DoubleMLPolicyTree::fit (blp_policy.mbt:1870)`, `DoubleMLPolicyTree::set_min_leaf_n (blp_policy.mbt:2227)`, `DoubleMLPolicyTree::predict (blp_policy.mbt:2289)`, `DoubleMLPolicyTree::split_feature (blp_policy.mbt:2307)`, `DoubleMLPolicyTree::split_value (blp_policy.mbt:2318)`, `DoubleMLPolicyTree::leaf_se (blp_policy.mbt:2408)`, `DoubleMLPolicyTree::leaf_se_reliable (blp_policy.mbt:2438)`, `DoubleMLPolicyTree::unreliable_leaves (blp_policy.mbt:2459)`, `DoubleMLPolicyTree::smallest_leaf_count (blp_policy.mbt:2483)`, `DoubleMLPolicyTree::policy_value (blp_policy.mbt:2537)`, `DoubleMLPolicyTree::policy_value_se (blp_policy.mbt:2605)`, `DoubleMLPolicyTree::leaf_influence (blp_policy.mbt:2668)`, `DoubleMLPolicyTree::leaf_psi_a (blp_policy.mbt:2709)`, `DoubleMLPolicyTree::sensitivity_analysis (blp_policy.mbt:2785)`, `DoubleMLDIDBinaryData::new (did_binary.mbt:30)`, `preprocess_did_binary (did_binary.mbt:111)`, `DoubleMLDIDBinary::new (did_binary.mbt:355)`, `DoubleMLDIDBinary::coef (did_binary.mbt:515)`, `DoubleMLDIDBinary::se (did_binary.mbt:527)`, `DoubleMLDIDBinary::confint (did_binary.mbt:541)`, `DoubleMLDIDBinary::predictions_m (did_binary.mbt:558)`, `DoubleMLDIDBinary::predictions_g0 (did_binary.mbt:572)`, `DoubleMLDIDBinary::predictions_g1 (did_binary.mbt:586)`, `DoubleMLDIDBinary::sandwich_se (did_binary.mbt:655)`, `DoubleMLDIDBinary::cluster_sandwich_se (did_binary.mbt:681)`, `DoubleMLDIDBinary::bias_corrected_coef (did_binary.mbt:703)`, `DoubleMLDIDBinary::psi_a_long (did_binary.mbt:724)`, `DoubleMLDIDBinary::psi_b_long (did_binary.mbt:744)`, `DoubleMLDIDBinary::inner_psi_a (did_binary.mbt:767)`, `DoubleMLDIDBinary::inner_psi_b (did_binary.mbt:782)`, `DoubleMLDIDBinary::fit (did_binary.mbt:806)`, `DoubleMLDIDBinary::bootstrap (did_binary.mbt:951)`, `DoubleMLDIDBinary::sensitivity_analysis (did_binary.mbt:980)`, `DoubleMLDIDBinary::sensitivity_analysis_cluster (did_binary.mbt:1000)`, `DoubleMLDIDBinary::tune (did_binary.mbt:1080)`, `stratified_kfold (resampling.mbt:19)`, `repeated_kfold (resampling.mbt:130)`, `matrix_predict (vectorized.mbt:50)`, `vector_subtract (vectorized.mbt:77)`, `vector_add (vectorized.mbt:96)`, `vector_scale (vectorized.mbt:115)`, `vector_multiply (vectorized.mbt:135)`, `vector_divide (vectorized.mbt:165)`, `reg_fit_means (regularized.mbt:119)`, `reg_mean_one_weights (regularized.mbt:152)`, `enet_coordinate_descent (regularized.mbt:200)`, `Ridge::coefficients (regularized.mbt:381)`, `Ridge::intercept (regularized.mbt:393)`, `Ridge::fit_weighted (regularized.mbt:421)`, `Ridge::predict (regularized.mbt:479)`, `predict (regularized.mbt:508)`, `Lasso::coefficients (regularized.mbt:576)`, `Lasso::intercept (regularized.mbt:588)`, `Lasso::fit_weighted (regularized.mbt:612)`, `Lasso::predict (regularized.mbt:650)`, `predict (regularized.mbt:677)`, `ElasticNet::coefficients (regularized.mbt:749)`, `ElasticNet::intercept (regularized.mbt:761)`, `ElasticNet::fit_weighted (regularized.mbt:784)`, `ElasticNet::predict (regularized.mbt:828)`, `predict (regularized.mbt:855)`, `enet_objective (regularized.mbt:879)`, `irm_style_sensitivity (sensitivity.mbt:31)`, `irm_style_sensitivity_from_elements (sensitivity.mbt:78)`, `sensitivity_from_variance_baselines (sensitivity.mbt:149)`, `irm_style_sensitivity_cluster_from_elements (sensitivity.mbt:233)`, `irm_style_sensitivity_cluster (sensitivity.mbt:319)`, `empirical_quantile (sensitivity.mbt:405)`, `irm_style_sensitivity_cluster_multi (sensitivity.mbt:451)`, `single_psi_sensitivity (sensitivity.mbt:492)`, `compute_sensitivity_bias (sensitivity.mbt:569)`, `gain_statistics (sensitivity.mbt:692)`, `GainStatsSource::new (sensitivity.mbt:862)`, `GainStatsSource::from_blp (sensitivity.mbt:908)`, `GainStatsSource::from_blp_cv (sensitivity.mbt:977)`, `GainStatsSource::from_blp_cv_repeated (sensitivity.mbt:1097)`, `GainStatsSource::from_blp_hc0 (sensitivity.mbt:1223)`, `median_sorted (sensitivity.mbt:1345)`, `joint_sensitivity (sensitivity.mbt:1519)`, `make_apo_data (v063_wbtest.mbt:16)`, `build_irm_tune_data (v065_wbtest.mbt:67)`, `build_dgp_data (v066_wbtest.mbt:21)`, `PSProcessorConfig::new (ps_processor.mbt:38)`, `PSProcessor::adjust_ps (ps_processor.mbt:248)`, `folds_to_cv_partition (ps_processor.mbt:331)`, `pava (ps_processor.mbt:440)`, `pool_tied_x (ps_processor.mbt:541)`, `fit_isotonic (ps_processor.mbt:581)`, `predict_isotonic (ps_processor.mbt:654)`, `isotonic_calibrate_cv (ps_processor.mbt:748)`, `normalize_ipw (ps_processor.mbt:910)`, `cs_bin_panel_subset (did_cs_binary.mbt:97)`, `cs_bin_crossfit_nuisance (did_cs_binary.mbt:219)`, `fit_cs_bin_g (did_cs_binary.mbt:391)`, `cs_bin_score_obs (did_cs_binary.mbt:441)`, `DoubleMLDIDCSBinary::new (did_cs_binary.mbt:718)`, `DoubleMLDIDCSBinary::coef (did_cs_binary.mbt:807)`, `DoubleMLDIDCSBinary::se (did_cs_binary.mbt:819)`, `DoubleMLDIDCSBinary::confint (did_cs_binary.mbt:832)`, `DoubleMLDIDCSBinary::predictions_g_d0_t0 (did_cs_binary.mbt:939)`, `DoubleMLDIDCSBinary::predictions_g_d0_t1 (did_cs_binary.mbt:954)`, `DoubleMLDIDCSBinary::predictions_g_d1_t0 (did_cs_binary.mbt:969)`, `DoubleMLDIDCSBinary::predictions_g_d1_t1 (did_cs_binary.mbt:984)`, `DoubleMLDIDCSBinary::predictions_m (did_cs_binary.mbt:1000)`, `DoubleMLDIDCSBinary::psi_a (did_cs_binary.mbt:1015)`, `DoubleMLDIDCSBinary::psi_b (did_cs_binary.mbt:1028)`, `DoubleMLDIDCSBinary::bootstrap (did_cs_binary.mbt:1193)`, `DoubleMLDIDCSBinary::cs_bin_sensitivity_nu2_elements (did_cs_binary.mbt:1263)`, `DoubleMLDIDCSBinary::cs_bin_sensitivity_residuals (did_cs_binary.mbt:1382)`, `DoubleMLDIDCSBinary::sensitivity_analysis_cluster (did_cs_binary.mbt:1465)`, `DoubleMLDIDCSBinary::sandwich_se (did_cs_binary.mbt:1521)`, `DoubleMLDIDCSBinary::cluster_sandwich_se (did_cs_binary.mbt:1554)`, `DoubleMLDIDCSBinary::bias_corrected_coef (did_cs_binary.mbt:1612)`, `DoubleMLDIDCSBinary::tune (did_cs_binary.mbt:1704)`, `mean_at (logistic_test.mbt:23)`, `permute (logistic_test.mbt:39)`, `make_did_CS2021 (dgp_did_CS2021.mbt:47)`, `make_did_SZ2020 (dgp_did_SZ2020.mbt:23)`, `make_simple_rdd_dgp (dgp_simple_rdd.mbt:46)`, `make_plr_CCDDHNR2018 (dgp_plr_CCDDHNR.mbt:49)`, `make_plr_turrell2018 (dgp_plr_turrell.mbt:24)`, `aggregate_group (did_aggregation.mbt:41)`, `aggregate_time (did_aggregation.mbt:107)`, `aggregate_event (did_aggregation.mbt:168)`, `generic_bootstrap_t_stat (bootstrap_helper.mbt:47)`, `generic_bootstrap_single_psi (bootstrap_helper.mbt:104)`, `generic_bootstrap_ols_per_coef (bootstrap_helper.mbt:165)`, `make_irm_discrete_treatments (dgp_irm_discrete.mbt:28)`, `make_pliv_multiway_cluster (dgp_pliv_cluster.mbt:39)`, `v085_int_array_eq (expand_v085_test.mbt:77)`, `v085_dbl_array_close (expand_v085_test.mbt:94)`, `expand_v086_psi (expand_v086_test.mbt:72)`, `expand_v086_ref_hc0 (expand_v086_test.mbt:96)`, `expand_v087_psi (expand_v087_test.mbt:99)`, `expand_v087_ref_hc0 (expand_v087_test.mbt:133)`, `expand_v087_ref_leverage (expand_v087_test.mbt:166)`, `expand_v087_ssm_data (expand_v087_test.mbt:207)`, `expand_v087_cs_binary_data (expand_v087_test.mbt:260)`, `expand_v088_input_a (expand_v088_test.mbt:74)`, `expand_v089_psi (expand_v089_test.mbt:86)`, `expand_v089_ref_hc0 (expand_v089_test.mbt:111)`, `expand_v089_ref_leverage (expand_v089_test.mbt:137)`, `expand_v089_ref_cluster (expand_v089_test.mbt:171)`, `expand_v089_did_binary_data (expand_v089_test.mbt:222)`, `expand_v089_apo_data (expand_v089_test.mbt:273)`, `expand_v090_data (expand_v090_test.mbt:85)`, `expand_v091_data (expand_v091_test.mbt:92)`, `expand_v091_iivm_data (expand_v091_test.mbt:119)`, `expand_v091_cluster_ids (expand_v091_test.mbt:166)`, `expand_v091_old_accumulator (expand_v091_test.mbt:183)`, `expand_v092_lplr_data (expand_v092_test.mbt:74)`, `expand_v092_cluster_ids (expand_v092_test.mbt:135)`, `expand_v093_lpq_data (expand_v093_test.mbt:83)`, `expand_v093_cluster_ids (expand_v093_test.mbt:132)`, `expand_v093_lpq_data_scaled (expand_v093_test.mbt:381)`, `expand_v094_pq_data_scaled (expand_v094_test.mbt:82)`, `expand_v094_cluster_ids (expand_v094_test.mbt:126)`, `expand_v095_qte_data (expand_v095_test.mbt:105)`, `expand_v095_row (expand_v095_test.mbt:159)`, `expand_v095_cluster_ids (expand_v095_test.mbt:170)`, `expand_v095_qte_data_wide (expand_v095_test.mbt:928)`, `v096_dgp (expand_v096_test.mbt:85)`, `v096_dgp_lopsided (expand_v096_test.mbt:124)`, `v096_side_wls (expand_v096_test.mbt:166)`, `v096_meat (expand_v096_test.mbt:246)`, `v096_meat_leverage (expand_v096_test.mbt:262)`, `v097_dgp (expand_v097_test.mbt:28)`, `v097_dgp_constant_leverage (expand_v097_test.mbt:50)`, `v097_reference (expand_v097_test.mbt:79)`, `v097_xa (expand_v097_test.mbt:147)`, `v097_hc_se (expand_v097_test.mbt:160)`, `v098_dbl_array_eq_nan_aware (expand_v098_test.mbt:121)`, `v098_dgp (expand_v098_test.mbt:172)`, `v098_int_array_eq (expand_v098_test.mbt:457)`, `v098_leaf_means_match_raw (expand_v098_test.mbt:474)`, `v099_dgp (expand_v099_test.mbt:61)`, `v099_identical (expand_v099_test.mbt:84)`, `expand_v101_qte_data (expand_v101_test.mbt:53)`, `expand_v101_cluster_ids (expand_v101_test.mbt:86)`, `expand_v101_row (expand_v101_test.mbt:99)`, `v106_build_panel (expand_v106_test.mbt:52)`, `v106_singletons (expand_v106_test.mbt:92)`, `v107_ssm_dgp (expand_v107_test.mbt:26)`, `v108_dgp (expand_v108_test.mbt:51)`, `v109_plr_data (expand_v109_test.mbt:44)`, `v110_rdd_data (expand_v110_test.mbt:45)`, `v115_rdd_data (expand_v115_test.mbt:76)`, `v115_exact_quadratic (expand_v115_test.mbt:335)`, `v116_lcg (expand_v116_test.mbt:57)`, `v116_assert_exact (expand_v116_test.mbt:134)`, `v117_threshold_data (expand_v117_test.mbt:39)`, `v117_xor_data (expand_v117_test.mbt:54)`, `v117_prob_dev (expand_v117_test.mbt:82)`, `v118_data (expand_v118_test.mbt:70)`, `v118_weights (expand_v118_test.mbt:84)`, `v118_mean (expand_v118_test.mbt:94)`, `v118_clf_data (expand_v118_test.mbt:114)`, `v120_max_abs_diff (expand_v120_test.mbt:54)`, `v120_means (expand_v120_test.mbt:87)`, `v120_expect (expand_v120_test.mbt:160)`, `v120_kfold_folds (expand_v120_test.mbt:6692)`, `v120_check_ridge (expand_v120_test.mbt:6717)`, `v120_check_enet (expand_v120_test.mbt:6749)`, `v121_max_abs_diff (expand_v121_test.mbt:50)`, `v121_expect (expand_v121_test.mbt:72)`, `v122_expect_bool (expand_v122_test.mbt:257)`, `v127_panel (expand_v127_test.mbt:40)`, `v127_raw (expand_v127_test.mbt:85)`, `v128_cs_data (expand_v128_test.mbt:31)`, `v128_xs_data (expand_v128_test.mbt:404)`, `v130_cs_data (expand_v130_test.mbt:36)`, `zz_gate_y_variant (expand_v130_test.mbt:485)`, `v1316_did_data (expand_v131_test.mbt:18)`, `v1317_data (expand_v131_test.mbt:177)`, `v1320_dgp (expand_v132_test.mbt:43)`, `v1330_data (expand_v133_test.mbt:37)`, `v1340_data (expand_v134_test.mbt:49)`, `v1350_data (expand_v135_test.mbt:42)`, `v1380_data (expand_v138_test.mbt:99)`, `v1390_data (expand_v139_test.mbt:78)`, `v1440_plr_fixture (expand_v144_test.mbt:22)`, `v1480_corr (expand_v148_test.mbt:57)`, `v1480_cell_fit (expand_v148_test.mbt:87)`, `v1510_dot (expand_v151_test.mbt:41)`, `v1510_center (expand_v151_test.mbt:50)`, `v1510_resid_after (expand_v151_test.mbt:79)`, `v1510_corr (expand_v151_test.mbt:250)`, `v1550_score_gate_dgp (expand_v155_test.mbt:36)`, `v1590_data (expand_v159_test.mbt:131)`, `build_clustered_dgp (plr_cluster_test.mbt:10)`, `build_row_dgp (plr_cluster_test.mbt:57)`, `rng_double2 (sensitivity_test.mbt:876)`, `make_did_cs_CS2021 (dgp_did_cs_CS2021.mbt:60)`, `DoubleMLDIDCrossSectionData::new (did_cross_section.mbt:35)`, `DoubleMLDIDCrossSection::new (did_cross_section.mbt:188)`, `DoubleMLDIDCrossSection::psi_a (did_cross_section.mbt:252)`, `DoubleMLDIDCrossSection::psi_b (did_cross_section.mbt:286)`, `DoubleMLDIDCrossSection::predictions_g_d0_t0 (did_cross_section.mbt:301)`, `DoubleMLDIDCrossSection::predictions_g_d0_t1 (did_cross_section.mbt:316)`, `DoubleMLDIDCrossSection::predictions_g_d1_t0 (did_cross_section.mbt:331)`, `DoubleMLDIDCrossSection::predictions_g_d1_t1 (did_cross_section.mbt:346)`, `DoubleMLDIDCrossSection::predictions_m (did_cross_section.mbt:363)`, `DoubleMLDIDCrossSection::coef (did_cross_section.mbt:377)`, `DoubleMLDIDCrossSection::se (did_cross_section.mbt:389)`, `DoubleMLDIDCrossSection::confint (did_cross_section.mbt:451)`, `crossfit_nuisance (did_cross_section.mbt:519)`, `fit_g_subset_predict (did_cross_section.mbt:630)`, `norm_ppf (did_cross_section.mbt:711)`, `compute_score (did_cross_section.mbt:738)`, `DoubleMLDIDCrossSection::tune (did_cross_section.mbt:1143)`, `DoubleMLDIDCrossSection::bootstrap (did_cross_section.mbt:1191)`, `DoubleMLDIDCrossSection::sensitivity_analysis (did_cross_section.mbt:1291)`, `DoubleMLDIDCrossSection::sensitivity_analysis_cluster (did_cross_section.mbt:1323)`, `DoubleMLDIDCrossSection::sandwich_se (did_cross_section.mbt:1400)`, `DoubleMLDIDCrossSection::cluster_sandwich_se (did_cross_section.mbt:1436)`, `DoubleMLDIDCrossSection::bias_corrected_coef (did_cross_section.mbt:1510)`, `build_iv_clustered_dgp (pliv_cluster_test.mbt:10)`, `make_irm_confounded_data (dgp_irm_confounded.mbt:34)`, `make_confounded_plr_data (dgp_plr_confounded.mbt:29)`, `plr_iv_test_dgp (plr_iv_type_wbtest.mbt:41)`, `make_simple_plr_data (bootstrap_v061_wbtest.mbt:19)`, `assert_bootstrap_t_stat_basic (bootstrap_v061_wbtest.mbt:42)`, `make_irm_heterogeneous_data (dgp_irm_heterogeneous.mbt:35)`, `expand_v100_psi_b_row (expand_v100_apos_test.mbt:124)`, `expand_v100_cluster_ids (expand_v100_apos_test.mbt:139)`, `expand_v100_square (expand_v100_apos_test.mbt:697)`, `expand_v100_didcs_cluster_ids (expand_v100_didcs_test.mbt:247)`, `expand_v100_didmulti_cluster_ids (expand_v100_didmulti_test.mbt:239)`

## 4. Control-flow analysis

CFG nodes are built from the parsed statement tree; execution paths come from the concrete-execution trace engine. Dead/unreachable detection is static; path coverage and budget findings are dynamic. See `docs/design.md` §5 for the mapping rules.

### 4.1 CFG diagrams (top 8 by cyclomatic complexity)

#### `DoubleMLDIDCS::fit` (did_cs.mbt)

_Diagram omitted: 269 nodes exceeds the readability cap (90). Findings for this function are listed below._

#### `transform_panel` (plpr.mbt)

_Diagram omitted: 138 nodes exceeds the readability cap (90). Findings for this function are listed below._

#### `rdd_rb_side` (rdd.mbt)

_Diagram omitted: 122 nodes exceeds the readability cap (90). Findings for this function are listed below._

#### `DoubleMLPLPR::fit` (plpr.mbt)

_Diagram omitted: 151 nodes exceeds the readability cap (90). Findings for this function are listed below._

#### `kfold_stratified` (kfold.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry kfold_stratified"]):::entryNode
  n1(["exit"]):::exitNode
  n2["require(n #gt; 0)"]:::stmtNode
  n3["require(strata.length() == n)"]:::stmtNode
  n4["require(n_folds #gt; 0)"]:::stmtNode
  n5["require(n_folds #lt;= n)"]:::stmtNode
  n6["let by_stratum : Array[(String, Array[Int32])] =[]"]:::stmtNode
  n7["for-init 0"]:::stmtNode
  n8{{"for (i #lt; n)"}}:::loopNode
  n9["let key = strata[i].to_string()"]:::stmtNode
  n10["let mut found = false"]:::stmtNode
  n11["for-init 0"]:::stmtNode
  n12{{"for (j #lt; by_stratum.length())"}}:::loopNode
  n13{"if (by_stratum[j].0 == key)"}:::branchNode
  n14["by_stratum[j].1. push(i)"]:::stmtNode
  n15["found = true"]:::stmtNode
  n16["break"]:::stmtNode
  n17("merge"):::mergeNode
  n18("after-loop"):::mergeNode
  n19{"if !found"}:::branchNode
  n20["by_stratum.push((key,[i]))"]:::stmtNode
  n21("merge"):::mergeNode
  n22("after-loop"):::mergeNode
  n23["let stratum_perm : Array[(String, Array[Int32])] =[]"]:::stmtNode
  n24["for-init 0"]:::stmtNode
  n25{{"for (k_idx #lt; by_stratum.length())"}}:::loopNode
  n26["let key = by_stratum[k_idx].0"]:::stmtNode
  n27["let arr = by_stratum[k_idx].1"]:::stmtNode
  n28["let sub_seed = seed + k_idx * 31337"]:::stmtNode
  n29["let bytes = seed_to_bytes(sub_seed)"]:::stmtNode
  n30["let rng = @random.Rand::chacha8(seed = Bytes::from_array(bytes))"]:::stmtNode
  n31["let perm : Array[Int32] = Array::makei(arr.length(), fn(i) { i})"]:::stmtNode
  n32["for-init (perm.length() - 1)"]:::stmtNode
  n33{{"for (i #gt; 0)"}}:::loopNode
  n34["let j = rng.int(limit = i + 1)"]:::stmtNode
  n35["perm.swap(i, j)"]:::stmtNode
  n36("after-loop"):::mergeNode
  n37["let shuffled : Array[Int32] = Array::make(arr.length(), 0)"]:::stmtNode
  n38["for-init 0"]:::stmtNode
  n39{{"for (i #lt; perm.length())"}}:::loopNode
  n40["shuffled[i] = arr[perm[i]]"]:::stmtNode
  n41("after-loop"):::mergeNode
  n42["stratum_perm.push((key, shuffled))"]:::stmtNode
  n43("after-loop"):::mergeNode
  n44["let folds : Array[Fold] =[]"]:::stmtNode
  n45["for-init 0"]:::stmtNode
  n46{{"for (f #lt; n_folds)"}}:::loopNode
  n47["let test_idx : Array[Int32] =[]"]:::stmtNode
  n48["let train_idx : Array[Int32] =[]"]:::stmtNode
  n49["for-init 0"]:::stmtNode
  n50{{"for (k_idx #lt; stratum_perm.length())"}}:::loopNode
  n51["let arr = stratum_perm[k_idx].1"]:::stmtNode
  n52{"if (arr.length() #gt;= n_folds)"}:::branchNode
  n53["let base = arr.length() / n_folds"]:::stmtNode
  n54["let rem = arr.length() - base * n_folds"]:::stmtNode
  n55["let test_size = if f #lt; rem { base + 1} else { base}"]:::stmtNode
  n56["let offset = f * base +(if f #lt; rem { f} else { rem})"]:::stmtNode
  n57["for-init 0"]:::stmtNode
  n58{{"for (k #lt; test_size)"}}:::loopNode
  n59["test_idx.push(arr[offset + k])"]:::stmtNode
  n60("after-loop"):::mergeNode
  n61["for-init 0"]:::stmtNode
  n62{{"for (k #lt; arr.length())"}}:::loopNode
  n63{"if ((k #lt; offset) &#124;&#124; (k #gt;= (offset + test_size)))"}:::branchNode
  n64["train_idx.push(arr[k])"]:::stmtNode
  n65("merge"):::mergeNode
  n66("after-loop"):::mergeNode
  n67{"if (f == 0)"}:::branchNode
  n68["for-init 0"]:::stmtNode
  n69{{"for (k #lt; arr.length())"}}:::loopNode
  n70["test_idx.push(arr[k])"]:::stmtNode
  n71("after-loop"):::mergeNode
  n72["for-init 0"]:::stmtNode
  n73{{"for (k #lt; arr.length())"}}:::loopNode
  n74["train_idx.push(arr[k])"]:::stmtNode
  n75("after-loop"):::mergeNode
  n76("merge"):::mergeNode
  n77("merge"):::mergeNode
  n78("after-loop"):::mergeNode
  n79["folds.push(Fold::new(train_idx, test_idx))"]:::stmtNode
  n80("after-loop"):::mergeNode
  n81["folds"]:::stmtNode
  n0 --> n2
  n2 --> n3
  n3 --> n4
  n4 --> n5
  n5 --> n6
  n6 --> n7
  n7 --> n8
  n9 --> n10
  n10 --> n11
  n11 --> n12
  n14 --> n15
  n15 --> n16
  n13 -->|true| n14
  n13 -->|false| n17
  n12 -->|true| n13
  n17 -.->|back| n12
  n12 -->|false| n18
  n18 --> n19
  n19 -->|true| n20
  n20 --> n21
  n19 -->|false| n21
  n8 -->|true| n9
  n21 -.->|back| n8
  n8 -->|false| n22
  n22 --> n23
  n23 --> n24
  n24 --> n25
  n26 --> n27
  n27 --> n28
  n28 --> n29
  n29 --> n30
  n30 --> n31
  n31 --> n32
  n32 --> n33
  n34 --> n35
  n33 -->|true| n34
  n35 -.->|back| n33
  n33 -->|false| n36
  n36 --> n37
  n37 --> n38
  n38 --> n39
  n39 -->|true| n40
  n40 -.->|back| n39
  n39 -->|false| n41
  n41 --> n42
  n25 -->|true| n26
  n42 -.->|back| n25
  n25 -->|false| n43
  n43 --> n44
  n44 --> n45
  n45 --> n46
  n47 --> n48
  n48 --> n49
  n49 --> n50
  n51 --> n52
  n53 --> n54
  n54 --> n55
  n55 --> n56
  n56 --> n57
  n57 --> n58
  n58 -->|true| n59
  n59 -.->|back| n58
  n58 -->|false| n60
  n60 --> n61
  n61 --> n62
  n63 -->|true| n64
  n64 --> n65
  n63 -->|false| n65
  n62 -->|true| n63
  n65 -.->|back| n62
  n62 -->|false| n66
  n68 --> n69
  n69 -->|true| n70
  n70 -.->|back| n69
  n69 -->|false| n71
  n72 --> n73
  n73 -->|true| n74
  n74 -.->|back| n73
  n73 -->|false| n75
  n67 -->|true| n68
  n67 -->|false| n72
  n71 --> n76
  n75 --> n76
  n52 -->|true| n53
  n52 -->|false| n67
  n66 --> n77
  n76 --> n77
  n50 -->|true| n51
  n77 -.->|back| n50
  n50 -->|false| n78
  n78 --> n79
  n46 -->|true| n47
  n79 -.->|back| n46
  n46 -->|false| n80
  n80 --> n81
  n81 --> n1
```

#### `DoubleMLDID::fit` (did.mbt)

_Diagram omitted: 98 nodes exceeds the readability cap (90). Findings for this function are listed below._

#### `cart_leaf_value` (rfl.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry cart_leaf_value"]):::entryNode
  n1(["exit"]):::exitNode
  n2["let n = sample_idx.length()"]:::stmtNode
  n3{"if (n == 0)"}:::branchNode
  n4["return 0"]:::stmtNode
  n5("merge"):::mergeNode
  n6["let weighted = w.length() #gt; 0"]:::stmtNode
  n7["let mut s = 0.0"]:::stmtNode
  n8{"if !weighted"}:::branchNode
  n9["for-init 0"]:::stmtNode
  n10{{"for (i #lt; n)"}}:::loopNode
  n11["s = s + y[sample_idx[i]]"]:::stmtNode
  n12("after-loop"):::mergeNode
  n13{"if (hess.length() == 0)"}:::branchNode
  n14["return (s / n.to_double())"]:::stmtNode
  n15("merge"):::mergeNode
  n16["let mut sw = 0.0"]:::stmtNode
  n17["for-init 0"]:::stmtNode
  n18{{"for (i #lt; n)"}}:::loopNode
  n19["let row = sample_idx[i]"]:::stmtNode
  n20["let wi = w[row]"]:::stmtNode
  n21["s = s + wi * y[row]"]:::stmtNode
  n22["sw = sw + wi"]:::stmtNode
  n23("after-loop"):::mergeNode
  n24{"if (hess.length() == 0)"}:::branchNode
  n25{"if (sw == 0)"}:::branchNode
  n26["return 0"]:::stmtNode
  n27("merge"):::mergeNode
  n28["return (s / sw)"]:::stmtNode
  n29("merge"):::mergeNode
  n30["let mut h = 0.0"]:::stmtNode
  n31["for-init 0"]:::stmtNode
  n32{{"for (i #lt; n)"}}:::loopNode
  n33["h = h + w[sample_idx[i]] * hess[sample_idx[i]]"]:::stmtNode
  n34("after-loop"):::mergeNode
  n35{"if (h == 0)"}:::branchNode
  n36["return 0"]:::stmtNode
  n37("merge"):::mergeNode
  n38["return (s / h)"]:::stmtNode
  n39("merge"):::mergeNode
  n40["let mut h = 0.0"]:::stmtNode
  n41["for-init 0"]:::stmtNode
  n42{{"for (i #lt; n)"}}:::loopNode
  n43["h = h + hess[sample_idx[i]]"]:::stmtNode
  n44("after-loop"):::mergeNode
  n45{"if (h == 0)"}:::branchNode
  n46["return 0"]:::stmtNode
  n47("merge"):::mergeNode
  n48["s / h"]:::stmtNode
  n0 --> n2
  n2 --> n3
  n4 --> n1
  n3 -->|true| n4
  n3 -->|false| n5
  n5 --> n6
  n6 --> n7
  n7 --> n8
  n9 --> n10
  n10 -->|true| n11
  n11 -.->|back| n10
  n10 -->|false| n12
  n12 --> n13
  n14 --> n1
  n13 -->|true| n14
  n13 -->|false| n15
  n16 --> n17
  n17 --> n18
  n19 --> n20
  n20 --> n21
  n21 --> n22
  n18 -->|true| n19
  n22 -.->|back| n18
  n18 -->|false| n23
  n23 --> n24
  n26 --> n1
  n25 -->|true| n26
  n25 -->|false| n27
  n27 --> n28
  n28 --> n1
  n24 -->|true| n25
  n24 -->|false| n29
  n29 --> n30
  n30 --> n31
  n31 --> n32
  n32 -->|true| n33
  n33 -.->|back| n32
  n32 -->|false| n34
  n34 --> n35
  n36 --> n1
  n35 -->|true| n36
  n35 -->|false| n37
  n37 --> n38
  n38 --> n1
  n8 -->|true| n9
  n8 -->|false| n16
  n15 --> n39
  n39 --> n40
  n40 --> n41
  n41 --> n42
  n42 -->|true| n43
  n43 -.->|back| n42
  n42 -->|false| n44
  n44 --> n45
  n46 --> n1
  n45 -->|true| n46
  n45 -->|false| n47
  n47 --> n48
  n48 --> n1
```

Observed path (trial 0, first 7 events): `def@501` -> `cond@502` -> `ret@503` -> `def@501` -> `cond@502` -> `ret@503` -> `def@495`

#### `GBClassifier::fit_weighted` (gbclf.mbt)

```mermaid
flowchart TD
  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px
  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px
  classDef branchNode fill:#fff9c4,stroke:#f9a825
  classDef loopNode fill:#e1bee7,stroke:#6a1b9a
  classDef mergeNode fill:#eceff1,stroke:#607d8b
  classDef deadNode fill:#eeeeee,stroke:#9e9e9e
  classDef stmtNode fill:#e3f2fd,stroke:#1565c0
  n0(["entry GBClassifier::fit_weighted"]):::entryNode
  n1(["exit"]):::exitNode
  n2["require(x.nrows == y.length())"]:::stmtNode
  n3["require(self.n_trees #gt;= 1)"]:::stmtNode
  n4["require(self.max_depth #gt;= 0)"]:::stmtNode
  n5["require(self.min_samples_leaf #gt;= 1)"]:::stmtNode
  n6["require(self.learning_rate #gt; 0.0 && self.learning_rate #lt;= 1.0)"]:::stmtNode
  n7["require(self.subsample #gt; 0.0 && self.subsample #lt;= 1.0)"]:::stmtNode
  n8["require(w_is_unweighted(w) &#124;&#124; w.length() == x.nrows)"]:::stmtNode
  n9["for-init 0"]:::stmtNode
  n10{{"for (i #lt; y.length())"}}:::loopNode
  n11["require(y[i] == 0.0 &#124;&#124; y[i] == 1.0)"]:::stmtNode
  n12("after-loop"):::mergeNode
  n13["for-init 0"]:::stmtNode
  n14{{"for (i #lt; w.length())"}}:::loopNode
  n15["require(w[i] #gt;= 0.0)"]:::stmtNode
  n16("after-loop"):::mergeNode
  n17["let n_obs = x.nrows"]:::stmtNode
  n18["let eps = 1.0e-9"]:::stmtNode
  n19["let mut sum_y = 0.0"]:::stmtNode
  n20["for-init 0"]:::stmtNode
  n21{{"for (i #lt; n_obs)"}}:::loopNode
  n22["sum_y = sum_y + y[i]"]:::stmtNode
  n23("after-loop"):::mergeNode
  n24["let raw_p = sum_y / n_obs.to_double()"]:::stmtNode
  n25["let base_rate = if raw_p #lt; eps { eps} else if raw_p #gt; 1.0 - eps { 1.0 - eps} else..."]:::stmtNode
  n26["let initial = @math.ln(base_rate /(1.0 - base_rate))"]:::stmtNode
  n27["let current_pred : Array[Double] = Array::make(n_obs, initial)"]:::stmtNode
  n28["let trees : Array[CART] =[]"]:::stmtNode
  n29["for-init 0"]:::stmtNode
  n30{{"for (r #lt; self.n_trees)"}}:::loopNode
  n31["let neg_grad : Array[Double] = Array::make(n_obs, 0.0)"]:::stmtNode
  n32["let hess : Array[Double] = Array::make(n_obs, 0.0)"]:::stmtNode
  n33["for-init 0"]:::stmtNode
  n34{{"for (i #lt; n_obs)"}}:::loopNode
  n35["let p = sigmoid(current_pred[i])"]:::stmtNode
  n36["neg_grad[i] = y[i] - p"]:::stmtNode
  n37["hess[i] = p *(1.0 - p)"]:::stmtNode
  n38("after-loop"):::mergeNode
  n39["let sample_idx : Array[Int32] = if self.subsample #lt; 1.0 { let n_sub =(n_obs.to_doubl..."]:::stmtNode
  n40["let x_sub : Matrix = { nrows : sample_idx.length(), ncols : x.ncols, data : Array::make..."]:::stmtNode
  n41["for-init 0"]:::stmtNode
  n42{{"for (j #lt; sample_idx.length())"}}:::loopNode
  n43["for-init 0"]:::stmtNode
  n44{{"for (k #lt; x.ncols)"}}:::loopNode
  n45["x_sub.data[j * x.ncols + k] = x.data[sample_idx[j] * x.ncols + k]"]:::stmtNode
  n46("after-loop"):::mergeNode
  n47("after-loop"):::mergeNode
  n48["let y_sub : Array[Double] = Array::make(sample_idx.length(), 0.0)"]:::stmtNode
  n49["for-init 0"]:::stmtNode
  n50{{"for (j #lt; sample_idx.length())"}}:::loopNode
  n51["y_sub[j] = neg_grad[sample_idx[j]]"]:::stmtNode
  n52("after-loop"):::mergeNode
  n53["let hess_sub : Array[Double] = Array::make(sample_idx.length(), 0.0)"]:::stmtNode
  n54["for-init 0"]:::stmtNode
  n55{{"for (j #lt; sample_idx.length())"}}:::loopNode
  n56["hess_sub[j] = hess[sample_idx[j]]"]:::stmtNode
  n57("after-loop"):::mergeNode
  n58["let w_sub : Array[Double] = Array::make(sample_idx.length(), 0.0)"]:::stmtNode
  n59["for-init 0"]:::stmtNode
  n60{{"for (j #lt; sample_idx.length())"}}:::loopNode
  n61["w_sub[j] = if w_is_unweighted(w) { 0.0} else { w[sample_idx[j]]}"]:::stmtNode
  n62("after-loop"):::mergeNode
  n63["let w_eff = if w_is_unweighted(w) {[]} else { w_sub}"]:::stmtNode
  n64["let feature_rng = chacha8_rng(self.bootstrap_seed + self.n_trees + r)"]:::stmtNode
  n65["let tree = cart_fit( x_sub, y_sub, Array::makei(sample_idx.length(), fn(j) { j}), 0, se..."]:::stmtNode
  n66["trees.push(tree)"]:::stmtNode
  n67["for-init 0"]:::stmtNode
  n68{{"for (i #lt; n_obs)"}}:::loopNode
  n69["current_pred[i] = current_pred[i] + self.learning_rate * cart_predict(tree, x, i)"]:::stmtNode
  n70("after-loop"):::mergeNode
  n71("after-loop"):::mergeNode
  n72["{ .. self, initial, base_rate, trees,}"]:::stmtNode
  n0 --> n2
  n2 --> n3
  n3 --> n4
  n4 --> n5
  n5 --> n6
  n6 --> n7
  n7 --> n8
  n8 --> n9
  n9 --> n10
  n10 -->|true| n11
  n11 -.->|back| n10
  n10 -->|false| n12
  n12 --> n13
  n13 --> n14
  n14 -->|true| n15
  n15 -.->|back| n14
  n14 -->|false| n16
  n16 --> n17
  n17 --> n18
  n18 --> n19
  n19 --> n20
  n20 --> n21
  n21 -->|true| n22
  n22 -.->|back| n21
  n21 -->|false| n23
  n23 --> n24
  n24 --> n25
  n25 --> n26
  n26 --> n27
  n27 --> n28
  n28 --> n29
  n29 --> n30
  n31 --> n32
  n32 --> n33
  n33 --> n34
  n35 --> n36
  n36 --> n37
  n34 -->|true| n35
  n37 -.->|back| n34
  n34 -->|false| n38
  n38 --> n39
  n39 --> n40
  n40 --> n41
  n41 --> n42
  n43 --> n44
  n44 -->|true| n45
  n45 -.->|back| n44
  n44 -->|false| n46
  n42 -->|true| n43
  n42 -.->|back| n42
  n42 -->|false| n47
  n47 --> n48
  n48 --> n49
  n49 --> n50
  n50 -->|true| n51
  n51 -.->|back| n50
  n50 -->|false| n52
  n52 --> n53
  n53 --> n54
  n54 --> n55
  n55 -->|true| n56
  n56 -.->|back| n55
  n55 -->|false| n57
  n57 --> n58
  n58 --> n59
  n59 --> n60
  n60 -->|true| n61
  n61 -.->|back| n60
  n60 -->|false| n62
  n62 --> n63
  n63 --> n64
  n64 --> n65
  n65 --> n66
  n66 --> n67
  n67 --> n68
  n68 -->|true| n69
  n69 -.->|back| n68
  n68 -->|false| n70
  n30 -->|true| n31
  n30 -.->|back| n30
  n30 -->|false| n71
  n71 --> n72
  n72 --> n1
```

### 4.2 CFG findings

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| BUDGET-EXCEEDED | warning | unknown | slice_matrix_rows | kfold.mbt:496 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kfold | kfold.mbt:468 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | draw_bootstrap_weights | did_multi.mbt:1154 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | kfold | kfold.mbt:474 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | DoubleMLAPOS::confint | apo.mbt:2127 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | DoubleMLAPOS::causal_contrast | apo.mbt:2250 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | DoubleMLDID::fit | did.mbt:611 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | GBLearner::fit_weighted | gbl.mbt:188 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | weighted_xtx_transpose | rdd.mbt:415 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | rdd_side | rdd.mbt:553 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | rdd_side | rdd.mbt:555 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | rdd_rb_side | rdd.mbt:3054 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | cholesky | linalg.mbt:52 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | rdd_rb_side | rdd.mbt:3051 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | rdd_design | rdd.mbt:390 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | rdd_design | rdd.mbt:385 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | rdd_design | rdd.mbt:387 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | cholesky | linalg.mbt:40 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | sort_indices_by_feature | rfl.mbt:568 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |
| BUDGET-EXCEEDED | warning | unknown | augment_one_col | ssm.mbt:561 | project | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided | dynamic | 0.6 |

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
  t1["source: treatment_level~"]:::src
  t2["source: n_folds~"]:::src
  t3["source: n_rep~"]:::src
  t4["source: seed~"]:::src
  t5["source: propensity_clip~"]:::src
  t6["source: normalize_ipw~"]:::src
  t7["source: ps_processor_config~"]:::src
  t8["source: ml_g~"]:::src
  t9["source: ml_m~"]:::src
  t10["source: data"]:::src
  t11["source: treatment_level~"]:::src
  t12["source: n_folds~"]:::src
  t13["source: n_rep~"]:::src
  t14["source: seed~"]:::src
  t15["source: propensity_clip~"]:::src
  t16["source: normalize_ipw~"]:::src
  t17["source: ps_processor_config~"]:::src
  t18["source: ml_g~"]:::src
  t19["source: ml_m~"]:::src
  t20["source: data"]:::src
  t21["source: treatment_level~"]:::src
  t22["source: n_folds~"]:::src
  t23["source: n_rep~"]:::src
  t24["source: seed~"]:::src
  t25["source: propensity_clip~"]:::src
  t26["source: normalize_ipw~"]:::src
  t27["source: ps_processor_config~"]:::src
  t28["source: ml_g~"]:::src
  t29["source: ml_m~"]:::src
  t30["source: data"]:::src
  t31["source: treatment_level~"]:::src
  t32["source: n_folds~"]:::src
  t33["source: n_rep~"]:::src
  t34["source: seed~"]:::src
  t35["source: propensity_clip~"]:::src
  t36["source: normalize_ipw~"]:::src
  t37["source: ps_processor_config~"]:::src
  t38["source: ml_g~"]:::src
  t39["source: ml_m~"]:::src
```

### 5.1 Taint sinks

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| TAINT-ALLOC | error | certain | cross_fit_apo | apo.mbt:286 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | cross_fit_apo | apo.mbt:287 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | slice_matrix_rows | kfold.mbt:493 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::fit_cluster | apo.mbt:579 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::fit_cluster | apo.mbt:580 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::fit_cluster | apo.mbt:581 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::fit_cluster | apo.mbt:582 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | cluster_sandwich_variance | sandwich.mbt:559 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | cluster_sandwich_variance | sandwich.mbt:560 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | cluster_sandwich_variance | sandwich.mbt:563 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | cluster_sandwich_variance | sandwich.mbt:564 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | draw_bootstrap_weights | did_multi.mbt:1132 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLAPOS::psi_b_row_at | apo.mbt:1822 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | DoubleMLAPOS::psi_b_row_at | apo.mbt:1825 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLAPOS::psi_a_row_at | apo.mbt:1850 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | DoubleMLAPOS::sandwich_se_at | apo.mbt:1930 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | DoubleMLAPOS::cluster_sandwich_se_at | apo.mbt:1977 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | DoubleMLAPOS::bias_corrected_coef_at | apo.mbt:2028 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLAPOS::confint | apo.mbt:2116 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | check_sample_splitting | kfold.mbt:300 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | cross_fit_did | did.mbt:443 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | cross_fit_did | did.mbt:444 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | cross_fit_did | did.mbt:445 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLDID::fit | did.mbt:553 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLDID::fit | did.mbt:554 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLDID::fit | did.mbt:555 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | irm_style_sensitivity_cluster_from_elements | sensitivity.mbt:262 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | irm_style_sensitivity_cluster_from_elements | sensitivity.mbt:263 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | irm_style_sensitivity_cluster_from_elements | sensitivity.mbt:264 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | irm_style_sensitivity_cluster_from_elements | sensitivity.mbt:269 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | irm_style_sensitivity_cluster_from_elements | sensitivity.mbt:270 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | irm_style_sensitivity_cluster_from_elements | sensitivity.mbt:271 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | irm_style_sensitivity_cluster_from_elements | sensitivity.mbt:276 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | irm_style_sensitivity_cluster_from_elements | sensitivity.mbt:277 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | irm_style_sensitivity_cluster_from_elements | sensitivity.mbt:278 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | GBLearner::fit_weighted | gbl.mbt:150 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | GBLearner::fit_weighted | gbl.mbt:154 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | GBLearner::fit_weighted | gbl.mbt:185 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | predict | gbl.mbt:251 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | cross_fit_irm | irm.mbt:363 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | cross_fit_irm | irm.mbt:364 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | cross_fit_irm | irm.mbt:365 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | cross_fit_irm | irm.mbt:385 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | cross_fit_irm | irm.mbt:400 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | cross_fit_irm | irm.mbt:409 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit_cluster | irm.mbt:762 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit_cluster | irm.mbt:763 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit_cluster | irm.mbt:764 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit_cluster | irm.mbt:765 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit_cluster | irm.mbt:766 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit_cluster | irm.mbt:767 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | irm_style_sensitivity_cluster | sensitivity.mbt:349 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | irm_style_sensitivity_cluster | sensitivity.mbt:350 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | irm_style_sensitivity_cluster | sensitivity.mbt:355 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | irm_style_sensitivity_cluster | sensitivity.mbt:356 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | irm_style_sensitivity_cluster | sensitivity.mbt:361 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | irm_style_sensitivity_cluster | sensitivity.mbt:362 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | plr_score_elements | plr.mbt:355 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | plr_score_elements | plr.mbt:356 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLPLR::fit_cluster | plr.mbt:716 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLPLR::fit_cluster | plr.mbt:717 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLPLR::fit_cluster | plr.mbt:718 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLPLR::fit_cluster | plr.mbt:719 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | weighted_xtx_transpose | rdd.mbt:413 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLRDD::hac_se | rdd.mbt:1360 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLRDD::cluster_hac_se | rdd.mbt:1489 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | DoubleMLRDD::cluster_hac_se | rdd.mbt:1490 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | DoubleMLRDD::cluster_hac_se | rdd.mbt:1494 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | DoubleMLRDD::cluster_hac_se | rdd.mbt:1495 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | rdd_rb_side | rdd.mbt:3037 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | rdd_rb_side | rdd.mbt:3069 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | cholesky | linalg.mbt:30 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | cholesky | linalg.mbt:48 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |
| TAINT-INDEX-RANGE | warning | certain | rdd_rb_side | rdd.mbt:3058 | project | untrusted input determines an array index; the observed index was inside the array, so no out-of-bounds access was witnessed | dynamic+symbolic | 0.5 |
| TAINT-INDEX-RANGE | warning | certain | rdd_rb_side | rdd.mbt:3060 | project | untrusted input determines an array index; the observed index was inside the array, so no out-of-bounds access was witnessed | dynamic+symbolic | 0.5 |
| TAINT-ALLOC | error | certain | bootstrap_indices | rfl.mbt:152 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-ALLOC | error | certain | predict | rfl.mbt:679 | project | tainted value controls an allocation size | dynamic+symbolic | 0.8 |
| TAINT-INDEX | error | certain | augment_one_col | ssm.mbt:559 | project | tainted value reaches an array index / buffer offset | dynamic+symbolic | 0.8 |

### 5.2 L2 abstract findings (may-analysis)

Abstract interpretation joins all paths and widens loops, so these alarms are *may* properties: a hit means the abstract state cannot exclude the defect, not that a concrete input was observed. Three rules keep the may-analysis from crying wolf. A branch that is unreachable in ONE iteration of a loop is not reported, because the loop's state changes between the iterations. A tainted index is only claimed when the container is known to be an array: the analyzer cannot see the type of a struct's field, and a Map's key is not an offset that untrusted input chose. And an allocation size that is PROVABLY CONSTANT is not claimed as one that untrusted input chose: no tainted value controls a size that is the same on every input.

**Scope.** The abstract layer analysed 1411 of 1411 — every function the abstract layer can analyse, in 273011 steps.

| Family | Project | Dependency | Total |
| --- | ---: | ---: | ---: |
| RANGE-VIOLATION | 1442 | 0 | 1442 |
| TAINT-ALLOC | 869 | 0 | 869 |
| TAINT-INDEX | 209 | 0 | 209 |
| UNSUPPORTED | 21 | 0 | 21 |

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::new | apo.mbt:116 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::new | apo.mbt:117 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::new | apo.mbt:118 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::new | apo.mbt:119 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::new | apo.mbt:120 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::coef | apo.mbt:198 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::se | apo.mbt:209 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::confint | apo.mbt:220 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::predictions_g | apo.mbt:231 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::predictions_m | apo.mbt:242 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | indicator_level | apo.mbt:252 | project | tainted value from parameter `d` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | cross_fit_apo | apo.mbt:286 | project | tainted value from parameter `x` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | cross_fit_apo | apo.mbt:287 | project | tainted value from parameter `x` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::fit | apo.mbt:409 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::fit | apo.mbt:410 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::fit | apo.mbt:413 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::fit | apo.mbt:475 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::fit_cluster | apo.mbt:556 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::fit_cluster | apo.mbt:562 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::fit_cluster | apo.mbt:579 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::fit_cluster | apo.mbt:580 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::fit_cluster | apo.mbt:581 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::fit_cluster | apo.mbt:582 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::fit_cluster | apo.mbt:606 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::fit_cluster | apo.mbt:607 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::fit_cluster | apo.mbt:648 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::fit_cluster | apo.mbt:649 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::sandwich_se | apo.mbt:771 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::sandwich_se | apo.mbt:773 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::sandwich_se | apo.mbt:776 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::sandwich_se | apo.mbt:779 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::cluster_sandwich_se | apo.mbt:804 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::cluster_sandwich_se | apo.mbt:806 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::cluster_sandwich_se | apo.mbt:807 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::cluster_sandwich_se | apo.mbt:810 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::cluster_sandwich_se | apo.mbt:819 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::bias_corrected_coef | apo.mbt:860 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::bootstrap | apo.mbt:902 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::bootstrap | apo.mbt:903 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::bootstrap | apo.mbt:906 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::tune | apo.mbt:976 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::tune | apo.mbt:977 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::tune | apo.mbt:986 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::tune | apo.mbt:1032 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::tune | apo.mbt:1033 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::tune | apo.mbt:1034 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::sensitivity_nu2_elements | apo.mbt:1097 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::sensitivity_nu2_elements | apo.mbt:1100 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::sensitivity_nu2_elements | apo.mbt:1111 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::sensitivity_nu2_elements | apo.mbt:1112 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::sensitivity_nu2_elements | apo.mbt:1119 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::sensitivity_analysis | apo.mbt:1132 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::sensitivity_analysis | apo.mbt:1135 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::sensitivity_analysis_cluster | apo.mbt:1163 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPO::sensitivity_analysis_cluster | apo.mbt:1166 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPO::sensitivity_analysis_cluster | apo.mbt:1167 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::new | apo.mbt:1304 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::new | apo.mbt:1305 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::new | apo.mbt:1306 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::new | apo.mbt:1307 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::new | apo.mbt:1308 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::new | apo.mbt:1309 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| UNSUPPORTED | info | certain | DoubleMLAPOS::new | apo.mbt:1340 | project | tainted value from parameter `treatment_levels` may reach abort/panic | L2-abstract | 0.5 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::fit | apo.mbt:1391 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::coefs | apo.mbt:1695 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::ses | apo.mbt:1706 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::psi_b_row_at | apo.mbt:1814 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::psi_b_row_at | apo.mbt:1815 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::psi_b_row_at | apo.mbt:1816 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::psi_b_row_at | apo.mbt:1817 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::psi_b_row_at | apo.mbt:1818 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::psi_b_row_at | apo.mbt:1820 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::psi_b_row_at | apo.mbt:1821 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPOS::psi_b_row_at | apo.mbt:1822 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::psi_a_row_at | apo.mbt:1844 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::psi_a_row_at | apo.mbt:1845 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::psi_a_row_at | apo.mbt:1846 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::psi_a_row_at | apo.mbt:1848 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::psi_a_row_at | apo.mbt:1849 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPOS::psi_a_row_at | apo.mbt:1850 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::m_inv_1x1_at | apo.mbt:1875 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::sandwich_se_at | apo.mbt:1925 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::sandwich_se_at | apo.mbt:1932 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::cluster_sandwich_se_at | apo.mbt:1971 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::cluster_sandwich_se_at | apo.mbt:1974 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::cluster_sandwich_se_at | apo.mbt:1981 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::bias_corrected_coef_at | apo.mbt:2024 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::bias_corrected_coef_at | apo.mbt:2025 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::bias_corrected_coef_at | apo.mbt:2026 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::bias_corrected_coef_at | apo.mbt:2027 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::bootstrap | apo.mbt:2052 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::bootstrap | apo.mbt:2053 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::bootstrap | apo.mbt:2056 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPOS::bootstrap | apo.mbt:2058 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::confint | apo.mbt:2100 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::confint | apo.mbt:2101 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::confint | apo.mbt:2103 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPOS::confint | apo.mbt:2108 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPOS::confint | apo.mbt:2116 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-INDEX | error | certain | DoubleMLAPOS::confint | apo.mbt:2132 | project | tainted value from parameter `self` may reach an array index / buffer offset | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::boot_t_stats | apo.mbt:2150 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| UNSUPPORTED | info | certain | DoubleMLAPOS::causal_contrast | apo.mbt:2227 | project | tainted value from parameter `reference_levels` may reach abort/panic | L2-abstract | 0.5 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::sensitivity_analysis | apo.mbt:2271 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPOS::sensitivity_analysis | apo.mbt:2273 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLAPOS::sensitivity_analysis_cluster | apo.mbt:2320 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLAPOS::sensitivity_analysis_cluster | apo.mbt:2322 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDIDData::new | did.mbt:40 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDIDData::new | did.mbt:46 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::new | did.mbt:277 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::new | did.mbt:278 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::new | did.mbt:279 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::new | did.mbt:280 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::new | did.mbt:281 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::new | did.mbt:282 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::new | did.mbt:284 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::coef | did.mbt:347 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::se | did.mbt:358 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::confint | did.mbt:375 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::confint | did.mbt:376 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | cross_fit_did | did.mbt:443 | project | tainted value from parameter `x` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | cross_fit_did | did.mbt:444 | project | tainted value from parameter `x` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | cross_fit_did | did.mbt:445 | project | tainted value from parameter `x` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLDID::fit | did.mbt:553 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLDID::fit | did.mbt:554 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLDID::fit | did.mbt:555 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLDID::fit | did.mbt:612 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLDID::fit | did.mbt:613 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLDID::fit | did.mbt:614 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLDID::fit | did.mbt:649 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLDID::fit | did.mbt:650 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLDID::fit | did.mbt:651 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLDID::fit | did.mbt:656 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::bootstrap | did.mbt:800 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::bootstrap | did.mbt:801 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::bootstrap | did.mbt:804 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::sensitivity_nu2_elements | did.mbt:876 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::sensitivity_nu2_elements | did.mbt:880 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLDID::sensitivity_nu2_elements | did.mbt:893 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLDID::sensitivity_nu2_elements | did.mbt:894 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLDID::sensitivity_nu2_elements | did.mbt:924 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::sensitivity_analysis | did.mbt:945 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLDID::sensitivity_analysis | did.mbt:950 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::sensitivity_analysis_cluster | did.mbt:981 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::sensitivity_analysis_cluster | did.mbt:986 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLDID::sensitivity_analysis_cluster | did.mbt:987 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::sandwich_se | did.mbt:1032 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::sandwich_se | did.mbt:1036 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::sandwich_se | did.mbt:1039 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::cluster_sandwich_se | did.mbt:1062 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::cluster_sandwich_se | did.mbt:1064 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::cluster_sandwich_se | did.mbt:1067 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::cluster_sandwich_se | did.mbt:1076 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::bias_corrected_coef | did.mbt:1116 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::tune | did.mbt:1204 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLDID::tune | did.mbt:1205 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | GBLearner::fit_weighted | gbl.mbt:132 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | GBLearner::fit_weighted | gbl.mbt:133 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | GBLearner::fit_weighted | gbl.mbt:134 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | GBLearner::fit_weighted | gbl.mbt:135 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | GBLearner::fit_weighted | gbl.mbt:136 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | GBLearner::fit_weighted | gbl.mbt:137 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | GBLearner::fit_weighted | gbl.mbt:138 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | GBLearner::fit_weighted | gbl.mbt:140 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | GBLearner::fit_weighted | gbl.mbt:150 | project | tainted value from parameter `x` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | GBLearner::fit_weighted | gbl.mbt:154 | project | tainted value from parameter `x` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | predict | gbl.mbt:251 | project | tainted value from parameter `x` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::new | irm.mbt:122 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::new | irm.mbt:123 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::new | irm.mbt:124 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::new | irm.mbt:125 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::new | irm.mbt:126 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::coef | irm.mbt:186 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::se | irm.mbt:197 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::confint | irm.mbt:215 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::confint | irm.mbt:216 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-INDEX | error | certain | filter_indices | irm.mbt:317 | project | tainted value from parameter `idx` may reach an array index / buffer offset | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | clip_vec | irm.mbt:329 | project | tainted value from parameter `v` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | cross_fit_irm | irm.mbt:363 | project | tainted value from parameter `x` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | cross_fit_irm | irm.mbt:364 | project | tainted value from parameter `x` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | cross_fit_irm | irm.mbt:365 | project | tainted value from parameter `x` may control an allocation size | L2-abstract | 0.6 |
| TAINT-INDEX | error | certain | cross_fit_irm | irm.mbt:375 | project | tainted value from parameter `folds` may reach an array index / buffer offset | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | cross_fit_irm | irm.mbt:379 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-INDEX | error | certain | cross_fit_irm | irm.mbt:390 | project | tainted value from parameter `folds` may reach an array index / buffer offset | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | cross_fit_irm | irm.mbt:394 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::fit | irm.mbt:469 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit | irm.mbt:551 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit | irm.mbt:552 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit | irm.mbt:554 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit | irm.mbt:555 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit | irm.mbt:556 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit | irm.mbt:557 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit | irm.mbt:616 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit | irm.mbt:617 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit | irm.mbt:639 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit | irm.mbt:640 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::fit_cluster | irm.mbt:737 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::fit_cluster | irm.mbt:743 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit_cluster | irm.mbt:762 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit_cluster | irm.mbt:763 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit_cluster | irm.mbt:764 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit_cluster | irm.mbt:765 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit_cluster | irm.mbt:766 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit_cluster | irm.mbt:767 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit_cluster | irm.mbt:801 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit_cluster | irm.mbt:802 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit_cluster | irm.mbt:850 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::fit_cluster | irm.mbt:851 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::bootstrap | irm.mbt:942 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::bootstrap | irm.mbt:943 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::bootstrap | irm.mbt:946 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::tune | irm.mbt:1022 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::tune | irm.mbt:1023 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::tune | irm.mbt:1024 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::sensitivity_nu2_elements | irm.mbt:1092 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::sensitivity_nu2_elements | irm.mbt:1096 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::sensitivity_nu2_elements | irm.mbt:1097 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::sensitivity_nu2_elements | irm.mbt:1098 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::sensitivity_nu2_elements | irm.mbt:1108 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::sensitivity_analysis | irm.mbt:1121 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::sensitivity_analysis | irm.mbt:1132 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::sensitivity_analysis_cluster | irm.mbt:1160 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::sensitivity_analysis_cluster | irm.mbt:1165 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLIRM::sensitivity_analysis_cluster | irm.mbt:1170 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::sandwich_se | irm.mbt:1202 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::sandwich_se | irm.mbt:1213 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::sandwich_se | irm.mbt:1221 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::cluster_sandwich_se | irm.mbt:1243 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::cluster_sandwich_se | irm.mbt:1245 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::cluster_sandwich_se | irm.mbt:1248 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::cluster_sandwich_se | irm.mbt:1257 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLIRM::bias_corrected_coef | irm.mbt:1298 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | silverman_bandwidth | kde.mbt:17 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-INDEX | error | certain | percentile_sorted | kde.mbt:77 | project | tainted value from parameters `p` and `sorted` may reach an array index / buffer offset | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | gaussian_kde | kde.mbt:91 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | gaussian_kde | kde.mbt:92 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | gaussian_kde_weighted | kde.mbt:133 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | gaussian_kde_weighted | kde.mbt:134 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | gaussian_kde_weighted | kde.mbt:135 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQData::new | lpq.mbt:21 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQData::new | lpq.mbt:22 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQData::new | lpq.mbt:23 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | lpq_score | lpq.mbt:48 | project | tainted value from parameter `data` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | lpq_score_ipw | lpq.mbt:77 | project | tainted value from parameter `data` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::new | lpq.mbt:188 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::new | lpq.mbt:189 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::new | lpq.mbt:190 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::new | lpq.mbt:191 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::fit | lpq.mbt:239 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLLPQ::fit | lpq.mbt:284 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLLPQ::fit | lpq.mbt:304 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLLPQ::fit | lpq.mbt:305 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLLPQ::fit | lpq.mbt:418 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLLPQ::fit | lpq.mbt:465 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::bootstrap | lpq.mbt:543 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::bootstrap | lpq.mbt:544 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::bootstrap | lpq.mbt:547 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::sensitivity_analysis | lpq.mbt:585 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::sensitivity_analysis_cluster | lpq.mbt:614 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::sensitivity_analysis_cluster | lpq.mbt:616 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLLPQ::sensitivity_analysis_cluster | lpq.mbt:625 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::confint | lpq.mbt:661 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::confint | lpq.mbt:662 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::coef | lpq.mbt:679 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::se | lpq.mbt:690 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::predictions_g0 | lpq.mbt:703 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::predictions_g1 | lpq.mbt:716 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::predictions_m | lpq.mbt:729 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::m_inv_1x1 | lpq.mbt:840 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::m_inv_1x1 | lpq.mbt:841 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::m_inv_1x1 | lpq.mbt:842 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::m_inv_1x1 | lpq.mbt:844 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::sandwich_se | lpq.mbt:887 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::cluster_sandwich_se | lpq.mbt:918 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::cluster_sandwich_se | lpq.mbt:926 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLLPQ::bias_corrected_coef | lpq.mbt:958 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLPLR::new | plr.mbt:107 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLPLR::new | plr.mbt:108 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLPLR::new | plr.mbt:109 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLPLR::coef | plr.mbt:160 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLPLR::se | plr.mbt:173 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLPLR::confint | plr.mbt:193 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLPLR::confint | plr.mbt:194 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | plr_score_elements | plr.mbt:355 | project | tainted value from parameter `n` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | plr_score_elements | plr.mbt:355 | project | allocation size may be negative | L2-abstract | 0.9 |
| TAINT-ALLOC | error | certain | plr_score_elements | plr.mbt:356 | project | tainted value from parameter `n` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | plr_score_elements | plr.mbt:356 | project | allocation size may be negative | L2-abstract | 0.9 |
| RANGE-VIOLATION | warning | certain | DoubleMLPLR::fit | plr.mbt:423 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLPLR::fit | plr.mbt:424 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLPLR::fit | plr.mbt:431 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLPLR::fit | plr.mbt:517 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLPLR::fit | plr.mbt:518 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLPLR::fit | plr.mbt:520 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLPLR::fit | plr.mbt:521 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLPLR::fit_cluster | plr.mbt:682 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLPLR::fit_cluster | plr.mbt:688 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| RANGE-VIOLATION | warning | certain | DoubleMLPLR::fit_cluster | plr.mbt:695 | project | assertion may fail on some inputs | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLPLR::fit_cluster | plr.mbt:716 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLPLR::fit_cluster | plr.mbt:717 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLPLR::fit_cluster | plr.mbt:718 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| TAINT-ALLOC | error | certain | DoubleMLPLR::fit_cluster | plr.mbt:719 | project | tainted value from parameter `self` may control an allocation size | L2-abstract | 0.6 |
| ... | ... | ... | ... | ... | ... | (truncated at 300 of 2541 rows) | ... | ... |

_This table shows the first 300 of 2541 findings, in the order the analysis produced them. The count table above is the whole set, family by family, and every finding -- the 2241 not shown here among them -- is in the report's `_findings.jsonl` sidecar._


### 5.3 EVA findings (evolved value analysis)

The evolved value analysis rides on the same fixpoint and asks the second question about a value: not *what is its range* but *what happens when it is used*. These are the memory-safety and undefined-behaviour classes, mapped onto what MoonBit actually does — MoonBit's integer arithmetic WRAPS instead of trapping, so an overflow here is a silent wrong value and not a crash.

The index class is proved by the interval the abstract domain already computes — the array's length and the index's range are both known, so the comparison covers the whole input abstraction — and it is filed here because an index is a value USED to address storage.

| Family | Project | Dependency | Total |
| --- | ---: | ---: | ---: |
| INDEX-OOB | 711 | 0 | 711 |
| INTEGER-OVERFLOW | 164 | 0 | 164 |
| DIVISION-BY-ZERO | 14 | 0 | 14 |

| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| INDEX-OOB | error | certain | DoubleMLAPO::fit | apo.mbt:456 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLAPO::fit | apo.mbt:457 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLAPO::sensitivity_nu2_elements | apo.mbt:1117 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLAPO::sensitivity_nu2_elements | apo.mbt:1121 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDID::fit | did.mbt:606 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDID::fit | did.mbt:607 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDID::fit | did.mbt:608 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDID::fit | did.mbt:616 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDID::fit | did.mbt:617 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDID::fit | did.mbt:618 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDID::fit | did.mbt:669 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDID::fit | did.mbt:675 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDID::fit | did.mbt:702 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDID::fit | did.mbt:703 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDID::fit | did.mbt:712 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDID::fit | did.mbt:713 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDID::sensitivity_nu2_elements | did.mbt:926 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | GBLearner::fit_weighted | gbl.mbt:146 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | GBLearner::fit_weighted | gbl.mbt:156 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | GBLearner::fit_weighted | gbl.mbt:216 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | predict | gbl.mbt:258 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | clip_vec | irm.mbt:331 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLIRM::sensitivity_nu2_elements | irm.mbt:1110 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | sample_sd | kde.mbt:40 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | percentile_sorted | kde.mbt:71 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | gaussian_kde | kde.mbt:97 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | gaussian_kde_weighted | kde.mbt:140 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | gaussian_kde_weighted | kde.mbt:141 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | lpq_score | lpq.mbt:51 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | lpq_score | lpq.mbt:52 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | lpq_score | lpq.mbt:53 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | lpq_score | lpq.mbt:54 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | lpq_score_ipw | lpq.mbt:81 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | lpq_score_ipw | lpq.mbt:82 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | plr_score_elements | plr.mbt:364 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | plr_score_elements | plr.mbt:365 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | plr_score_elements | plr.mbt:370 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | plr_score_elements | plr.mbt:371 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLPLR::sensitivity_analysis_cluster | plr.mbt:1162 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLPLR::sensitivity_analysis_cluster | plr.mbt:1163 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | weighted_xtx_transpose | rdd.mbt:413 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLRDD::cluster_hac_se | rdd.mbt:1482 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLRDD::cluster_hac_se | rdd.mbt:1483 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLRDD::cluster_hac_se | rdd.mbt:1484 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLRDD::cluster_hac_se | rdd.mbt:1492 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLRDD::cluster_hac_se | rdd.mbt:1501 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLRDD::cluster_hac_se | rdd.mbt:1510 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_nn_matched_sigma4 | rdd.mbt:2692 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_nn_matched_sigma4 | rdd.mbt:2697 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_nn_matched_sigma4 | rdd.mbt:2703 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | rdd_nn_matched_sigma4 | rdd.mbt:2702 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | rdd_nn_matched_sigma4 | rdd.mbt:2724 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_nn_matched_sigma4 | rdd.mbt:2725 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_nn_matched_sigma4 | rdd.mbt:2729 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_nn_matched_sigma4 | rdd.mbt:2730 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | nn_residual | rdd.mbt:2826 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | nn_residual | rdd.mbt:2841 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | nn_residual | rdd.mbt:2842 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | nn_residual | rdd.mbt:2849 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | nn_residual | rdd.mbt:2850 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | nn_residual | rdd.mbt:2871 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | nn_residual | rdd.mbt:2872 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | rdd_rb_side | rdd.mbt:2995 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | rdd_rb_side | rdd.mbt:3015 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | rdd_rb_side | rdd.mbt:3031 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | rdd_rb_side | rdd.mbt:3032 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | rdd_rb_side | rdd.mbt:3037 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | rdd_rb_side | rdd.mbt:3039 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_rb_side | rdd.mbt:3041 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_rb_side | rdd.mbt:3050 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_rb_side | rdd.mbt:3056 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_rb_side | rdd.mbt:3058 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_rb_side | rdd.mbt:3060 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_rb_side | rdd.mbt:3076 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_rb_side | rdd.mbt:3078 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_rb_side | rdd.mbt:3082 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_rb_side | rdd.mbt:3084 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_rb_side | rdd.mbt:3086 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | rdd_rb_side | rdd.mbt:3101 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | rdd_rb_side | rdd.mbt:3101 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_rb_side | rdd.mbt:3102 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_rb_side | rdd.mbt:3109 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_rb_side | rdd.mbt:3141 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_rb_side | rdd.mbt:3143 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | rdd_rb_side | rdd.mbt:3147 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | cart_fit | rfl.mbt:222 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | cart_fit | rfl.mbt:232 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | cart_fit | rfl.mbt:237 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | cart_fit | rfl.mbt:240 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | cart_leaf_value | rfl.mbt:510 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | cart_leaf_value | rfl.mbt:520 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | cart_leaf_value | rfl.mbt:533 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | cart_leaf_value | rfl.mbt:542 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | augment_one_col | ssm.mbt:561 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLSSM::fit | ssm.mbt:811 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLSSM::fit | ssm.mbt:812 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLSSM::fit | ssm.mbt:813 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLSSM::fit | ssm.mbt:814 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLSSM::fit | ssm.mbt:831 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLSSM::fit | ssm.mbt:832 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLSSM::fit | ssm.mbt:833 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLSSM::fit | ssm.mbt:834 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLSSM::fit | ssm.mbt:856 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLCVAR::sensitivity_analysis | cvar.mbt:415 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | cvar_ipw_score | cvar.mbt:548 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | cvar_ipw_score | cvar.mbt:551 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | solve_ipw_root | cvar.mbt:580 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | solve_ipw_root | cvar.mbt:581 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | cvar_inner_crossfit | cvar.mbt:693 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | prelim_beta_per_fold | lplr.mbt:95 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | lplr_score_at | lplr.mbt:199 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | lplr_score_at | lplr.mbt:200 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | newton_solve_score | lplr.mbt:252 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | newton_solve_score | lplr.mbt:253 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | concat_d_x | lplr.mbt:613 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | cross_fit_predict_inner | lplr.mbt:1629 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | unit_means | plpr.mbt:123 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | unit_means | plpr.mbt:138 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | unit_means | plpr.mbt:141 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | unit_means | plpr.mbt:142 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | unit_means | plpr.mbt:149 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | unit_means | plpr.mbt:152 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | est_coef_cluster | plpr.mbt:209 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | var_est_cluster | plpr.mbt:269 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | var_est_cluster | plpr.mbt:281 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | var_est_cluster | plpr.mbt:282 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | transform_panel | plpr.mbt:336 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | transform_panel | plpr.mbt:339 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | transform_panel | plpr.mbt:348 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | transform_panel | plpr.mbt:360 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | transform_panel | plpr.mbt:369 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | transform_panel | plpr.mbt:373 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | transform_panel | plpr.mbt:405 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | transform_panel | plpr.mbt:409 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | transform_panel | plpr.mbt:414 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | transform_panel | plpr.mbt:415 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | transform_panel | plpr.mbt:443 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | transform_panel | plpr.mbt:454 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | transform_panel | plpr.mbt:455 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | transform_panel | plpr.mbt:459 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | transform_panel | plpr.mbt:463 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | tune_score_outcome | tune.mbt:191 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | tune_argmin | tune.mbt:217 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | GBClassifier::fit_weighted | gbclf.mbt:189 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | GBClassifier::fit_weighted | gbclf.mbt:208 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | GBClassifier::fit_weighted | gbclf.mbt:209 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | GBClassifier::fit_weighted | gbclf.mbt:273 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | Fold::new | kfold.mbt:228 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | check_sample_splitting | kfold.mbt:294 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | check_sample_splitting | kfold.mbt:312 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | kfold_stratified | kfold.mbt:368 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | kfold | kfold.mbt:454 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| DIVISION-BY-ZERO | error | certain | kfold | kfold.mbt:458 | project | the divisor may be zero, and the runtime turns that into a panic | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | slice_matrix_rows | kfold.mbt:491 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | expand_unit_folds_to_rows | kfold.mbt:557 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | build_row_unit_map | kfold.mbt:592 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | build_row_unit_map | kfold.mbt:595 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | cluster_causal_param_and_se | kfold.mbt:654 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | double_cross_fit_predict | kfold.mbt:757 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | discover_groups_times | did_cs.mbt:91 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | discover_groups_times | did_cs.mbt:93 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | discover_groups_times | did_cs.mbt:94 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | discover_groups_times | did_cs.mbt:116 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | discover_groups_times | did_cs.mbt:123 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDIDCS::fit | did_cs.mbt:1487 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDIDCS::fit | did_cs.mbt:1509 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDIDCS::fit | did_cs.mbt:1692 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDIDCS::fit | did_cs.mbt:1694 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDIDCS::fit | did_cs.mbt:1787 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDIDCS::fit | did_cs.mbt:1788 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDIDCS::fit | did_cs.mbt:1792 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDIDCS::fit | did_cs.mbt:1799 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDIDCS::fit | did_cs.mbt:1800 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDIDCS::fit | did_cs.mbt:1809 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLDIDCS::fit | did_cs.mbt:1810 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | solve_spd | linalg.mbt:83 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | LinearRegression::fit_weighted | linear.mbt:220 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | LinearRegression::fit_weighted | linear.mbt:222 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | LinearRegression::sandwich_se_weighted | linear.mbt:318 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | LinearRegression::sandwich_se_weighted | linear.mbt:319 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | LinearRegression::sandwich_se | linear.mbt:379 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | Matrix::zeros | matrix.mbt:30 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | Matrix::ones | matrix.mbt:46 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | Matrix::from_array | matrix.mbt:68 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | Matrix::from_rows | matrix.mbt:140 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | Matrix::from_rows | matrix.mbt:143 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | matvec | matrix.mbt:202 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | matvec_t | matrix.mbt:227 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | dot | matrix.mbt:253 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | make_irm_data | dgp_irm.mbt:56 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | make_irm_data | dgp_irm.mbt:58 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | make_irm_data | dgp_irm.mbt:78 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | make_irm_data | dgp_irm.mbt:90 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | make_irm_data | dgp_irm.mbt:106 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_irm_data | dgp_irm.mbt:107 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_irm_data | dgp_irm.mbt:113 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | make_ssm_data | dgp_ssm.mbt:53 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | make_ssm_data | dgp_ssm.mbt:55 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | make_ssm_data | dgp_ssm.mbt:75 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | make_ssm_data | dgp_ssm.mbt:87 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | make_ssm_data | dgp_ssm.mbt:104 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_ssm_data | dgp_ssm.mbt:105 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_ssm_data | dgp_ssm.mbt:112 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | gather_rows | learner.mbt:351 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | var_est | var_est.mbt:43 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | var_est_with_jacobian | var_est.mbt:84 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | make_iivm_data | dgp_iivm.mbt:56 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | make_iivm_data | dgp_iivm.mbt:58 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | make_iivm_data | dgp_iivm.mbt:78 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | make_iivm_data | dgp_iivm.mbt:90 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | make_iivm_data | dgp_iivm.mbt:112 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_iivm_data | dgp_iivm.mbt:114 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_iivm_data | dgp_iivm.mbt:118 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | make_lplr_LZZ2020 | dgp_lplr.mbt:45 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | make_lplr_LZZ2020 | dgp_lplr.mbt:50 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | make_lplr_LZZ2020 | dgp_lplr.mbt:52 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | make_lplr_LZZ2020 | dgp_lplr.mbt:64 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | make_lplr_LZZ2020 | dgp_lplr.mbt:65 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_lplr_LZZ2020 | dgp_lplr.mbt:69 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_lplr_LZZ2020 | dgp_lplr.mbt:70 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | make_lplr_LZZ2020 | dgp_lplr.mbt:71 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | make_lplr_LZZ2020 | dgp_lplr.mbt:71 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_lplr_LZZ2020 | dgp_lplr.mbt:78 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_lplr_LZZ2020 | dgp_lplr.mbt:79 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_lplr_LZZ2020 | dgp_lplr.mbt:80 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_lplr_LZZ2020 | dgp_lplr.mbt:81 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_lplr_LZZ2020 | dgp_lplr.mbt:82 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_lplr_LZZ2020 | dgp_lplr.mbt:83 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_lplr_LZZ2020 | dgp_lplr.mbt:90 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | make_pliv_CHS2015 | dgp_pliv.mbt:43 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | make_pliv_CHS2015 | dgp_pliv.mbt:45 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | make_pliv_CHS2015 | dgp_pliv.mbt:65 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | make_pliv_CHS2015 | dgp_pliv.mbt:77 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | make_pliv_CHS2015 | dgp_pliv.mbt:95 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_pliv_CHS2015 | dgp_pliv.mbt:96 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_pliv_CHS2015 | dgp_pliv.mbt:97 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_pliv_CHS2015 | dgp_pliv.mbt:100 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INTEGER-OVERFLOW | error | certain | make_plpr_CP2025 | dgp_plpr.mbt:60 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INTEGER-OVERFLOW | error | certain | make_plpr_CP2025 | dgp_plpr.mbt:62 | project | the result may leave the range of its integer type, and MoonBit wraps it silently | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | make_plpr_CP2025 | dgp_plpr.mbt:81 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_plpr_CP2025 | dgp_plpr.mbt:127 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_plpr_CP2025 | dgp_plpr.mbt:128 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_plpr_CP2025 | dgp_plpr.mbt:131 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_plpr_CP2025 | dgp_plpr.mbt:135 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_plpr_CP2025 | dgp_plpr.mbt:138 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_plpr_CP2025 | dgp_plpr.mbt:139 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | make_plpr_CP2025 | dgp_plpr.mbt:143 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | LogisticRegression::fit | logistic.mbt:168 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | LogisticRegression::fit | logistic.mbt:174 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | LogisticRegression::fit | logistic.mbt:185 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | LogisticRegression::fit | logistic.mbt:194 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | argsort_asc | p_adjust.mbt:99 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | argsort_asc | p_adjust.mbt:100 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | argsort_asc | p_adjust.mbt:101 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| DIVISION-BY-ZERO | error | certain | romano_wolf_p_adjust | p_adjust.mbt:143 | project | the divisor may be zero, and the runtime turns that into a panic | L2-EVA | 0.7 |
| INDEX-OOB | error | certain | romano_wolf_p_adjust | p_adjust.mbt:153 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | romano_wolf_p_adjust | p_adjust.mbt:160 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | romano_wolf_p_adjust | p_adjust.mbt:161 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | romano_wolf_p_adjust | p_adjust.mbt:162 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | romano_wolf_p_adjust | p_adjust.mbt:184 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | romano_wolf_p_adjust | p_adjust.mbt:191 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | romano_wolf_p_adjust | p_adjust.mbt:205 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | romano_wolf_p_adjust | p_adjust.mbt:206 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | romano_wolf_p_adjust | p_adjust.mbt:212 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | holm_bonferroni_p_adjust | p_adjust.mbt:255 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | holm_bonferroni_p_adjust | p_adjust.mbt:256 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | holm_bonferroni_p_adjust | p_adjust.mbt:262 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | bonferroni_p_adjust | p_adjust.mbt:274 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | bh_fdr_p_adjust | p_adjust.mbt:319 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | bh_fdr_p_adjust | p_adjust.mbt:320 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | bh_fdr_p_adjust | p_adjust.mbt:326 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | by_fdr_p_adjust | p_adjust.mbt:367 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | by_fdr_p_adjust | p_adjust.mbt:368 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | by_fdr_p_adjust | p_adjust.mbt:374 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | bh_step_up_sorted | p_adjust.mbt:415 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | bh_step_up_sorted | p_adjust.mbt:418 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | bh_step_up_sorted | p_adjust.mbt:427 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | bh_step_up_sorted | p_adjust.mbt:428 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | tsbh_p_adjust | p_adjust.mbt:535 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | storey_m0_hat | p_adjust.mbt:564 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | tsby_p_adjust | p_adjust.mbt:649 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | tsby_p_adjust | p_adjust.mbt:655 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | tsby_p_adjust | p_adjust.mbt:656 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | tsby_p_adjust | p_adjust.mbt:662 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | array_min | quantile.mbt:11 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | array_max | quantile.mbt:30 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | pq_score_ipw | quantile.mbt:127 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | pq_score_orthogonal | quantile.mbt:167 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLQTE::fit_cluster | quantile.mbt:1934 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLQTE::cluster_joint_covariance | quantile.mbt:2827 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLQTE::cluster_joint_covariance | quantile.mbt:2828 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLQTE::cluster_joint_covariance | quantile.mbt:2829 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLQTE::cluster_joint_covariance | quantile.mbt:2838 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | DoubleMLQTE::cluster_joint_covariance | quantile.mbt:2853 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | psi_at | sandwich.mbt:226 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | sandwich_variance_hc0 | sandwich.mbt:291 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | sandwich_variance_hc2 | sandwich.mbt:390 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | sandwich_variance_hc3 | sandwich.mbt:438 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | cluster_sandwich_variance | sandwich.mbt:550 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| INDEX-OOB | error | certain | cluster_sandwich_variance | sandwich.mbt:562 | project | index may be out of bounds on some inputs | L2-EVA | 0.6 |
| ... | ... | ... | ... | ... | ... | (truncated at 300 of 889 rows) | ... | ... |

_This table shows the first 300 of 889 findings, in the order the analysis produced them. The count table above is the whole set, family by family, and every finding -- the 589 not shown here among them -- is in the report's `_findings.jsonl` sidecar._


### 5.4 The global region

MoonBit resolves top-level bindings by DEPENDENCY, not by file order: a global may read a global declared later in the file. The analyzer evaluates the global region once, in dependency order, outside the trials -- so a global's value does not depend on the input the analyzer happened to sample.

A top-level binding is IMMUTABLE in MoonBit: `let mut` at the top level is a parse error, so a global is a constant of the module. The analyzer still leaves a global unknown when the module assigns to it, because the analyzer does not compile the target and cannot know that the assignment is an error.

| Global | Type | Value | Location | State |
| --- | --- | --- | --- | --- |
| `V120_TOL` | Double | 1 | expand_v120_test.mbt:6683 | resolved in dependency order |
| `N_ENET_CASES` | Int32 | 5 | expand_v120_test.mbt:6676 | resolved in dependency order |
| `N_RIDGE_CASES` | Int32 | 3 | expand_v120_test.mbt:6672 | resolved in dependency order |
| `V120_MAX_ITER` | Int32 | 1000000 | expand_v120_test.mbt:6686 | resolved in dependency order |
| `g_cross_fit_count` | Ref[Int32] | ? | quantile.mbt:61 | resolved in dependency order |
| `TUNE_SCORE_FAIL_SENTINEL` | Double | 1.0000000000000002e+300 | tune.mbt:432 | resolved in dependency order |


### 5.5 Where the allocations live

MoonBit has no addresses: there is no pointer type, no address arithmetic and no address space, so a hardware memory model -- frames at fixed addresses, a heap, MMIO registers -- has nothing to model here. What there IS to model is placement. A **global** binding lives in the module's global region. An allocation that does not **escape** the function that made it could live in that function's frame. An allocation that **escapes** -- returned, stored into another object, handed to a call the analyzer cannot see into -- outlives the frame, so it is heap-allocated. A value from **outside** the analysed module has a region the analyzer cannot name.

The classification is STATIC: it is computed over the AST, so it does not depend on which inputs a run sampled.

Allocation sites: 1219 — HEAP 654, FRAME 565.

| Allocation | Kind | Region | Location | Why |
| --- | --- | --- | --- | --- |
| indicator_level | Array.make | **HEAP** — heap (escapes the frame) | apo.mbt:252 | returned as the last expression of the function, so it outlives the frame |
| cross_fit_apo | Array.make | **FRAME** — frame (does not escape) | apo.mbt:286 | bound to the local g and never leaves the frame |
| cross_fit_apo | Array.make | **HEAP** — heap (escapes the frame) | apo.mbt:287 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| DoubleMLAPO::fit | Array.make | **HEAP** — heap (escapes the frame) | apo.mbt:409 | stored into another object, so it outlives the frame |
| DoubleMLAPO::fit | Array.make | **HEAP** — heap (escapes the frame) | apo.mbt:410 | stored into another object, so it outlives the frame |
| DoubleMLAPO::fit | Array.make | **FRAME** — frame (does not escape) | apo.mbt:413 | bound to the local fold_ids and never leaves the frame |
| DoubleMLAPO::fit | Array.make | **FRAME** — frame (does not escape) | apo.mbt:475 | bound to the local pa and never leaves the frame |
| DoubleMLAPO::fit_cluster | Array.make | **FRAME** — frame (does not escape) | apo.mbt:579 | bound to the local coefs and never leaves the frame |
| DoubleMLAPO::fit_cluster | Array.make | **FRAME** — frame (does not escape) | apo.mbt:580 | bound to the local ses and never leaves the frame |
| DoubleMLAPO::fit_cluster | Array.make | **HEAP** — heap (escapes the frame) | apo.mbt:581 | stored into another object, so it outlives the frame |
| DoubleMLAPO::fit_cluster | Array.make | **HEAP** — heap (escapes the frame) | apo.mbt:582 | stored into another object, so it outlives the frame |
| DoubleMLAPO::fit_cluster | Array.make | **FRAME** — frame (does not escape) | apo.mbt:606 | bound to the local pa and never leaves the frame |
| DoubleMLAPO::fit_cluster | Array.make | **FRAME** — frame (does not escape) | apo.mbt:607 | bound to the local pb and never leaves the frame |
| DoubleMLAPO::fit_cluster | Array.make | **FRAME** — frame (does not escape) | apo.mbt:648 | bound to the local pa and never leaves the frame |
| DoubleMLAPO::fit_cluster | Array.make | **FRAME** — frame (does not escape) | apo.mbt:649 | bound to the local pb and never leaves the frame |
| DoubleMLAPO::bootstrap | Array.make | **FRAME** — frame (does not escape) | apo.mbt:930 | bound to the local boot_t_stat_zero and never leaves the frame |
| DoubleMLAPO::bootstrap | array literal | **FRAME** — frame (does not escape) | apo.mbt:940 | bound to the local se_flat and never leaves the frame |
| DoubleMLAPO::sensitivity_nu2_elements | Array.make | **HEAP** — heap (escapes the frame) | apo.mbt:1100 | stored into another object, so it outlives the frame |
| DoubleMLAPO::sensitivity_nu2_elements | Array.make | **HEAP** — heap (escapes the frame) | apo.mbt:1111 | stored into another object, so it outlives the frame |
| DoubleMLAPO::sensitivity_nu2_elements | Array.make | **HEAP** — heap (escapes the frame) | apo.mbt:1112 | stored into another object, so it outlives the frame |
| DoubleMLAPO::sensitivity_nu2_elements | Array.make | **FRAME** — frame (does not escape) | apo.mbt:1119 | bound to the local nu2_score_element and never leaves the frame |
| DoubleMLAPO::sensitivity_analysis | Array.make | **HEAP** — heap (escapes the frame) | apo.mbt:1135 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| DoubleMLAPO::sensitivity_analysis_cluster | Array.make | **HEAP** — heap (escapes the frame) | apo.mbt:1167 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| DoubleMLAPOS::psi_b_row_at | Array.make | **FRAME** — frame (does not escape) | apo.mbt:1822 | bound to the local row and never leaves the frame |
| DoubleMLAPOS::bootstrap | Array.make | **FRAME** — frame (does not escape) | apo.mbt:2058 | bound to the local per_level and never leaves the frame |
| DoubleMLAPOS::confint | Array.make | **FRAME** — frame (does not escape) | apo.mbt:2108 | bound to the local out and never leaves the frame |
| DoubleMLAPOS::confint | Array.make | **FRAME** — frame (does not escape) | apo.mbt:2116 | bound to the local max_t_arr and never leaves the frame |
| DoubleMLAPOS::causal_contrast | array literal | **HEAP** — heap (escapes the frame) | apo.mbt:2215 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| DoubleMLAPOS::causal_contrast | array literal | **HEAP** — heap (escapes the frame) | apo.mbt:2234 | returned as the last expression of the function, so it outlives the frame |
| DoubleMLAPOS::causal_contrast | array literal | **HEAP** — heap (escapes the frame) | apo.mbt:2237 | passed to a call the analyzer cannot see into, so it may outlive the frame |
| DoubleMLAPOS::sensitivity_analysis | Array.make | **HEAP** — heap (escapes the frame) | apo.mbt:2273 | returned as the last expression of the function, so it outlives the frame |
| DoubleMLAPOS::sensitivity_analysis_cluster | Array.make | **HEAP** — heap (escapes the frame) | apo.mbt:2322 | returned as the last expression of the function, so it outlives the frame |
| cross_fit_did | Array.make | **FRAME** — frame (does not escape) | did.mbt:443 | bound to the local g0 and never leaves the frame |
| cross_fit_did | Array.make | **FRAME** — frame (does not escape) | did.mbt:444 | bound to the local g1 and never leaves the frame |
| cross_fit_did | Array.make | **FRAME** — frame (does not escape) | did.mbt:445 | bound to the local m and never leaves the frame |
| DoubleMLDID::fit | Array.make | **HEAP** — heap (escapes the frame) | did.mbt:553 | stored into another object, so it outlives the frame |
| DoubleMLDID::fit | Array.make | **HEAP** — heap (escapes the frame) | did.mbt:554 | stored into another object, so it outlives the frame |
| DoubleMLDID::fit | Array.make | **HEAP** — heap (escapes the frame) | did.mbt:555 | stored into another object, so it outlives the frame |
| DoubleMLDID::fit | array literal | **FRAME** — frame (does not escape) | did.mbt:556 | bound to the local fold_ids and never leaves the frame |
| DoubleMLDID::fit | Array.make | **HEAP** — heap (escapes the frame) | did.mbt:612 | stored into another object, so it outlives the frame |

_Showing the first 40 of 1219 allocation sites._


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

20 claim(s) could not be decided. They are listed here rather than being absent: an absent claim and a claim that was decided and found clean are NOT the same thing, and only the second is good news.

| Family | Severity | Function | Location | What could not be decided |
| --- | --- | --- | --- | --- |
| BUDGET-EXCEEDED | warning | slice_matrix_rows | kfold.mbt:496 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kfold | kfold.mbt:468 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | draw_bootstrap_weights | did_multi.mbt:1154 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | kfold | kfold.mbt:474 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | DoubleMLAPOS::confint | apo.mbt:2127 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | DoubleMLAPOS::causal_contrast | apo.mbt:2250 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | DoubleMLDID::fit | did.mbt:611 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | GBLearner::fit_weighted | gbl.mbt:188 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | weighted_xtx_transpose | rdd.mbt:415 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | rdd_side | rdd.mbt:553 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | rdd_side | rdd.mbt:555 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | rdd_rb_side | rdd.mbt:3054 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | cholesky | linalg.mbt:52 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | rdd_rb_side | rdd.mbt:3051 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | rdd_design | rdd.mbt:390 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | rdd_design | rdd.mbt:385 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | rdd_design | rdd.mbt:387 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | cholesky | linalg.mbt:40 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | sort_indices_by_feature | rfl.mbt:568 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |
| BUDGET-EXCEEDED | warning | augment_one_col | ssm.mbt:561 | this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided |


### 5.11 Which dimension found which rule

| Family | L2-abstract | L2-EVA | dynamic+symbolic | dynamic | Total |
| --- | ---: | ---: | ---: | ---: | ---: |
| RANGE-VIOLATION | 1442 | · | · | · | 1442 |
| TAINT-ALLOC | 869 | · | 49 | · | 918 |
| INDEX-OOB | · | 711 | · | · | 711 |
| TAINT-INDEX | 209 | · | 27 | · | 236 |
| INTEGER-OVERFLOW | · | 164 | · | · | 164 |
| UNSUPPORTED | 21 | · | · | · | 21 |
| BUDGET-EXCEEDED | · | · | · | 20 | 20 |
| DIVISION-BY-ZERO | · | 14 | · | · | 14 |
| TAINT-INDEX-RANGE | · | · | 2 | · | 2 |
| **Total** | **2541** | **889** | **78** | **20** | **3528** |

9 families over 4 method(s); 2 of them were found by MORE THAN ONE method and so rest on more than one kind of evidence: TAINT-ALLOC, TAINT-INDEX.


### 5.12 Counterexamples: the smallest input that reproduces each finding

_The counterexample minimisation was not run._ Pass `--counterexamples` to re-run each finding an execution produced on its own input, and to shrink that input to the smallest one that still reproduces it.


## 6. Value ranges

Ranges are the union of concrete samples across synthesized input trials. They are *observed* intervals, not abstract-interpretation fixpoints: a missing input can hide a wider interval.

### 6.1 Per-program-point observations

Every definition event is keyed by function, source line and variable, so a value can be inspected at the exact program point that produced it (the full stream is in the JSONL trace).

| Function | Line | Variable | Observed values |
| --- | --- | --- | --- |
| iqr | 51 | n | 0, 1, 3, 2, ? |
| iqr | 57 | q1 | 0, () |
| iqr | 58 | q3 | 0, () |
| mean | 276 | s | 0 |
| mean | 277 | c | 0 |
| mean | 279 | y | 0, 1.5 |
| mean | 280 | t | 0, 1.5, 3, 4.5, 6, 7.5 |
| mean | 281 | c | 0 |
| mean | 282 | s | 0, 1.5, 3, 4.5, 6, 7.5 |
| kfold | 455 | j | ? |
| psi_at | 223 | n | ? |
| cholesky | 15 | n | ? |
| cholesky | 16 | l | ? |
| cholesky | 20 | s | 0 |
| cholesky | 32 | d | ? |
| cholesky | 39 | t | 0 |
| iqr | 55 | sorted | [0], [0, 1.5, -2], [1.5, 0] |
| kfold | 451 | rng | ? |
| kfold | 459 | rem | ? |
| predict | 250 | n | ? |
| predict | 678 | n | ? |
| cart_fit | 215 | n | 0, ? |
| cart_fit | 266 | j | ? |
| cart_fit | 278 | f | ? |
| clip_vec | 328 | n | ?, 0 |
| clip_vec | 331 | x | ? |
| kfold | 453 | perm | ? |
| kfold | 458 | base | ? |
| lpq_score | 51 | a | ? |
| norm_cdf | 688 | t | ? |
| psi_at | 224 | psi | ? |
| rdd_side | 539 | v | 0 |
| rdd_side | 548 | u | ? |
| rdd_side | 556 | e | ? |
| rdd_side | 558 | v | ? |
| sample_sd | 33 | n | 0, 1, 3, 2, ? |
| sample_sd | 37 | m | () |
| sample_sd | 40 | d | ? |
| solve_spd | 76 | n | ? |
| solve_spd | 79 | l | () |
| cholesky | 21 | s_c | 0 |
| cholesky | 40 | t_c | 0 |
| kfold | 450 | bytes | () |
| kfold | 460 | folds | [] |
| lpq_score | 50 | iy | ? |
| norm_cdf | 682 | b1 | 0.31938153 |
| norm_cdf | 683 | b2 | -0.356563782 |
| norm_cdf | 684 | b3 | 1.781477937 |
| norm_cdf | 685 | b4 | -1.821255978 |
| norm_cdf | 686 | b5 | 1.330274429 |
| norm_ppf | 714 | lo | -8 |
| norm_ppf | 715 | hi | 8 |
| norm_ppf | 721 | lo | 0 |
| norm_ppf | 723 | hi | 0 |
| predict | 251 | out | ? |
| predict | 679 | out | ? |
| rdd_side | 550 | pw | ? |
| rdd_side | 553 | pw | ? |
| cart_fit | 267 | tmp | ? |
| cholesky | 30 | diag | ? |
| clip_vec | 329 | out | ?, [] |
| kfold | 461 | offset | 0 |
| kfold | 475 | offset | ? |
| lpq_score | 48 | out | ? |
| norm_cdf | 689 | phi | ? |
| norm_ppf | 716 | mid | 0 |
| norm_ppf | 718 | mid | 0 |
| rdd_design | 365 | u | ? |
| rdd_design | 372 | p | ? |
| rdd_design | 374 | y | [], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0... |
| rdd_design | 375 | w | [], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0... |
| rdd_design | 377 | i | 0 |
| rdd_design | 378 | u | ? |
| rdd_design | 390 | y | [?, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,... |
| rdd_design | 392 | w | [?, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,... |
| sample_sd | 38 | acc | 0 |
| sample_sd | 41 | acc | ? |
| gaussian_kde | 90 | n | 0 |
| norm_cdf | 690 | poly | ? |
| rdd_design | 382 | pw | ? |
| rdd_design | 385 | pw | ? |
| rdd_side | 538 | beta | ? |
| rdd_side | 549 | pred | ? |
| rdd_side | 552 | pred | ? |
| kfold | 464 | test_idx | [] |
| lpq_score_ipw | 80 | w | ? |
| nn_residual | 2812 | n | 0 |
| norm_cdf | 687 | abs_x | ? |
| rdd_design | 363 | ids | [] |
| rdd_design | 373 | out | ? |
| rdd_rb_side | 3005 | u | ? |
| rdd_rb_side | 3012 | n | 64, 0 |
| rdd_rb_side | 3039 | u | ? |
| rdd_side | 511 | model | ? |
| rdd_side | 540 | resid | ? |
| seed_to_bytes | 38 | b | ? |
| unique_units | 175 | g | ? |
| cross_fit_apo | 285 | n | ? |
| cross_fit_apo | 286 | g | ? |
| cross_fit_apo | 287 | m | ? |
| cross_fit_apo | 293 | p | () |
| cross_fit_did | 445 | m | ? |
| cross_fit_irm | 365 | m | ? |
| gaussian_kde | 95 | acc | 0 |
| kfold | 463 | test_size | ? |
| kfold | 468 | train_idx | [] |
| lpq_score_ipw | 79 | iy | ? |
| nn_residual | 2822 | i0 | 0 |
| norm_cdf | 681 | p_coef | 0.2316419 |
| normalize_ipw | 914 | n | ? |
| predict | 252 | n_trees | ? |
| predict | 680 | n_trees | ? |
| rdd_rb_side | 3031 | kq | ?, 0, 1, 2, 3 |
| rdd_rb_side | 3032 | kp | ?, 0, 2 |
| rdd_rb_side | 3033 | uu | [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,... |
| rdd_rb_side | 3034 | yy | [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,... |
| rdd_rb_side | 3035 | wh | [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,... |
| rdd_rb_side | 3036 | wb | [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,... |
| rdd_rb_side | 3037 | xp | ?, [], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0... |
| rdd_rb_side | 3040 | uu | [?, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,... |
| rdd_rb_side | 3041 | yy | [?, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,... |
| rdd_rb_side | 3042 | wh | [(), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0... |
| rdd_rb_side | 3043 | wb | [(), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0... |
| rdd_rb_side | 3047 | xp | [], [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0... |
| rdd_rb_side | 3048 | pw | 1 |
| rdd_rb_side | 3050 | pw | ? |
| rdd_rb_side | 3054 | gq | ? |
| rdd_rb_side | 3056 | wk | () |
| rdd_rb_side | 3058 | xa | ? |
| rdd_side | 503 | is_ols | ? |
| rdd_side | 555 | target | ? |
| seed_to_bytes | 26 | b0 | ? |
| seed_to_bytes | 27 | b1 | ? |
| seed_to_bytes | 28 | b2 | ? |
| seed_to_bytes | 29 | b3 | ? |
| cart_fit | 289 | cur_val | ? |
| cross_fit_apo | 289 | tr | ? |
| cross_fit_apo | 290 | te | ? |
| cross_fit_apo | 291 | tg | () |
| cross_fit_did | 443 | g0 | ? |
| cross_fit_did | 444 | g1 | ? |
| cross_fit_irm | 363 | g0 | ? |
| cross_fit_irm | 364 | g1 | ? |
| cross_fit_irm | 380 | p0 | () |
| cross_fit_irm | 395 | p1 | () |
| cross_fit_irm | 404 | pm | () |
| lpq_score_ipw | 77 | out | ? |
| nn_residual | 2836 | cap | ? |
| nn_residual | 2839 | res | [] |
| norm_cdf | 691 | phi_pos | ? |
| norm_ppf | 719 | cdf_mid | () |
| normalize_ipw | 929 | om | ? |
| normalize_ipw | 942 | w1 | ? |
| normalize_ipw | 943 | w0 | ? |
| rdd_rb_side | 3002 | gov | ? |
| rdd_rb_side | 3003 | ids | [] |
| rdd_rb_side | 3060 | val | ? |
| vector_subtract | 79 | n | ? |
| augment_one_col | 554 | n | ? |
| augment_one_col | 555 | p | ? |
| cart_fit | 220 | weighted | false, true |
| cart_fit | 250 | mtry_eff | ? |
| cart_fit | 287 | last_val | ? |
| cart_fit | 292 | last_val | ? |
| cart_leaf_value | 501 | n | 0 |
| cross_fit_irm | 384 | row | ? |
| cross_fit_irm | 399 | row | ? |
| cross_fit_irm | 408 | row | ? |
| gaussian_kde | 93 | inv_h | ?, 1, -0.6666666666666666, 0.0009765625 |
| nn_residual | 2820 | dups | [] |
| normalize_ipw | 940 | out | ? |
| rdd_hc0_term | 1237 | wi2 | 0, ? |
| tune_score_grid | 286 | n | ? |
| unique_units | 173 | uniq | [] |
| <global> | 6683 | V120_TOL | 1 |
| DoubleMLDID::fit | 494 | n | ? |
| DoubleMLLPQ::fit | 238 | n | ? |
| DoubleMLRDD::fit | 669 | n | ? |
| aggregate_coef_se | 48 | n | 0 |
| cart_fit | 263 | feat_pool | ? |
| cart_fit | 275 | best_left | [] |
| cross_fit_apo | 288 | fold | 0 |
| cross_fit_irm | 366 | fold | 0, 1, -1 |
| filter_indices | 315 | out | [] |
| percentile_sorted | 66 | n | 1, 3, 2, 0 |
| rdd_rb_side | 3069 | rhs_q | [] |
| rdd_rb_side | 3070 | rhs_q | [] |
| rdd_rb_side | 3071 | gamma | () |
| seed_to_bytes | 30 | bytes | [] |
| unique_units | 176 | found | false |
| unique_units | 179 | found | true |
| vector_subtract | 81 | out | ? |
| DoubleMLLPQ::fit | 240 | nf | ? |
| DoubleMLLPQ::fit | 275 | tr | () |
| RDDKernel::weight | 313 | t | ? |
| aggregate_coef_se | 55 | ub | [] |
| augment_one_col | 556 | out | ? |
| cart_fit | 249 | n_features | ? |
| cart_fit | 272 | best_score | 1.0000000000000002e+300 |
| cart_fit | 276 | best_right | [] |
| cart_fit | 283 | sorted_idx | () |
| cross_fit_did | 442 | n_obs | ? |
| cross_fit_irm | 362 | n_obs | ? |
| indicator_level | 252 | out | [], ? |
| nn_residual | 2821 | dupsid | [] |
| percentile_sorted | 74 | lo | ? |
| percentile_sorted | 75 | hi | ? |
| rdd_side_offsets | 2639 | u | ? |
| slice_matrix_rows | 488 | n | ? |
| DoubleMLRDD::bias | 2103 | h | ? |
| build_row_unit_map | 588 | n | ? |
| build_row_unit_map | 592 | g | ? |
| cart_fit | 264 | mtry_actual | ? |
| gaussian_kde | 94 | inv_norm | ?, 0.3989422804014327, -0.2659615202676218, 0.00038959207... |
| normalize_ipw | 915 | m_clip | () |
| normalize_ipw | 932 | sum_t1 | 0 |
| normalize_ipw | 933 | sum_t0 | 0 |
| normalize_ipw | 935 | sum_t1 | ? |
| normalize_ipw | 936 | sum_t0 | ? |
| silverman_bandwidth | 16 | n | 0, 1, 3, 2, ? |
| DoubleMLDID::fit | 501 | nrep | ? |
| bootstrap_indices | 151 | rng | () |
| bootstrap_indices | 152 | out | ? |
| cart_fit | 273 | best_feature | -1 |
| normalize_ipw | 927 | om_clip | ? |
| normalize_ipw | 938 | mean_t1 | ? |
| normalize_ipw | 939 | mean_t0 | ? |
| percentile_sorted | 73 | rank | ? |
| percentile_sorted | 76 | frac | ? |
| rdd_kernel_weights | 1653 | u | ? |
| rdd_kernel_weights | 1660 | u | ? |
| rdd_side_offsets | 2637 | out | [] |
| silverman_bandwidth | 18 | sd | 0, () |
| slice_matrix_rows | 489 | out | ? |
| slice_matrix_rows | 491 | row | ? |
| <global> | 6676 | N_ENET_CASES | 5 |
| DoubleMLAPO::tune | 993 | grid | () |
| DoubleMLDID::confint | 377 | z | () |
| DoubleMLDID::fit | 555 | m_acc | ? |
| DoubleMLIRM::confint | 217 | z | () |
| DoubleMLLPQ::confint | 664 | z | ? |
| DoubleMLLPQ::fit | 276 | folds | () |
| DoubleMLPLR::confint | 195 | z | () |
| DoubleMLRDD::fit | 732 | preds | ? |
| DoubleMLRDD::hac_se | 1325 | n | ? |
| DoubleMLRDD::hac_se | 1329 | w | () |
| DoubleMLRDD::hac_se | 1367 | h | ? |
| DoubleMLSSM::tune | 449 | grid | () |
| cross_fit_irm | 368 | test_idx | ? |
| cross_fit_irm | 373 | train_d0 | [] |
| irm_style_sensitivity | 38 | n | ? |
| rdd_rb_side | 3019 | score_ref | ? |
| rdd_side | 480 | _destructured | () |
| silverman_bandwidth | 21 | n_d | ? |
| <global> | 6672 | N_RIDGE_CASES | 3 |
| <global> | 6686 | V120_MAX_ITER | 1000000 |
| DoubleMLDID::confint | 378 | lo | ? |
| DoubleMLDID::confint | 379 | hi | ? |
| DoubleMLDID::fit | 553 | g0_acc | ? |
| DoubleMLDID::fit | 554 | g1_acc | ? |
| DoubleMLDID::tune | 1207 | grid | () |
| DoubleMLIRM::confint | 218 | lo | ? |
| DoubleMLIRM::confint | 219 | hi | ? |
| DoubleMLIRM::tune | 1031 | grid | () |
| DoubleMLPLR::confint | 196 | lo | ? |
| DoubleMLPLR::confint | 197 | hi | ? |
| DoubleMLRDD::hac_se | 1342 | p1 | ? |
| DoubleMLRDD::tune | 1842 | grid | () |
| DoubleMLSSM::confint | 311 | lo | ? |
| DoubleMLSSM::confint | 312 | hi | ? |
| aggregate_coef_se | 60 | ub_hat | ? |
| aggregate_coef_se | 61 | se_hat | ? |
| cart_fit | 274 | best_threshold | 0 |
| cross_fit_apo | 321 | m_clipped | ? |
| cross_fit_did | 477 | m_clipped | () |
| cross_fit_irm | 367 | train_idx | ? |
| cross_fit_irm | 428 | m_clipped | ? |
| gaussian_kde_weighted | 132 | n | 0 |
| nn_residual | 2838 | nn_tol_eps | 1.4901161193847656 |
| rdd_local_side_count | 1689 | u | ? |
| DoubleMLAPO::bootstrap | 907 | n | ? |
| DoubleMLAPOS::confint | 2106 | z | () |
| DoubleMLAPOS::confint | 2121 | t | ? |
| DoubleMLAPOS::fit | 1392 | n_obs | ? |
| DoubleMLAPOS::tune | 1036 | grid | () |
| DoubleMLDID::fit | 515 | memoize | true |
| DoubleMLIRM::bootstrap | 947 | n | ? |
| DoubleMLLPQ::fit | 244 | memoize | ? |
| DoubleMLPLR::bootstrap | 988 | n | ? |
| DoubleMLRDD::fit | 679 | memoize | ? |
| DoubleMLRDD::hac_se | 1360 | div | ? |
| build_row_unit_map | 593 | found | false |
| build_row_unit_map | 597 | found | true |
| plr_score_elements | 355 | psi_a | ? |
| plr_score_elements | 356 | psi_b | ? |
| rdd_limit | 2027 | _destructured | () |
| rdd_nn_matched_sigma4 | 2694 | m | ? |
| rdd_pilot_stage | 2588 | h_pilot | () |
| single_psi_sensitivity | 499 | n | ? |
| weighted_xtx_transpose | 407 | p | ? |
| ... | ... | ... | (truncated at 300 rows) |

### 6.2 Function-level range union (L1)

| Function | Variable | Min | Max | Samples | Observed values | First site |
| --- | --- | --- | --- | --- | --- | --- |
| iqr | n | 0 | 3 | 8 | 0, 1, 3, 2 | kde.mbt:51:3 |
| iqr | q1 | 0 | 0 | 2 | 0 | kde.mbt:57:3 |
| iqr | q3 | 0 | 0 | 2 | 0 | kde.mbt:58:3 |
| mean | c | 0 | 0 | 260 | 0 | matrix.mbt:277:3 |
| mean | s | 0 | 96 | 260 | 0, 1.5, 3, 4.5, 6, 7.5, 9, 10.5, 12, 13.5, 15... | matrix.mbt:276:3 |
| mean | t | 0 | 96 | 256 | 0, 1.5, 3, 4.5, 6, 7.5, 9, 10.5, 12, 13.5, 15... | matrix.mbt:280:5 |
| mean | y | 0 | 1.5 | 256 | 0, 1.5 | matrix.mbt:279:5 |
| iqr | <ret> | 0 | 0 | 2 | 0 | kde.mbt:50:1-60:2 |
| cart_fit | n | 0 | 0 | 4 | 0 | rfl.mbt:215:3 |
| cholesky | s | 0 | 0 | 30 | 0 | linalg.mbt:20:7 |
| cholesky | t | 0 | 0 | 1908 | 0 | linalg.mbt:39:9 |
| clip_vec | n | 0 | 0 | 4 | 0 | irm.mbt:328:3 |
| rdd_side | v | 0 | 0 | 8 | 0 | rdd.mbt:539:5 |
| norm_cdf | b1 | 0.31938153 | 0.31938153 | 1024 | 0.31938153 | did_cross_section.mbt:682:3 |
| norm_cdf | b2 | -0.356563782 | -0.356563782 | 1024 | -0.356563782 | did_cross_section.mbt:683:3 |
| norm_cdf | b3 | 1.781477937 | 1.781477937 | 1024 | 1.781477937 | did_cross_section.mbt:684:3 |
| norm_cdf | b4 | -1.821255978 | -1.821255978 | 1024 | -1.821255978 | did_cross_section.mbt:685:3 |
| norm_cdf | b5 | 1.330274429 | 1.330274429 | 1024 | 1.330274429 | did_cross_section.mbt:686:3 |
| norm_ppf | hi | 0 | 8 | 1040 | 8, 0 | did_cross_section.mbt:715:5 |
| norm_ppf | lo | -8 | 0 | 1040 | -8, 0 | did_cross_section.mbt:714:5 |
| sample_sd | n | 0 | 3 | 8 | 0, 1, 3, 2 | kde.mbt:33:3 |
| cholesky | s_c | 0 | 0 | 30 | 0 | linalg.mbt:21:7 |
| cholesky | t_c | 0 | 0 | 1904 | 0 | linalg.mbt:40:9 |
| kfold | offset | 0 | 0 | 40 | 0 | kfold.mbt:461:5 |
| norm_ppf | mid | 0 | 0 | 1040 | 0 | did_cross_section.mbt:716:5 |
| rdd_design | i | 0 | 0 | 216 | 0 | rdd.mbt:377:5 |
| nn_residual | n | 0 | 0 | 4 | 0 | rdd.mbt:2812:5 |
| rdd_rb_side | n | 0 | 64 | 20 | 64, 0 | rdd.mbt:3012:3 |
| sample_sd | acc | 0 | 0 | 4 | 0 | kde.mbt:38:3 |
| gaussian_kde | n | 0 | 0 | 4 | 0 | kde.mbt:90:5 |
| nn_residual | i0 | 0 | 0 | 4 | 0 | rdd.mbt:2822:5 |
| rdd_rb_side | kp | 0 | 2 | 12 | 0, 2 | rdd.mbt:3032:3 |
| rdd_rb_side | kq | 0 | 3 | 8 | 0, 1, 2, 3 | rdd.mbt:3031:3 |
| rdd_rb_side | pw | 1 | 1 | 282 | 1 | rdd.mbt:3048:5 |
| norm_cdf | p_coef | 0.2316419 | 0.2316419 | 1024 | 0.2316419 | did_cross_section.mbt:681:3 |
| sample_sd | <ret> | 0 | 0 | 2 | 0 | kde.mbt:32:1-44:2 |
| gaussian_kde | acc | 0 | 0 | 4 | 0 | kde.mbt:95:5 |
| rdd_hc0_term | wi2 | 0 | 0 | 4 | 0 | rdd.mbt:1237:3 |
| cart_fit | weighted | 0 | 1 | 8 | false, true | rfl.mbt:220:3 |
| cart_leaf_value | n | 0 | 0 | 8 | 0 | rfl.mbt:501:3 |
| cross_fit_apo | fold | 0 | 0 | 2 | 0 | apo.mbt:288:3-312:4 |
| cross_fit_irm | fold | -1 | 1 | 6 | 0, 1, -1 | irm.mbt:366:5-411:6 |
| gaussian_kde | inv_h | -0.6666666666666666 | 1 | 3 | 1, -0.6666666666666666, 0.0009765625 | kde.mbt:93:5 |
| rdd_hc0_term | <ret> | 0 | 0 | 4 | 0 | rdd.mbt:1236:1-1239:2 |
| unique_units | found | 0 | 1 | 1524 | false, true | plpr.mbt:176:5 |
| aggregate_coef_se | n | 0 | 0 | 4 | 0 | aggregator.mbt:48:5 |
| cart_fit | best_score | 1.0000000000000002e+300 | 1.0000000000000002e+300 | 4 | 1.0000000000000002e+300 | rfl.mbt:272:3 |
| percentile_sorted | n | 0 | 3 | 16 | 1, 3, 2, 0 | kde.mbt:66:3 |
| normalize_ipw | sum_t0 | 0 | 0 | 6 | 0 | ps_processor.mbt:933:3 |
| normalize_ipw | sum_t1 | 0 | 0 | 6 | 0 | ps_processor.mbt:932:3 |
| cart_fit | best_feature | -1 | -1 | 4 | -1 | rfl.mbt:273:3 |
| cart_leaf_value | <ret> | 0 | 0 | 4 | 0 | rfl.mbt:495:1-548:2 |
| gaussian_kde | inv_norm | -0.2659615202676218 | 0.3989422804014327 | 3 | 0.3989422804014327, -0.2659615202676218, 0.00... | kde.mbt:94:5 |
| plr_is_iv_score | <ret> | 0 | 0 | 4 | false | plr.mbt:401:1-403:2 |
| plr_is_po_score | <ret> | 0 | 0 | 4 | false | plr.mbt:396:1-398:2 |
| silverman_bandwidth | n | 0 | 3 | 4 | 0, 1, 3, 2 | kde.mbt:16:5 |
| nn_residual | nn_tol_eps | 1.4901161193847656 | 1.4901161193847656 | 4 | 1.4901161193847656 | rdd.mbt:2838:5 |
| silverman_bandwidth | sd | 0 | 0 | 42 | 0 | kde.mbt:18:5 |
| cart_fit | best_threshold | 0 | 0 | 4 | 0 | rfl.mbt:274:3 |
| gaussian_kde_weighted | n | 0 | 0 | 4 | 0 | kde.mbt:132:5 |
| percentile_sorted | <ret> | 0 | 0 | 4 | 0 | kde.mbt:65:1-78:2 |
| DoubleMLAPOS::confint | mx | 0 | 0 | 12 | 0 | apo.mbt:2118:9 |
| DoubleMLDID::fit | memoize | 1 | 1 | 4 | true | did.mbt:515:3 |
| build_row_unit_map | found | 0 | 1 | 1536 | false, true | kfold.mbt:593:5 |
| weighted_xtx_transpose | s | 0 | 0 | 120 | 0 | rdd.mbt:411:7 |
| DoubleMLAPOS::fit | memoize | 1 | 1 | 4 | true | apo.mbt:1420:5-1422:31 |
| gaussian_kde_weighted | acc | 0 | 0 | 4 | 0 | kde.mbt:138:5 |
| rdd_nn_matched_sigma4 | acc | 0 | 0 | 4 | 0 | rdd.mbt:2695:3 |
| rdd_nn_matched_sigma4 | n_l | 0 | 0 | 4 | 0 | rdd.mbt:2665:3 |
| rdd_nn_matched_sigma4 | n_r | 0 | 0 | 4 | 0 | rdd.mbt:2666:3 |
| single_psi_sensitivity | rv | 1.0000000000000002e+300 | 1.0000000000000002e+300 | 4 | 1.0000000000000002e+300 | sensitivity.mbt:531:3 |
| sort_indices_by_feature | j | -1 | 0 | 1211 | 0, -1 | rfl.mbt:567:5 |
| sort_indices_by_feature | n | 0 | 0 | 4 | 0 | rfl.mbt:561:3 |
| DoubleMLDID::fit | cache_hit | 1 | 1 | 4 | true | did.mbt:542:3-552:6 |
| DoubleMLLPQ::fit | cache_hit | 1 | 1 | 4 | true | lpq.mbt:264:5-274:8 |
| DoubleMLRDD::fit | cache_hit | 1 | 1 | 4 | true | rdd.mbt:722:5-725:8 |
| check_sample_splitting | rep | -1 | 1 | 30 | 0, 1, -1 | kfold.mbt:296:3-314:4 |
| rdd_local_side_count | <ret> | 0 | 64 | 4 | 0, 64 | rdd.mbt:1681:1-1697:2 |
| rdd_local_side_count | count | 0 | 64 | 456 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 | rdd.mbt:1687:3 |
| DoubleMLAPOS::fit | cache_hit | 1 | 1 | 4 | true | apo.mbt:1459:5-1469:8 |
| cluster_sandwich_variance | c | 0 | 1 | 2304 | 0, 1 | sandwich.mbt:550:7 |
| gaussian_kde_weighted | inv_h | -0.6666666666666666 | 1 | 3 | 1, -0.6666666666666666, 0.0009765625 | kde.mbt:136:5 |
| DoubleMLRDD::hac_se | acc_left | 0 | 0 | 4 | 0 | rdd.mbt:1390:5 |
| cluster_sandwich_variance | nc | 0 | 64 | 1152 | 64, 0 | sandwich.mbt:569:7 |
| single_psi_sensitivity | y_sum | 0 | 0 | 4 | 0 | sensitivity.mbt:504:3 |
| DoubleMLAPO::fit_cluster | se_r | 0 | 0 | 4 | 0 | apo.mbt:585:7 |
| DoubleMLIRM::fit_cluster | se_r | 0 | 0 | 4 | 0 | irm.mbt:773:7 |
| DoubleMLPLR::fit_cluster | se_r | 0 | 0 | 4 | 0 | plr.mbt:728:7 |
| DoubleMLRDD::cluster_hac_se | c | 0 | 1 | 192 | 0, 1 | rdd.mbt:1492:7 |
| DoubleMLRDD::hac_se | acc_right | 0 | 0 | 4 | 0 | rdd.mbt:1391:5 |
| GBLearner::fit_weighted | sum_y | 0 | 0 | 4 | 0 | gbl.mbt:144:5 |
| cluster_sandwich_variance | acc | 0 | 0 | 24 | 0 | sandwich.mbt:566:5 |
| single_psi_sensitivity | mb_sum | 0 | 0 | 4 | 0 | sensitivity.mbt:526:3 |
| DoubleMLRDD::cluster_hac_se | nc | 0 | 64 | 192 | 64, 0 | rdd.mbt:1501:7 |
| gaussian_kde_weighted | inv_norm | -0.2659615202676218 | 0.3989422804014327 | 3 | 0.3989422804014327, -0.2659615202676218, 0.00... | kde.mbt:137:5 |
| single_psi_sensitivity | nu2_sum | 0 | 0 | 4 | 0 | sensitivity.mbt:503:3 |
| DoubleMLAPO::sandwich_se | mean_a | 0 | 0 | 4 | 0 | apo.mbt:775:5 |
| DoubleMLDID::sandwich_se | mean_a | 0 | 0 | 4 | 0 | did.mbt:1035:5 |
| DoubleMLIRM::sandwich_se | mean_a | 0 | 0 | 4 | 0 | irm.mbt:1212:5 |
| DoubleMLPLR::sandwich_se | mean_a | 0 | 0 | 4 | 0 | plr.mbt:1188:5 |
| DoubleMLRDD::cluster_hac_se | acc | 0 | 0 | 4 | 0 | rdd.mbt:1498:5 |
| cluster_sandwich_variance | acc_c | 0 | 0 | 24 | 0 | sandwich.mbt:567:5 |
| generic_bootstrap_t_stat | ss_psi | 0 | 0 | 8 | 0 | bootstrap_helper.mbt:72:3 |
| DoubleMLAPO::fit_cluster | attempt | 0 | 0 | 4 | 0 | apo.mbt:586:7 |
| DoubleMLAPO::fit_cluster | theta_r | 0 | 0 | 4 | 0 | apo.mbt:584:7 |
| DoubleMLIRM::fit_cluster | attempt | 0 | 0 | 4 | 0 | irm.mbt:774:7 |
| DoubleMLIRM::fit_cluster | theta_r | 0 | 0 | 4 | 0 | irm.mbt:772:7 |
| DoubleMLPLR::fit_cluster | attempt | 0 | 0 | 4 | 0 | plr.mbt:729:7 |
| DoubleMLPLR::fit_cluster | theta_r | 0 | 0 | 4 | 0 | plr.mbt:727:7 |
| irm_style_sensitivity_cluster | rv | 1.0000000000000002e+300 | 1.0000000000000002e+300 | 12 | 1.0000000000000002e+300 | sensitivity.mbt:392:3 |
| silverman_bandwidth | iqr_over_134 | 0 | 0 | 41 | 0 | kde.mbt:19:5 |
| DoubleMLAPOS::m_inv_1x1_at | mean_a | 0 | 0 | 4 | 0 | apo.mbt:1874:5 |
| DoubleMLRDD::cluster_hac_se | acc_c | 0 | 0 | 4 | 0 | rdd.mbt:1499:5 |
| cluster_sandwich_variance | max_cid | -1 | 1 | 42 | -1, 0, 1 | sandwich.mbt:548:5 |
| single_psi_sensitivity | sigma2_sum | 0 | 0 | 4 | 0 | sensitivity.mbt:511:3 |
| DoubleMLAPO::fit_cluster | succeeded | 0 | 0 | 4 | false | apo.mbt:587:7 |
| DoubleMLIRM::fit_cluster | succeeded | 0 | 0 | 4 | false | irm.mbt:775:7 |
| DoubleMLPLR::fit_cluster | succeeded | 0 | 0 | 4 | false | plr.mbt:730:7 |
| DoubleMLAPOS::causal_contrast | found | 0 | 1 | 384 | false, true | apo.mbt:2218:5 |
| DoubleMLRDD::cluster_hac_se | max_cid | -1 | 1 | 7 | -1, 0, 1 | rdd.mbt:1480:5 |
| generic_bootstrap_single_psi | ss_psi | 0 | 0 | 4 | 0 | bootstrap_helper.mbt:111:3 |
| DoubleMLRDD::optimal_bandwidth | l_max | 2 | 2 | 4 | 2 | rdd.mbt:1946:3 |
| DoubleMLRDD::optimal_bandwidth | l_min | 0.5 | 0.5 | 4 | 0.5 | rdd.mbt:1945:3 |
| cluster_sandwich_variance | n_clusters | 1 | 2 | 18 | 1, 2 | sandwich.mbt:557:5 |
| irm_style_sensitivity_cluster | mb_sum | 0 | 0 | 12 | 0 | sensitivity.mbt:387:3 |
| DoubleMLAPOS::causal_contrast | ref_idx | 0 | 0 | 36 | 0 | apo.mbt:2236:5 |
| DoubleMLAPOS::causal_contrast | ref_lvl | 0 | 1.5 | 192 | 0, 1.5 | apo.mbt:2217:5 |
| DoubleMLRDD::optimal_bandwidth | n_grid | 50 | 50 | 4 | 50 | rdd.mbt:1947:3 |
| irm_style_sensitivity_cluster | max_cid | -1 | -1 | 12 | -1 | sensitivity.mbt:339:3 |
| DoubleMLRDD::cluster_hac_se | n_clusters | 1 | 2 | 3 | 1, 2 | rdd.mbt:1488:5 |
| irm_style_sensitivity_cluster | ss_psi_a | 0 | 0 | 12 | 0 | sensitivity.mbt:367:3 |
| irm_style_sensitivity_cluster | ss_resid | 0 | 0 | 12 | 0 | sensitivity.mbt:366:3 |
| irm_style_sensitivity_from_elements | rv | 1.0000000000000002e+300 | 1.0000000000000002e+300 | 20 | 1.0000000000000002e+300 | sensitivity.mbt:125:3 |
| sensitivity_from_variance_baselines | rv | 1.0000000000000002e+300 | 1.0000000000000002e+300 | 8 | 1.0000000000000002e+300 | sensitivity.mbt:168:3 |
| DoubleMLAPO::cluster_sandwich_se | mean_a | 0 | 0 | 4 | 0 | apo.mbt:809:5 |
| DoubleMLDID::cluster_sandwich_se | mean_a | 0 | 0 | 4 | 0 | did.mbt:1066:5 |
| DoubleMLIRM::cluster_sandwich_se | mean_a | 0 | 0 | 4 | 0 | irm.mbt:1247:5 |
| DoubleMLPLR::cluster_sandwich_se | mean_a | 0 | 0 | 4 | 0 | plr.mbt:1224:5 |
| DoubleMLPLR::sensitivity_analysis | ss_v2 | 0 | 0 | 4 | 0 | plr.mbt:1098:3 |
| DoubleMLRDD::optimal_bandwidth | best_mse | 1.0000000000000002e+300 | 1.0000000000000002e+300 | 4 | 1.0000000000000002e+300 | rdd.mbt:1952:3 |
| irm_style_sensitivity_from_elements | nu2 | 0 | 0 | 20 | 0 | sensitivity.mbt:115:5 |
| DoubleMLRDD::optimal_bias_bandwidth | l_max | 2 | 2 | 4 | 2 | rdd.mbt:1995:3 |
| DoubleMLRDD::optimal_bias_bandwidth | l_min | 0.5 | 0.5 | 4 | 0.5 | rdd.mbt:1994:3 |
| DoubleMLPLR::sensitivity_analysis | ss_resid | 0 | 0 | 4 | 0 | plr.mbt:1099:3 |
| DoubleMLRDD::optimal_bias_bandwidth | n_grid | 50 | 50 | 4 | 50 | rdd.mbt:1996:3 |
| irm_style_sensitivity_from_elements | mb_sum | 0 | 0 | 20 | 0 | sensitivity.mbt:120:3 |
| irm_style_sensitivity_from_elements | ss_nu2 | 0 | 0 | 20 | 0 | sensitivity.mbt:92:3 |
| sensitivity_from_variance_baselines | mb_sum | 0 | 0 | 8 | 0 | sensitivity.mbt:163:3 |
| DoubleMLDID::sensitivity_nu2_elements | sum_d | 0 | 0 | 4 | 0 | did.mbt:882:3 |
| DoubleMLRDD::optimal_bias_bandwidth | best_mse | 1.0000000000000002e+300 | 1.0000000000000002e+300 | 4 | 1.0000000000000002e+300 | rdd.mbt:1998:3 |
| irm_style_sensitivity_from_elements | ss_resid | 0 | 0 | 20 | 0 | sensitivity.mbt:91:3 |
| DoubleMLDID::sensitivity_nu2_elements | sum_w_d0 | 0 | 0 | 4 | 0 | did.mbt:883:3 |
| irm_style_sensitivity_cluster_from_elements | rv | 1.0000000000000002e+300 | 1.0000000000000002e+300 | 12 | 1.0000000000000002e+300 | sensitivity.mbt:314:3 |
| DoubleMLLPQ::sensitivity_analysis_cluster | y_sum | 0 | 0 | 4 | 0 | lpq.mbt:620:3 |
| DoubleMLPLR::sensitivity_analysis_cluster | ss_v2 | 0 | 0 | 4 | 0 | plr.mbt:1159:3 |
| DoubleMLPLR::sensitivity_analysis_cluster | max_cid | -1 | -1 | 4 | -1 | plr.mbt:1141:3 |
| irm_style_sensitivity_cluster_from_elements | ss_rr | 0 | 0 | 12 | 0 | sensitivity.mbt:283:3 |
| DoubleMLPLR::sensitivity_analysis_cluster | ss_resid | 0 | 0 | 4 | 0 | plr.mbt:1160:3 |
| irm_style_sensitivity_cluster_from_elements | mb_sum | 0 | 0 | 12 | 0 | sensitivity.mbt:309:3 |
| irm_style_sensitivity_cluster_from_elements | ss_nu2 | 0 | 0 | 12 | 0 | sensitivity.mbt:282:3 |
| irm_style_sensitivity_cluster_from_elements | max_cid | -1 | -1 | 12 | -1 | sensitivity.mbt:252:3 |
| irm_style_sensitivity_cluster_from_elements | ss_resid | 0 | 0 | 12 | 0 | sensitivity.mbt:281:3 |

### 6.3 Abstract may-ranges (L2)

These intervals are the abstract interpreter's fixpoint approximation at widening, not observed samples; they cover the whole input abstraction and therefore over-approximate.

| Function | Variable | May-range | Observations |
| --- | --- | --- | --- |
| dot | c | [0, 0] | 1 |
| dot | s | [0, 0] | 1 |
| iqr | n | [0, 2147483647] | 1 |
| mean | c | [0, 0] | 1 |
| mean | s | [0, 0] | 1 |
| pava | k | [0, 1000004] | 11 |
| pava | n | [0, 2147483647] | 1 |
| expit | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| logit | p | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| pava | _i | [0, 1000001] | 12 |
| matmul | c | [0, 0] | 3 |
| matvec | c | [0, 0] | 2 |
| matvec | s | [0, 0] | 2 |
| psi_at | n | [0, 2147483647] | 1 |
| inv_spd | s | [0, 0] | 3 |
| mean_at | s | [0, 0] | 1 |
| norm_sf | p | [0.2316419, 0.2316419] | 1 |
| norm_sf | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| permute | n | [-2147483648, 2147483647] | 1 |
| predict | s | [0, 0] | 4 |
| sigmoid | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v097_xa | a | [-2147483648, 2147483647] | 1 |
| v097_xa | i | [-2147483648, 2147483647] | 1 |
| var_est | n | [0, 2147483647] | 1 |
| cart_fit | n | [0, 2147483647] | 1 |
| cholesky | s | [0, 0] | 2 |
| cholesky | t | [0, 0] | 3 |
| clip_vec | n | [0, 2147483647] | 1 |
| count_eq | n | [0, 1000001] | 6 |
| exp_safe | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kfold | seed | [-2147483648, 2147483647] | 1 |
| logit | eps~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| matmul | sum | [0, 0] | 3 |
| matvec_t | s | [0, 0] | 2 |
| norm_cdf | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| norm_ppf | p | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| norm_sf | b1 | [0.31938153, 0.31938153] | 1 |
| norm_sf | b2 | [-0.356563782, -0.356563782] | 1 |
| norm_sf | b3 | [1.781477937, 1.781477937] | 1 |
| norm_sf | b4 | [-1.821255978, -1.821255978] | 1 |
| norm_sf | b5 | [1.330274429, 1.330274429] | 1 |
| rdd_side | h | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_side | v | [0, 0] | 1 |
| sin_safe | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| solve_pq | q | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v096_dgp | n | [-2147483648, 2147483647] | 1 |
| v097_dgp | n | [-2147483648, 2147483647] | 1 |
| v098_dgp | n | [-2147483648, 2147483647] | 1 |
| v098_dgp | p | [3, 3] | 1 |
| v099_dgp | n | [-2147483648, 2147483647] | 1 |
| v099_dgp | p | [-2147483648, 2147483647] | 1 |
| v099_dgp | s | [0, 0] | 2 |
| v108_dgp | n | [-2147483648, 2147483647] | 1 |
| v108_dgp | p | [-2147483648, 2147483647] | 1 |
| v116_dgp | n | [240, 240] | 1 |
| v116_lcg | i | [-2147483648, 2147483647] | 1 |
| v116_rel | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v116_rel | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v127_raw | n | [-2147483648, 2147483647] | 1 |
| variance | c | [0, 0] | 1 |
| variance | s | [0, 0] | 1 |
| clip_vec | hi | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| clip_vec | lo | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kahan_sum | c | [0, 0] | 1 |
| kfold | n_obs | [-2147483648, 2147483647] | 1 |
| lpq_score | q | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| norm_cdf | b1 | [0.31938153, 0.31938153] | 1 |
| norm_cdf | b2 | [-0.356563782, -0.356563782] | 1 |
| norm_cdf | b3 | [1.781477937, 1.781477937] | 1 |
| norm_cdf | b4 | [-1.821255978, -1.821255978] | 1 |
| norm_cdf | b5 | [1.330274429, 1.330274429] | 1 |
| norm_ppf | hi | [-1000000, 1000000] | 6 |
| norm_ppf | lo | [-1000000, 1000000] | 6 |
| psi_at | coef | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_limit | h | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_limit | m | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| sample_sd | n | [0, 2147483647] | 1 |
| solve_spd | c | [0, 0] | 4 |
| v118_data | n | [-2147483648, 2147483647] | 1 |
| v118_mean | s | [0, 0] | 1 |
| v1320_dgp | n | [-2147483648, 2147483647] | 1 |
| v1320_dgp | p | [-2147483648, 2147483647] | 1 |
| v1510_dot | s | [0, 0] | 1 |
| cholesky | s_c | [0, 0] | 2 |
| cholesky | t_c | [0, 0] | 3 |
| grand_mean | s | [0, 0] | 1 |
| kfold | offset | [0, 0] | 1 |
| matvec_t | s_c | [0, 0] | 2 |
| norm_ppf | mid | [-1000000, 1000000] | 6 |
| permute | seed | [-2147483648, 2147483647] | 1 |
| rdd_design | h | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_side | mjx | [0, 0] | 2 |
| rng_double | _ | [0, 0] | 1 |
| unit_means | n | [0, 2147483647] | 1 |
| v097_hc_se | j | [-2147483648, 2147483647] | 1 |
| v097_hc_se | n | [0, 2147483647] | 1 |
| v115_stage | n | [-2147483648, 2147483647] | 1 |
| v118_exact | k | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v118_exact | n | [-2147483648, 2147483647] | 1 |
| v118_mean | hi | [-2147483648, 2147483647] | 1 |
| v118_mean | lo | [-2147483648, 2147483647] | 1 |
| v127_panel | n | [-2147483648, 2147483647] | 1 |
| v127_panel | p | [-2147483648, 2147483647] | 1 |
| v1317_data | n | [-2147483648, 2147483647] | 1 |
| v1317_data | p | [-2147483648, 2147483647] | 1 |
| v1330_data | n | [-2147483648, 2147483647] | 1 |
| v1330_data | p | [-2147483648, 2147483647] | 1 |
| v1340_data | n | [-2147483648, 2147483647] | 1 |
| v1340_data | p | [-2147483648, 2147483647] | 1 |
| v1350_data | n | [-2147483648, 2147483647] | 1 |
| v1350_data | p | [-2147483648, 2147483647] | 1 |
| v1380_data | n | [-2147483648, 2147483647] | 1 |
| v1380_data | p | [-2147483648, 2147483647] | 1 |
| v1390_data | n | [-2147483648, 2147483647] | 1 |
| v1470_mean | s | [0, 0] | 1 |
| v1480_corr | n | [0, 2147483647] | 1 |
| v1510_mean | s | [0, 0] | 1 |
| v1510_var | ss | [0, 0] | 1 |
| v1590_data | n | [-2147483648, 2147483647] | 1 |
| vector_add | n | [0, 2147483647] | 1 |
| Matrix::get | i | [-2147483648, 2147483647] | 1 |
| Matrix::get | j | [-2147483648, 2147483647] | 1 |
| Matrix::set | i | [-2147483648, 2147483647] | 1 |
| Matrix::set | j | [-2147483648, 2147483647] | 1 |
| Matrix::set | v | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| argsort_asc | j | [0, 1] | 6 |
| argsort_asc | n | [0, 2147483647] | 1 |
| cart_fit | mtry | [-2147483648, 2147483647] | 1 |
| gather_rows | p | [-2147483648, 2147483647] | 1 |
| kahan_sum | sum | [0, 0] | 1 |
| kfold | n_folds | [-2147483648, 2147483647] | 1 |
| nn_residual | e | [0, 1000005] | 18 |
| nn_residual | m | [-1000000, 1000001] | 3 |
| nn_residual | n | [0, 2147483647] | 1 |
| nn_residual | s | [0, 1000001] | 3 |
| pava | cur_size | [1, 1] | 6 |
| pava | last_idx | [0, 0] | 10 |
| pool_tied_x | i | [0, 1000000] | 7 |
| pool_tied_x | j | [1, 1000005] | 36 |
| pool_tied_x | n | [0, 2147483647] | 1 |
| rdd_rb_side | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_rb_side | h | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_rb_side | n | [0, 6] | 1 |
| rdd_rb_side | p | [-2147483648, 2147483647] | 1 |
| rdd_rb_side | q | [-2147483648, 2147483647] | 1 |
| rdd_rb_side | s | [0, 0] | 2 |
| rdd_side | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_side | quad | [0, 0] | 2 |
| rdd_side | side | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rng_double2 | i | [-2147483648, 2147483647] | 1 |
| sample_sd | acc | [0, 0] | 1 |
| solve_pq | clip | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| solve_pq | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| solve_pq | seed | [-2147483648, 2147483647] | 1 |
| v096_meat | acc | [0, 0] | 1 |
| v097_hc0_se | j | [-2147483648, 2147483647] | 1 |
| v099_dgp | seed | [-2147483648, 2147483647] | 1 |
| v108_dgp | seed | [-2147483648, 2147483647] | 1 |
| v116_lcg | salt | [-2147483648, 2147483647] | 1 |
| v127_panel | x0 | [0, 0] | 2 |
| v130_fit | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v1470_rel | got | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v1480_corr | sx | [0, 0] | 1 |
| v1480_corr | sy | [0, 0] | 1 |
| v1480_rel | got | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v1490_rel | got | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| var_est | gamma | [0, 0] | 1 |
| cart_fit | depth | [-2147483648, 2147483647] | 1 |
| fit_isotonic | k | [0, 1000004] | 11 |
| fit_isotonic | m | [0, 1000001] | 12 |
| fit_isotonic | n | [0, 2147483647] | 1 |
| fold_mix_int | v | [-2147483648, 2147483647] | 1 |
| gaussian_kde | h | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| gaussian_kde | n | [0, 2147483647] | 1 |
| gaussian_kde | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| lpq_score | comp | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| lpq_score | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| lpq_score | sign | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| nn_residual | i0 | [0, 1000001] | 4 |
| pq_score_ipw | q | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_hc0_term | e | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_hc0_term | m | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_hc0_term | w | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_limit | side | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_rb_side | ai | [0, 0] | 2 |
| rdd_rb_side | kp | [-2147483647, 2147483647] | 1 |
| rdd_rb_side | kq | [-2147483647, 2147483647] | 1 |
| rdd_rb_side | pw | [1, 1] | 2 |
| row_unit_max | m | [0, 0] | 1 |
| tune_argmin | bi | [0, 1] | 5 |
| v084_apo_dgp | n | [400, 400] | 1 |
| v084_apo_dgp | p | [3, 3] | 1 |
| v097_hc_se | acc | [0, 0] | 1 |
| v097_hc_se | mjx | [0, 0] | 2 |
| v097_hc_se | pow | [-2147483648, 2147483647] | 1 |
| v107_ssm_dgp | n | [-2147483648, 2147483647] | 1 |
| v107_ssm_dgp | p | [-2147483648, 2147483647] | 1 |
| v107_ssm_fit | n | [-2147483648, 2147483647] | 1 |
| v107_ssm_fit | p | [-2147483648, 2147483647] | 1 |
| v118_weights | k | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v118_weights | n | [-2147483648, 2147483647] | 1 |
| v120_close | tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v124_pq_data | n | [500, 500] | 1 |
| v127_panel | row | [0, 0] | 3 |
| v128_cs_data | n | [-2147483648, 2147483647] | 1 |
| v128_cs_data | p | [-2147483648, 2147483647] | 1 |
| v128_xs_data | n | [-2147483648, 2147483647] | 1 |
| v128_xs_data | p | [-2147483648, 2147483647] | 1 |
| v130_cs_data | n | [-2147483648, 2147483647] | 1 |
| v130_cs_data | p | [-2147483648, 2147483647] | 1 |
| v1317_apo | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v1317_data | lin | [0, 0] | 2 |
| v1317_irm | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v1320_dgp | seed | [-2147483648, 2147483647] | 1 |
| v1470_rel | want | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v1480_corr | sxx | [0, 0] | 1 |
| v1480_corr | sxy | [0, 0] | 1 |
| v1480_corr | syy | [0, 0] | 1 |
| v1480_rel | want | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v1490_rel | want | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v1510_corr | saa | [0, 0] | 1 |
| v1510_corr | sab | [0, 0] | 1 |
| v1510_corr | sbb | [0, 0] | 1 |
| v1520_fit | seed | [-2147483648, 2147483647] | 1 |
| vector_scale | n | [0, 2147483647] | 1 |
| vector_scale | s | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Lasso::new | tol~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| build_row_dgp | n | [-2147483648, 2147483647] | 1 |
| build_row_dgp | p | [3, 3] | 1 |
| compute_score | n | [0, 2147483647] | 1 |
| count_eq | target | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| default_5fold | i | [0, 1000001] | 7 |
| default_5fold | j | [0, 1000001] | 42 |
| default_5fold | k | [5, 5] | 1 |
| default_5fold | n | [-2147483648, 2147483647] | 1 |
| lplr_score_at | n | [0, 2147483647] | 1 |
| lpq_score | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| lpq_score_ipw | q | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_apo_data | n | [-2147483648, 2147483647] | 1 |
| make_apo_data | p | [2, 2] | 1 |
| make_irm_data | j | [-1, 0] | 18 |
| make_irm_data | s | [0, 0] | 3 |
| make_ssm_data | j | [-1, 0] | 18 |
| make_ssm_data | s | [0, 0] | 3 |
| median_sorted | n | [0, 2147483647] | 1 |
| nn_residual | s_y | [0, 0] | 2 |
| norm_cdf | p_coef | [0.2316419, 0.2316419] | 1 |
| normalize_ipw | n | [0, 2147483647] | 1 |
| range_indices | n | [-2147483648, 2147483647] | 1 |
| rdd_design | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_design | side | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_limit | order | [-2147483648, 2147483647] | 1 |
| rdd_rb_side | v00 | [0, 0] | 1 |
| rdd_side | cutoff | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_side | order~ | [-2147483648, 2147483647] | 1 |
| rdd_weight_at | h | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_weight_at | u | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| storey_m0_hat | n | [0, 2147483647] | 1 |
| tsbh_p_adjust | n | [0, 2147483647] | 1 |
| tsby_p_adjust | c | [0, 0] | 1 |
| tsby_p_adjust | k | [-2, 2147483645] | 2 |
| tsby_p_adjust | n | [0, 2147483647] | 1 |
| v096_rel_diff | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v096_rel_diff | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v096_side_wls | h | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v096_side_wls | n | [0, 6] | 1 |
| v097_rel_diff | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v097_rel_diff | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v109_plr_data | n | [-2147483648, 2147483647] | 1 |
| v109_plr_data | p | [-2147483648, 2147483647] | 1 |
| v110_rdd_data | n | [-2147483648, 2147483647] | 1 |
| v115_rdd_data | n | [-2147483648, 2147483647] | 1 |
| v117_prob_dev | s | [0, 0] | 1 |
| v117_xor_data | n | [-2147483648, 2147483647] | 1 |
| v118_clf_data | n | [-2147483648, 2147483647] | 1 |
| v120_means | yacc | [0, 0] | 1 |
| v122_irm_data | n | [300, 300] | 1 |
| v123_ssm_data | n | [400, 400] | 1 |
| v124_lpq_data | n | [500, 500] | 1 |
| v124_qte_data | n | [500, 500] | 1 |
| v127_panel | seed | [-2147483648, 2147483647] | 1 |
| v1317_data | seed | [-2147483648, 2147483647] | 1 |
| v1330_data | seed | [-2147483648, 2147483647] | 1 |
| v1340_data | seed | [-2147483648, 2147483647] | 1 |
| v1350_data | seed | [-2147483648, 2147483647] | 1 |
| v1380_data | seed | [-2147483648, 2147483647] | 1 |
| v1390_data | seed | [-2147483648, 2147483647] | 1 |
| v1440_plr_fit | n | [-2147483648, 2147483647] | 1 |
| v1470_cells | c00 | [0, 1000001] | 6 |
| v1470_cells | c01 | [0, 1000001] | 6 |
| v1470_cells | c10 | [0, 1000001] | 6 |
| v1470_cells | c11 | [0, 1000001] | 6 |
| v1590_data | seed | [-2147483648, 2147483647] | 1 |
| var_est | gamma_c | [0, 0] | 1 |
| vector_divide | n | [0, 2147483647] | 1 |
| add_ridge | lambda | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| build_dgp_data | n | [-2147483648, 2147483647] | 1 |
| build_dgp_data | p | [-2147483648, 2147483647] | 1 |
| cart_predict | row | [-2147483648, 2147483647] | 1 |
| chacha8_rng | seed | [-2147483648, 2147483647] | 1 |
| cvar_ipw_score | n | [0, 2147483647] | 1 |
| gaussian_kde | acc | [0, 0] | 1 |
| make_iivm_data | j | [-1, 0] | 18 |
| make_iivm_data | s | [0, 0] | 3 |
| matrix_predict | c | [0, 0] | 2 |
| matrix_predict | s | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 2 |
| pool_tied_x | size | [-999999, 1000000] | 6 |
| rdd_hc0_term | wi2 | [-Infinity, Infinity] | 1 |
| rdd_rb_side | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_rb_side | ls_a | [0, 0] | 1 |
| rdd_rb_side | side | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_rb_side | xibc | [0, 0] | 1 |
| rdd_xi_bc_pair | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_xi_bc_pair | m | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_xi_bc_pair | p | [-2147483648, 2147483647] | 1 |
| rdd_xi_bc_pair | q | [-2147483648, 2147483647] | 1 |
| solve_pq | n_folds | [-2147483648, 2147483647] | 1 |
| v096_side_wls | mg | [0, 0] | 4 |
| v096_side_wls | mj | [0, 0] | 2 |
| v097_dgp | p_basis | [2, 2] | 1 |
| v098_rel_close | a | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v098_rel_close | b | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v098_sample_sd | n | [0, 2147483647] | 1 |
| v107_plpr_data | n | [240, 240] | 1 |
| v107_plpr_data | p | [2, 2] | 1 |
| v115_stage | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v117_accuracy | ok | [0, 1000001] | 6 |
| v120_means | total | [0, 0] | 1 |
| v123_iivm_data | n | [400, 400] | 1 |
| v127_panel | slope | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v128_cs_data | row | [0, 0] | 3 |
| v128_cs_fit | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v130_cs_data | row | [0, 0] | 3 |
| v1316_did_data | n | [-2147483648, 2147483647] | 1 |
| v1316_did_data | p | [-2147483648, 2147483647] | 1 |
| v1380_data | slope | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v1380_data | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v1450_lplr_fit | n | [-2147483648, 2147483647] | 1 |
| v1470_all | fitted | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Lasso::new | alpha~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Ridge::new | alpha~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| aggregate_group | w | [1, 1] | 10 |
| bh_fdr_p_adjust | k | [-2, 2147483645] | 2 |
| bh_fdr_p_adjust | n | [0, 2147483647] | 1 |
| build_panel_dgp | _ | [0, 2147483647] | 1 |
| build_panel_dgp | n | [-2147483648, 2147483647] | 1 |
| build_panel_dgp | p | [2, 2] | 1 |
| build_row_dgp | row | [0, 0] | 3 |
| by_fdr_p_adjust | c | [0, 0] | 1 |
| by_fdr_p_adjust | k | [-2, 2147483645] | 2 |
| by_fdr_p_adjust | n | [0, 2147483647] | 1 |
| cart_leaf_value | h | [0, 0] | 2 |
| cart_leaf_value | n | [0, 2147483647] | 1 |
| cart_leaf_value | s | [0, 0] | 1 |
| default_5fold | rem | [-4, 4] | 1 |
| expand_v092_fit | n | [-2147483648, 2147483647] | 1 |
| expand_v093_fit | n | [-2147483648, 2147483647] | 1 |
| expand_v094_fit | n | [-2147483648, 2147483647] | 1 |
| expand_v095_fit | n | [-2147483648, 2147483647] | 1 |
| expand_v095_row | j | [-2147483648, 2147483647] | 1 |
| expand_v095_row | m | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v095_row | n | [-2147483648, 2147483647] | 1 |
| expand_v101_row | j | [-2147483648, 2147483647] | 1 |
| expand_v101_row | m | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v101_row | n | [-2147483648, 2147483647] | 1 |
| expand_v102_fit | n | [-2147483648, 2147483647] | 1 |
| fold_mix_double | v | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_did_CS2021 | j | [-1, 0] | 18 |
| make_did_CS2021 | s | [0, 0] | 3 |
| make_did_SZ2020 | j | [-1, 0] | 18 |
| make_did_SZ2020 | s | [0, 0] | 3 |
| make_iivm_data | xb | [0, 0] | 2 |
| make_irm_data | acc | [-700000, 700000] | 18 |
| make_ssm_data | acc | [-700000, 700000] | 18 |
| plr_iv_test_dgp | n | [-2147483648, 2147483647] | 1 |
| rdd_design | cutoff | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_design | order~ | [-2147483648, 2147483647] | 1 |
| rdd_pilot_stage | m | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| transform_panel | c | [0, 1000001] | 12 |
| transform_panel | k | [0, 1000000] | 7 |
| transform_panel | n | [0, 6] | 1 |
| tune_score_grid | n | [0, 2147483647] | 1 |
| v084_apo_dgp | seed | [-2147483648, 2147483647] | 1 |
| v085_policy_dgp | n | [300, 300] | 1 |
| v085_policy_dgp | p | [2, 2] | 1 |
| v098_sample_sd | ss | [0, 0] | 1 |
| v106_singletons | n | [-2147483648, 2147483647] | 1 |
| v107_ssm_fit | seed | [-2147483648, 2147483647] | 1 |
| v107_ssm_fit_ml | n | [-2147483648, 2147483647] | 1 |
| v107_ssm_fit_ml | p | [-2147483648, 2147483647] | 1 |
| v109_drawn_reps | n | [-2147483648, 2147483647] | 1 |
| v120_close | actual | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v126_clip_of | clip | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v128_cs_data | seed | [-2147483648, 2147483647] | 1 |
| v128_xs_data | seed | [-2147483648, 2147483647] | 1 |
| v130_cs_data | seed | [-2147483648, 2147483647] | 1 |
| v1470_cells | other | [0, 1000001] | 6 |
| v1480_cell_fit | mc | [0, 0] | 1 |
| v1480_cell_fit | mg | [0, 0] | 1 |
| v1480_cell_fit | yv | [0, 0] | 1 |
| var_est_cluster | m | [0, 1000001] | 12 |
| var_est_cluster | s | [0, 0] | 3 |
| vector_multiply | n | [0, 2147483647] | 1 |
| vector_subtract | n | [0, 2147483647] | 1 |
| Matrix::identity | n | [-2147483648, 2147483647] | 1 |
| Matrix::ones | ncols | [-2147483648, 2147483647] | 1 |
| Matrix::ones | nrows | [-2147483648, 2147483647] | 1 |
| cart_fit | max_depth | [-2147483648, 2147483647] | 1 |
| cart_leaf_value | sw | [0, 0] | 1 |
| cs_bin_score_obs | n | [0, 2147483647] | 1 |
| cvar_ipw_score | acc | [0, 0] | 1 |
| default_5fold | base | [-429496729, 429496729] | 1 |
| enet_objective | l1n | [0, 0] | 1 |
| enet_objective | l2n | [0, 0] | 1 |
| enet_objective | rss | [0, 0] | 1 |
| expand_v090_data | n | [-2147483648, 2147483647] | 1 |
| expand_v090_data | p | [-2147483648, 2147483647] | 1 |
| expand_v091_data | n | [-2147483648, 2147483647] | 1 |
| expand_v091_data | p | [-2147483648, 2147483647] | 1 |
| expand_v100_flat | f | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v100_flat | g | [-2147483648, 2147483647] | 1 |
| expand_v100_flat | t | [-2147483648, 2147483647] | 1 |
| fill_normal_pool | i | [0, 1000002] | 6 |
| fit_cs_bin_g | sub_n | [0, 1000001] | 7 |
| kfold_stratified | n | [-2147483648, 2147483647] | 1 |
| lpq_score_ipw | comp | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| lpq_score_ipw | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| lpq_score_ipw | sign | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_apo_data | seed | [-2147483648, 2147483647] | 1 |
| make_iivm_data | acc | [-700000, 700000] | 18 |
| make_irm_data | seed | [-2147483648, 2147483647] | 1 |
| make_plpr_CP2025 | j | [-1, 0] | 18 |
| make_plpr_CP2025 | s | [0, 0] | 3 |
| make_ssm_data | seed | [-2147483648, 2147483647] | 1 |
| pq_score_ipw | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| predict_isotonic | j | [0, 1000001] | 12 |
| rdd_rb_side | cutoff | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_side_offsets | h | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_side_offsets | m | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| reg_fit_means | wsum | [0, 0] | 1 |
| reg_fit_means | yacc | [0, 0] | 1 |
| seed_to_bytes | seed | [-2147483648, 2147483647] | 1 |
| solve_pq | treatment | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| stratified_kfold | i | [0, 1000000] | 7 |
| stratified_kfold | j | [1, 1000005] | 36 |
| v096_side_wls | pred | [0, 0] | 2 |
| v096_side_wls | quad | [0, 0] | 2 |
| v096_side_wls | side | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v097_reference | acc | [0, 0] | 8 |
| v098_rel_close | tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v098_sample_sd | sum | [0, 0] | 1 |
| v106_build_panel | n | [-2147483648, 2147483647] | 1 |
| v106_build_panel | p | [3, 3] | 1 |
| v107_plpr_data | row | [0, 0] | 3 |
| v109_plr_data | seed | [-2147483648, 2147483647] | 1 |
| v120_kfold_folds | k | [-2147483648, 2147483647] | 1 |
| v120_kfold_folds | n | [-2147483648, 2147483647] | 1 |
| v127_panel | n_units | [-2147483648, 2147483647] | 1 |
| v1316_did_data | lin | [0, 0] | 2 |
| v1316_did_fit | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v1440_plr_fit | seed | [-2147483648, 2147483647] | 1 |
| v1470_cells | fitted | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v1480_cell_fit | cnt | [0, 1000001] | 6 |
| var_est_cluster | sd | [0, 0] | 3 |
| vector_divide | eps~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::fit | s | [0, 0] | 12 |
| DoubleMLPQ::se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| Matrix::zeros | ncols | [-2147483648, 2147483647] | 1 |
| Matrix::zeros | nrows | [-2147483648, 2147483647] | 1 |
| RDDKernel::weight | h | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| RDDKernel::weight | u | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| aggregate_coef_se | n | [0, 2147483647] | 1 |
| aggregate_event | n_e | [0, 36] | 1 |
| aggregate_time | flat | [0, 0] | 4 |
| bh_step_up_sorted | k | [-2, 2147483645] | 2 |
| bh_step_up_sorted | n | [0, 2147483647] | 1 |
| build_dgp_data | seed | [-2147483648, 2147483647] | 1 |
| build_lzz2020_dgp | n | [-2147483648, 2147483647] | 1 |
| build_lzz2020_dgp | p | [6, 6] | 1 |
| build_panel_dgp | row | [0, 0] | 3 |
| cart_fit | best_score | [1.0000000000000002e+300, 1.0000000000000002e+300] | 1 |
| cart_fit | left_count | [1, 1] | 3 |
| default_5fold | start | [0, 0] | 1 |
| est_coef_cluster | fa | [0, 0] | 2 |
| est_coef_cluster | fb | [0, 0] | 2 |
| est_coef_cluster | sa | [0, 0] | 1 |
| est_coef_cluster | sb | [0, 0] | 1 |
| expand_v086_close | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v086_close | y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v087_close | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v087_close | y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v088_close | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v088_close | y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v089_close | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v089_close | y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v090_close | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v090_close | y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v091_close | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v091_close | y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v092_close | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v092_close | y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v093_close | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v093_close | y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v094_close | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v094_close | y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v095_close | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v095_close | y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v100_close | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v100_close | y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v101_close | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v101_close | y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v102_fit | att | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| fit_propensity | clip | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| joint_sensitivity | k | [0, 2147483647] | 1 |
| joint_sensitivity | z | [1.959963984540054, 1.959963984540054] | 1 |
| lplr_score_at | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| lpq_score_ipw | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_did_CS2021 | acc | [-700000, 700000] | 18 |
| make_did_CS2021 | idx | [0, 0] | 3 |
| make_did_SZ2020 | acc | [-700000, 700000] | 18 |
| make_did_SZ2020 | idx | [0, 0] | 3 |
| make_iivm_data | seed | [-2147483648, 2147483647] | 1 |
| make_irm_data | dim_x | [-2147483648, 2147483647] | 1 |
| make_irm_data | idx_a | [0, 0] | 3 |
| make_irm_data | idx_b | [1, 1] | 3 |
| make_irm_data | n_obs | [-2147483648, 2147483647] | 1 |
| make_irm_data | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_lplr_LZZ2020 | n | [-2147483648, 2147483647] | 1 |
| make_lplr_LZZ2020 | p | [6, 6] | 1 |
| make_pliv_CHS2015 | j | [-1, 0] | 18 |
| make_pliv_CHS2015 | s | [0, 0] | 3 |
| make_pliv_data | seed | [-2147483648, 2147483647] | 1 |
| make_ssm_data | dim_x | [-2147483648, 2147483647] | 1 |
| make_ssm_data | idx_a | [0, 0] | 3 |
| make_ssm_data | idx_b | [1, 1] | 3 |
| make_ssm_data | n_obs | [-2147483648, 2147483647] | 1 |
| make_ssm_data | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| matrix_predict | bias | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| percentile_sorted | n | [0, 2147483647] | 1 |
| percentile_sorted | p | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| policy_tree_build | n | [0, 2147483647] | 1 |
| rdd_rb_side | nnmatch | [-2147483648, 2147483647] | 1 |
| slice_matrix_rows | n | [0, 2147483647] | 1 |
| storey_m0_hat | alpha | [0.05, 0.05] | 1 |
| transform_panel | end | [0, 6] | 21 |
| tsbh_p_adjust | alpha | [0.05, 0.05] | 1 |
| v096_dgp_lopsided | n | [-2147483648, 2147483647] | 1 |
| v096_side_wls | ridge | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v107_ssm_dgp | theta0 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v110_rdd_data | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v115_rdd_data | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v120_close | expected | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v122_extreme_data | n | [300, 300] | 1 |
| v126_extreme_data | n | [600, 600] | 1 |
| v127_panel_fit | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v1316_did_data | seed | [-2147483648, 2147483647] | 1 |
| v1390_pq_coefs | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v1440_plr_fixture | n | [-2147483648, 2147483647] | 1 |
| v1440_plr_fixture | p | [-2147483648, 2147483647] | 1 |
| v1450_lplr_fit | seed | [-2147483648, 2147483647] | 1 |
| v1510_resid_after | k | [0, 2147483647] | 1 |
| v1510_resid_after | n | [0, 2147483647] | 1 |
| DoubleMLAPO::se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLData::z | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::fit | sd | [0, 0] | 12 |
| DoubleMLLPQ::se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::new | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::bias | b~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::bias | p~ | [-2147483648, 2147483647] | 1 |
| DoubleMLRDD::bias | q~ | [-2147483648, 2147483647] | 1 |
| DoubleMLRDD::se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| ElasticNet::new | tol~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| GBLearner::new | mtry~ | [-2147483648, 2147483647] | 1 |
| Lasso::new | max_iter~ | [-2147483648, 2147483647] | 1 |
| RFLearner::new | mtry~ | [-2147483648, 2147483647] | 1 |
| aggregate_event | flat | [0, 0] | 6 |
| aggregate_group | flat | [0, 0] | 10 |
| aggregate_time | sum_w | [0, 0] | 2 |
| aggregate_time | total | [0, 0] | 1 |
| blp_hac_require_df | n | [-2147483648, 2147483647] | 1 |
| build_panel_dgp | seed | [-2147483648, 2147483647] | 1 |
| build_row_dgp | theta0 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| build_row_unit_map | n | [0, 2147483647] | 1 |
| cart_fit | right_count | [-1, 2147483646] | 3 |
| compute_score | mean_d | [0, 0] | 1 |
| compute_score | mean_t | [0, 0] | 1 |
| cvar_ipw_score | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| empirical_quantile | j | [0, 1] | 6 |
| empirical_quantile | q | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| enet_objective | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v086_psi | coef | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v087_psi | coef | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v089_psi | coef | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v102_cs_dgp | n | [-2147483648, 2147483647] | 1 |
| expand_v102_cs_dgp | p | [-2147483648, 2147483647] | 1 |
| filter_two_values | v1 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| filter_two_values | v2 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| fit_cs_bin_g | d_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| fit_cs_bin_g | n_train | [0, 2147483647] | 1 |
| fit_cs_bin_g | t_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_did_CS2021 | seed | [-2147483648, 2147483647] | 1 |
| make_did_SZ2020 | seed | [-2147483648, 2147483647] | 1 |
| make_did_cs_CS2021 | j | [-1, 0] | 18 |
| make_did_cs_CS2021 | s | [0, 0] | 3 |
| make_iivm_data | dim_x | [-2147483648, 2147483647] | 1 |
| make_iivm_data | idx_a | [0, 0] | 3 |
| make_iivm_data | idx_b | [1, 1] | 3 |
| make_iivm_data | n_obs | [-2147483648, 2147483647] | 1 |
| make_iivm_data | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_irm_data | half_n | [-1073741823, 1073741823] | 1 |
| make_irm_data | half_z | [-1073741823, 1073741823] | 1 |
| make_pliv_data | dim_x | [-2147483648, 2147483647] | 1 |
| make_pliv_data | n_obs | [-2147483648, 2147483647] | 1 |
| make_pliv_data | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_plpr_CP2025 | acc | [-700000, 700000] | 18 |
| make_plpr_CP2025 | idx | [0, 0] | 3 |
| make_ssm_data | half_n | [-1073741823, 1073741823] | 1 |
| make_ssm_data | half_z | [-1073741823, 1073741823] | 1 |
| newton_solve_score | n | [0, 2147483647] | 1 |
| newton_solve_score | s | [0, 0] | 2 |
| nn_residual | nnmatch~ | [-2147483648, 2147483647] | 1 |
| normalize_ipw | sum_t0 | [0, 0] | 1 |
| normalize_ipw | sum_t1 | [0, 0] | 1 |
| plr_iv_test_dgp | seed | [-2147483648, 2147483647] | 1 |
| plr_score_elements | n | [-2147483648, 2147483647] | 1 |
| policy_tree_build | bf | [-1, 0] | 3 |
| policy_tree_build | bv | [0, 0] | 1 |
| policy_tree_build | nl | [0, 1000001] | 12 |
| policy_tree_build | nr | [0, 1000001] | 12 |
| policy_tree_build | sl | [0, 0] | 2 |
| policy_tree_build | sr | [0, 0] | 2 |
| qte_post_scale | n_obs | [-2147483648, 2147483647] | 1 |
| quantile_test_data | n | [400, 400] | 1 |
| rdd_kernel_weights | h | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| repeated_kfold | n_obs | [-2147483648, 2147483647] | 1 |
| repeated_kfold | n_rep | [-2147483648, 2147483647] | 1 |
| storey_m0_hat | m0_hat | [1, 1] | 1 |
| transform_panel | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| tune_score_grid | seed | [-2147483648, 2147483647] | 1 |
| tune_score_outcome | n | [0, 2147483647] | 1 |
| v085_policy_dgp | seed | [-2147483648, 2147483647] | 1 |
| v096_side_wls | cutoff | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v106_build_panel | row | [0, 0] | 3 |
| v107_ssm_fit_ml | seed | [-2147483648, 2147483647] | 1 |
| v109_drawn_reps | seed | [-2147483648, 2147483647] | 1 |
| v120_rel_diff | actual | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v125_lpq_nonlinear | n | [600, 600] | 1 |
| v128_cs_data | n_units | [-2147483648, 2147483647] | 1 |
| v130_cs_data | n_units | [-2147483648, 2147483647] | 1 |
| v1450_lplr_fit | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v1480_cell_fit | d_val | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v1480_cell_fit | t_val | [-2147483648, 2147483647] | 1 |
| v1510_resid_after | nb | [0, 1000001] | 7 |
| DoubleMLAPO::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::new | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::fit | ss_y | [0, 0] | 1 |
| DoubleMLBLP::rss | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::new | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::new | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::fit | comp | [0, 0] | 1 |
| DoubleMLLPQ::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::new | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::new | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::new | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPQ::tune | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::new | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::ses | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::new | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::new | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| aggregate_event | sum_w | [0, 0] | 2 |
| aggregate_group | sum_w | [-999999, 1000001] | 12 |
| aggregate_group | total | [0, 0] | 1 |
| blp_hac_require_df | p1 | [-2147483648, 2147483647] | 1 |
| bonferroni_p_adjust | n | [0, 2147483647] | 1 |
| build_bootstrap_dgp | n | [960, 960] | 1 |
| build_bootstrap_dgp | p | [3, 3] | 1 |
| build_clustered_dgp | n | [-2147483648, 2147483647] | 1 |
| build_clustered_dgp | p | [3, 3] | 1 |
| build_irm_tune_data | n | [-2147483648, 2147483647] | 1 |
| build_irm_tune_data | p | [-2147483648, 2147483647] | 1 |
| build_row_dgp | n_units | [-2147483648, 2147483647] | 1 |
| cart_fit | best_feature | [-1, -1] | 1 |
| enet_soft_threshold | t | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v086_psi | n_obs | [-2147483648, 2147483647] | 1 |
| expand_v087_psi | n_obs | [-2147483648, 2147483647] | 1 |
| expand_v088_hc_pair | n | [-2147483648, 2147483647] | 1 |
| expand_v088_input_a | n | [-2147483648, 2147483647] | 1 |
| expand_v089_psi | n_obs | [-2147483648, 2147483647] | 1 |
| expand_v094_pq_data | n | [-2147483648, 2147483647] | 1 |
| expand_v100_apos | seed | [-2147483648, 2147483647] | 1 |
| indicator_level | level | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kfold_stratified | seed | [-2147483648, 2147483647] | 1 |
| make_did_CS2021 | dim_x | [-2147483648, 2147483647] | 1 |
| make_did_CS2021 | idx_a | [0, 0] | 4 |
| make_did_CS2021 | idx_b | [1, 1] | 4 |
| make_did_CS2021 | n_obs | [-2147483648, 2147483647] | 1 |
| make_did_CS2021 | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_did_SZ2020 | dim_x | [-2147483648, 2147483647] | 1 |
| make_did_SZ2020 | idx_a | [0, 0] | 3 |
| make_did_SZ2020 | idx_b | [1, 1] | 3 |
| make_did_SZ2020 | n_obs | [-2147483648, 2147483647] | 1 |
| make_did_SZ2020 | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_iivm_data | beta_x | [0.5, 0.5] | 1 |
| make_iivm_data | beta_z | [1, 1] | 1 |
| make_iivm_data | half_n | [-1073741823, 1073741823] | 1 |
| make_iivm_data | half_z | [-1073741823, 1073741823] | 1 |
| make_pliv_CHS2015 | acc | [-700000, 700000] | 18 |
| make_plpr_CP2025 | seed | [-2147483648, 2147483647] | 1 |
| newton_solve_score | sd | [0, 0] | 2 |
| policy_tree_build | bnl | [0, 1000000] | 3 |
| policy_tree_build | bnr | [0, 1000000] | 3 |
| policy_tree_build | ssl | [0, 0] | 2 |
| policy_tree_build | ssr | [0, 0] | 2 |
| policy_tree_build | sum | [0, 0] | 2 |
| pq_score_orthogonal | q | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_hac_require_df | p1 | [-2147483648, 2147483647] | 1 |
| rdd_pilot_stage | order | [-2147483648, 2147483647] | 1 |
| rdd_side_offsets | side | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| silverman_bandwidth | n | [0, 2147483647] | 1 |
| solve_pq | newton_steps | [0, 100] | 6 |
| storey_m0_hat | n_above | [0, 1000001] | 6 |
| stratified_kfold | seed | [-2147483648, 2147483647] | 1 |
| transform_panel | n_out | [0, 36] | 1 |
| v098_small_leaf_dgp | n | [-2147483648, 2147483647] | 1 |
| v107_plpr_data | theta0 | [1, 1] | 1 |
| v109_drawn_reps | n_rep | [-2147483648, 2147483647] | 1 |
| v117_threshold_data | n | [-2147483648, 2147483647] | 1 |
| v120_check_enet | worst | [0, 0] | 1 |
| v127_panel_fit | pclip~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v128_cs_fit_nrep | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v1390_changed_steps | n | [0, 1000001] | 6 |
| v1440_plr_fixture | acc | [0, 0] | 2 |
| v1480_cell_fit | fitted | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| var_est_cluster | gamma | [0, 0] | 1 |
| var_est_cluster | j_hat | [0, 0] | 1 |
| DoubleMLAPO::coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::new | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLAPO::tune | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::new | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::ses | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::new | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::new | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDID::tune | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::fit | _nu | [0, 0] | 1 |
| DoubleMLDIDCS::fit | _sd | [0, 0] | 1 |
| DoubleMLDIDCS::fit | _st | [0, 0] | 1 |
| DoubleMLIIVM::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::new | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::new | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLIRM::tune | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::new | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::new | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLIV::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::new | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::fit | se_r | [0, 0] | 2 |
| DoubleMLPLPR::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::new | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLR::tune | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::tune | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLQTE::new | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLQTE::tune | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::bias | rho~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::bias | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::tau_bc | b~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::tau_bc | p~ | [-2147483648, 2147483647] | 1 |
| DoubleMLRDD::tau_bc | q~ | [-2147483648, 2147483647] | 1 |
| DoubleMLRDD::tune | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::new | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLSSM::tune | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| ElasticNet::new | alpha~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| GainStatsSource::new | n | [0, 2147483647] | 1 |
| bootstrap_indices | seed | [-2147483648, 2147483647] | 1 |
| build_lzz2020_dgp | need | [-2147483648, 2147483647] | 1 |
| build_lzz2020_dgp | seed | [-2147483648, 2147483647] | 1 |
| build_panel_dgp | theta0 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| crossfit_nuisance | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| crossfit_nuisance | seed | [-2147483648, 2147483647] | 1 |
| did_bootstrap_t_stat | s | [0, 0] | 3 |
| enet_fit_tail | l1_ratio | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| enet_fit_tail | self_tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v086_ref_hc0 | m2 | [-Infinity, Infinity] | 1 |
| expand_v087_ref_hc0 | m2 | [-Infinity, Infinity] | 1 |
| expand_v087_ssm_data | n | [-2147483648, 2147483647] | 1 |
| expand_v087_ssm_data | p | [-2147483648, 2147483647] | 1 |
| expand_v089_apo_data | n | [-2147483648, 2147483647] | 1 |
| expand_v089_apo_data | p | [-2147483648, 2147483647] | 1 |
| expand_v089_ref_hc0 | m2 | [-Infinity, Infinity] | 1 |
| expand_v093_lpq_data | n | [-2147483648, 2147483647] | 1 |
| expand_v095_qte_data | n | [-2147483648, 2147483647] | 1 |
| expand_v101_qte_data | n | [-2147483648, 2147483647] | 1 |
| expand_v101_qte_data | p | [3, 3] | 1 |
| expand_v102_cs_dgp | att | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| filter_by_value | target | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| lplr_initial_theta | den | [0, 0] | 1 |
| make_did_CS2021 | half_n | [-1073741823, 1073741816] | 1 |
| make_did_CS2021 | half_z | [-1073741823, 1073741823] | 1 |
| make_did_CS2021 | true_n | [-2147483648, 2147483632] | 1 |
| make_did_SZ2020 | half_a | [-536870911, 536870911] | 1 |
| make_did_SZ2020 | half_b | [1, 1] | 1 |
| make_did_SZ2020 | half_n | [-1073741823, 1073741822] | 1 |
| make_did_SZ2020 | half_z | [-1073741823, 1073741823] | 1 |
| make_did_SZ2020 | true_n | [-2147483648, 2147483644] | 1 |
| make_did_cs_CS2021 | acc | [-700000, 700000] | 18 |
| make_did_cs_CS2021 | idx | [0, 0] | 3 |
| make_lplr_LZZ2020 | half | [-1073741823, 1073741823] | 1 |
| make_lplr_LZZ2020 | need | [-2147483648, 2147483647] | 1 |
| make_lplr_LZZ2020 | seed | [-2147483648, 2147483647] | 1 |
| make_pliv_CHS2015 | seed | [-2147483648, 2147483647] | 1 |
| make_plpr_CP2025 | dim_x | [-2147483648, 2147483647] | 1 |
| make_plpr_CP2025 | idx_a | [0, 0] | 3 |
| make_plpr_CP2025 | idx_b | [1, 1] | 3 |
| make_plpr_CP2025 | n_obs | [-2147483648, 2147483647] | 1 |
| make_plpr_CP2025 | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_plr_CCDDHNR2018 | j | [-1, 0] | 18 |
| make_plr_CCDDHNR2018 | s | [0, 0] | 3 |
| make_plr_turrell2018 | j | [-1, 0] | 18 |
| make_plr_turrell2018 | s | [0, 0] | 3 |
| make_simple_plr_data | n | [-2147483648, 2147483647] | 1 |
| make_simple_plr_data | p | [2, 2] | 1 |
| nn_residual | nn_tol_eps | [1.4901161193847656, 1.4901161193847656] | 1 |
| policy_tree_build | best | [-9.999999999999998e+307, -9.999999999999998e+307] | 1 |
| predict_isotonic | n_fit | [0, 2147483647] | 1 |
| predict_isotonic | n_new | [0, 2147483647] | 1 |
| rdd_local_side_count | h | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| reg_mean_one_weights | n | [-2147483648, 2147483647] | 1 |
| repeated_kfold | n_folds | [-2147483648, 2147483647] | 1 |
| robustness_value | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| romano_wolf_p_adjust | j | [0, 1] | 6 |
| romano_wolf_p_adjust | n | [0, 2147483647] | 1 |
| solve_normal_eqs | ridge | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| sort_rows_by_id_time | j | [0, 1] | 6 |
| stratified_kfold | n_obs | [0, 2147483647] | 1 |
| tune_score_outcome | sse | [0, 0] | 1 |
| v096_meat_leverage | acc | [0, 0] | 1 |
| v107_plpr_data | n_units | [60, 60] | 1 |
| v110_rdd_data | y_scale~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v115_exact_quadratic | n | [-2147483648, 2147483647] | 1 |
| v120_check_ridge | worst | [0, 0] | 1 |
| v120_rel_diff | expected | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v128_cs_data | n_periods | [3, 3] | 1 |
| v128_cs_fit_nrep | n_rep | [-2147483648, 2147483647] | 1 |
| v130_cs_data | n_periods | [3, 3] | 1 |
| v1440_plr_fixture | seed | [-2147483648, 2147483647] | 1 |
| v1500_no_base_period | n | [540, 540] | 1 |
| v1500_no_base_period | p | [2, 2] | 1 |
| v1550_score_gate_dgp | n | [-2147483648, 2147483647] | 1 |
| zz_gate_y_variant | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::new | n_rep~ | [-2147483648, 2147483647] | 1 |
| DoubleMLAPO::tune | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLAPOS::new | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLAPOS::tune | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::basis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::fit | mean_y | [0, 0] | 1 |
| DoubleMLBLP::hac_se | acc | [0, 0] | 2 |
| DoubleMLBLP::hac_se | mjx | [0, 0] | 4 |
| DoubleMLBLP::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::var_y | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::new | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLCVAR::tune | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::new | n_rep~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDID::tune | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::fit | _s00 | [0, 0] | 1 |
| DoubleMLDIDCS::fit | _s01 | [0, 0] | 1 |
| DoubleMLDIDCS::fit | _s10 | [0, 0] | 1 |
| DoubleMLDIDCS::fit | _s11 | [0, 0] | 1 |
| DoubleMLDIDCS::fit | _sig | [0, 0] | 1 |
| DoubleMLDIDCS::fit | _w00 | [0, 0] | 1 |
| DoubleMLDIDCS::fit | _w01 | [0, 0] | 1 |
| DoubleMLDIDCS::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::new | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::new | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLIIVM::tune | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::new | n_rep~ | [-2147483648, 2147483647] | 1 |
| DoubleMLIRM::tune | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLLPLR::coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::confint | z | [1.959963984540054, 1.959963984540054] | 1 |
| DoubleMLLPLR::new | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLLPLR::tune | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::new | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLIV::tune | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::confint | z | [1.959963984540054, 1.959963984540054] | 1 |
| DoubleMLPLPR::new | panel | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::new | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLPR::tune | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::new | n_rep~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLR::tune | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLQTE::coefs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::confint | mx | [0, 0] | 2 |
| DoubleMLQTE::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::tune | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLRDD::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::tune | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLSSM::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::new | n_rep~ | [-2147483648, 2147483647] | 1 |
| DoubleMLSSM::psi_a | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::psi_b | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::tune | seed~ | [-2147483648, 2147483647] | 1 |
| GBClassifier::new | mtry~ | [-2147483648, 2147483647] | 1 |
| GBLearner::new | n_trees~ | [-2147483648, 2147483647] | 1 |
| Matrix::from_rows | nrows | [0, 2147483647] | 1 |
| RFClassifier::new | mtry~ | [-2147483648, 2147483647] | 1 |
| RFLearner::new | n_trees~ | [-2147483648, 2147483647] | 1 |
| aggregate_time | n_groups | [0, 2147483647] | 1 |
| bh_step_up_sorted | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| bootstrap_indices | n_obs | [-2147483648, 2147483647] | 1 |
| build_bootstrap_dgp | row | [0, 0] | 3 |
| build_clustered_dgp | row | [0, 0] | 3 |
| build_lzz2020_dgp | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| build_panel_dgp | n_units | [-2147483648, 2147483647] | 1 |
| build_row_dgp | n_periods | [-2147483648, 2147483647] | 1 |
| cart_fit | best_threshold | [0, 0] | 1 |
| compute_score | mean_d0t0 | [0, 0] | 1 |
| compute_score | mean_d0t1 | [0, 0] | 1 |
| compute_score | mean_d1t0 | [0, 0] | 1 |
| compute_score | mean_d1t1 | [0, 0] | 1 |
| crossfit_nuisance | n_rep | [-2147483648, 2147483647] | 1 |
| cs_bin_panel_subset | n_c | [0, 1000001] | 7 |
| cs_bin_panel_subset | n_g | [0, 1000001] | 7 |
| cs_bin_score_obs | mean_d | [0, 0] | 1 |
| cs_bin_score_obs | mean_t | [0, 0] | 1 |
| cvar_ipw_score | quantile | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| discover_groups_times | n | [0, 2147483647] | 1 |
| enet_objective | l1_ratio | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v086_ref_hc0 | acc | [0, 0] | 1 |
| expand_v087_ref_hc0 | acc | [0, 0] | 1 |
| expand_v089_ref_hc0 | acc | [0, 0] | 1 |
| expand_v090_near_zero | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v091_iivm_data | n | [-2147483648, 2147483647] | 1 |
| expand_v091_iivm_data | p | [-2147483648, 2147483647] | 1 |
| expand_v092_lplr_data | n | [-2147483648, 2147483647] | 1 |
| expand_v092_lplr_data | p | [-2147483648, 2147483647] | 1 |
| expand_v100_psi_b_row | j | [-2147483648, 2147483647] | 1 |
| expand_v100_psi_b_row | m | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v100_psi_b_row | n | [-2147483648, 2147483647] | 1 |
| gaussian_kde_weighted | h | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| gaussian_kde_weighted | n | [0, 2147483647] | 1 |
| gaussian_kde_weighted | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| irm_style_sensitivity | n | [0, 2147483647] | 1 |
| isotonic_calibrate_cv | n | [0, 2147483647] | 1 |
| joint_sensitivity | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_did_CS2021 | n_units | [-536870912, 536870908] | 1 |
| make_did_SZ2020 | n_units | [-1073741824, 1073741822] | 1 |
| make_did_cs_CS2021 | seed | [-2147483648, 2147483647] | 1 |
| make_lplr_LZZ2020 | alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_lplr_LZZ2020 | idx_a | [0, 0] | 2 |
| make_lplr_LZZ2020 | idx_b | [1, 1] | 2 |
| make_pliv_CHS2015 | dim_x | [-2147483648, 2147483647] | 1 |
| make_pliv_CHS2015 | idx_a | [0, 0] | 3 |
| make_pliv_CHS2015 | idx_b | [1, 1] | 3 |
| make_pliv_CHS2015 | n_obs | [-2147483648, 2147483647] | 1 |
| make_pliv_CHS2015 | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_plpr_CP2025 | half_a | [-268435455, 268435456] | 1 |
| make_plpr_CP2025 | half_b | [2, 2] | 1 |
| make_plpr_CP2025 | half_n | [-1073741823, 1073741822] | 1 |
| make_plpr_CP2025 | half_z | [-1073741823, 1073741823] | 1 |
| make_plpr_CP2025 | true_n | [-2147483648, 2147483644] | 1 |
| outcome_indicator | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| policy_tree_build | depth | [-2147483648, 2147483647] | 1 |
| policy_tree_predict | row | [-2147483648, 2147483647] | 1 |
| preprocess_did_binary | i | [0, 1000000] | 7 |
| preprocess_did_binary | j | [1, 1000005] | 36 |
| rdd_kernel_weights | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_nn_matched_sigma4 | a | [-1000001, 1073741823] | 12 |
| rdd_nn_matched_sigma4 | b | [0, 1073741828] | 12 |
| rdd_pilot_stage | nnmatch | [-2147483648, 2147483647] | 1 |
| romano_wolf_p_adjust | cv | [0, 0] | 10 |
| sandwich_variance | n_obs | [-2147483648, 2147483647] | 1 |
| solve_ipw_root | quantile | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| solve_pq | widen_attempts | [0, 20] | 6 |
| v106_build_panel | theta0 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v109_drawn_reps | n_folds | [-2147483648, 2147483647] | 1 |
| v120_max_abs_diff | worst | [0, 0] | 1 |
| v121_max_abs_diff | worst | [0, 0] | 1 |
| v1440_plr_fit | data_seed | [-2147483648, 2147483647] | 1 |
| v1500_conforming_data | n | [800, 800] | 1 |
| v1500_conforming_data | p | [3, 3] | 1 |
| var_est_cluster | n_folds | [-2147483648, 2147483647] | 1 |
| var_est_cluster | n_units | [0, 2147483647] | 1 |
| var_est_with_jacobian | n | [0, 2147483647] | 1 |
| zz_gate_y_variant | scale | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::coefs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::confint | mx | [0, 0] | 2 |
| DoubleMLAPOS::new | n_rep~ | [-2147483648, 2147483647] | 1 |
| DoubleMLAPOS::tune | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLBLP::hac_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::new | n_rep~ | [-2147483648, 2147483647] | 1 |
| DoubleMLCVAR::tune | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::fit | sub_n | [0, 1000001] | 252 |
| DoubleMLDIDCS::new | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::tune | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSData::new | n | [0, 2147483647] | 1 |
| DoubleMLData::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::new | n_rep~ | [-2147483648, 2147483647] | 1 |
| DoubleMLIIVM::tune | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLLPLR::new | n_rep~ | [-2147483648, 2147483647] | 1 |
| DoubleMLLPLR::tune | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLIV::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::new | n_rep~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLIV::tune | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLPR::new | n_rep~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLPR::tune | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPQ::confint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::new | n_folds~ | [-2147483648, 2147483647] | 1 |
| DoubleMLRDD::hac_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::kernel | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::new | cutoff~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::tau_bc | rho~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::tau_bc | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| FitCache::from_fit | n_obs | [-2147483648, 2147483647] | 1 |
| FitCache::from_fit | n_rep | [-2147483648, 2147483647] | 1 |
| FitCache::is_valid | n_obs | [-2147483648, 2147483647] | 1 |
| FitCache::is_valid | n_rep | [-2147483648, 2147483647] | 1 |
| Matrix::from_array | ncols | [-2147483648, 2147483647] | 1 |
| Matrix::from_array | nrows | [-2147483648, 2147483647] | 1 |
| PSProcessor::adjust_ps | n | [0, 2147483647] | 1 |
| aggregate_event | n_groups | [0, 2147483647] | 1 |
| aggregate_group | n_groups | [0, 2147483647] | 1 |
| aggregate_time | n_periods | [0, 2147483647] | 1 |
| bias_corrected_theta | acc | [0, 0] | 1 |
| build_irm_tune_data | seed | [-2147483648, 2147483647] | 1 |
| build_iv_clustered_dgp | n | [-2147483648, 2147483647] | 1 |
| build_iv_clustered_dgp | p | [3, 3] | 1 |
| cs_bin_panel_subset | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| cvar_inner_crossfit | seed | [-2147483648, 2147483647] | 1 |
| enet_fit_tail | self_alpha | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v087_ssm_data | idx | [-2147483648, 2147483647] | 2 |
| expand_v100_didcs_data | n | [800, 800] | 1 |
| expand_v100_didcs_data | p | [3, 3] | 1 |
| expand_v100_live_cells | f | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| kfold_stratified | n_folds | [-2147483648, 2147483647] | 1 |
| make_did_CS2021 | n_groups | [4, 4] | 1 |
| make_did_SZ2020 | n_groups | [2, 2] | 1 |
| make_did_cs_CS2021 | dim_x | [-2147483648, 2147483647] | 1 |
| make_did_cs_CS2021 | idx_a | [0, 0] | 4 |
| make_did_cs_CS2021 | idx_b | [1, 1] | 4 |
| make_did_cs_CS2021 | n_obs | [-2147483648, 2147483647] | 1 |
| make_did_cs_CS2021 | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_pliv_CHS2015 | half_n | [-1073741823, 1073741823] | 1 |
| make_pliv_CHS2015 | half_z | [-1073741823, 1073741823] | 1 |
| make_plpr_CP2025 | n_units | [-536870912, 536870911] | 1 |
| make_plr_CCDDHNR2018 | a_0 | [1, 1] | 1 |
| make_plr_CCDDHNR2018 | a_1 | [0.25, 0.25] | 1 |
| make_plr_CCDDHNR2018 | acc | [-700000, 700000] | 18 |
| make_plr_CCDDHNR2018 | b_0 | [1, 1] | 1 |
| make_plr_CCDDHNR2018 | b_1 | [0.25, 0.25] | 1 |
| make_plr_CCDDHNR2018 | s_1 | [1, 1] | 1 |
| make_plr_CCDDHNR2018 | s_2 | [1, 1] | 1 |
| make_plr_turrell2018 | acc | [-500000, 500000] | 18 |
| make_simple_rdd_dgp | half | [-1073741823, 1073741823] | 1 |
| make_simple_rdd_dgp | seed | [-2147483648, 2147483647] | 1 |
| newton_solve_score | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| prelim_beta_per_fold | den | [0, 0] | 1 |
| prelim_beta_per_fold | num | [0, 0] | 1 |
| qte_leverage_divisor | eps | [1, 1] | 1 |
| rdd_nn_matched_sigma4 | hi | [-1, 2147483646] | 6 |
| rdd_nn_matched_sigma4 | lo | [0, 1073741824] | 6 |
| rdd_pilot_bandwidth | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| romano_wolf_p_adjust | p_k | [-999999, 1000001] | 12 |
| single_psi_sensitivity | n | [0, 2147483647] | 1 |
| stratified_kfold | n_folds | [-2147483648, 2147483647] | 1 |
| v085_dbl_array_close | tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v098_leaf_index_walk | row | [-2147483648, 2147483647] | 1 |
| v106_build_panel | n_units | [-2147483648, 2147483647] | 1 |
| v107_plpr_data | n_periods | [4, 4] | 1 |
| v1500_no_base_period | row | [0, 0] | 3 |
| weighted_xtx_transpose | s | [0, 0] | 3 |
| DoubleMLAPO::confint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::new | n_folds~ | [-2147483648, 2147483647] | 1 |
| DoubleMLAPOS::fitted | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::fitted | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::confint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::new | n_folds~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::confint | mx | [0, 0] | 2 |
| DoubleMLDIDCS::new | n_rep~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::se_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::tune | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLIRM::confint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::new | n_folds~ | [-2147483648, 2147483647] | 1 |
| DoubleMLLPQ::confint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::new | n_folds~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLPR::fit | attempt | [0, 0] | 2 |
| DoubleMLPLPR::fit | theta_r | [0, 0] | 2 |
| DoubleMLPLR::confint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::new | n_folds~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPQ::new | quantile~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::confint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::new | n_folds~ | [-2147483648, 2147483647] | 1 |
| DoubleMLQTE::psi_row | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::confint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::n_local | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::tau_bc_se | b~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::tau_bc_se | q~ | [-2147483648, 2147483647] | 1 |
| DoubleMLSSM::confint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::new | n_folds~ | [-2147483648, 2147483647] | 1 |
| ElasticNet::new | l1_ratio~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| ElasticNet::new | max_iter~ | [-2147483648, 2147483647] | 1 |
| GBLearner::new | max_depth~ | [-2147483648, 2147483647] | 1 |
| GBLearner::new | subsample~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| LogisticRegression::fit | s | [0, 0] | 6 |
| RFLearner::new | max_depth~ | [-2147483648, 2147483647] | 1 |
| aggregate_event | n_periods | [0, 2147483647] | 1 |
| aggregate_group | n_periods | [0, 2147483647] | 1 |
| aggregate_time | sum_w2_se2 | [0, 0] | 2 |
| build_bootstrap_dgp | y_val | [0, 0] | 3 |
| build_cross_section_dgp | n | [-2147483648, 2147483647] | 1 |
| build_cross_section_dgp | p | [-2147483648, 2147483647] | 1 |
| build_panel_dgp | n_periods | [-2147483648, 2147483647] | 1 |
| cart_fit | min_samples_leaf | [-2147483648, 2147483647] | 1 |
| crossfit_nuisance | n_folds | [-2147483648, 2147483647] | 1 |
| expand_v086_ref_hc0 | m_val | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v086_ref_hc0 | n_obs | [-2147483648, 2147483647] | 1 |
| expand_v087_ref_hc0 | m_val | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v087_ref_hc0 | n_obs | [-2147483648, 2147483647] | 1 |
| expand_v089_ref_cluster | n | [0, 2147483647] | 1 |
| expand_v089_ref_hc0 | m_val | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v089_ref_hc0 | n_obs | [-2147483648, 2147483647] | 1 |
| expand_v091_cluster_ids | n | [-2147483648, 2147483647] | 1 |
| expand_v091_iivm_data | idx | [-2147483648, 2147483647] | 3 |
| expand_v092_cluster_ids | n | [-2147483648, 2147483647] | 1 |
| expand_v093_cluster_ids | n | [-2147483648, 2147483647] | 1 |
| expand_v093_lpq_data | need | [-2147483648, 2147483647] | 1 |
| expand_v094_cluster_ids | n | [-2147483648, 2147483647] | 1 |
| expand_v095_cluster_ids | n | [-2147483648, 2147483647] | 1 |
| expand_v095_qte_data | need | [-2147483648, 2147483647] | 1 |
| expand_v100_cluster_ids | n | [-2147483648, 2147483647] | 1 |
| expand_v100_didcs_close | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v100_didcs_close | y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v101_cluster_ids | n | [-2147483648, 2147483647] | 1 |
| expand_v101_qte_data | seed | [-2147483648, 2147483647] | 1 |
| gaussian_kde_weighted | acc | [0, 0] | 1 |
| kfold_stratified | sub_seed | [-2147483648, 2147483647] | 6 |
| make_did_CS2021 | n_periods | [4, 4] | 1 |
| make_did_CS2021 | panel_row | [0, 0] | 3 |
| make_did_SZ2020 | n_periods | [2, 2] | 1 |
| make_did_SZ2020 | panel_row | [0, 0] | 3 |
| make_did_cs_CS2021 | half_a | [-536870911, 536870911] | 1 |
| make_did_cs_CS2021 | half_n | [-1073741823, 1073741822] | 1 |
| make_did_cs_CS2021 | half_z | [-1073741823, 1073741823] | 1 |
| make_did_cs_CS2021 | true_n | [-2147483648, 2147483644] | 1 |
| make_irm_data | n_normals_x | [-2147483648, 2147483647] | 1 |
| make_plr_CCDDHNR2018 | seed | [-2147483648, 2147483647] | 1 |
| make_plr_turrell2018 | seed | [-2147483648, 2147483647] | 1 |
| make_simple_plr_data | seed | [-2147483648, 2147483647] | 1 |
| make_simple_rdd_dgp | idx_a | [0, 0] | 2 |
| make_simple_rdd_dgp | idx_b | [1, 1] | 2 |
| make_simple_rdd_dgp | n_obs | [-2147483648, 2147483647] | 1 |
| make_simple_rdd_dgp | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_ssm_data | n_normals_x | [-2147483648, 2147483647] | 1 |
| pq_score_orthogonal | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_hac_require_df | n_left | [-2147483648, 2147483647] | 1 |
| rdd_kernel_weights | cutoff | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_local_side_count | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_local_side_count | side | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_nn_matched_sigma4 | acc | [0, 0] | 1 |
| rdd_nn_matched_sigma4 | mid | [0, 1073741823] | 4 |
| rdd_nn_matched_sigma4 | n_l | [0, 2147483647] | 1 |
| rdd_nn_matched_sigma4 | n_r | [0, 2147483647] | 1 |
| rdd_nn_matched_sigma4 | sum | [0, 0] | 2 |
| sandwich_variance_hc0 | acc | [0, 0] | 1 |
| sandwich_variance_hc2 | acc | [0, 0] | 1 |
| sandwich_variance_hc2 | eps | [1, 1] | 1 |
| sandwich_variance_hc3 | acc | [0, 0] | 1 |
| sandwich_variance_hc3 | eps | [1, 1] | 1 |
| sort_indices_by_feature | j | [-1, 0] | 6 |
| sort_indices_by_feature | n | [0, 2147483647] | 1 |
| stratified_kfold | n_strata | [0, 6] | 1 |
| v115_exact_quadratic | jump | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v125_lpq_floor_dominant | n | [500, 500] | 1 |
| v128_cs_data | cohort_count | [3, 3] | 1 |
| v128_cs_data | n_per_cohort | [-2147483648, 2147483647] | 1 |
| v130_cs_data | cohort_count | [3, 3] | 1 |
| v130_cs_data | n_per_cohort | [-2147483648, 2147483647] | 1 |
| v1500_conforming_data | row | [0, 0] | 3 |
| ConstantLearner::new | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::confint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::new | n_folds~ | [-2147483648, 2147483647] | 1 |
| DoubleMLBLP::leverage | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::n_params | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::confint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::new | n_folds~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDBinary::se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::new | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::confint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::new | n_folds~ | [-2147483648, 2147483647] | 1 |
| DoubleMLLPLR::confint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::new | n_folds~ | [-2147483648, 2147483647] | 1 |
| DoubleMLLPQ::new | quantile~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::confint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::new | n_folds~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLPR::confint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::new | n_folds~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPQ::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::confint | level~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::learner_l | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::learner_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::m_inv_1x1 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::new | treatment~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::leverage | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| FitCache::from_fit | n_folds | [-2147483648, 2147483647] | 1 |
| FitCache::is_valid | n_folds | [-2147483648, 2147483647] | 1 |
| GBClassifier::new | n_trees~ | [-2147483648, 2147483647] | 1 |
| GainStatsSource::new | n_rep | [-2147483648, 2147483647] | 1 |
| GainStatsSource::new | var_y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| RFClassifier::new | n_trees~ | [-2147483648, 2147483647] | 1 |
| aggregate_event | sum_w2_se2 | [0, 0] | 2 |
| aggregate_group | sum_w2_se2 | [0, 0] | 2 |
| aggregate_time | sum_w_theta | [0, 0] | 2 |
| bias_corrected_theta | acc_c | [0, 0] | 1 |
| build_bootstrap_dgp | cohort | [0, 0] | 2 |
| build_bootstrap_dgp | theta0 | [1, 1] | 1 |
| build_clustered_dgp | theta0 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| build_iv_clustered_dgp | row | [0, 0] | 3 |
| build_row_unit_map | n_units | [0, 2147483647] | 1 |
| compute_score | mean_d0t0_pw | [0, 0] | 1 |
| compute_score | mean_d0t1_pw | [0, 0] | 1 |
| compute_sensitivity_bias | n | [0, 2147483647] | 1 |
| cs_bin_crossfit_nuisance | n | [0, 2147483647] | 1 |
| cs_bin_crossfit_nuisance | p | [-2147483648, 2147483647] | 1 |
| cs_bin_score_obs | mean_d0t0 | [0, 0] | 1 |
| cs_bin_score_obs | mean_d0t1 | [0, 0] | 1 |
| cs_bin_score_obs | mean_d1t0 | [0, 0] | 1 |
| cs_bin_score_obs | mean_d1t1 | [0, 0] | 1 |
| cvar_inner_crossfit | q_comp | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| did_bootstrap_t_stat | n_obs | [-2147483648, 2147483647] | 1 |
| enet_coordinate_descent | ym | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| enet_soft_threshold | thresh | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_gt_keyword | n_groups | [0, 2147483647] | 1 |
| expand_v088_pinned_close | x | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v088_pinned_close | y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v089_ref_cluster | m2 | [-Infinity, Infinity] | 1 |
| expand_v092_lplr_data | need | [-2147483648, 2147483647] | 1 |
| expand_v100_didcs_data | row | [0, 0] | 3 |
| fit_g_subset_predict | sub_n | [0, 1000001] | 7 |
| holm_bonferroni_p_adjust | n | [0, 2147483647] | 1 |
| irm_style_sensitivity | cf_d | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| irm_style_sensitivity | cf_y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| joint_sensitivity | joint_rv | [1.0000000000000002e+300, 1.0000000000000002e+300] | 1 |
| make_confounded_plr_data | j | [-1, 0] | 18 |
| make_confounded_plr_data | s | [0, 0] | 3 |
| make_did_CS2021 | half_alpha | [-268435455, 268435454] | 1 |
| make_did_cs_CS2021 | n_units | [-1073741824, 1073741822] | 1 |
| make_iivm_data | n_normals_x | [-2147483648, 2147483647] | 1 |
| make_irm_confounded_data | j | [-1, 0] | 18 |
| make_irm_confounded_data | s | [0, 0] | 3 |
| make_plpr_CP2025 | n_periods | [4, 4] | 1 |
| make_plr_CCDDHNR2018 | dim_x | [-2147483648, 2147483647] | 1 |
| make_plr_CCDDHNR2018 | idx_a | [0, 0] | 4 |
| make_plr_CCDDHNR2018 | idx_b | [1, 1] | 4 |
| make_plr_CCDDHNR2018 | n_obs | [-2147483648, 2147483647] | 1 |
| make_plr_CCDDHNR2018 | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_plr_turrell2018 | dim_x | [20, 20] | 1 |
| make_plr_turrell2018 | idx_a | [0, 0] | 3 |
| make_plr_turrell2018 | idx_b | [1, 1] | 3 |
| make_plr_turrell2018 | n_obs | [-2147483648, 2147483647] | 1 |
| make_plr_turrell2018 | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| policy_tree_cache_decode | b | [-2147483648, 2147483647] | 1 |
| policy_tree_leaf_index | acc | [-2147483648, 2147483647] | 1 |
| policy_tree_leaf_index | row | [-2147483648, 2147483647] | 1 |
| preprocess_did_binary | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| qte_leverage_divisor | n_obs | [-2147483648, 2147483647] | 1 |
| rdd_hac_require_df | n_right | [-2147483648, 2147483647] | 1 |
| rdd_local_side_count | count | [0, 1000001] | 6 |
| reg_mean_one_weights | total | [0, 0] | 1 |
| sandwich_variance | n_params | [-2147483648, 2147483647] | 1 |
| stratified_half_split | seed | [-2147483648, 2147483647] | 1 |
| trim_predictions | threshold | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v106_build_panel | n_periods | [-2147483648, 2147483647] | 1 |
| DoubleMLAPO::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::learner_g | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::learner_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::learner_g | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::new | quantile~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::confint | level~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::learner_g | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::learner_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::new | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::coef_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::confint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::fit | coef_idx | [0, 1000004] | 11 |
| DoubleMLDIDCS::new | n_folds~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDData::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::confint | m | [0, 0] | 2 |
| DoubleMLDIDMulti::new | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDMulti::tune | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::confint | level~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::learner_g | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::learner_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::warnings | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::confint | level~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::m_inv_1x1 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::new | treatment~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::confint | level~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPQ::fit_cluster | s_u | [0, 0] | 2 |
| DoubleMLPQ::n_features | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::confint | level~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::learner_l | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::learner_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::learner_g | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::new | bandwidth~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::tau_bc_se | rho~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::tau_bc_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDDData::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::learner_g | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::learner_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSMData::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| aggregate_event | sum_w_theta | [0, 0] | 2 |
| aggregate_group | sum_w_theta | [0, 0] | 2 |
| bh_step_up_sorted | rejectmax | [-1, 0] | 3 |
| build_bootstrap_dgp | n_units | [240, 240] | 1 |
| build_clustered_dgp | n_units | [-2147483648, 2147483647] | 1 |
| build_cross_section_dgp | att | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| cluster_sandwich_variance | n | [0, 2147483647] | 1 |
| cs_bin_panel_subset | g_value | [-2147483648, 2147483647] | 1 |
| cvar_inner_crossfit | n_folds | [-2147483648, 2147483647] | 1 |
| draw_bootstrap_weights | seed | [-2147483648, 2147483647] | 1 |
| enet_coordinate_descent | l1n | [0, 0] | 5 |
| enet_coordinate_descent | l2n | [0, 0] | 5 |
| enet_coordinate_descent | rho | [0, 0] | 10 |
| enet_coordinate_descent | rss | [0, 0] | 5 |
| enet_coordinate_descent | tol | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| enet_coordinate_descent | yn2 | [0, 0] | 1 |
| enet_fit_tail | self_max_iter | [-2147483648, 2147483647] | 1 |
| expand_gt_keyword | n_periods | [0, 2147483647] | 1 |
| expand_unit_folds_to_rows | n | [0, 2147483647] | 1 |
| expand_v087_ref_leverage | m2 | [-Infinity, Infinity] | 1 |
| expand_v089_ref_cluster | acc | [0, 0] | 1 |
| expand_v089_ref_leverage | m2 | [-Infinity, Infinity] | 1 |
| expand_v090_hc_identities | n | [-2147483648, 2147483647] | 1 |
| expand_v095_qte_data_wide | n | [-2147483648, 2147483647] | 1 |
| expand_v100_didmulti_cell | m | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v100_didmulti_data | n | [800, 800] | 1 |
| expand_v100_didmulti_data | p | [3, 3] | 1 |
| irm_style_sensitivity | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_did_CS2021 | n_normals_x | [-2147483648, 2147483647] | 1 |
| make_did_CS2021 | x_dot_gamma | [0, 0] | 3 |
| make_did_SZ2020 | n_normals_x | [-2147483648, 2147483647] | 1 |
| make_did_SZ2020 | x_dot_gamma | [0, 0] | 3 |
| make_did_cs_CS2021 | n_groups | [2, 2] | 1 |
| make_plr_CCDDHNR2018 | half_n | [-1073741823, 1073741823] | 1 |
| make_plr_CCDDHNR2018 | half_z | [-1073741823, 1073741823] | 1 |
| make_plr_turrell2018 | half_n | [-1073741823, 1073741823] | 1 |
| make_plr_turrell2018 | half_z | [-1073741823, 1073741823] | 1 |
| policy_tree_build | threshold | [0, 0] | 2 |
| rdd_local_side_count | cutoff | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| rdd_nn_matched_sigma4 | taken | [0, 1000001] | 12 |
| sandwich_variance_hc0 | acc_c | [0, 0] | 1 |
| sandwich_variance_hc0 | n_obs | [-2147483648, 2147483647] | 1 |
| sandwich_variance_hc1 | n_obs | [-2147483648, 2147483647] | 1 |
| sandwich_variance_hc2 | acc_c | [0, 0] | 1 |
| sandwich_variance_hc2 | n_obs | [-2147483648, 2147483647] | 1 |
| sandwich_variance_hc3 | acc_c | [0, 0] | 1 |
| sandwich_variance_hc3 | n_obs | [-2147483648, 2147483647] | 1 |
| single_psi_sensitivity | cf_d | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| single_psi_sensitivity | cf_y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v098_leaf_means_match_raw | f | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| v1500_conforming_data | theta | [1, 1] | 1 |
| v1500_conforming_data | y_val | [0, 0] | 3 |
| v1500_no_base_period | cohort | [0, 0] | 2 |
| var_est_with_jacobian | gamma | [0, 0] | 1 |
| DoubleMLAPO::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLAPO::n_features | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::boot_seed | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::confint | level~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::learner_g | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::learner_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLCVAR::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::learner_g | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::learner_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::new | treatment~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDBinary::coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::new | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDBinary::tune | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinaryData::new | n | [0, 2147483647] | 1 |
| DoubleMLDIDCS::group_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::n_groups | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::new | max_id | [-1, -1] | 1 |
| DoubleMLDIDMulti::new | n_rep~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDMulti::tune | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLIIVM::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::confint | level~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::learner_g | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::learner_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::learner_r | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVMData::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLIRM::n_features | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::learner_g | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::learner_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLLPQ::n_features | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::confint | level~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIVData::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLR::n_features | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::fit_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLQTE::fit_cluster | s_u | [0, 0] | 4 |
| DoubleMLQTE::n_features | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::bandwidth_mse | h | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLRDD::hac_se | acc_left | [0, 0] | 1 |
| DoubleMLRDD::n_features | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::tau_bc_se_rb | b~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::tau_bc_se_rb | q~ | [-2147483648, 2147483647] | 1 |
| DoubleMLSSM::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| GBClassifier::new | max_depth~ | [-2147483648, 2147483647] | 1 |
| GBClassifier::new | subsample~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| LinearRegression::new | ridge~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| LogisticRegression::fit | diff | [0, 0] | 5 |
| LogisticRegression::fit | step | [0, 1000001] | 6 |
| LogisticRegression::fit | tol~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| RFClassifier::new | max_depth~ | [-2147483648, 2147483647] | 1 |
| build_panel_dgp | alpha_scale~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| check_sample_splitting | n_obs | [-2147483648, 2147483647] | 1 |
| compute_sensitivity_bias | nu2 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| cvar_inner_crossfit | quantile | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| draw_bootstrap_weights | n_obs | [-2147483648, 2147483647] | 1 |
| enet_coordinate_descent | iter | [0, 1000001] | 6 |
| enet_coordinate_descent | w_l1 | [0, 0] | 5 |
| expand_v087_cs_binary_data | p | [-2147483648, 2147483647] | 1 |
| expand_v087_ref_leverage | acc | [0, 0] | 1 |
| expand_v087_ref_leverage | eps | [1, 1] | 1 |
| expand_v089_ref_leverage | acc | [0, 0] | 1 |
| expand_v089_ref_leverage | eps | [1, 1] | 1 |
| expand_v094_pq_data_scaled | n | [-2147483648, 2147483647] | 1 |
| expand_v100_didcs_data | y_val | [0, 0] | 3 |
| expand_v100_didmulti_cell | gi | [-1, 0] | 3 |
| expand_v100_didmulti_cell | pi | [-1, 0] | 3 |
| fit_g_subset_predict | d_value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| fit_g_subset_predict | n_train | [0, 2147483647] | 1 |
| fit_g_subset_predict | t_value | [-2147483648, 2147483647] | 1 |
| joint_sensitivity | joint_rv_q | [1.0000000000000002e+300, 1.0000000000000002e+300] | 1 |
| make_confounded_plr_data | acc | [-700000, 700000] | 18 |
| make_did_CS2021 | n_per_cohort | [-134217728, 134217727] | 1 |
| make_did_SZ2020 | n_per_cohort | [-536870912, 536870911] | 1 |
| make_did_cs_CS2021 | n_periods | [2, 2] | 1 |
| make_did_cs_CS2021 | panel_row | [0, 0] | 3 |
| make_irm_confounded_data | acc | [-700000, 700000] | 18 |
| make_pliv_multiway_cluster | j | [-1, 0] | 18 |
| make_pliv_multiway_cluster | s | [0, 0] | 3 |
| make_plpr_CP2025 | n_normals_x | [-2147483648, 2147483647] | 1 |
| newton_solve_score | max_iter~ | [-2147483648, 2147483647] | 1 |
| single_psi_sensitivity | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| single_psi_sensitivity | y_sum | [0, 0] | 1 |
| tune_score_grid | n_folds_tune | [-2147483648, 2147483647] | 1 |
| v097_dgp_constant_leverage | n | [-2147483648, 2147483647] | 1 |
| v123_ssm_selection_extreme | n | [400, 400] | 1 |
| v1500_conforming_data | cohort | [0, 0] | 2 |
| v1500_no_base_period | n_units | [180, 180] | 1 |
| DoubleMLAPO::bootstrap | ss_psi | [0, 0] | 1 |
| DoubleMLAPO::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::fit_cluster | se_r | [0, 0] | 2 |
| DoubleMLAPO::fit_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLAPOS::n_rep_boot | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::orth_signal | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::predictions | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLCVAR::n_features | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::new | n_rep~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDBinary::tune | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::confint | level~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::learner_g | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::learner_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::n_periods | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::period_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::new | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::new | n_units | [0, 0] | 1 |
| DoubleMLData::n_features | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLIRM::bootstrap | ss_psi | [0, 0] | 1 |
| DoubleMLIRM::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::fit_cluster | se_r | [0, 0] | 2 |
| DoubleMLIRM::fit_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLLPQ::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLPR::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLR::bootstrap | ss_psi | [0, 0] | 1 |
| DoubleMLPLR::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::fit_cluster | se_r | [0, 0] | 2 |
| DoubleMLPLR::fit_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::tune_result | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::fit_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::bootstrap | ss_psi | [0, 0] | 1 |
| DoubleMLRDD::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::fit | cov_raw_jump | [0, 0] | 1 |
| DoubleMLRDD::hac_se | acc_right | [0, 0] | 1 |
| DoubleMLRDD::kernel_weights | h | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| GBLearner::fit_weighted | sum_y | [0, 0] | 1 |
| GBLearner::new | learning_rate~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| GainStatsSource::from_blp | blp | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| JointSensitivityInput::new | se | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| build_bootstrap_dgp | n_periods | [4, 4] | 1 |
| build_clustered_dgp | n_periods | [-2147483648, 2147483647] | 1 |
| build_iv_clustered_dgp | theta0 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| cluster_causal_param_and_se | n | [0, 2147483647] | 1 |
| cluster_sandwich_variance | acc | [0, 0] | 1 |
| cross_fit_did | propensity_clip | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| cs_bin_crossfit_nuisance | seed | [-2147483648, 2147483647] | 1 |
| cs_bin_score_obs | mean_d0t0_pw | [0, 0] | 1 |
| cs_bin_score_obs | mean_d0t1_pw | [0, 0] | 1 |
| cvar_inner_crossfit | treatment | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| did_bootstrap_t_stat | n_thetas | [-2147483648, 2147483647] | 1 |
| double_cross_fit_predict | seed | [-2147483648, 2147483647] | 1 |
| expand_v089_did_binary_data | n | [-2147483648, 2147483647] | 1 |
| expand_v089_did_binary_data | p | [-2147483648, 2147483647] | 1 |
| expand_v089_ref_cluster | m_val | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v093_lpq_data_scaled | n | [-2147483648, 2147483647] | 1 |
| expand_v100_didcs_data | cohort | [0, 0] | 2 |
| expand_v100_didcs_data | theta0 | [1, 1] | 1 |
| expand_v100_didmulti_cell | idx | [-2147483648, 2147483647] | 1 |
| expand_v100_didmulti_data | row | [0, 0] | 3 |
| generic_bootstrap_t_stat | coef | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generic_bootstrap_t_stat | seed | [-2147483648, 2147483647] | 1 |
| joint_sensitivity | joint_lower | [0, 0] | 1 |
| joint_sensitivity | joint_upper | [0, 0] | 1 |
| lplr_initial_theta | beta_start | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_confounded_plr_data | seed | [-2147483648, 2147483647] | 1 |
| make_irm_confounded_data | seed | [-2147483648, 2147483647] | 1 |
| make_irm_heterogeneous_data | j | [-1, 0] | 18 |
| make_irm_heterogeneous_data | s | [0, 0] | 3 |
| make_pliv_CHS2015 | n_normals_x | [-2147483648, 2147483647] | 1 |
| newton_solve_score | tol_theta~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| policy_tree_cache_decode | slot | [-2147483648, 2147483647] | 1 |
| policy_tree_cache_encode | slot | [0, 429496729] | 1 |
| policy_tree_ints_to_doubles | n | [0, 2147483647] | 1 |
| preprocess_did_binary | g_value | [-2147483648, 2147483647] | 1 |
| preprocess_did_binary | pre_idx | [-1, -1] | 6 |
| rdd_nn_matched_sigma4 | nnmatch | [-2147483648, 2147483647] | 1 |
| single_psi_sensitivity | mb_sum | [0, 0] | 1 |
| solve_ipw_root | widen_attempts | [0, 20] | 6 |
| v1500_conforming_data | n_units | [200, 200] | 1 |
| var_est_with_jacobian | gamma_c | [0, 0] | 1 |
| DoubleMLAPOS::boot_method | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::new | g_value | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::se_at | group_idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCSBinary::coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::new | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCSBinary::tune | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::bootstrap | gi | [-1, 0] | 6 |
| DoubleMLDIDMulti::bootstrap | pi | [-1, 0] | 6 |
| DoubleMLDIDMulti::confint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::new | n_folds~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDMulti::se_at_idx | gi | [-1, 0] | 3 |
| DoubleMLDIDMulti::se_at_idx | pi | [-1, 0] | 3 |
| DoubleMLDIDMulti::t_stats | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::bootstrap | ss_psi | [0, 0] | 1 |
| DoubleMLIIVM::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::fit_cluster | se_r | [0, 0] | 2 |
| DoubleMLIIVM::fit_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::fit | max_attempts~ | [-2147483648, 2147483647] | 1 |
| DoubleMLLPLR::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::bootstrap | ss_psi | [0, 0] | 1 |
| DoubleMLPLIV::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::fit_cluster | se_r | [0, 0] | 2 |
| DoubleMLPLIV::fit_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::fit | max_attempts~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPQ::tune | n_folds_tune~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPolicyTree::new | depth~ | [-2147483648, 2147483647] | 1 |
| DoubleMLQTE::m_inv_1x1_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::tau_bc_se_rb | rho~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::tau_bc_se_rb | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| GBClassifier::fit_weighted | eps | [1, 1] | 1 |
| GBLearner::new | bootstrap_seed~ | [-2147483648, 2147483647] | 1 |
| JointSensitivityInput::new | rho | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| LogisticRegression::fit | ridge~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| RFLearner::new | bootstrap_seed~ | [-2147483648, 2147483647] | 1 |
| bias_corrected_theta | theta_hat | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| build_iv_clustered_dgp | n_units | [-2147483648, 2147483647] | 1 |
| cs_bin_crossfit_nuisance | n_rep | [-2147483648, 2147483647] | 1 |
| did_multi_inner_cell_at_idx | gi | [-1, 0] | 3 |
| did_multi_inner_cell_at_idx | pi | [-1, 0] | 3 |
| enet_coordinate_descent | l1_reg | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| enet_coordinate_descent | l2_reg | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| enet_coordinate_descent | n_iter | [0, 1000001] | 6 |
| expand_v087_cs_binary_data | row | [0, 0] | 3 |
| expand_v087_ref_leverage | m_val | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v087_ref_leverage | n_obs | [-2147483648, 2147483647] | 1 |
| expand_v087_ref_leverage | power | [-2147483648, 2147483647] | 1 |
| expand_v089_ref_leverage | m_val | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v089_ref_leverage | n_obs | [-2147483648, 2147483647] | 1 |
| expand_v089_ref_leverage | power | [-2147483648, 2147483647] | 1 |
| expand_v091_old_accumulator | m2 | [-Infinity, Infinity] | 1 |
| expand_v095_qte_data_wide | need | [-2147483648, 2147483647] | 1 |
| expand_v100_didcs_data | n_units | [200, 200] | 1 |
| generic_bootstrap_t_stat | n_obs | [0, 2147483647] | 1 |
| make_confounded_plr_data | dim_x | [-2147483648, 2147483647] | 1 |
| make_confounded_plr_data | idx_a | [0, 0] | 3 |
| make_confounded_plr_data | idx_b | [1, 1] | 3 |
| make_confounded_plr_data | n_obs | [-2147483648, 2147483647] | 1 |
| make_confounded_plr_data | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_did_CS2021 | unit_in_cohort | [0, 0] | 2 |
| make_did_SZ2020 | unit_in_cohort | [0, 0] | 2 |
| make_did_cs_CS2021 | n_normals_x | [-2147483648, 2147483647] | 1 |
| make_did_cs_CS2021 | x_dot_gamma | [0, 0] | 3 |
| make_irm_confounded_data | dim_x | [-2147483648, 2147483647] | 1 |
| make_irm_confounded_data | idx_a | [0, 0] | 3 |
| make_irm_confounded_data | idx_b | [1, 1] | 3 |
| make_irm_confounded_data | n_obs | [-2147483648, 2147483647] | 1 |
| make_irm_confounded_data | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_irm_discrete_treatments | j | [-1, 0] | 18 |
| make_irm_discrete_treatments | s | [0, 0] | 3 |
| make_pliv_multiway_cluster | acc | [-700000, 700000] | 18 |
| newton_solve_score | theta_start | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| preprocess_did_binary | eval_idx | [-1, -1] | 6 |
| sandwich_variance_hc0 | n_params | [-2147483648, 2147483647] | 1 |
| sandwich_variance_hc1 | n_params | [-2147483648, 2147483647] | 1 |
| sandwich_variance_hc2 | n_params | [-2147483648, 2147483647] | 1 |
| sandwich_variance_hc3 | n_params | [-2147483648, 2147483647] | 1 |
| single_psi_sensitivity | nu2_sum | [0, 0] | 1 |
| v120_check_l1_ratio_zero | total | [0, 0] | 1 |
| v120_check_l1_ratio_zero | worst | [0, 0] | 1 |
| v1500_no_base_period | n_periods | [3, 3] | 1 |
| var_est_with_jacobian | jacobian | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::predictions_g | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::predictions_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::tune | n_folds_tune~ | [-2147483648, 2147483647] | 1 |
| DoubleMLAPOS::boot_t_stats | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::m_inv_1x1_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::psi_a_row_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::psi_b_row_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::cluster_hac_se | acc | [0, 0] | 2 |
| DoubleMLBLP::cluster_hac_se | mjx | [0, 0] | 3 |
| DoubleMLBLP::confint_joint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::predictions_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::tune | n_folds_tune~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDBinary::confint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::new | n_folds~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::se_at | period_idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCSBinary::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::new | n_rep~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCSBinary::psi_a | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::psi_b | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::tune | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDMulti::confint | z_975 | [1.959963984540054, 1.959963984540054] | 1 |
| DoubleMLDIDMulti::p_adjust | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::p_values | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::se_at_idx | idx | [-2147483648, 2147483647] | 1 |
| DoubleMLIIVM::fit | max_attempts~ | [-2147483648, 2147483647] | 1 |
| DoubleMLIRM::predictions_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::tune | n_folds_tune~ | [-2147483648, 2147483647] | 1 |
| DoubleMLLPQ::predictions_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::fit | max_attempts~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLPR::fit | max_attempts~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLR::predictions_l | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::predictions_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::tune | n_folds_tune~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPQ::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::tune | n_folds_tune~ | [-2147483648, 2147483647] | 1 |
| DoubleMLRDD::bandwidth_mse | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::cluster_hac_se | acc | [0, 0] | 1 |
| DoubleMLRDD::tune | n_folds_tune~ | [-2147483648, 2147483647] | 1 |
| DoubleMLSSM::predictions_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::tune | n_folds_tune~ | [-2147483648, 2147483647] | 1 |
| JointSensitivityInput::new | cf_d | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| JointSensitivityInput::new | cf_y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| JointSensitivityInput::new | coef | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| LearnerDispatch::constant | value | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| cluster_sandwich_variance | acc_c | [0, 0] | 1 |
| compute_sensitivity_bias | sigma2 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| cs_bin_panel_subset | t_value_pre | [-2147483648, 2147483647] | 1 |
| did_bootstrap_t_stat | n_rep_boot | [-2147483648, 2147483647] | 1 |
| did_multi_inner_cell_at_idx | est | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| did_multi_inner_cell_at_idx | idx | [-2147483648, 2147483647] | 1 |
| expand_v089_did_binary_data | row | [0, 0] | 3 |
| expand_v089_ref_cluster | max_cid | [-1, -1] | 1 |
| expand_v091_old_accumulator | acc | [0, 0] | 1 |
| expand_v094_pq_data_scaled | need | [-2147483648, 2147483647] | 1 |
| expand_v100_didcs_cluster_ids | n | [-2147483648, 2147483647] | 1 |
| expand_v100_didmulti_data | y_val | [0, 0] | 3 |
| expand_v100_didmulti_live_idx | m | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| generic_bootstrap_t_stat | ss_psi | [0, 0] | 1 |
| irm_style_sensitivity_cluster | n | [0, 2147483647] | 1 |
| make_confounded_plr_data | half_n | [-1073741823, 1073741823] | 1 |
| make_confounded_plr_data | half_z | [-1073741823, 1073741823] | 1 |
| make_did_cs_CS2021 | n_per_cohort | [-536870912, 536870911] | 1 |
| make_irm_confounded_data | half_n | [-1073741823, 1073741823] | 1 |
| make_irm_confounded_data | half_z | [-1073741823, 1073741823] | 1 |
| make_irm_heterogeneous_data | acc | [-700000, 700000] | 18 |
| make_pliv_multiway_cluster | seed | [-2147483648, 2147483647] | 1 |
| policy_tree_ints_from_doubles | n | [0, 2147483647] | 1 |
| sort_indices_by_feature | feature | [-2147483648, 2147483647] | 1 |
| v1500_conforming_data | n_periods | [4, 4] | 1 |
| DoubleMLAPO::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::fit_cluster | attempt | [0, 0] | 2 |
| DoubleMLAPO::fit_cluster | theta_r | [0, 0] | 2 |
| DoubleMLAPOS::tune | n_folds_tune~ | [-2147483648, 2147483647] | 1 |
| DoubleMLBLP::cluster_hac_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::confint_joint | theta | [0, 0] | 6 |
| DoubleMLBLP::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::predictions_g | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::predictions_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::tune | n_folds_tune~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDID::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::predictions_g0 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::predictions_g1 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::fit | found_idx | [0, 0] | 16 |
| DoubleMLDIDCS::cell_flat_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::coef_at | group_idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::m_inv_1x1_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::fitted | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::new | g_value | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCrossSection::se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDData::n_features | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::coef_at_idx | gi | [-1, 0] | 3 |
| DoubleMLDIDMulti::coef_at_idx | pi | [-1, 0] | 3 |
| DoubleMLDIDMulti::confint | level~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::learner_g | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::learner_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::se_at_idx | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::predictions_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::tune | n_folds_tune~ | [-2147483648, 2147483647] | 1 |
| DoubleMLIRM::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::fit_cluster | attempt | [0, 0] | 2 |
| DoubleMLIRM::fit_cluster | theta_r | [0, 0] | 2 |
| DoubleMLIRM::predictions_g0 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::predictions_g1 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::new | n_folds_inner~ | [-2147483648, 2147483647] | 1 |
| DoubleMLLPLR::predictions_a | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::predictions_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::predictions_t | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::tune | n_folds_tune~ | [-2147483648, 2147483647] | 1 |
| DoubleMLLPQ::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::predictions_g0 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::predictions_g1 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::predictions_l | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::predictions_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::predictions_r | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::tune | n_folds_tune~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLPR::predictions_l | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::predictions_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::tune | n_folds_tune~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLR::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::fit_cluster | attempt | [0, 0] | 2 |
| DoubleMLPLR::fit_cluster | theta_r | [0, 0] | 2 |
| DoubleMLPQ::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::fit_cluster | ss_units | [0, 0] | 1 |
| DoubleMLPQ::new | propensity_clip~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::fit | n_leaves | [0, 0] | 1 |
| DoubleMLPolicyTree::leaf_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::predict | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::joint_covariance | m2 | [1, 1] | 1 |
| DoubleMLQTE::sandwich_se_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::cluster_hac_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::kernel_weights | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::n_local_params | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::tau_bc_collapsed | b~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::tau_bc_collapsed | q~ | [-2147483648, 2147483647] | 1 |
| DoubleMLSSM::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::predictions_pi | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSMData::n_features | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| GBClassifier::fit_weighted | sum_y | [0, 0] | 1 |
| GBClassifier::new | learning_rate~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| GBLearner::new | min_samples_leaf~ | [-2147483648, 2147483647] | 1 |
| GainStatsSource::from_blp | n_rep~ | [-2147483648, 2147483647] | 1 |
| GainStatsSource::from_blp_cv | blp | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| RFLearner::new | min_samples_leaf~ | [-2147483648, 2147483647] | 1 |
| assert_bootstrap_finite | n_finite | [0, 1000001] | 6 |
| build_bootstrap_dgp | cohort_count | [4, 4] | 1 |
| build_bootstrap_dgp | n_per_cohort | [60, 60] | 1 |
| build_iv_clustered_dgp | n_periods | [-2147483648, 2147483647] | 1 |
| cs_bin_crossfit_nuisance | n_folds | [0, 2147483647] | 1 |
| cs_bin_panel_subset | t_value_eval | [-2147483648, 2147483647] | 1 |
| double_cross_fit_predict | n_inner | [-2147483648, 2147483647] | 1 |
| enet_coordinate_descent | max_iter | [-2147483648, 2147483647] | 1 |
| expand_v088_derived_leverage | hc0 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v088_derived_leverage | hc2 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v090_hc_identities | se_hc0 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v090_hc_identities | se_hc1 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v090_hc_identities | se_hc2 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v090_hc_identities | se_hc3 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v093_lpq_data_scaled | need | [-2147483648, 2147483647] | 1 |
| expand_v094_pq_data_scaled | width | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v100_didcs_data | n_periods | [4, 4] | 1 |
| expand_v100_didmulti_data | cohort | [0, 0] | 2 |
| expand_v100_didmulti_data | theta0 | [1, 1] | 1 |
| hash_hyperparams | propensity_clip | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_irm_discrete_treatments | acc | [-700000, 700000] | 18 |
| make_irm_discrete_treatments | d_i | [0, 3] | 10 |
| make_irm_heterogeneous_data | seed | [-2147483648, 2147483647] | 1 |
| make_pliv_multiway_cluster | dim_x | [-2147483648, 2147483647] | 1 |
| make_pliv_multiway_cluster | idx_a | [0, 0] | 3 |
| make_pliv_multiway_cluster | idx_b | [1, 1] | 3 |
| make_pliv_multiway_cluster | n_obs | [-2147483648, 2147483647] | 1 |
| make_pliv_multiway_cluster | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_plr_CCDDHNR2018 | n_normals_x | [-2147483648, 2147483647] | 1 |
| make_plr_turrell2018 | n_normals_x | [-2147483648, 2147483647] | 1 |
| policy_tree_honest_leaf_se | n_est | [0, 2147483647] | 1 |
| DoubleMLAPO::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::new | propensity_clip~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::new | treatment_level~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::sandwich_se_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::blp_hat_diagonal | acc | [0, 0] | 2 |
| DoubleMLBLP::cluster_hac_se | acc_c | [0, 0] | 2 |
| DoubleMLBLP::confint_joint | level~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::fit | prop_weight_mean | [0, 0] | 1 |
| DoubleMLDID::new | propensity_clip~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::confint | level~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::learner_g | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::learner_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinaryData::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::coef_at | period_idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::fit | pre_period_idx | [-1, 0] | 18 |
| DoubleMLDIDCS::group_at | group_idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::predictions_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::tune | n_folds_tune~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCSBinary::confint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::g_value | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::new | n_folds~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCrossSection::fit | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::new | data | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDMulti::coef_at_idx | idx | [-2147483648, 2147483647] | 1 |
| DoubleMLData::n_cluster_vars | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::fit_cluster | attempt | [0, 0] | 2 |
| DoubleMLIIVM::fit_cluster | theta_r | [0, 0] | 2 |
| DoubleMLIIVM::predictions_g0 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::predictions_g1 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::predictions_r0 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::predictions_r1 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVMData::n_features | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::new | propensity_clip~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::new | propensity_clip~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::fit_cluster | attempt | [0, 0] | 2 |
| DoubleMLPLIV::fit_cluster | theta_r | [0, 0] | 2 |
| DoubleMLPLIVData::n_features | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPQ::fit_cluster | sum_units | [0, 0] | 1 |
| DoubleMLPQ::sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::fit_cluster | ss_units | [0, 0] | 2 |
| DoubleMLQTE::joint_covariance | acc | [0, 0] | 3 |
| DoubleMLQTE::new | propensity_clip~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::bandwidth_mse | order~ | [-2147483648, 2147483647] | 1 |
| DoubleMLRDD::cluster_hac_se | acc_c | [0, 0] | 1 |
| DoubleMLRDD::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::pilot_bandwidth | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::new | propensity_clip~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| GBClassifier::new | bootstrap_seed~ | [-2147483648, 2147483647] | 1 |
| GainStatsSource::from_blp_hc0 | blp | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| GainStatsSource::from_blp_hc0 | r_i | [0, 0] | 4 |
| LinearRegression::sandwich_se | acc | [0, 0] | 2 |
| LinearRegression::sandwich_se | mjx | [0, 0] | 4 |
| LogisticRegression::fit | max_iter~ | [-2147483648, 2147483647] | 1 |
| RFClassifier::new | bootstrap_seed~ | [-2147483648, 2147483647] | 1 |
| assert_bootstrap_t_stat_basic | sum | [0, 0] | 1 |
| cluster_sandwich_variance | max_cid | [-1, -1] | 1 |
| crossfit_nuisance | propensity_clip | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| draw_bootstrap_weights | n_rep_boot | [-2147483648, 2147483647] | 1 |
| expand_v087_cs_binary_data | n_rows | [-2147483648, 2147483647] | 1 |
| expand_v091_old_accumulator | m_val | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v091_old_accumulator | n_obs | [-2147483648, 2147483647] | 1 |
| expand_v093_lpq_data_scaled | width | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v100_didmulti_data | n_units | [200, 200] | 1 |
| generic_bootstrap_psi_matrix | seed | [-2147483648, 2147483647] | 1 |
| generic_bootstrap_single_psi | seed | [-2147483648, 2147483647] | 1 |
| make_did_cs_CS2021 | unit_in_cohort | [0, 0] | 2 |
| make_irm_discrete_treatments | seed | [-2147483648, 2147483647] | 1 |
| make_irm_heterogeneous_data | dim_x | [-2147483648, 2147483647] | 1 |
| make_irm_heterogeneous_data | idx_a | [0, 0] | 3 |
| make_irm_heterogeneous_data | idx_b | [1, 1] | 3 |
| make_irm_heterogeneous_data | n_obs | [-2147483648, 2147483647] | 1 |
| make_pliv_multiway_cluster | half_n | [-1073741823, 1073741823] | 1 |
| make_pliv_multiway_cluster | half_z | [-1073741823, 1073741823] | 1 |
| make_pliv_multiway_cluster | max_ca | [25, 25] | 1 |
| make_pliv_multiway_cluster | max_cb | [25, 25] | 1 |
| preprocess_did_binary | t_value_pre | [-2147483648, 2147483647] | 1 |
| single_psi_sensitivity | sigma2_sum | [0, 0] | 1 |
| v1500_no_base_period | cohort_count | [3, 3] | 1 |
| v1500_no_base_period | n_per_cohort | [60, 60] | 1 |
| DoubleMLAPO::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLAPO::sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::causal_contrast | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::new | propensity_clip~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::blp_hat_diagonal | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLCVAR::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::new | propensity_clip~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDID::sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDBinary::n_features | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::new | t_value_pre | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDBinary::psi_a_long | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::psi_b_long | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::sandwich_se_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::new | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCrossSection::tune | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSectionData::new | n | [0, 2147483647] | 1 |
| DoubleMLDIDMulti::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::coef_at_idx | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLData::is_cluster_data | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::new | propensity_clip~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLIRM::sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLIV::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLR::sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::is_honest | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLQTE::fit_cluster | sum_units | [0, 0] | 2 |
| DoubleMLQTE::joint_covariance | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::bandwidth_sigma4 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLRDD::tau_bc_collapsed | rho~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::tau_bc_collapsed | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::tau_bc_se_rb | nnmatch~ | [-2147483648, 2147483647] | 1 |
| DoubleMLSSM::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLSSM::predictions_g_d0 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::predictions_g_d1 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| FitCache::from_fit | fold_split_seed | [-2147483648, 2147483647] | 1 |
| FitCache::is_valid | fold_split_seed | [-2147483648, 2147483647] | 1 |
| GainStatsSource::from_blp_cv | n_rep | [1, 1] | 1 |
| GainStatsSource::from_blp_cv | seed~ | [-2147483648, 2147483647] | 1 |
| build_iv_clustered_dgp | iv_strength | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| cluster_sandwich_variance | n_params | [-2147483648, 2147483647] | 1 |
| double_cross_fit_predict | rng_state | [-2147483648, 2147483647] | 7 |
| enet_coordinate_descent | max_change | [0, 0] | 5 |
| expand_v087_cs_binary_data | n_units | [-2147483648, 2147483647] | 1 |
| expand_v100_didmulti_cluster_ids | n | [-2147483648, 2147483647] | 1 |
| generic_bootstrap_psi_matrix | n_obs | [-2147483648, 2147483647] | 1 |
| generic_bootstrap_single_psi | n_obs | [0, 2147483647] | 1 |
| irm_style_sensitivity_cluster | cf_d | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| irm_style_sensitivity_cluster | cf_y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_irm_discrete_treatments | dim_x | [-2147483648, 2147483647] | 1 |
| make_irm_discrete_treatments | idx_a | [0, 0] | 3 |
| make_irm_discrete_treatments | idx_b | [1, 1] | 3 |
| make_irm_discrete_treatments | n_obs | [-2147483648, 2147483647] | 1 |
| make_irm_discrete_treatments | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_irm_heterogeneous_data | half_n | [-1073741823, 1073741823] | 1 |
| make_irm_heterogeneous_data | half_z | [-1073741823, 1073741823] | 1 |
| preprocess_did_binary | t_value_eval | [-2147483648, 2147483647] | 1 |
| v1500_conforming_data | cohort_count | [4, 4] | 1 |
| v1500_conforming_data | n_per_cohort | [50, 50] | 1 |
| DoubleMLAPOS::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLAPOS::sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::treatment_levels | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::cluster_hac_se | max_cid | [-1, -1] | 1 |
| DoubleMLBLP::confint_joint | variance | [0, 0] | 6 |
| DoubleMLCVAR::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLCVAR::sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::inner_psi_a | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::inner_psi_b | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::new | t_value_eval | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDBinary::sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::new | propensity_clip~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::period_at | period_idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::sensitivity_nu2 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::confint | level~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::learner_g | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::learner_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::new | n_rep~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCrossSection::psi_a | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::psi_b | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::tune | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLIIVM::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLIIVM::sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLLPLR::sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLIV::sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPolicyTree::leaf_psi_a | leaf | [-2147483648, 2147483647] | 1 |
| DoubleMLPolicyTree::leaf_psi_a | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::min_leaf_n | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::new | min_leaf_n~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPolicyTree::new | split_seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLQTE::joint_covariance | acc_c | [0, 0] | 3 |
| DoubleMLQTE::psi_row | quantile_index | [-2147483648, 2147483647] | 1 |
| DoubleMLRDD::bandwidth_mse | nnmatch~ | [-2147483648, 2147483647] | 1 |
| DoubleMLRDD::cluster_hac_se | max_cid | [-1, -1] | 1 |
| DoubleMLRDD::optimal_bandwidth | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| GBClassifier::new | min_samples_leaf~ | [-2147483648, 2147483647] | 1 |
| GainStatsSource::from_blp_cv | n_pred | [0, 0] | 1 |
| GainStatsSource::from_blp_hc0 | m_row | [0, 0] | 2 |
| GainStatsSource::from_blp_hc0 | n_rep | [1, 1] | 1 |
| GainStatsSource::from_blp_hc0 | ridge | [1, 1] | 1 |
| GainStatsSource::from_blp_hc0 | seed~ | [-2147483648, 2147483647] | 1 |
| JointSensitivityInput::new | sigma_sq | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| RFClassifier::new | min_samples_leaf~ | [-2147483648, 2147483647] | 1 |
| expand_v089_did_binary_data | n_units | [-2147483648, 2147483647] | 1 |
| expand_v090_hc_identities | se_pooled | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v100_didcs_data | cohort_count | [4, 4] | 1 |
| expand_v100_didcs_data | n_per_cohort | [50, 50] | 1 |
| expand_v100_didmulti_data | n_periods | [4, 4] | 1 |
| generic_bootstrap_ols_per_coef | m_xi | [0, 0] | 3 |
| generic_bootstrap_ols_per_coef | seed | [-2147483648, 2147483647] | 1 |
| generic_bootstrap_single_psi | ss_psi | [0, 0] | 1 |
| generic_bootstrap_t_stat | n_rep_boot | [-2147483648, 2147483647] | 1 |
| irm_style_sensitivity_cluster | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_irm_discrete_treatments | half_n | [-1073741823, 1073741823] | 1 |
| make_irm_discrete_treatments | half_z | [-1073741823, 1073741823] | 1 |
| policy_tree_honest_leaf_se | n_leaves | [0, 2147483647] | 1 |
| var_est_cluster | n_folds_per_cluster | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDBinary::n_obs_subset | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCSBinary::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCSBinary::n_c_subset | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::n_g_subset | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::new | t_value_pre | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDMulti::tune | n_folds_tune~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPQ::bias_corrected_coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::cluster_sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::est_indices | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::policy_value | acc | [0, 0] | 1 |
| DoubleMLPolicyTree::set_min_leaf_n | n | [-2147483648, 2147483647] | 1 |
| DoubleMLPolicyTree::split_value | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::bandwidth_sigma4 | order~ | [-2147483648, 2147483647] | 1 |
| DoubleMLRDD::optimal_bandwidth | l_max | [2, 2] | 1 |
| DoubleMLRDD::optimal_bandwidth | l_min | [0.5, 0.5] | 1 |
| GainStatsSource::from_blp_hc0 | sum_sq | [0, 0] | 2 |
| assert_bootstrap_finite | expected_len | [-2147483648, 2147483647] | 1 |
| expand_v087_cs_binary_data | n_periods | [3, 3] | 1 |
| irm_style_sensitivity_cluster | mb_sum | [0, 0] | 1 |
| make_confounded_plr_data | n_normals_x | [-2147483648, 2147483647] | 1 |
| make_irm_confounded_data | n_normals_x | [-2147483648, 2147483647] | 1 |
| DoubleMLAPO::bias_corrected_coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::cluster_sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::n_treatment_levels | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::sensitivity_analysis | dot | [0, 0] | 3 |
| DoubleMLDID::bias_corrected_coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::cluster_sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::predictions_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::tune | n_folds_tune~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::cell_flat_at | group_idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::cell_psi_a_row_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::cell_psi_b_row_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::m_inv_1x1_at | group_idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::sensitivity_folds | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::n_obs_panel | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::new | t_value_eval | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCSBinary::sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::t_value_pre | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::confint | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::new | n_folds~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDMulti::aggregate_time | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::n_combinations | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLData::is_instrument_data | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVMData::n_cluster_vars | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::bias_corrected_coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::cluster_sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::bias_corrected_coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::cluster_sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIVData::n_cluster_vars | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::bias_corrected_coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::cluster_sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::set_sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::policy_value | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::optimal_bandwidth | n_grid | [50, 50] | 1 |
| DoubleMLSSM::bias_corrected_coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::cluster_sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| GainStatsSource::from_blp_cv | n_folds~ | [-2147483648, 2147483647] | 1 |
| cluster_causal_param_and_se | n_folds_u | [-2147483648, 2147483647] | 1 |
| generic_bootstrap_psi_matrix | n_thetas | [-2147483648, 2147483647] | 1 |
| irm_style_sensitivity_cluster | max_cid | [-1, -1] | 1 |
| irm_style_sensitivity_from_elements | n | [0, 2147483647] | 1 |
| make_irm_heterogeneous_data | theta_sum | [0, 0] | 1 |
| sensitivity_from_variance_baselines | n | [-2147483648, 2147483647] | 1 |
| DoubleMLAPO::fit_cluster | max_attempts~ | [-2147483648, 2147483647] | 1 |
| DoubleMLAPO::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::set_sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::bias_corrected_coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::cluster_sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::set_sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::predictions_g0 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::predictions_g1 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinaryData::n_features | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::cell_flat_at | period_idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::m_inv_1x1_at | period_idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::sensitivity_sigma2 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::t_value_eval | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::aggregate_event | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::aggregate_group | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::bias_corrected_coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::cluster_sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVMData::is_cluster_data | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::fit_cluster | max_attempts~ | [-2147483648, 2147483647] | 1 |
| DoubleMLIRM::propensity_score_raw | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::set_sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::bias_corrected_coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::cluster_sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::bias_corrected_coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::cluster_sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIVData::is_cluster_data | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::bias_corrected_coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::cluster_sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::fit_cluster | max_attempts~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLR::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::set_sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::policy_value_se | ss | [0, 0] | 1 |
| DoubleMLPolicyTree::split_feature | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::split_indices | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::set_sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::bandwidth_sigma4 | nnmatch~ | [-2147483648, 2147483647] | 1 |
| DoubleMLRDD::bandwidth_variance_term | h | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::optimal_bias_bandwidth | q~ | [-2147483648, 2147483647] | 1 |
| DoubleMLRDD::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::set_sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| GainStatsSource::from_blp_hc0 | n_folds~ | [-2147483648, 2147483647] | 1 |
| assert_bootstrap_t_stat_basic | n_finite | [0, 1000001] | 6 |
| double_cross_fit_predict_dispatch | seed | [-2147483648, 2147483647] | 1 |
| expand_gt_keyword | anticipation_periods | [-2147483648, 2147483647] | 1 |
| expand_v090_hc_identities | se_singleton | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v100_didmulti_data | cohort_count | [4, 4] | 1 |
| expand_v100_didmulti_data | n_per_cohort | [50, 50] | 1 |
| irm_style_sensitivity_cluster | ss_psi_a | [0, 0] | 1 |
| irm_style_sensitivity_cluster | ss_resid | [0, 0] | 1 |
| make_pliv_multiway_cluster | n_normals_x | [-2147483648, 2147483647] | 1 |
| v120_check_unpenalised_intercept | plain | [0, 0] | 1 |
| DoubleMLAPO::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::set_sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::set_sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::new | propensity_clip~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::predictions_g_d0_t0 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::predictions_g_d0_t1 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::predictions_g_d1_t0 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::predictions_g_d1_t1 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::sandwich_se_at | group_idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::sensitivity_psi_nu2 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::predictions_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::tune | n_folds_tune~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCrossSection::bootstrap | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::confint | level~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::has_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::learner_g | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::learner_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSectionData::n_obs | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLIIVM::fit_cluster | max_attempts~ | [-2147483648, 2147483647] | 1 |
| DoubleMLIIVM::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::set_sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::set_sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::fit_cluster | max_attempts~ | [-2147483648, 2147483647] | 1 |
| DoubleMLPLIV::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::set_sample_splitting | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::sensitivity_analysis | ss_v2 | [0, 0] | 1 |
| DoubleMLPolicyTree::enable_honesty | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::leaf_influence | leaf | [-2147483648, 2147483647] | 1 |
| DoubleMLPolicyTree::leaf_influence | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::set_min_leaf_n | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::optimal_bandwidth | best_mse | [1.0000000000000002e+300, 1.0000000000000002e+300] | 1 |
| DoubleMLRDD::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| expand_v087_cs_binary_data | n_per_cohort | [-2147483648, 2147483647] | 1 |
| generic_bootstrap_psi_matrix | n_rep_boot | [-2147483648, 2147483647] | 1 |
| generic_bootstrap_single_psi | n_rep_boot | [-2147483648, 2147483647] | 1 |
| make_irm_heterogeneous_data | n_normals_x | [-2147483648, 2147483647] | 1 |
| make_pliv_multiway_cluster | n_clusters_a | [50, 50] | 1 |
| make_pliv_multiway_cluster | n_clusters_b | [50, 50] | 1 |
| sensitivity_from_variance_baselines | nu2 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::new | anticipation_periods~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::sandwich_se_at | period_idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::bootstrap | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDMulti::sandwich_se_at_idx | idx | [-2147483648, 2147483647] | 1 |
| DoubleMLIIVM::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::policy_value_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::bias_corrected_coef_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::cluster_joint_covariance | m2 | [1, 1] | 1 |
| DoubleMLQTE::cluster_sandwich_se_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::m_inv_1x1_at | quantile_index | [-2147483648, 2147483647] | 1 |
| DoubleMLRDD::optimal_bias_bandwidth | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| assert_bootstrap_t_stat_basic | n_rep_boot | [-2147483648, 2147483647] | 1 |
| cross_fit_predict_conditional_dispatch | n | [0, 2147483647] | 1 |
| cs_bin_crossfit_nuisance | propensity_clip | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| cs_bin_panel_subset | anticipation_periods | [-2147483648, 2147483647] | 1 |
| irm_style_sensitivity_cluster_multi | cf_d | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| irm_style_sensitivity_cluster_multi | cf_y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| irm_style_sensitivity_from_elements | cf_d | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| irm_style_sensitivity_from_elements | cf_y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| make_irm_discrete_treatments | n_normals_x | [-2147483648, 2147483647] | 1 |
| resolve_ps_processor | trimming_threshold~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| sensitivity_from_variance_baselines | cf_d | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| sensitivity_from_variance_baselines | cf_y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::bias_corrected_coef_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::cluster_sandwich_se_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::sensitivity_riesz_rep | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::new | propensity_clip~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::bootstrap | ss_psi | [0, 0] | 1 |
| DoubleMLDIDCrossSection::clear_cache | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::sandwich_se_at_idx | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::sensitivity_analysis | gi | [-1, 0] | 6 |
| DoubleMLDIDMulti::sensitivity_analysis | pi | [-1, 0] | 6 |
| DoubleMLPolicyTree::leaf_se_reliable | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::cluster_joint_covariance | acc | [0, 0] | 3 |
| DoubleMLRDD::bandwidth_variance_term | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::optimal_bias_bandwidth | l_max | [2, 2] | 1 |
| DoubleMLRDD::optimal_bias_bandwidth | l_min | [0.5, 0.5] | 1 |
| GainStatsSource::from_blp_cv | ss_resid_oof | [0, 0] | 1 |
| GainStatsSource::from_blp_cv_repeated | blp | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| PSProcessorConfig::new | extreme_threshold~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| double_cross_fit_predict_dispatch | n_inner | [-2147483648, 2147483647] | 1 |
| generic_bootstrap_ols_per_coef | n_rep_boot | [-2147483648, 2147483647] | 1 |
| irm_style_sensitivity_from_elements | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| sensitivity_from_variance_baselines | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::sensitivity_nu2_elements | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::m_inv_1x1_at | treatment_index | [-2147483648, 2147483647] | 1 |
| DoubleMLAPOS::psi_a_row_at | treatment_index | [-2147483648, 2147483647] | 1 |
| DoubleMLAPOS::psi_b_row_at | treatment_index | [-2147483648, 2147483647] | 1 |
| DoubleMLDID::sensitivity_nu2_elements | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::bias_corrected_coef_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::cell_psi_a_row_at | group_idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::cell_psi_b_row_at | group_idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::cluster_sandwich_se_at | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::sensitivity_psi_sigma2 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLIRM::sensitivity_nu2_elements | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::sensitivity_analysis | ss_resid | [0, 0] | 1 |
| DoubleMLPolicyTree::enable_split_seed | seed | [-2147483648, 2147483647] | 1 |
| DoubleMLPolicyTree::enable_split_seed | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::unreliable_leaves | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::cluster_joint_covariance | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::sandwich_se_at | quantile_index | [-2147483648, 2147483647] | 1 |
| DoubleMLRDD::optimal_bias_bandwidth | n_grid | [50, 50] | 1 |
| GainStatsSource::from_blp_hc0 | ss_resid_oof | [0, 0] | 1 |
| LinearRegression::sandwich_se_weighted | acc | [0, 0] | 2 |
| LinearRegression::sandwich_se_weighted | mjx | [0, 0] | 4 |
| PSProcessorConfig::new | clipping_threshold~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| irm_style_sensitivity_from_elements | mb_sum | [0, 0] | 1 |
| irm_style_sensitivity_from_elements | ss_nu2 | [0, 0] | 1 |
| preprocess_did_binary | anticipation_periods | [-2147483648, 2147483647] | 1 |
| sensitivity_from_variance_baselines | mb_sum | [0, 0] | 1 |
| sensitivity_from_variance_baselines | sigma2 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::sensitivity_nu2_elements | sum_d | [0, 0] | 1 |
| DoubleMLDIDBinary::bias_corrected_coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::cluster_sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::cell_psi_a_row_at | period_idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::cell_psi_b_row_at | period_idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCrossSection::predictions_m | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::tune | n_folds_tune~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDMulti::new | anticipation_periods~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDMulti::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::cluster_joint_covariance | acc_c | [0, 0] | 3 |
| DoubleMLRDD::bandwidth_variance_term | order~ | [-2147483648, 2147483647] | 1 |
| DoubleMLRDD::require_hac_preconditions | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| GainStatsSource::from_blp_cv_repeated | n_rep | [1, 1] | 1 |
| GainStatsSource::from_blp_cv_repeated | seed~ | [-2147483648, 2147483647] | 1 |
| DoubleMLAPOS::sandwich_se_at | treatment_index | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDBinary::new | anticipation_periods~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDBinary::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::enable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSectionData::n_features | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::smallest_leaf_count | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::optimal_bias_bandwidth | best_mse | [1.0000000000000002e+300, 1.0000000000000002e+300] | 1 |
| DoubleMLRDD::optimal_bias_bandwidth | nnmatch~ | [-2147483648, 2147483647] | 1 |
| LinearRegression::covariance_diagonal | sigma2 | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| LogisticRegression::predict_class | threshold~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| irm_style_sensitivity_cluster_multi | n_thetas | [0, 2147483647] | 1 |
| irm_style_sensitivity_from_elements | ss_resid | [0, 0] | 1 |
| DoubleMLBLP::sensitivity_analysis_cluster | dot | [0, 0] | 3 |
| DoubleMLDIDBinary::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::bias_corrected_coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::cluster_sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::predictions_g_d0_t0 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::predictions_g_d0_t1 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::predictions_g_d1_t0 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::predictions_g_d1_t1 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::disable_memoize | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::new | propensity_clip~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::cluster_joint_covariance | max_cid | [-1, -1] | 1 |
| DoubleMLRDD::bandwidth_variance_term | nnmatch~ | [-2147483648, 2147483647] | 1 |
| irm_style_sensitivity_cluster_from_elements | n | [0, 2147483647] | 1 |
| DoubleMLAPO::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::sensitivity_nu2_elements | sum_w_d0 | [0, 0] | 1 |
| DoubleMLDIDCSBinary::new | anticipation_periods~ | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCSBinary::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::bootstrap | n_rep_boot~ | [-2147483648, 2147483647] | 1 |
| DoubleMLIRM::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPQ::sensitivity_analysis_cluster | y_sum | [0, 0] | 1 |
| DoubleMLPolicyTree::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| GainStatsSource::from_blp_cv_repeated | n_folds~ | [-2147483648, 2147483647] | 1 |
| DoubleMLAPO::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPO::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLBLP::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDID::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::bias_corrected_coef_at | group_idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::cluster_sandwich_se_at | group_idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCSBinary::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIRM::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPQ::sensitivity_analysis_cluster | y_sum | [0, 0] | 1 |
| DoubleMLPLIV::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::sensitivity_analysis_cluster | ss_v2 | [0, 0] | 1 |
| DoubleMLQTE::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLQTE::sensitivity_analysis_cluster | y_sum | [0, 0] | 1 |
| DoubleMLRDD::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLRDD::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLSSM::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| cluster_causal_param_and_se | n_folds_per_cluster | [-2147483648, 2147483647] | 1 |
| resolve_ps_processor_config | trimming_threshold~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLAPOS::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLCVAR::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::bias_corrected_coef_at | period_idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::cluster_sandwich_se_at | period_idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDCS::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::bias_corrected_coef_at_idx | idx | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDMulti::cluster_sandwich_se_at_idx | idx | [-2147483648, 2147483647] | 1 |
| DoubleMLIIVM::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLIIVM::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLLPLR::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLIV::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLPR::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPolicyTree::smallest_leaf_count | smallest | [-1, -1] | 1 |
| GainStatsSource::from_blp_cv_repeated | n_pred_rep | [0, 0] | 2 |
| GainStatsSource::from_blp_cv_repeated | n_repeats~ | [-2147483648, 2147483647] | 1 |
| irm_style_sensitivity_cluster_from_elements | cf_d | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| irm_style_sensitivity_cluster_from_elements | cf_y | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCS::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::bias_corrected_coef | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::cluster_sandwich_se | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::predictions_g_d0_t0 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::predictions_g_d0_t1 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::predictions_g_d1_t0 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::predictions_g_d1_t1 | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::bias_corrected_coef_at_idx | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::cluster_sandwich_se_at_idx | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::sensitivity_analysis_cluster | gi | [-1, 0] | 6 |
| DoubleMLDIDMulti::sensitivity_analysis_cluster | pi | [-1, 0] | 6 |
| DoubleMLPLR::sensitivity_analysis_cluster | max_cid | [-1, -1] | 1 |
| irm_style_sensitivity_cluster_from_elements | ss_rr | [0, 0] | 1 |
| irm_style_sensitivity_cluster_from_elements | theta | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::sensitivity_analysis | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLPLR::sensitivity_analysis_cluster | ss_resid | [0, 0] | 1 |
| DoubleMLQTE::bias_corrected_coef_at | quantile_index | [-2147483648, 2147483647] | 1 |
| DoubleMLQTE::cluster_sandwich_se_at | quantile_index | [-2147483648, 2147483647] | 1 |
| GainStatsSource::from_blp_cv_repeated | ss_resid_oof | [0, 0] | 2 |
| irm_style_sensitivity_cluster_from_elements | mb_sum | [0, 0] | 1 |
| irm_style_sensitivity_cluster_from_elements | ss_nu2 | [0, 0] | 1 |
| DoubleMLDIDCrossSection::sensitivity_analysis | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::sensitivity_analysis | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| irm_style_sensitivity_cluster_from_elements | max_cid | [-1, -1] | 1 |
| DoubleMLAPOS::bias_corrected_coef_at | treatment_index | [-2147483648, 2147483647] | 1 |
| DoubleMLAPOS::cluster_sandwich_se_at | treatment_index | [-2147483648, 2147483647] | 1 |
| DoubleMLDIDBinary::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDMulti::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| GainStatsSource::from_blp_cv_repeated | ss_resid_total | [0, 0] | 1 |
| irm_style_sensitivity_cluster_from_elements | ss_resid | [0, 0] | 1 |
| DoubleMLDIDBinary::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDBinary::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::cs_bin_sensitivity_residuals | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::cs_bin_sensitivity_nu2_elements | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::cs_bin_sensitivity_nu2_elements | sum_d | [0, 0] | 1 |
| DoubleMLDIDCSBinary::cs_bin_sensitivity_nu2_elements | sum_t | [0, 0] | 1 |
| DoubleMLDIDCrossSection::sensitivity_analysis_cluster | self | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::sensitivity_analysis_cluster | cf_d~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCrossSection::sensitivity_analysis_cluster | cf_y~ | [-1.7976931348623157e+308, 1.7976931348623157e+308] | 1 |
| DoubleMLDIDCSBinary::cs_bin_sensitivity_nu2_elements | sum_d1t0 | [0, 0] | 1 |
| DoubleMLDIDCSBinary::cs_bin_sensitivity_nu2_elements | sum_d1t1 | [0, 0] | 1 |
| DoubleMLDIDCSBinary::cs_bin_sensitivity_nu2_elements | sum_w_d0t0 | [0, 0] | 1 |
| DoubleMLDIDCSBinary::cs_bin_sensitivity_nu2_elements | sum_w_d0t1 | [0, 0] | 1 |

## 7. Program slicing

### backward slice on `theta_hat@aggregate_coef_se`

```mermaid
flowchart TD
  classDef sliceNode fill:#e3f2fd,stroke:#1565c0
  s0["stmt L53: let theta_hat = coefs_sorted[n / 2]"]:::sliceNode
  s1["stmt L51: let coefs_sorted = coefs.copy()"]:::sliceNode
  s2["stmt L48: let n = coefs.length()"]:::sliceNode
  s3["src L33: require(coefs.length() == ses.length())"]:::sliceNode
  s1 -->|data| s0
  s2 -->|data| s0
  s3 -->|data| s1
  s3 -->|data| s2
```

| Line | Kind | Statement | Site |
| --- | --- | --- | --- |
| 53 | def | `let theta_hat = coefs_sorted[n / 2]` | aggregator.mbt |
| 51 | def | `let coefs_sorted = coefs.copy()` | aggregator.mbt |
| 48 | def | `let n = coefs.length()` | aggregator.mbt |
| 33 | source | `require(coefs.length() == ses.length())` | aggregator.mbt |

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

Specification gaps (escalated, no `//@ requires`/`//@ ensures`): `DoubleMLAPO::new (apo.mbt:101)`, `DoubleMLAPO::coef (apo.mbt:196)`, `DoubleMLAPO::se (apo.mbt:207)`, `DoubleMLAPO::confint (apo.mbt:218)`, `DoubleMLAPO::predictions_g (apo.mbt:229)`, `DoubleMLAPO::predictions_m (apo.mbt:240)`, `indicator_level (apo.mbt:251)`, `cross_fit_apo (apo.mbt:275)`, `DoubleMLAPO::fit (apo.mbt:337)`, `DoubleMLAPO::fit_cluster (apo.mbt:549)`, `DoubleMLAPO::sandwich_se (apo.mbt:766)`, `DoubleMLAPO::cluster_sandwich_se (apo.mbt:799)`, `DoubleMLAPO::bias_corrected_coef (apo.mbt:858)`, `DoubleMLAPO::bootstrap (apo.mbt:895)`, `DoubleMLAPO::tune (apo.mbt:968)`, `DoubleMLAPOS::tune (apo.mbt:1024)`, `DoubleMLAPO::sensitivity_nu2_elements (apo.mbt:1094)`, `DoubleMLAPO::sensitivity_analysis (apo.mbt:1127)`, `DoubleMLAPO::sensitivity_analysis_cluster (apo.mbt:1157)`, `DoubleMLAPOS::new (apo.mbt:1282)`, `DoubleMLAPOS::fit (apo.mbt:1379)`, `DoubleMLAPOS::coefs (apo.mbt:1693)`, `DoubleMLAPOS::ses (apo.mbt:1704)`, `DoubleMLAPOS::psi_b_row_at (apo.mbt:1808)`, `DoubleMLAPOS::psi_a_row_at (apo.mbt:1838)`, `DoubleMLAPOS::m_inv_1x1_at (apo.mbt:1868)`, `DoubleMLAPOS::sandwich_se_at (apo.mbt:1919)`, `DoubleMLAPOS::cluster_sandwich_se_at (apo.mbt:1965)`, `DoubleMLAPOS::bias_corrected_coef_at (apo.mbt:2019)`, `DoubleMLAPOS::bootstrap (apo.mbt:2045)`, `DoubleMLAPOS::confint (apo.mbt:2094)`, `DoubleMLAPOS::boot_t_stats (apo.mbt:2148)`, `DoubleMLAPOS::causal_contrast (apo.mbt:2200)`, `DoubleMLAPOS::sensitivity_analysis (apo.mbt:2266)`, `DoubleMLAPOS::sensitivity_analysis_cluster (apo.mbt:2314)`, `DoubleMLDIDData::new (did.mbt:31)`, `DoubleMLDID::new (did.mbt:252)`, `DoubleMLDID::coef (did.mbt:345)`, `DoubleMLDID::se (did.mbt:356)`, `DoubleMLDID::confint (did.mbt:369)`, `cross_fit_did (did.mbt:433)`, `DoubleMLDID::fit (did.mbt:483)`, `DoubleMLDID::bootstrap (did.mbt:793)`, `DoubleMLDID::sensitivity_nu2_elements (did.mbt:873)`, `DoubleMLDID::sensitivity_analysis (did.mbt:940)`, `DoubleMLDID::sensitivity_analysis_cluster (did.mbt:975)`, `DoubleMLDID::sandwich_se (did.mbt:1027)`, `DoubleMLDID::cluster_sandwich_se (did.mbt:1057)`, `DoubleMLDID::bias_corrected_coef (did.mbt:1114)`, `DoubleMLDID::tune (did.mbt:1196)`, `GBLearner::fit_weighted (gbl.mbt:125)`, `predict (gbl.mbt:249)`, `DoubleMLIRM::new (irm.mbt:109)`, `DoubleMLIRM::coef (irm.mbt:184)`, `DoubleMLIRM::se (irm.mbt:195)`, `DoubleMLIRM::confint (irm.mbt:209)`, `filter_indices (irm.mbt:314)`, `clip_vec (irm.mbt:327)`, `cross_fit_irm (irm.mbt:352)`, `DoubleMLIRM::fit (irm.mbt:462)`, `DoubleMLIRM::fit_cluster (irm.mbt:730)`, `DoubleMLIRM::bootstrap (irm.mbt:935)`, `DoubleMLIRM::tune (irm.mbt:1014)`, `DoubleMLIRM::sensitivity_nu2_elements (irm.mbt:1089)`, `DoubleMLIRM::sensitivity_analysis (irm.mbt:1116)`, `DoubleMLIRM::sensitivity_analysis_cluster (irm.mbt:1154)`, `DoubleMLIRM::sandwich_se (irm.mbt:1197)`, `DoubleMLIRM::cluster_sandwich_se (irm.mbt:1238)`, `DoubleMLIRM::bias_corrected_coef (irm.mbt:1296)`, `silverman_bandwidth (kde.mbt:14)`, `sample_sd (kde.mbt:32)`, `percentile_sorted (kde.mbt:65)`, `gaussian_kde (kde.mbt:88)`, `gaussian_kde_weighted (kde.mbt:125)`, `DoubleMLLPQData::new (lpq.mbt:14)`, `lpq_score (lpq.mbt:37)`, `lpq_score_ipw (lpq.mbt:68)`, `DoubleMLLPQ::new (lpq.mbt:178)`, `DoubleMLLPQ::fit (lpq.mbt:236)`, `DoubleMLLPQ::bootstrap (lpq.mbt:536)`, `DoubleMLLPQ::sensitivity_analysis (lpq.mbt:580)`, `DoubleMLLPQ::sensitivity_analysis_cluster (lpq.mbt:608)`, `DoubleMLLPQ::confint (lpq.mbt:655)`, `DoubleMLLPQ::coef (lpq.mbt:677)`, `DoubleMLLPQ::se (lpq.mbt:688)`, `DoubleMLLPQ::predictions_g0 (lpq.mbt:701)`, `DoubleMLLPQ::predictions_g1 (lpq.mbt:714)`, `DoubleMLLPQ::predictions_m (lpq.mbt:727)`, `DoubleMLLPQ::m_inv_1x1 (lpq.mbt:838)`, `DoubleMLLPQ::sandwich_se (lpq.mbt:872)`, `DoubleMLLPQ::cluster_sandwich_se (lpq.mbt:911)`, `DoubleMLLPQ::bias_corrected_coef (lpq.mbt:956)`, `DoubleMLPLR::new (plr.mbt:98)`, `DoubleMLPLR::coef (plr.mbt:158)`, `DoubleMLPLR::se (plr.mbt:171)`, `DoubleMLPLR::confint (plr.mbt:187)`, `plr_score_elements (plr.mbt:348)`, `DoubleMLPLR::fit (plr.mbt:414)`, `DoubleMLPLR::fit_cluster (plr.mbt:673)`, `DoubleMLPLR::bootstrap (plr.mbt:976)`, `DoubleMLPLR::sensitivity_analysis (plr.mbt:1086)`, `DoubleMLPLR::sensitivity_analysis_cluster (plr.mbt:1129)`, `DoubleMLPLR::sandwich_se (plr.mbt:1180)`, `DoubleMLPLR::cluster_sandwich_se (plr.mbt:1215)`, `DoubleMLPLR::bias_corrected_coef (plr.mbt:1272)`, `DoubleMLRDDData::new (rdd.mbt:15)`, `DoubleMLRDD::new (rdd.mbt:160)`, `rdd_design (rdd.mbt:354)`, `weighted_xtx_transpose (rdd.mbt:405)`, `rdd_side (rdd.mbt:460)`, `DoubleMLRDD::fit (rdd.mbt:663)`, `DoubleMLRDD::coef (rdd.mbt:1001)`, `DoubleMLRDD::se (rdd.mbt:1012)`, `DoubleMLRDD::confint (rdd.mbt:1023)`, `DoubleMLRDD::leverage (rdd.mbt:1194)`, `rdd_hac_require_df (rdd.mbt:1261)`, `DoubleMLRDD::hac_se (rdd.mbt:1321)`, `DoubleMLRDD::cluster_hac_se (rdd.mbt:1462)`, `DoubleMLRDD::sensitivity_analysis (rdd.mbt:1556)`, `DoubleMLRDD::sensitivity_analysis_cluster (rdd.mbt:1593)`, `DoubleMLRDD::bootstrap (rdd.mbt:1720)`, `DoubleMLRDD::tune (rdd.mbt:1831)`, `DoubleMLRDD::bias (rdd.mbt:2089)`, `DoubleMLRDD::tau_bc (rdd.mbt:2228)`, `DoubleMLRDD::tau_bc_collapsed (rdd.mbt:2290)`, `DoubleMLRDD::tau_bc_se (rdd.mbt:2343)`, `DoubleMLRDD::bandwidth_mse (rdd.mbt:2414)`, `DoubleMLRDD::bandwidth_variance_term (rdd.mbt:2487)`, `rdd_pilot_stage (rdd.mbt:2580)`, `rdd_nn_matched_sigma4 (rdd.mbt:2658)`, `nn_residual (rdd.mbt:2806)`, `rdd_rb_side (rdd.mbt:2982)`, `DoubleMLRDD::tau_bc_se_rb (rdd.mbt:3199)`, `bootstrap_indices (rfl.mbt:150)`, `cart_fit (rfl.mbt:202)`, `cart_leaf_value (rfl.mbt:495)`, `sort_indices_by_feature (rfl.mbt:555)`, `RFLearner::fit_weighted (rfl.mbt:610)`, `predict (rfl.mbt:677)`, `DoubleMLSSMData::new (ssm.mbt:18)`, `DoubleMLSSM::new (ssm.mbt:152)`, `DoubleMLSSM::coef (ssm.mbt:286)`, `DoubleMLSSM::se (ssm.mbt:297)`, `DoubleMLSSM::confint (ssm.mbt:308)`, `DoubleMLSSM::bootstrap (ssm.mbt:356)`, `DoubleMLSSM::tune (ssm.mbt:438)`, `DoubleMLSSM::psi_a (ssm.mbt:469)`, `DoubleMLSSM::psi_b (ssm.mbt:480)`, `DoubleMLSSM::sensitivity_analysis (ssm.mbt:498)`, `DoubleMLSSM::sensitivity_analysis_cluster (ssm.mbt:526)`, `augment_one_col (ssm.mbt:553)`, `filter_two_values (ssm.mbt:570)`, `cross_fit_ssm (ssm.mbt:600)`, `DoubleMLSSM::fit (ssm.mbt:692)`, `DoubleMLSSM::sandwich_se (ssm.mbt:957)`, `DoubleMLSSM::cluster_sandwich_se (ssm.mbt:988)`, `DoubleMLSSM::bias_corrected_coef (ssm.mbt:1047)`, `DoubleMLCVAR::new (cvar.mbt:128)`, `DoubleMLCVAR::coef (cvar.mbt:280)`, `DoubleMLCVAR::se (cvar.mbt:292)`, `DoubleMLCVAR::confint (cvar.mbt:304)`, `DoubleMLCVAR::predictions_g (cvar.mbt:317)`, `DoubleMLCVAR::predictions_m (cvar.mbt:333)`, `DoubleMLCVAR::sensitivity_analysis (cvar.mbt:376)`, `DoubleMLCVAR::sensitivity_analysis_cluster (cvar.mbt:431)`, `stratified_half_split (cvar.mbt:465)`, `cvar_ipw_score (cvar.mbt:535)`, `solve_ipw_root (cvar.mbt:573)`, `cvar_inner_crossfit (cvar.mbt:668)`, `DoubleMLCVAR::fit (cvar.mbt:841)`, `DoubleMLCVAR::tune (cvar.mbt:1213)`, `DoubleMLCVAR::bootstrap (cvar.mbt:1265)`, `DoubleMLCVAR::sandwich_se (cvar.mbt:1328)`, `DoubleMLCVAR::cluster_sandwich_se (cvar.mbt:1356)`, `DoubleMLCVAR::bias_corrected_coef (cvar.mbt:1414)`, `DoubleMLData::new (data.mbt:42)`, `DoubleMLIIVMData::new (iivm.mbt:18)`, `DoubleMLIIVM::new (iivm.mbt:178)`, `DoubleMLIIVM::coef (iivm.mbt:292)`, `DoubleMLIIVM::se (iivm.mbt:303)`, `DoubleMLIIVM::confint (iivm.mbt:316)`, `filter_by_value (iivm.mbt:400)`, `cross_fit_iivm (iivm.mbt:434)`, `DoubleMLIIVM::fit (iivm.mbt:550)`, `DoubleMLIIVM::fit_cluster (iivm.mbt:817)`, `DoubleMLIIVM::bootstrap (iivm.mbt:1035)`, `DoubleMLIIVM::tune (iivm.mbt:1111)`, `DoubleMLIIVM::sensitivity_analysis (iivm.mbt:1156)`, `DoubleMLIIVM::sensitivity_analysis_cluster (iivm.mbt:1181)`, `DoubleMLIIVM::sandwich_se (iivm.mbt:1230)`, `DoubleMLIIVM::cluster_sandwich_se (iivm.mbt:1258)`, `DoubleMLIIVM::bias_corrected_coef (iivm.mbt:1315)`, `DoubleMLBinaryData::new (lplr.mbt:46)`, `prelim_beta_per_fold (lplr.mbt:76)`, `lplr_score_at (lplr.mbt:184)`, `newton_solve_score (lplr.mbt:236)`, `DoubleMLLPLR::new (lplr.mbt:354)`, `DoubleMLLPLR::coef (lplr.mbt:530)`, `DoubleMLLPLR::se (lplr.mbt:541)`, `DoubleMLLPLR::confint (lplr.mbt:552)`, `DoubleMLLPLR::predictions_t (lplr.mbt:565)`, `DoubleMLLPLR::predictions_m (lplr.mbt:578)`, `DoubleMLLPLR::predictions_a (lplr.mbt:593)`, `concat_d_x (lplr.mbt:608)`, `DoubleMLLPLR::fit (lplr.mbt:661)`, `DoubleMLLPLR::bootstrap (lplr.mbt:1452)`, `DoubleMLLPLR::tune (lplr.mbt:1535)`, `cross_fit_predict_inner (lplr.mbt:1618)`, `predict (lplr.mbt:1687)`, `DoubleMLLPLR::sensitivity_analysis (lplr.mbt:1750)`, `DoubleMLLPLR::sensitivity_analysis_cluster (lplr.mbt:1782)`, `DoubleMLLPLR::sandwich_se (lplr.mbt:1886)`, `DoubleMLLPLR::cluster_sandwich_se (lplr.mbt:1922)`, `DoubleMLLPLR::bias_corrected_coef (lplr.mbt:1968)`, `DoubleMLPLIVData::new (pliv.mbt:23)`, `DoubleMLPLIV::new (pliv.mbt:155)`, `DoubleMLPLIV::coef (pliv.mbt:206)`, `DoubleMLPLIV::se (pliv.mbt:217)`, `DoubleMLPLIV::confint (pliv.mbt:230)`, `DoubleMLPLIV::fit (pliv.mbt:310)`, `DoubleMLPLIV::fit_cluster (pliv.mbt:539)`, `DoubleMLPLIV::bootstrap (pliv.mbt:733)`, `DoubleMLPLIV::tune (pliv.mbt:811)`, `DoubleMLPLIV::sensitivity_analysis (pliv.mbt:875)`, `DoubleMLPLIV::sensitivity_analysis_cluster (pliv.mbt:897)`, `DoubleMLPLIV::sandwich_se (pliv.mbt:943)`, `DoubleMLPLIV::cluster_sandwich_se (pliv.mbt:971)`, `DoubleMLPLIV::bias_corrected_coef (pliv.mbt:1028)`, `DoubleMLPanelData::new (plpr.mbt:51)`, `sort_rows_by_id_time (plpr.mbt:95)`, `unit_means (plpr.mbt:116)`, `est_coef_cluster (plpr.mbt:198)`, `var_est_cluster (plpr.mbt:252)`, `transform_panel (plpr.mbt:319)`, `DoubleMLPLPR::new (plpr.mbt:554)`, `DoubleMLPLPR::coef (plpr.mbt:655)`, `DoubleMLPLPR::se (plpr.mbt:666)`, `DoubleMLPLPR::confint (plpr.mbt:677)`, `DoubleMLPLPR::predictions_l (plpr.mbt:690)`, `DoubleMLPLPR::predictions_m (plpr.mbt:703)`, `DoubleMLPLPR::sensitivity_analysis (plpr.mbt:763)`, `DoubleMLPLPR::fit (plpr.mbt:801)`, `DoubleMLPLPR::bootstrap (plpr.mbt:1181)`, `DoubleMLPLPR::tune (plpr.mbt:1277)`, `DoubleMLPLPR::sensitivity_analysis_cluster (plpr.mbt:1330)`, `DoubleMLPLPR::sandwich_se (plpr.mbt:1401)`, `DoubleMLPLPR::cluster_sandwich_se (plpr.mbt:1437)`, `DoubleMLPLPR::bias_corrected_coef (plpr.mbt:1495)`, `tune_score_outcome (tune.mbt:175)`, `tune_argmin (tune.mbt:215)`, `tune_score_grid (tune.mbt:278)`, `DoubleMLPLR::tune (tune.mbt:352)`, `GBClassifier::fit_weighted (gbclf.mbt:163)`, `predict (gbclf.mbt:302)`, `kahan_sum (kahan.mbt:58)`, `Fold::new (kfold.mbt:225)`, `check_sample_splitting (kfold.mbt:288)`, `kfold_stratified (kfold.mbt:346)`, `kfold (kfold.mbt:439)`, `slice_matrix_rows (kfold.mbt:487)`, `slice_vector (kfold.mbt:501)`, `expand_unit_folds_to_rows (kfold.mbt:536)`, `build_row_unit_map (kfold.mbt:584)`, `cluster_causal_param_and_se (kfold.mbt:640)`, `cross_fit_predict (kfold.mbt:675)`, `double_cross_fit_predict (kfold.mbt:731)`, `RFClassifier::fit_weighted (rfclf.mbt:148)`, `predict (rfclf.mbt:212)`, `DoubleMLDIDCSData::new (did_cs.mbt:37)`, `discover_groups_times (did_cs.mbt:85)`, `DoubleMLDIDCS::new (did_cs.mbt:322)`, `DoubleMLDIDCS::coef_at (did_cs.mbt:446)`, `DoubleMLDIDCS::se_at (did_cs.mbt:491)`, `DoubleMLDIDCS::group_at (did_cs.mbt:774)`, `DoubleMLDIDCS::period_at (did_cs.mbt:789)`, `DoubleMLDIDCS::cell_flat_at (did_cs.mbt:941)`, `DoubleMLDIDCS::cell_psi_a_row_at (did_cs.mbt:969)`, `DoubleMLDIDCS::cell_psi_b_row_at (did_cs.mbt:995)`, `DoubleMLDIDCS::m_inv_1x1_at (did_cs.mbt:1030)`, `DoubleMLDIDCS::sandwich_se_at (did_cs.mbt:1092)`, `DoubleMLDIDCS::cluster_sandwich_se_at (did_cs.mbt:1161)`, `DoubleMLDIDCS::fit (did_cs.mbt:1244)`, `DoubleMLDIDCS::bootstrap (did_cs.mbt:1871)`, `DoubleMLDIDCS::sensitivity_analysis (did_cs.mbt:1953)`, `DoubleMLDIDCS::confint (did_cs.mbt:1999)`, `DoubleMLDIDCS::sensitivity_analysis_cluster (did_cs.mbt:2071)`, `DoubleMLDIDCS::tune (did_cs.mbt:2201)`, `cholesky (linalg.mbt:12)`, `solve_spd (linalg.mbt:74)`, `add_ridge (linalg.mbt:120)`, `inv_spd (linalg.mbt:141)`, `LinearRegression::coefficients (linear.mbt:46)`, `LinearRegression::fit (linear.mbt:96)`, `LinearRegression::xtwx_inv_diag (linear.mbt:134)`, `LinearRegression::covariance_diagonal (linear.mbt:163)`, `LinearRegression::fit_weighted (linear.mbt:197)`, `LinearRegression::predict (linear.mbt:257)`, `LinearRegression::sandwich_se_weighted (linear.mbt:287)`, `LinearRegression::sandwich_se (linear.mbt:350)`, `predict (linear.mbt:438)`, `Matrix::zeros (matrix.mbt:27)`, `Matrix::ones (matrix.mbt:43)`, `Matrix::from_array (matrix.mbt:61)`, `Matrix::copy (matrix.mbt:112)`, `Matrix::from_rows (matrix.mbt:136)`, `matmul (matrix.mbt:162)`, `matvec (matrix.mbt:194)`, `matvec_t (matrix.mbt:219)`, `dot (matrix.mbt:247)`, `make_irm_data (dgp_irm.mbt:45)`, `make_ssm_data (dgp_ssm.mbt:42)`, `predict (learner.mbt:83)`, `predict (learner.mbt:132)`, `gather_rows (learner.mbt:350)`, `cross_fit_predict_conditional_dispatch (learner.mbt:383)`, `var_est (var_est.mbt:24)`, `var_est_with_jacobian (var_est.mbt:76)`, `count_eq (apo_test.mbt:22)`, `make_iivm_data (dgp_iivm.mbt:44)`, `make_lplr_LZZ2020 (dgp_lplr.mbt:41)`, `make_pliv_CHS2015 (dgp_pliv.mbt:32)`, `make_pliv_data (dgp_pliv.mbt:146)`, `make_plpr_CP2025 (dgp_plpr.mbt:46)`, `LogisticRegression::coefficients (logistic.mbt:31)`, `LogisticRegression::fit (logistic.mbt:105)`, `LogisticRegression::predict (logistic.mbt:218)`, `LogisticRegression::predict_class (logistic.mbt:251)`, `argsort_asc (p_adjust.mbt:91)`, `romano_wolf_p_adjust (p_adjust.mbt:128)`, `holm_bonferroni_p_adjust (p_adjust.mbt:231)`, `bonferroni_p_adjust (p_adjust.mbt:270)`, `bh_fdr_p_adjust (p_adjust.mbt:303)`, `by_fdr_p_adjust (p_adjust.mbt:347)`, `bh_step_up_sorted (p_adjust.mbt:404)`, `tsbh_p_adjust (p_adjust.mbt:500)`, `storey_m0_hat (p_adjust.mbt:559)`, `tsby_p_adjust (p_adjust.mbt:625)`, `array_min (quantile.mbt:7)`, `array_max (quantile.mbt:26)`, `outcome_indicator (quantile.mbt:40)`, `cross_fit_conditional (quantile.mbt:77)`, `pq_score_ipw (quantile.mbt:116)`, `pq_score_orthogonal (quantile.mbt:156)`, `fit_propensity (quantile.mbt:191)`, `solve_pq (quantile.mbt:236)`, `DoubleMLPQ::new (quantile.mbt:479)`, `DoubleMLPQ::fit (quantile.mbt:536)`, `DoubleMLPQ::fit_cluster (quantile.mbt:759)`, `DoubleMLPQ::coef (quantile.mbt:913)`, `DoubleMLPQ::se (quantile.mbt:924)`, `DoubleMLPQ::confint (quantile.mbt:976)`, `DoubleMLPQ::bootstrap (quantile.mbt:1006)`, `DoubleMLPQ::sensitivity_analysis (quantile.mbt:1050)`, `DoubleMLPQ::sensitivity_analysis_cluster (quantile.mbt:1072)`, `DoubleMLPQ::m_inv_1x1 (quantile.mbt:1176)`, `DoubleMLPQ::sandwich_se (quantile.mbt:1217)`, `DoubleMLPQ::cluster_sandwich_se (quantile.mbt:1258)`, `DoubleMLPQ::bias_corrected_coef (quantile.mbt:1303)`, `DoubleMLPQ::tune (quantile.mbt:1342)`, `DoubleMLQTE::fit (quantile.mbt:1575)`, `DoubleMLQTE::fit_cluster (quantile.mbt:1848)`, `DoubleMLQTE::confint (quantile.mbt:2075)`, `DoubleMLQTE::bootstrap (quantile.mbt:2137)`, `DoubleMLQTE::sensitivity_analysis (quantile.mbt:2215)`, `DoubleMLQTE::sensitivity_analysis_cluster (quantile.mbt:2271)`, `DoubleMLQTE::m_inv_1x1_at (quantile.mbt:2442)`, `DoubleMLQTE::psi_row (quantile.mbt:2470)`, `DoubleMLQTE::sandwich_se_at (quantile.mbt:2536)`, `DoubleMLQTE::cluster_sandwich_se_at (quantile.mbt:2574)`, `DoubleMLQTE::bias_corrected_coef_at (quantile.mbt:2628)`, `DoubleMLQTE::joint_covariance (quantile.mbt:2740)`, `DoubleMLQTE::cluster_joint_covariance (quantile.mbt:2814)`, `DoubleMLQTE::tune (quantile.mbt:2901)`, `psi_at (sandwich.mbt:215)`, `sandwich_variance_hc0 (sandwich.mbt:273)`, `sandwich_variance_hc1 (sandwich.mbt:317)`, `sandwich_variance_hc2 (sandwich.mbt:366)`, `sandwich_variance_hc3 (sandwich.mbt:416)`, `cluster_sandwich_variance (sandwich.mbt:534)`, `bias_corrected_theta (sandwich.mbt:646)`, `did_bootstrap_t_stat (bootstrap.mbt:70)`, `DoubleMLDIDMulti::new (did_multi.mbt:83)`, `expand_gt_keyword (did_multi.mbt:211)`, `DoubleMLDIDMulti::coef_at_idx (did_multi.mbt:305)`, `DoubleMLDIDMulti::se_at_idx (did_multi.mbt:337)`, `did_multi_inner_cell_at_idx (did_multi.mbt:381)`, `DoubleMLDIDMulti::sandwich_se_at_idx (did_multi.mbt:459)`, `DoubleMLDIDMulti::cluster_sandwich_se_at_idx (did_multi.mbt:515)`, `DoubleMLDIDMulti::bias_corrected_coef_at_idx (did_multi.mbt:560)`, `DoubleMLDIDMulti::tune (did_multi.mbt:682)`, `DoubleMLDIDMulti::bootstrap (did_multi.mbt:732)`, `DoubleMLDIDMulti::t_stats (did_multi.mbt:826)`, `DoubleMLDIDMulti::p_values (did_multi.mbt:856)`, `DoubleMLDIDMulti::p_adjust (did_multi.mbt:942)`, `DoubleMLDIDMulti::confint (did_multi.mbt:1029)`, `draw_bootstrap_weights (did_multi.mbt:1126)`, `DoubleMLDIDMulti::aggregate_group (did_multi.mbt:1175)`, `DoubleMLDIDMulti::aggregate_time (did_multi.mbt:1196)`, `DoubleMLDIDMulti::aggregate_event (did_multi.mbt:1217)`, `DoubleMLDIDMulti::sensitivity_analysis (did_multi.mbt:1263)`, `DoubleMLDIDMulti::sensitivity_analysis_cluster (did_multi.mbt:1333)`, `build_lzz2020_dgp (lplr_test.mbt:21)`, `build_panel_dgp (plpr_test.mbt:12)`, `aggregate_coef_se (aggregator.mbt:33)`, `DoubleMLBLP::new (blp_policy.mbt:68)`, `DoubleMLBLP::fit (blp_policy.mbt:106)`, `DoubleMLBLP::coef (blp_policy.mbt:356)`, `DoubleMLBLP::se (blp_policy.mbt:367)`, `DoubleMLBLP::n_obs (blp_policy.mbt:379)`, `DoubleMLBLP::bootstrap (blp_policy.mbt:409)`, `DoubleMLBLP::rss (blp_policy.mbt:462)`, `DoubleMLBLP::sensitivity_analysis (blp_policy.mbt:498)`, `DoubleMLBLP::sensitivity_analysis_cluster (blp_policy.mbt:564)`, `DoubleMLBLP::var_y (blp_policy.mbt:620)`, `DoubleMLBLP::orth_signal (blp_policy.mbt:635)`, `DoubleMLBLP::basis (blp_policy.mbt:650)`, `DoubleMLBLP::predictions (blp_policy.mbt:670)`, `DoubleMLBLP::confint_joint (blp_policy.mbt:721)`, `DoubleMLBLP::blp_hat_diagonal (blp_policy.mbt:922)`, `DoubleMLBLP::leverage (blp_policy.mbt:958)`, `blp_hac_require_df (blp_policy.mbt:986)`, `DoubleMLBLP::hac_se (blp_policy.mbt:1032)`, `DoubleMLBLP::cluster_hac_se (blp_policy.mbt:1175)`, `policy_tree_build (blp_policy.mbt:1276)`, `DoubleMLPolicyTree::new (blp_policy.mbt:1585)`, `policy_tree_ints_to_doubles (blp_policy.mbt:1707)`, `policy_tree_ints_from_doubles (blp_policy.mbt:1721)`, `policy_tree_cache_decode (blp_policy.mbt:1782)`, `policy_tree_honest_leaf_se (blp_policy.mbt:1840)`, `DoubleMLPolicyTree::fit (blp_policy.mbt:1870)`, `DoubleMLPolicyTree::set_min_leaf_n (blp_policy.mbt:2227)`, `DoubleMLPolicyTree::predict (blp_policy.mbt:2289)`, `DoubleMLPolicyTree::split_feature (blp_policy.mbt:2307)`, `DoubleMLPolicyTree::split_value (blp_policy.mbt:2318)`, `DoubleMLPolicyTree::leaf_se (blp_policy.mbt:2408)`, `DoubleMLPolicyTree::leaf_se_reliable (blp_policy.mbt:2438)`, `DoubleMLPolicyTree::unreliable_leaves (blp_policy.mbt:2459)`, `DoubleMLPolicyTree::smallest_leaf_count (blp_policy.mbt:2483)`, `DoubleMLPolicyTree::policy_value (blp_policy.mbt:2537)`, `DoubleMLPolicyTree::policy_value_se (blp_policy.mbt:2605)`, `DoubleMLPolicyTree::leaf_influence (blp_policy.mbt:2668)`, `DoubleMLPolicyTree::leaf_psi_a (blp_policy.mbt:2709)`, `DoubleMLPolicyTree::sensitivity_analysis (blp_policy.mbt:2785)`, `DoubleMLDIDBinaryData::new (did_binary.mbt:30)`, `preprocess_did_binary (did_binary.mbt:111)`, `DoubleMLDIDBinary::new (did_binary.mbt:355)`, `DoubleMLDIDBinary::coef (did_binary.mbt:515)`, `DoubleMLDIDBinary::se (did_binary.mbt:527)`, `DoubleMLDIDBinary::confint (did_binary.mbt:541)`, `DoubleMLDIDBinary::predictions_m (did_binary.mbt:558)`, `DoubleMLDIDBinary::predictions_g0 (did_binary.mbt:572)`, `DoubleMLDIDBinary::predictions_g1 (did_binary.mbt:586)`, `DoubleMLDIDBinary::sandwich_se (did_binary.mbt:655)`, `DoubleMLDIDBinary::cluster_sandwich_se (did_binary.mbt:681)`, `DoubleMLDIDBinary::bias_corrected_coef (did_binary.mbt:703)`, `DoubleMLDIDBinary::psi_a_long (did_binary.mbt:724)`, `DoubleMLDIDBinary::psi_b_long (did_binary.mbt:744)`, `DoubleMLDIDBinary::inner_psi_a (did_binary.mbt:767)`, `DoubleMLDIDBinary::inner_psi_b (did_binary.mbt:782)`, `DoubleMLDIDBinary::fit (did_binary.mbt:806)`, `DoubleMLDIDBinary::bootstrap (did_binary.mbt:951)`, `DoubleMLDIDBinary::sensitivity_analysis (did_binary.mbt:980)`, `DoubleMLDIDBinary::sensitivity_analysis_cluster (did_binary.mbt:1000)`, `DoubleMLDIDBinary::tune (did_binary.mbt:1080)`, `stratified_kfold (resampling.mbt:19)`, `repeated_kfold (resampling.mbt:130)`, `matrix_predict (vectorized.mbt:50)`, `vector_subtract (vectorized.mbt:77)`, `vector_add (vectorized.mbt:96)`, `vector_scale (vectorized.mbt:115)`, `vector_multiply (vectorized.mbt:135)`, `vector_divide (vectorized.mbt:165)`, `reg_fit_means (regularized.mbt:119)`, `reg_mean_one_weights (regularized.mbt:152)`, `enet_coordinate_descent (regularized.mbt:200)`, `Ridge::coefficients (regularized.mbt:381)`, `Ridge::intercept (regularized.mbt:393)`, `Ridge::fit_weighted (regularized.mbt:421)`, `Ridge::predict (regularized.mbt:479)`, `predict (regularized.mbt:508)`, `Lasso::coefficients (regularized.mbt:576)`, `Lasso::intercept (regularized.mbt:588)`, `Lasso::fit_weighted (regularized.mbt:612)`, `Lasso::predict (regularized.mbt:650)`, `predict (regularized.mbt:677)`, `ElasticNet::coefficients (regularized.mbt:749)`, `ElasticNet::intercept (regularized.mbt:761)`, `ElasticNet::fit_weighted (regularized.mbt:784)`, `ElasticNet::predict (regularized.mbt:828)`, `predict (regularized.mbt:855)`, `enet_objective (regularized.mbt:879)`, `irm_style_sensitivity (sensitivity.mbt:31)`, `irm_style_sensitivity_from_elements (sensitivity.mbt:78)`, `sensitivity_from_variance_baselines (sensitivity.mbt:149)`, `irm_style_sensitivity_cluster_from_elements (sensitivity.mbt:233)`, `irm_style_sensitivity_cluster (sensitivity.mbt:319)`, `empirical_quantile (sensitivity.mbt:405)`, `irm_style_sensitivity_cluster_multi (sensitivity.mbt:451)`, `single_psi_sensitivity (sensitivity.mbt:492)`, `compute_sensitivity_bias (sensitivity.mbt:569)`, `gain_statistics (sensitivity.mbt:692)`, `GainStatsSource::new (sensitivity.mbt:862)`, `GainStatsSource::from_blp (sensitivity.mbt:908)`, `GainStatsSource::from_blp_cv (sensitivity.mbt:977)`, `GainStatsSource::from_blp_cv_repeated (sensitivity.mbt:1097)`, `GainStatsSource::from_blp_hc0 (sensitivity.mbt:1223)`, `median_sorted (sensitivity.mbt:1345)`, `joint_sensitivity (sensitivity.mbt:1519)`, `make_apo_data (v063_wbtest.mbt:16)`, `build_irm_tune_data (v065_wbtest.mbt:67)`, `build_dgp_data (v066_wbtest.mbt:21)`, `PSProcessorConfig::new (ps_processor.mbt:38)`, `PSProcessor::adjust_ps (ps_processor.mbt:248)`, `folds_to_cv_partition (ps_processor.mbt:331)`, `pava (ps_processor.mbt:440)`, `pool_tied_x (ps_processor.mbt:541)`, `fit_isotonic (ps_processor.mbt:581)`, `predict_isotonic (ps_processor.mbt:654)`, `isotonic_calibrate_cv (ps_processor.mbt:748)`, `normalize_ipw (ps_processor.mbt:910)`, `cs_bin_panel_subset (did_cs_binary.mbt:97)`, `cs_bin_crossfit_nuisance (did_cs_binary.mbt:219)`, `fit_cs_bin_g (did_cs_binary.mbt:391)`, `cs_bin_score_obs (did_cs_binary.mbt:441)`, `DoubleMLDIDCSBinary::new (did_cs_binary.mbt:718)`, `DoubleMLDIDCSBinary::coef (did_cs_binary.mbt:807)`, `DoubleMLDIDCSBinary::se (did_cs_binary.mbt:819)`, `DoubleMLDIDCSBinary::confint (did_cs_binary.mbt:832)`, `DoubleMLDIDCSBinary::predictions_g_d0_t0 (did_cs_binary.mbt:939)`, `DoubleMLDIDCSBinary::predictions_g_d0_t1 (did_cs_binary.mbt:954)`, `DoubleMLDIDCSBinary::predictions_g_d1_t0 (did_cs_binary.mbt:969)`, `DoubleMLDIDCSBinary::predictions_g_d1_t1 (did_cs_binary.mbt:984)`, `DoubleMLDIDCSBinary::predictions_m (did_cs_binary.mbt:1000)`, `DoubleMLDIDCSBinary::psi_a (did_cs_binary.mbt:1015)`, `DoubleMLDIDCSBinary::psi_b (did_cs_binary.mbt:1028)`, `DoubleMLDIDCSBinary::bootstrap (did_cs_binary.mbt:1193)`, `DoubleMLDIDCSBinary::cs_bin_sensitivity_nu2_elements (did_cs_binary.mbt:1263)`, `DoubleMLDIDCSBinary::cs_bin_sensitivity_residuals (did_cs_binary.mbt:1382)`, `DoubleMLDIDCSBinary::sensitivity_analysis_cluster (did_cs_binary.mbt:1465)`, `DoubleMLDIDCSBinary::sandwich_se (did_cs_binary.mbt:1521)`, `DoubleMLDIDCSBinary::cluster_sandwich_se (did_cs_binary.mbt:1554)`, `DoubleMLDIDCSBinary::bias_corrected_coef (did_cs_binary.mbt:1612)`, `DoubleMLDIDCSBinary::tune (did_cs_binary.mbt:1704)`, `mean_at (logistic_test.mbt:23)`, `permute (logistic_test.mbt:39)`, `make_did_CS2021 (dgp_did_CS2021.mbt:47)`, `make_did_SZ2020 (dgp_did_SZ2020.mbt:23)`, `make_simple_rdd_dgp (dgp_simple_rdd.mbt:46)`, `make_plr_CCDDHNR2018 (dgp_plr_CCDDHNR.mbt:49)`, `make_plr_turrell2018 (dgp_plr_turrell.mbt:24)`, `aggregate_group (did_aggregation.mbt:41)`, `aggregate_time (did_aggregation.mbt:107)`, `aggregate_event (did_aggregation.mbt:168)`, `generic_bootstrap_t_stat (bootstrap_helper.mbt:47)`, `generic_bootstrap_single_psi (bootstrap_helper.mbt:104)`, `generic_bootstrap_ols_per_coef (bootstrap_helper.mbt:165)`, `make_irm_discrete_treatments (dgp_irm_discrete.mbt:28)`, `make_pliv_multiway_cluster (dgp_pliv_cluster.mbt:39)`, `v085_int_array_eq (expand_v085_test.mbt:77)`, `v085_dbl_array_close (expand_v085_test.mbt:94)`, `expand_v086_psi (expand_v086_test.mbt:72)`, `expand_v086_ref_hc0 (expand_v086_test.mbt:96)`, `expand_v087_psi (expand_v087_test.mbt:99)`, `expand_v087_ref_hc0 (expand_v087_test.mbt:133)`, `expand_v087_ref_leverage (expand_v087_test.mbt:166)`, `expand_v087_ssm_data (expand_v087_test.mbt:207)`, `expand_v087_cs_binary_data (expand_v087_test.mbt:260)`, `expand_v088_input_a (expand_v088_test.mbt:74)`, `expand_v089_psi (expand_v089_test.mbt:86)`, `expand_v089_ref_hc0 (expand_v089_test.mbt:111)`, `expand_v089_ref_leverage (expand_v089_test.mbt:137)`, `expand_v089_ref_cluster (expand_v089_test.mbt:171)`, `expand_v089_did_binary_data (expand_v089_test.mbt:222)`, `expand_v089_apo_data (expand_v089_test.mbt:273)`, `expand_v090_data (expand_v090_test.mbt:85)`, `expand_v091_data (expand_v091_test.mbt:92)`, `expand_v091_iivm_data (expand_v091_test.mbt:119)`, `expand_v091_cluster_ids (expand_v091_test.mbt:166)`, `expand_v091_old_accumulator (expand_v091_test.mbt:183)`, `expand_v092_lplr_data (expand_v092_test.mbt:74)`, `expand_v092_cluster_ids (expand_v092_test.mbt:135)`, `expand_v093_lpq_data (expand_v093_test.mbt:83)`, `expand_v093_cluster_ids (expand_v093_test.mbt:132)`, `expand_v093_lpq_data_scaled (expand_v093_test.mbt:381)`, `expand_v094_pq_data_scaled (expand_v094_test.mbt:82)`, `expand_v094_cluster_ids (expand_v094_test.mbt:126)`, `expand_v095_qte_data (expand_v095_test.mbt:105)`, `expand_v095_row (expand_v095_test.mbt:159)`, `expand_v095_cluster_ids (expand_v095_test.mbt:170)`, `expand_v095_qte_data_wide (expand_v095_test.mbt:928)`, `v096_dgp (expand_v096_test.mbt:85)`, `v096_dgp_lopsided (expand_v096_test.mbt:124)`, `v096_side_wls (expand_v096_test.mbt:166)`, `v096_meat (expand_v096_test.mbt:246)`, `v096_meat_leverage (expand_v096_test.mbt:262)`, `v097_dgp (expand_v097_test.mbt:28)`, `v097_dgp_constant_leverage (expand_v097_test.mbt:50)`, `v097_reference (expand_v097_test.mbt:79)`, `v097_xa (expand_v097_test.mbt:147)`, `v097_hc_se (expand_v097_test.mbt:160)`, `v098_dbl_array_eq_nan_aware (expand_v098_test.mbt:121)`, `v098_dgp (expand_v098_test.mbt:172)`, `v098_int_array_eq (expand_v098_test.mbt:457)`, `v098_leaf_means_match_raw (expand_v098_test.mbt:474)`, `v099_dgp (expand_v099_test.mbt:61)`, `v099_identical (expand_v099_test.mbt:84)`, `expand_v101_qte_data (expand_v101_test.mbt:53)`, `expand_v101_cluster_ids (expand_v101_test.mbt:86)`, `expand_v101_row (expand_v101_test.mbt:99)`, `v106_build_panel (expand_v106_test.mbt:52)`, `v106_singletons (expand_v106_test.mbt:92)`, `v107_ssm_dgp (expand_v107_test.mbt:26)`, `v108_dgp (expand_v108_test.mbt:51)`, `v109_plr_data (expand_v109_test.mbt:44)`, `v110_rdd_data (expand_v110_test.mbt:45)`, `v115_rdd_data (expand_v115_test.mbt:76)`, `v115_exact_quadratic (expand_v115_test.mbt:335)`, `v116_lcg (expand_v116_test.mbt:57)`, `v116_assert_exact (expand_v116_test.mbt:134)`, `v117_threshold_data (expand_v117_test.mbt:39)`, `v117_xor_data (expand_v117_test.mbt:54)`, `v117_prob_dev (expand_v117_test.mbt:82)`, `v118_data (expand_v118_test.mbt:70)`, `v118_weights (expand_v118_test.mbt:84)`, `v118_mean (expand_v118_test.mbt:94)`, `v118_clf_data (expand_v118_test.mbt:114)`, `v120_max_abs_diff (expand_v120_test.mbt:54)`, `v120_means (expand_v120_test.mbt:87)`, `v120_expect (expand_v120_test.mbt:160)`, `v120_kfold_folds (expand_v120_test.mbt:6692)`, `v120_check_ridge (expand_v120_test.mbt:6717)`, `v120_check_enet (expand_v120_test.mbt:6749)`, `v121_max_abs_diff (expand_v121_test.mbt:50)`, `v121_expect (expand_v121_test.mbt:72)`, `v122_expect_bool (expand_v122_test.mbt:257)`, `v127_panel (expand_v127_test.mbt:40)`, `v127_raw (expand_v127_test.mbt:85)`, `v128_cs_data (expand_v128_test.mbt:31)`, `v128_xs_data (expand_v128_test.mbt:404)`, `v130_cs_data (expand_v130_test.mbt:36)`, `zz_gate_y_variant (expand_v130_test.mbt:485)`, `v1316_did_data (expand_v131_test.mbt:18)`, `v1317_data (expand_v131_test.mbt:177)`, `v1320_dgp (expand_v132_test.mbt:43)`, `v1330_data (expand_v133_test.mbt:37)`, `v1340_data (expand_v134_test.mbt:49)`, `v1350_data (expand_v135_test.mbt:42)`, `v1380_data (expand_v138_test.mbt:99)`, `v1390_data (expand_v139_test.mbt:78)`, `v1440_plr_fixture (expand_v144_test.mbt:22)`, `v1480_corr (expand_v148_test.mbt:57)`, `v1480_cell_fit (expand_v148_test.mbt:87)`, `v1510_dot (expand_v151_test.mbt:41)`, `v1510_center (expand_v151_test.mbt:50)`, `v1510_resid_after (expand_v151_test.mbt:79)`, `v1510_corr (expand_v151_test.mbt:250)`, `v1550_score_gate_dgp (expand_v155_test.mbt:36)`, `v1590_data (expand_v159_test.mbt:131)`, `build_clustered_dgp (plr_cluster_test.mbt:10)`, `build_row_dgp (plr_cluster_test.mbt:57)`, `rng_double2 (sensitivity_test.mbt:876)`, `make_did_cs_CS2021 (dgp_did_cs_CS2021.mbt:60)`, `DoubleMLDIDCrossSectionData::new (did_cross_section.mbt:35)`, `DoubleMLDIDCrossSection::new (did_cross_section.mbt:188)`, `DoubleMLDIDCrossSection::psi_a (did_cross_section.mbt:252)`, `DoubleMLDIDCrossSection::psi_b (did_cross_section.mbt:286)`, `DoubleMLDIDCrossSection::predictions_g_d0_t0 (did_cross_section.mbt:301)`, `DoubleMLDIDCrossSection::predictions_g_d0_t1 (did_cross_section.mbt:316)`, `DoubleMLDIDCrossSection::predictions_g_d1_t0 (did_cross_section.mbt:331)`, `DoubleMLDIDCrossSection::predictions_g_d1_t1 (did_cross_section.mbt:346)`, `DoubleMLDIDCrossSection::predictions_m (did_cross_section.mbt:363)`, `DoubleMLDIDCrossSection::coef (did_cross_section.mbt:377)`, `DoubleMLDIDCrossSection::se (did_cross_section.mbt:389)`, `DoubleMLDIDCrossSection::confint (did_cross_section.mbt:451)`, `crossfit_nuisance (did_cross_section.mbt:519)`, `fit_g_subset_predict (did_cross_section.mbt:630)`, `norm_ppf (did_cross_section.mbt:711)`, `compute_score (did_cross_section.mbt:738)`, `DoubleMLDIDCrossSection::tune (did_cross_section.mbt:1143)`, `DoubleMLDIDCrossSection::bootstrap (did_cross_section.mbt:1191)`, `DoubleMLDIDCrossSection::sensitivity_analysis (did_cross_section.mbt:1291)`, `DoubleMLDIDCrossSection::sensitivity_analysis_cluster (did_cross_section.mbt:1323)`, `DoubleMLDIDCrossSection::sandwich_se (did_cross_section.mbt:1400)`, `DoubleMLDIDCrossSection::cluster_sandwich_se (did_cross_section.mbt:1436)`, `DoubleMLDIDCrossSection::bias_corrected_coef (did_cross_section.mbt:1510)`, `build_iv_clustered_dgp (pliv_cluster_test.mbt:10)`, `make_irm_confounded_data (dgp_irm_confounded.mbt:34)`, `make_confounded_plr_data (dgp_plr_confounded.mbt:29)`, `plr_iv_test_dgp (plr_iv_type_wbtest.mbt:41)`, `make_simple_plr_data (bootstrap_v061_wbtest.mbt:19)`, `assert_bootstrap_t_stat_basic (bootstrap_v061_wbtest.mbt:42)`, `make_irm_heterogeneous_data (dgp_irm_heterogeneous.mbt:35)`, `expand_v100_psi_b_row (expand_v100_apos_test.mbt:124)`, `expand_v100_cluster_ids (expand_v100_apos_test.mbt:139)`, `expand_v100_square (expand_v100_apos_test.mbt:697)`, `expand_v100_didcs_cluster_ids (expand_v100_didcs_test.mbt:247)`, `expand_v100_didmulti_cluster_ids (expand_v100_didmulti_test.mbt:239)`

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
LunaFlow analyze riantr/moonbit_doubleML@latest --funnel
```

The findings tables above are bounded, so this report may not carry every finding. The ones it does not carry are in the `_findings.jsonl` sidecar beside this file -- one JSON object per finding, with the family, the severity, the function, the file, the line, the scope, the message, the method and the confidence. The sidecar holds EVERY finding the report rendered, so nothing is lost to the bound.

### 10.1 Which code the findings are about

A module's tree can hold a copy of somebody else's code: the toolchain writes a module's vendored dependencies into `.mooncakes`, `moon fetch` writes the modules it fetched into `.repos`, and a project may keep its own checked-in copy under `.ref` -- `riantr/moonbit_openssl` keeps `moonbitlang/core` there, and that directory carries its own `moon.mod`. A finding is the **project's** when its file is not under one of those directories, and a **dependency's** when it is. The rule is the FIRST segment of the path, so `md/digest.mbt` is the project's and `md/vendor/digest.mbt` is too.

| Scope | Findings |
| --- | ---: |
| project | 3528 |
| dependency | 0 |
| **total** | 3528 |

| Family | Project findings | Dependency findings | Total |
| --- | ---: | ---: | ---: |
| RANGE-VIOLATION | 1442 | 0 | 1442 |
| TAINT-ALLOC | 918 | 0 | 918 |
| INDEX-OOB | 711 | 0 | 711 |
| TAINT-INDEX | 236 | 0 | 236 |
| INTEGER-OVERFLOW | 164 | 0 | 164 |
| UNSUPPORTED | 21 | 0 | 21 |
| BUDGET-EXCEEDED | 20 | 0 | 20 |
| DIVISION-BY-ZERO | 14 | 0 | 14 |
| TAINT-INDEX-RANGE | 2 | 0 | 2 |

The counts are the DISTINCT findings -- a finding two layers both reported is one row, exactly as the sidecar has it -- and they are the whole set the tables above rendered, not a sample of it.
Full method description, comparison with Frama-C/TIS, Joern, CodeQL, SVF and Soot, and the acceptance tests are in `docs/design.md`.
