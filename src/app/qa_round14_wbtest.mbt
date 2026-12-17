///|
/// ROUND 14: the QA round driven by `moonbit_doWhy`'s advice on 0.1.52.
///
///   S1  the report states the analyzer's own version and argv in section 1;
///       the summary carries the same (pinned by `scripts/qa/root_package.mjs`);
///   S2  the parameter-array evidence shape no longer says "index assumed in
///       bounds" beside "length as modelled";
///   S3  a tainted value reaching abort/panic is TAINT-ABORT, not UNSUPPORTED;
///       UNSUPPORTED stays in the roster for compatibility;
///   S4  the section 0 table opens with the BUDGET-EXCEEDED coverage note
///       (max_steps included), and cluster ids are deterministic;
///   S5  a cluster is split by scope (project/test/dependency);
///   S6  the sidecar carries the cluster key (pinned by root_package.mjs).

///|
fn r14_input() -> ReportInput {
  let ast = r10_mod("pub fn f(x : Int) -> Int {\n  x + 1\n}\n")
  let run = run_module(ast, RunOptions::default())
  {
    coord: "demo/x",
    version: "1.0.0",
    pinning: "none",
    root: ".",
    target: "native",
    deps: [],
    files: 1,
    funcs: 1,
    stmts: 1,
    unsupported: 0,
    unsupported_shapes: Map([]),
    unsupported_kinds: 0,
    unsupported_expressions: 0,
    unsupported_expression_shapes: Map([]),
    inventory: MatchInventory::new(),
    issues: 0,
    cfgs: [],
    cfg_findings: [],
    run,
    taint: TaintGraph::new(),
    slices: [],
    coverage: None,
    opts: ReportOptions::default(),
    elapsed_ms: 0,
    level: 1,
    funnel: None,
    abstract_result: None,
    proof: None,
    abs_universe: 0,
    cfg_universe: 0,
  }
}

///|
test "r14 S1: the report states the analyzer version and command in section 1" {
  let md = render_report(
    r14_input(),
    analyzer_version="0.1.53",
    command_line="LunaFlow analyze --dir . --out _build/qa/x",
  )
  assert_true(md.contains("| Analyzer | LunaFlow 0.1.53 |"))
  assert_true(
    md.contains(
      "| Analyzer command | `LunaFlow analyze --dir . --out _build/qa/x` |",
    ),
  )
  // CONTROL: a caller that passes no analyzer version does not get a row
  // claiming one.
  let bare = render_report(r14_input())
  assert_true(!bare.contains("| Analyzer |"))
  assert_true(!bare.contains("| Analyzer command |"))
}

///|
test "r14 S2: parameter-array evidence shape no longer says assumed in bounds" {
  let neg = Finding::undecided(
    FTaintIndex,
    "md/a.mbt",
    1,
    "f",
    "tainted value reaches an array index / buffer offset",
    "dynamic+symbolic",
    0.8,
    "chars[i] = -1 (synthesized input; parameter array, length 0 as modelled, observed index is negative)",
  )
  assert_eq(
    neg.cluster_evidence(),
    "synthesized input; parameter array (length as modelled, observed index negative)",
  )
  let past = Finding::undecided(
    FTaintIndex,
    "md/a.mbt",
    2,
    "g",
    "tainted value reaches an array index / buffer offset",
    "dynamic+symbolic",
    0.8,
    "xs[i] = 4 (synthesized input; parameter array, length 2 as modelled, observed index is past the modelled length)",
  )
  assert_eq(
    past.cluster_evidence(),
    "synthesized input; parameter array (length as modelled, observed index past the modelled length)",
  )
  let plain = Finding::undecided(
    FTaintIndex,
    "md/a.mbt",
    3,
    "h",
    "tainted value reaches an array index / buffer offset",
    "dynamic+symbolic",
    0.8,
    "xs[i] = ? (synthesized input; parameter array, length 0 as modelled)",
  )
  assert_eq(
    plain.cluster_evidence(),
    "synthesized input; parameter array (length as modelled)",
  )
  // The contradictory wording is gone from every shape.
  assert_true(!neg.cluster_evidence().contains("assumed in bounds"))
  assert_true(!past.cluster_evidence().contains("assumed in bounds"))
  assert_true(!plain.cluster_evidence().contains("assumed in bounds"))
  // CONTROL: a non-parameter array keeps its own shape.
  let local_arr = Finding::undecided(
    FTaintIndex,
    "md/a.mbt",
    4,
    "k",
    "tainted value reaches an array index / buffer offset",
    "dynamic+symbolic",
    0.8,
    "xs[i] = ? (synthesized input; array length 64 as modelled)",
  )
  assert_eq(
    local_arr.cluster_evidence(),
    "synthesized input; array length as modelled",
  )
}

///|
test "r14 S3: a tainted abort is TAINT-ABORT, not UNSUPPORTED" {
  let tainted =
    #|pub fn pick(values : Array[Int], idx : Int) -> Unit {
    #|  let v = values[idx]
    #|  abort(v.to_string())
    #|}
    #|
  let res = run_abstract(r10_mod(tainted), 10, 100000)
  let mut aborts = 0
  let mut unsupported = 0
  for f in res.findings {
    if f.kind == FTaintAbort {
      aborts = aborts + 1
      assert_eq(f.kind.code(), "TAINT-ABORT")
      assert_eq(f.reason_code(), "TAINT-ABORT.may-parameter")
      assert_eq(f.severity(), "error")
      assert_true(f.assumption().contains("abort/panic sink"))
      assert_true(f.message.contains("may reach abort/panic"))
    }
    if f.kind == FUnsupported {
      unsupported = unsupported + 1
    }
  }
  assert_eq(aborts, 1)
  assert_eq(unsupported, 0)
  // Both families are still in the roster, and the generic one says why.
  let roster = family_roster()
  assert_true(roster.contains(FTaintAbort))
  assert_true(roster.contains(FUnsupported))
  assert_eq(family_title(FTaintAbort), "TaintedAbort")
  assert_true(family_property(FTaintAbort).contains("abort/panic"))
  assert_true(family_property(FUnsupported).contains("RESERVED"))
  // CONTROL: a literal abort is not a tainted abort.
  let literal =
    #|pub fn stop() -> Unit {
    #|  abort("literal")
    #|}
    #|
  let lres = run_abstract(r10_mod(literal), 10, 100000)
  let mut literal_aborts = 0
  for f in lres.findings {
    if f.kind == FTaintAbort {
      literal_aborts = literal_aborts + 1
    }
  }
  assert_eq(literal_aborts, 0)
}

///|
test "r14 S4/S5: clusters split by scope, ids are deterministic, opening names the budget" {
  let budget = Finding::undecided(
    FBudget,
    "md/a.mbt",
    10,
    "slow",
    "this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided",
    "dynamic",
    0.6,
    "function step budget max_steps=20",
  )
  let project = Finding::undecided(
    FTaintIndex,
    "md/a.mbt",
    11,
    "f",
    "tainted value from parameter `x` may reach an array index / buffer offset",
    "L2-abstract",
    0.6,
    "x[0]",
  )
  let testf = Finding::undecided(
    FTaintIndex,
    "md/a_test.mbt",
    12,
    "f",
    "tainted value from parameter `y` may reach an array index / buffer offset",
    "L2-abstract",
    0.6,
    "x[1]",
  )
  let dep = Finding::undecided(
    FTaintIndex,
    ".ref/core/a.mbt",
    13,
    "g",
    "tainted value from parameter `z` may reach an array index / buffer offset",
    "L2-abstract",
    0.6,
    "x[2]",
  )
  let clusters = finding_clusters([budget, project, testf, dep])
  // The three taint findings share a cluster across the three scopes; the
  // budget finding is its own cluster.
  assert_eq(clusters.length(), 2)
  let mut taint_at = -1
  let mut i = 0
  while i < clusters.length() {
    if clusters[i].rule == "TAINT-INDEX" {
      taint_at = i
    }
    i = i + 1
  }
  assert_true(taint_at >= 0)
  let tc = clusters[taint_at]
  assert_eq(tc.project, 1)
  assert_eq(tc.tests, 1)
  assert_eq(tc.dependency, 1)
  assert_eq(tc.total, 3)
  // Deterministic ids: another input order gives the same id for the same key.
  let again = finding_clusters([dep, testf, project, budget])
  assert_eq(again.length(), clusters.length())
  let mut k = 0
  while k < clusters.length() {
    assert_eq(again[k].id, clusters[k].id)
    assert_eq(again[k].rule, clusters[k].rule)
    assert_eq(again[k].reason, clusters[k].reason)
    k = k + 1
  }
  let table = cluster_table([budget, project, testf, dep], max_steps=20)
  assert_true(
    table.contains("**Coverage limit, not defects:** 1 of the 4 findings"),
  )
  assert_true(table.contains("`max_steps=20`"))
  assert_true(table.contains("`findings_actionable` = 3"))
  // Both tables carry the Cluster column, and the same cluster id is used in
  // the 0.1 and 0.2 tables for the cross-scope taint cluster.
  assert_true(
    table.contains(
      "| Cluster | Rule | Reason code | Message shape | Evidence shape | Project | Test | Total |",
    ),
  )
  assert_true(table.contains("| " + tc.id + " | TAINT-INDEX |"))
  assert_true(
    table.contains(
      "| Cluster | Rule | Reason code | Message shape | Evidence shape | Count |",
    ),
  )
  assert_true(table.contains("| " + tc.id + " | TAINT-INDEX |"))
  // CONTROL: a set with no budget findings says so instead.
  let clean = cluster_table([project], max_steps=2000)
  assert_true(
    clean.contains(
      "None of the 1 findings is a `BUDGET-EXCEEDED` coverage report",
    ),
  )
  assert_true(clean.contains("`max_steps=2000`"))
}
